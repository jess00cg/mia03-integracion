-- Mart de PokeAPI, como el ejemplo de la clase.

select
    *,
    case
        when base_experience >= 200 then 'Legendary'
        when base_experience >= 100 then 'Strong'
        else 'Normal'
    end as power_tier
from {{ ref('int_pokemon_with_types') }}
