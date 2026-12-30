-- Ejemplo de la clase: extrae los tipos del JSON anidado de PokeAPI.

with pokemon as (

    select * from {{ ref('stg_pokeapi__pokemon') }}

)

select
    pokemon_id,
    pokemon_name,
    height,
    weight,
    base_experience,
    json_extract_string(types, '$[0].type.name') as type_primary,
    json_extract_string(types, '$[1].type.name') as type_secondary,
    loaded_at
from pokemon
