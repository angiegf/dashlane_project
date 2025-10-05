{% set event_names = dbt_utils.get_column_values(
    table=ref('stg_events'),
    column='event_name'
) %}

with events as (
    select user_id, event_dt, event_name
    from {{ ref('stg_events') }}
),

account_creation as (
    select user_id, user_created_dt
    from {{ ref('stg_user_attributes') }}
),

user_event_counts_by_day as (
    select
        e.user_id,
        event_dt - user_created_dt as days_since_account_creation,
        {% for event_name in event_names %}
            sum(case when event_name = '{{ event_name }}' then 1 else 0 end) as {{ event_name }}_count{% if not loop.last %},{% endif %}
        {% endfor %}

    from events as e
    left join account_creation as a 
        on e.user_id = a.user_id
    group by 1,2
)

select *
from user_event_counts_by_day