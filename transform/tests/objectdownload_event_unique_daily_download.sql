-- Snowflake does not enforce primary keys on dynamic tables.
select
    user_id,
    association_object_id,
    association_object_type,
    record_date
from {{ ref('objectdownload_event') }}
group by
    user_id,
    association_object_id,
    association_object_type,
    record_date
having count(*) > 1
