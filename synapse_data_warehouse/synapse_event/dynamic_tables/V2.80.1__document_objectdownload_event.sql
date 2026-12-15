USE SCHEMA {{database_name}}.SYNAPSE_EVENT; --noqa: JJ01,PRS,TMP

COMMENT ON DYNAMIC TABLE OBJECTDOWNLOAD_EVENT IS 'This dynamic table, indexed by the USER_ID, ASSOCIATION_OBJECT_ID, ASSOCIATION_OBJECT_TYPE and RECORD_DATE columns, contains file handle download events. We only record the most recent download of an object per user per day, so a user downloading the same object – uniquely identified by `ASSOCIATION_OBJECT_ID` and `ASSOCIATION_OBJECT_TYPE` – multiple times in a single day counts as a single download record.

## What one row represents

This table''s source, `SYNAPSE_RAW.FILEDOWNLOAD`, does not directly capture an entity download by a client. Instead, it captures each time Synapse generates a pre-signed URL for a file, attachment, or bulk download, all of which correspond to a file handle. The URL may ultimately go unused, or the transfer may fail or be interrupted, so a row merely provides indirect evidence of a download. The Platform team performed a comparison of pre-signed URL events with actual data egress from Synapse and found that a typical Synapse user will request a pre-signed URL for a file handle multiple times a day but only download each file handle once. Hence this is the measure we adopt in this table as a "download". The Platform report found that estimating egress in this manner resulted in a roughly 8% higher egress estimate than true egress. You can read the full report here: [Reconcile Synapse Download Records with S3 Egress charges|https://sagebionetworks.jira.com/wiki/x/DoBptQ].

## Entity previews versus downloads

Viewing a file entity''s page in the browser can generate a download record in this table even when the user never clicks Download. The web client will either fetch a generated preview file handle or fetch the original file handle to render it in the browser. You can differentiate between preview and original file handles by joining the `FILE_HANDLE_ID` column to the `FILE_EVENT` table and inspecting the `IS_PREVIEW` column.

Nevertheless, it''s not always possible to determine whether a download of the original file handle was due to viewing the object in the browser or due to downloading the object by clicking Download. The web client will download the original file handle whenever it has a supported renderer for that file, even if Synapse has generated a separate preview. This includes PDFs, supported image formats (e.g., JPG, PNG, TIFF), and recognized code files. Otherwise, the client uses the generated preview handle if one is available and supported.';

COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.TIMESTAMP IS 'The time Synapse queued the retained event for recording after generating the pre-signed URL. Used to select the latest event in each daily group.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.USER_ID IS 'PRIMARY KEY (Composite). Synapse user ID associated with the request that generated the pre-signed URL.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.PROJECT_ID IS 'ID of the project containing the associated entity. Applies to FileEntity and TableEntity.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.FILE_HANDLE_ID IS 'ID of the file handle associated with the retained event. It can identify an original file or a generated preview. Join to FILE_EVENT.ID and inspect IS_PREVIEW to identify the handle type. An original handle may be requested for preview rendering in the browser.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.DOWNLOADED_FILE_HANDLE_ID IS 'ID of the file handle for which Synapse generated the URL. For a bulk download, this identifies the ZIP or package and FILE_HANDLE_ID identifies a member file. For a direct request, the two IDs are the same.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.ASSOCIATION_OBJECT_ID IS 'PRIMARY KEY (Composite). ID of the Synapse object associated with the file handle, without the syn prefix where applicable.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.ASSOCIATION_OBJECT_TYPE IS 'PRIMARY KEY (Composite). Type of the Synapse object associated with the file handle, such as FileEntity, TableEntity, WikiAttachment, WikiMarkdown, UserProfileAttachment, MessageAttachment, or TeamAttachment.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.STACK IS 'Synapse stack that processed the request, such as prod or dev.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.INSTANCE IS 'Version of the Synapse stack that processed the request.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.RECORD_DATE IS 'PRIMARY KEY (Composite). Date derived from the event TIMESTAMP. Use this column for date-range filters.';
COMMENT ON COLUMN OBJECTDOWNLOAD_EVENT.SESSION_ID IS 'UUID of the API request associated with the retained URL event. Join to PROCESSEDACCESSRECORD on SESSION_ID for more context about the request.';
