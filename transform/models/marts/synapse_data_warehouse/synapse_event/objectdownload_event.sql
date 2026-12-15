-- Schemachange (V2.56.0, V2.80.1) still creates this table before dbt runs, because the
-- schemachange-managed SYNAPSE_AGGREGATE.OBJECTDOWNLOAD_AGGREGATE reads from it.
-- dbt replaces it on deploy.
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
    dynamic_table_refresh_boundary({{ ref('stg_synapse__filedownload') }})
