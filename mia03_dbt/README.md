# mia03_dbt

Proyecto dbt de la Tarea 5 (MIA 03 – Introducción a la Ingeniería de Datos, FP-UNA).
Transforma en MotherDuck los datos que Airbyte cargó desde PokeAPI y GitHub.

## Capas

| Capa | Modelos | Materialización |
| --- | --- | --- |
| Staging | `stg_pokeapi__pokemon`, `stg_github__issues`, `stg_github__repositories`, `stg_github__issue_labels` | view |
| Intermediate | `int_github__issue_labels`, `int_github__issues_enriched`, `int_pokemon_with_types` | view |
| Marts | `fct_issues`, `dim_repository`, `dim_user`, `dim_label`, `dim_date`, `bridge_issue_labels`, `obt_issues`, `obt_pokemon` | table |

## Cómo ejecutarlo

```bash
pip install dbt-duckdb
mkdir -p ~/.dbt && cp profiles.example.yml ~/.dbt/profiles.yml
export MOTHERDUCK_TOKEN="<tu token>"   # nunca se guarda en el repositorio
dbt debug
dbt run
dbt docs generate && dbt docs serve --port 8080
```
