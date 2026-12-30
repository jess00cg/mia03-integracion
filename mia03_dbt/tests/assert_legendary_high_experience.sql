-- Regla de negocio de la clase: un Pokémon Legendary requiere experiencia base de 200 o más.

select
    pokemon_id,
    pokemon_name,
    power_tier,
    base_experience
from {{ ref('obt_pokemon') }}
where power_tier = 'Legendary'
  and base_experience < 200
