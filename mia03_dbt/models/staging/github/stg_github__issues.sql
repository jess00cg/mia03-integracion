with source as (

    select * from {{ source('raw', 'github_issues') }}

),

renamed as (

    select
        id                                   as issue_id,
        number                               as issue_number,
        title,
        state,
        state_reason,
        repository                           as repository_full_name,
        user_id                              as author_id,
        "user" ->> 'login'                   as author_login,
        "user" ->> 'type'                    as author_type,
        author_association,
        coalesce(pull_request ->> 'url', '') <> '' as is_pull_request,
        comments                             as comments_count,
        labels,
        created_at,
        closed_at,
        updated_at,
        _airbyte_extracted_at                as loaded_at
    from source

)

select * from renamed
