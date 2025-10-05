with source as (

    select * from {{ source('public', 'user_attributes') }}

),

renamed as (

    select
        user_id,
        creation_app_platform,
        case 
            when creation_app_platform in ('saex','web','catalyst') then 'desktop' 
            else 'mobile'
        end as creation_device,
        user_retained_4_weeks as flag_retained_4_weeks,
        user_created_on as user_created_dt,
        case 
            when user_retained_4_weeks in (0,1) then 1 
            else 0 
        end as flag_valid_retention
    
    from source

)

select * from renamed