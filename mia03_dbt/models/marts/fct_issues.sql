-- Grano: un issue o pull request.

select
    issue_id,
    issue_number,
    repository_id,
    author_id,
    created_date_key,
    closed_date_key,
    state,
    state_reason,
    author_association,
    is_pull_request,
    comments_count,
    days_to_close
from {{ ref('int_github__issues_enriched') }}
