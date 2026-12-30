select
    label_id,
    label_name,
    color,
    description,
    is_default
from {{ ref('stg_github__issue_labels') }}
