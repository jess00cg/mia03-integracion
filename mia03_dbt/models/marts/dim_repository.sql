select
    repository_id,
    repository_full_name as full_name,
    repository_name,
    repository_language  as language,
    stargazers_count,
    forks_count,
    created_at
from {{ ref('stg_github__repositories') }}
