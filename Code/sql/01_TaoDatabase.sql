-- Tạo database riêng cho bài thực nghiệm ETC; không sửa Northwind.
-- ETC_ThucNghiem là tên thiết kế của gói mã, chưa phải cấu hình đã chạy.
use master;
go

if @@TRANCOUNT <> 0
begin
    raiserror(N'Hãy mở cửa sổ mới, không có giao tác đang mở.', 16, 1);
    return;
end;

set implicit_transactions off;

if DB_ID(N'ETC_ThucNghiem') is null
begin
    create database ETC_ThucNghiem;
    print N'Đã tạo ETC_ThucNghiem trên instance đang kết nối.';
end
else
    print N'Database đã tồn tại. Không xóa database hoặc dữ liệu hiện có.';

select name
     , compatibility_level
     , is_read_committed_snapshot_on
     , snapshot_isolation_state_desc
from sys.databases
where name = N'ETC_ThucNghiem';
go
