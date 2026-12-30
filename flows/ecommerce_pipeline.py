"""Pipeline ELT de Maven Fuzzy Factory orquestado con Prefect 3.

MySQL --(Airbyte)--> MotherDuck --(dbt build)--> marts para Metabase.

Uso:
    python flows/ecommerce_pipeline.py            # una ejecución
    python flows/ecommerce_pipeline.py --serve    # deployment con schedule diario
"""

import os
import subprocess
import sys
import time

import httpx
from dotenv import load_dotenv
from prefect import flow, get_run_logger, task

load_dotenv(os.path.join(os.path.dirname(__file__), ".env"))

AIRBYTE_API_URL = os.environ["AIRBYTE_API_URL"].rstrip("/")
AIRBYTE_CONNECTION_ID = os.environ["AIRBYTE_CONNECTION_ID"]
AIRBYTE_CLIENT_ID = os.environ["AIRBYTE_CLIENT_ID"]
AIRBYTE_CLIENT_SECRET = os.environ["AIRBYTE_CLIENT_SECRET"]
DBT_PROJECT_DIR = os.environ["DBT_PROJECT_DIR"]
DBT_PROFILES_DIR = os.environ.get("DBT_PROFILES_DIR", os.path.expanduser("~/.dbt"))

FAILED_STATES = {"failed", "cancelled"}


def airbyte_headers(client: httpx.Client) -> dict:
    """Pide un token nuevo: en Airbyte OSS los tokens duran pocos minutos."""
    response = client.post(
        f"{AIRBYTE_API_URL}/applications/token",
        json={
            "client_id": AIRBYTE_CLIENT_ID,
            "client_secret": AIRBYTE_CLIENT_SECRET,
            "grant-type": "client_credentials",
        },
    )
    response.raise_for_status()
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


@task(retries=2, retry_delay_seconds=60, log_prints=True)
def sync_airbyte(poll_seconds: int = 15, timeout_minutes: int = 60) -> int:
    logger = get_run_logger()
    with httpx.Client(timeout=30) as client:
        created = client.post(
            f"{AIRBYTE_API_URL}/jobs",
            headers=airbyte_headers(client),
            json={"jobType": "sync", "connectionId": AIRBYTE_CONNECTION_ID},
        )
        created.raise_for_status()
        job_id = created.json()["jobId"]
        logger.info(f"Sync de Airbyte iniciado: job {job_id}")

        deadline = time.time() + timeout_minutes * 60
        while time.time() < deadline:
            job = client.get(
                f"{AIRBYTE_API_URL}/jobs/{job_id}",
                headers=airbyte_headers(client),
            )
            job.raise_for_status()
            status = job.json()["status"]
            logger.info(f"Job {job_id}: {status}")
            if status == "succeeded":
                return job_id
            if status in FAILED_STATES:
                raise RuntimeError(f"El sync de Airbyte terminó en estado {status}")
            time.sleep(poll_seconds)

    raise TimeoutError(f"El sync de Airbyte no terminó en {timeout_minutes} minutos")


@task(retries=1, retry_delay_seconds=30, log_prints=True)
def build_dbt(select: str | None = None) -> None:
    logger = get_run_logger()
    command = ["dbt", "build", "--profiles-dir", DBT_PROFILES_DIR]
    if select:
        command += ["--select", select]
    logger.info("Ejecutando: " + " ".join(command))

    result = subprocess.run(
        command, cwd=DBT_PROJECT_DIR, capture_output=True, text=True, env=os.environ.copy()
    )
    for line in result.stdout.splitlines():
        logger.info(line)
    if result.returncode != 0:
        logger.error(result.stderr)
        raise RuntimeError("dbt build falló: revisar los logs de esta task")


@flow(name="Ecommerce ELT Pipeline", log_prints=True)
def ecommerce_pipeline(run_extract: bool = True, dbt_select: str | None = None) -> dict:
    if run_extract:
        sync_airbyte()
    build_dbt(select=dbt_select)
    return {"status": "success"}


@flow(name="dbt Only Pipeline", log_prints=True)
def dbt_only_pipeline(select: str | None = None) -> None:
    build_dbt(select=select)


if __name__ == "__main__":
    if "--serve" in sys.argv:
        ecommerce_pipeline.serve(
            name="ecommerce-daily",
            cron="0 6 * * *",
            parameters={"run_extract": True, "dbt_select": None},
            tags=["ecommerce", "mia03"],
        )
    else:
        ecommerce_pipeline()
