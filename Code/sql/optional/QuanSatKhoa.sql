-- Tùy chọn: cửa sổ C chỉ quan sát trong khi A giữ giao tác và B đang chờ.
-- Không gán quyền; quyền thực tế phải ghi vào biên bản.
use ETC_ThucNghiem;
go
set nocount on;
select SYSDATETIMEOFFSET() as ThoiDiemQuanSat
     , @@SPID as SessionQuanSat
     , HAS_PERMS_BY_NAME(null, null, 'VIEW SERVER STATE') as CoViewServerState
     , HAS_PERMS_BY_NAME(null, null, 'VIEW SERVER PERFORMANCE STATE') as CoViewPerformanceState;

begin try
    select R.session_id
         , R.status
         , R.command
         , R.blocking_session_id
         , R.wait_type
         , R.wait_time
         , R.wait_resource
         , R.open_transaction_count
    from sys.dm_exec_requests as R
    where R.database_id = DB_ID() and R.session_id <> @@SPID
    order by R.session_id;

    select L.request_session_id
         , L.resource_type
         , L.resource_description
         , L.resource_associated_entity_id
         , L.request_mode
         , L.request_status
    from sys.dm_tran_locks as L
    where L.resource_database_id = DB_ID()
      and L.request_session_id <> @@SPID
    order by L.request_session_id, L.resource_type;

    select W.session_id
         , W.wait_duration_ms
         , W.wait_type
         , W.blocking_session_id
         , W.resource_description
    from sys.dm_os_waiting_tasks as W
    where W.session_id in
    (
        select R.session_id from sys.dm_exec_requests as R
        where R.database_id = DB_ID() and R.session_id <> @@SPID
    )
    order by W.session_id;
end try
begin catch
    select ERROR_NUMBER() as MaLoiQuanSat, ERROR_MESSAGE() as LyDoKhongQuanSatDuoc;
end catch;
go
