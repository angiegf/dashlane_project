{% set column_names = dbt_utils.get_filtered_columns_in_relation(
    from=ref('int_events_count_by_day'),
    except=['user_id']
) %}

with user_attributes as (

    select * from {{ ref('stg_user_attributes') }}

),
user_event_counts_by_day0 as (

    select 
        user_id,
        {% for column_name in column_names %}
            case when sum({{ column_name }}) > 0 then 1 else 0 end as flag_{{ column_name | replace('_count', '') }}_day0,
            sum({{ column_name }}) as {{ column_name }}_day0
            {% if not loop.last %},{% endif %}
        {% endfor %}

    from {{ ref('int_events_count_by_day') }}
    where days_since_account_creation = 0
    group by 1

),
user_event_counts_total as (
    select 
        user_id,
        {% for column_name in column_names %}
        -- Create a flag indicating if the event ever occurred
            case when sum({{ column_name }}) > 0 then 1 else 0 end as flag_{{ column_name | replace('_count', '') }},
        -- Create a total count of the event occurrences
            sum({{ column_name }}) as {{ column_name }}_total{% if not loop.last %},{% endif %}
        {% endfor %},
        -- Create a total count of all events
        {% for column_name in column_names %}
            sum({{ column_name}})
            {% if not loop.last %}+{% endif %}
        {% endfor %} as total_events_count
    from {{ ref('int_events_count_by_day') }}
    group by 1
),
user_days_to_first_event as (
    select 
        user_id,
        {% for column_name in column_names %}
            min(case when {{ column_name }} > 0 then days_since_account_creation end) as days_to_first_{{ column_name | replace('_count', '') }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from {{ ref('int_events_count_by_day') }}
    group by 1
),
user_unique_event_count as (
    select 
        user_id,
        {% for column_name in column_names %}
            case when sum({{ column_name }}) > 0 then 1 else 0  end
            {% if not loop.last %}+{% endif %}
        {% endfor %} as unique_event_count
    from {{ ref('int_events_count_by_day') }}
    group by 1
)

select
    ua.user_id,
    ua.creation_app_platform,
    ua.creation_device,
    ua.flag_retained_4_weeks,
    ua.user_created_dt,
    flag_add_new_password_to_vault_day0,
    flag_log_in_to_dashlane_day0,
    flag_perform_autofill_day0,
    flag_generate_password_day0,
    flag_add_new_payment_method_to_vault_day0,
    flag_add_new_personal_document_to_vault_day0,   
    add_new_password_to_vault_count_day0,
    log_in_to_dashlane_count_day0,
    perform_autofill_count_day0,
    generate_password_count_day0,
    add_new_payment_method_to_vault_count_day0,
    add_new_personal_document_to_vault_count_day0,
    flag_add_new_password_to_vault,
    flag_log_in_to_dashlane,
    flag_perform_autofill,
    flag_generate_password,
    flag_add_new_payment_method_to_vault,
    flag_add_new_personal_document_to_vault,
    add_new_password_to_vault_count_total,
    log_in_to_dashlane_count_total,
    perform_autofill_count_total,
    generate_password_count_total,
    add_new_payment_method_to_vault_count_total,
    add_new_personal_document_to_vault_count_total,
    total_events_count,
    days_to_first_add_new_password_to_vault,
    days_to_first_log_in_to_dashlane,
    days_to_first_perform_autofill,
    days_to_first_generate_password,
    days_to_first_add_new_payment_method_to_vault,
    days_to_first_add_new_personal_document_to_vault,
    unique_event_count
from user_attributes as ua
left join user_event_counts_by_day0 as uecd0
    on ua.user_id = uecd0.user_id
left join user_event_counts_total as uect
    on ua.user_id =uect.user_id
left join user_days_to_first_event as udtfe
    on ua.user_id = udtfe.user_id
left join user_unique_event_count as uuec
    on ua.user_id = uuec.user_id
where ua.flag_valid_retention = 1
