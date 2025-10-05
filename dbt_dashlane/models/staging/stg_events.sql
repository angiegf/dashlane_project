with source as (

    select * from {{ source('public', 'events') }}

),

renamed as (

    select
        event_id,
        user_id,
        event_name,
        cast(to_timestamp(event_at) as date) as event_dt,
        to_timestamp(event_at) as event_date
    
    from source

)

select * from renamed