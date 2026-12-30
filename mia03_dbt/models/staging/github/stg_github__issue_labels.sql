with source as (

    select * from {{ source('raw', 'github_issue_labels') }}

),

renamed as (

    select
        id                    as label_id,
        name                  as label_name,
        color,
        description,
        "default"             as is_default,
        repository            as repository_full_name,
        _airbyte_extracted_at as loaded_at
    from source

)

select * from renamed
