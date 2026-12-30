-- Una fila por par issue-etiqueta: "desarma" el array JSON labels de cada issue.

with issues as (

    select issue_id, labels
    from {{ ref('stg_github__issues') }}

),

exploded as (

    select
        issue_id,
        unnest(from_json(labels, '["JSON"]')) as label
    from issues

)

select
    issue_id,
    cast(label ->> 'id' as bigint) as label_id,
    label ->> 'name'               as label_name
from exploded
