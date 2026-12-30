with source as (

    select * from {{ source('raw', 'github_repositories') }}

),

renamed as (

    select
        id                    as repository_id,
        full_name             as repository_full_name,
        name                  as repository_name,
        language              as repository_language,
        stargazers_count,
        forks_count,
        created_at,
        _airbyte_extracted_at as loaded_at
    from source

)

select * from renamed
