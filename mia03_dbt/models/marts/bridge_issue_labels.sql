-- Relación muchos a muchos entre issues y etiquetas.

select distinct
    issue_id,
    label_id
from {{ ref('int_github__issue_labels') }}
where label_id is not null
