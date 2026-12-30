-- Autores de issues, tomados del campo JSON user.

select
    author_id               as user_id,
    any_value(author_login) as login,
    any_value(author_type)  as user_type
from {{ ref('stg_github__issues') }}
where author_id is not null
group by author_id
