-- Consistencia: la OBT y la tabla de hechos deben tener la misma cantidad de issues.
-- Si devuelve una fila, algún join duplicó o perdió registros.

with fct as (

    select count(*) as filas from {{ ref('fct_issues') }}

),

obt as (

    select count(*) as filas from {{ ref('obt_issues') }}

)

select
    fct.filas as filas_fct,
    obt.filas as filas_obt
from fct, obt
where fct.filas <> obt.filas
