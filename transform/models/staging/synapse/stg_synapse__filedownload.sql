with

source as (
    select * from {{ source('synapse_raw', 'filedownload') }}
),

staging as (
    select
        timestamp,
        user_id,
        project_id,
        file_handle_id,
        downloaded_file_handle_id,
        association_object_id,
        association_object_type,
        stack,
        instance,
        record_date,
        session_id
    from
        source
    where
        user_id is not null
        and association_object_id is not null
        and association_object_type is not null
        and record_date is not null
    -- Users often request a URL for the same object several times a day, but
    -- usually transfer it once. Count one download per user, object, and day.
    qualify row_number() over (
        partition by user_id, association_object_id, association_object_type, record_date
        order by timestamp desc
    ) = 1
)

select * from staging
