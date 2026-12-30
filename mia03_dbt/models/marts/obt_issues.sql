-- One Big Table: una fila por issue, lista para Metabase.

select
    issue_id,
    issue_number,
    title,
    state,
    state_reason,
    is_pull_request,
    comments_count,
    created_at,
    closed_at,
    created_year_month,
    days_to_close,
    author_login,
    author_type,
    author_association,
    repository_full_name,
    repository_language,
    repository_stars,
    label_1,
    label_2,
    label_3,
    labels_count
from {{ ref('int_github__issues_enriched') }}
