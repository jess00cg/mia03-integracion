-- Dimensión de fechas generada: un día por fila, de 2018 a 2027.

with days as (

    select cast(range as date) as date_day
    from range(timestamp '2018-01-01', timestamp '2028-01-01', interval 1 day)

)

select
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    date_day                                      as "date",
    year(date_day)                                as year,
    month(date_day)                               as month,
    strftime(date_day, '%Y-%m')                   as year_month,
    dayname(date_day)                             as day_of_week
from days
