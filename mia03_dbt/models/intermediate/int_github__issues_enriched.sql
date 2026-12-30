-- Issues con su repositorio, claves de fecha, tiempo de cierre y primeras etiquetas.

with issues as (

    select * from {{ ref('stg_github__issues') }}

),

repositories as (

    select * from {{ ref('stg_github__repositories') }}

)

select
    i.issue_id,
    i.issue_number,
    i.title,
    i.state,
    i.state_reason,
    i.is_pull_request,
    i.comments_count,
    i.author_id,
    i.author_login,
    i.author_type,
    i.author_association,
    r.repository_id,
    i.repository_full_name,
    r.repository_language,
    r.stargazers_count                                  as repository_stars,
    i.created_at,
    i.closed_at,
    strftime(i.created_at, '%Y-%m')                     as created_year_month,
    cast(strftime(i.created_at, '%Y%m%d') as integer)   as created_date_key,
    cast(strftime(i.closed_at, '%Y%m%d') as integer)    as closed_date_key,
    date_diff('day', i.created_at, i.closed_at)         as days_to_close,
    json_extract_string(i.labels, '$[0].name')          as label_1,
    json_extract_string(i.labels, '$[1].name')          as label_2,
    json_extract_string(i.labels, '$[2].name')          as label_3,
    coalesce(json_array_length(i.labels), 0)            as labels_count
from issues i
left join repositories r
    on r.repository_full_name = i.repository_full_name
