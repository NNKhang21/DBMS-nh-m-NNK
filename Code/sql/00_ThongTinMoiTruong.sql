-- Chạy trong từng Session A/B để lưu cấu hình thực tế trước một bộ chạy.
-- Không thay RCSI, SNAPSHOT, compatibility level hoặc mức cô lập tại đây.
use master;
go

select SYSDATETIMEOFFSET() as ThoiDiemGhiNhan
     , @@SERVERNAME as TenServer
     , SERVERPROPERTY('ServerName') as ServerName
     , SERVERPROPERTY('InstanceName') as InstanceName
     , SERVERPROPERTY('ProductVersion') as ProductVersion
     , SERVERPROPERTY('ProductLevel') as ProductLevel
     , SERVERPROPERTY('Edition') as Edition
     , SERVERPROPERTY('EngineEdition') as EngineEdition
     , @@VERSION as ThongTinDayDu;

select @@SPID as SessionID
     , S.program_name as ChuongTrinhKetNoi
     , S.host_name as TenMayClient
     , S.transaction_isolation_level as MaMucCoLap
     , case S.transaction_isolation_level
           when 0 then 'UNSPECIFIED'
           when 1 then 'READ UNCOMMITTED'
           when 2 then 'READ COMMITTED'
           when 3 then 'REPEATABLE READ'
           when 4 then 'SERIALIZABLE'
           when 5 then 'SNAPSHOT'
       end as MucCoLap
     , @@TRANCOUNT as SoGiaoTacDangMo
     , case when (16384 & @@OPTIONS) = 16384 then 'ON' else 'OFF' end as XACT_ABORT
     , case when (2 & @@OPTIONS) = 2 then 'ON' else 'OFF' end as IMPLICIT_TRANSACTIONS
from sys.dm_exec_sessions as S
where S.session_id = @@SPID;

select name as TenDatabase
     , compatibility_level as CompatibilityLevel
     , is_read_committed_snapshot_on as RCSI
     , snapshot_isolation_state_desc as SnapshotIsolation
     , collation_name as Collation
     , DATABASEPROPERTYEX(name, 'IsOptimizedLockingOn') as OptimizedLocking
from sys.databases
where name = N'ETC_ThucNghiem';

-- OptimizedLocking = NULL: không tự diễn giải thành OFF; xem phiên bản/quyền.
-- Docker/image/tag/volume/port/SSMS build và cấu hình máy ghi riêng theo README.
go
