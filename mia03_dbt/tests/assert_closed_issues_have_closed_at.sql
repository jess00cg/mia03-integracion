-- Regla de negocio: todo issue cerrado debe tener fecha de cierre.
-- Si devuelve filas, el cálculo de días hasta el cierre quedaría incompleto.

select
    issue_id,
    state,
    closed_date_key
from {{ ref('fct_issues') }}
where state = 'closed'
  and closed_date_key is null
