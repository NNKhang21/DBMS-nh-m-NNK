-- TC03 biến thể (độ trễ trước UPDATE), Session A; phải mở hai cửa sổ SSMS có @@SPID khác nhau.
-- A: giữ 15 giây sau UPDATE; B: chạy ngay trong khoảng A đang giữ giao tác.
-- Không SELECT TaiKhoan trước EXEC: nếu có, B có thể chờ ngay tại SELECT.
-- Chụp dữ liệu đầu kỳ bằng 08_XemDuLieu.sql TRƯỚC KHI khởi chạy A/B.

use ETC_ThucNghiem;
go

if @@TRANCOUNT <> 0
begin
    raiserror(N'Hãy mở cửa sổ mới, không có giao tác đang mở.', 16, 1);
    return;
end;

set implicit_transactions off;
set nocount on;
set xact_abort on;
set transaction isolation level read committed;

select @@SPID as SessionID, N'TC03 Session A' as Phien, SYSDATETIME() as BatDau;
exec dbo.usp_ThuPhi_P1
    @MaLuotQua = 'LQ-TC03-A'
    , @GiuKhoaGiay = 15
    , @GayLoiSauTru = 0
    , @TreTruocUpdate = 3;
select @@SPID as SessionID, N'TC03 Session A' as Phien, SYSDATETIME() as KetThuc;
-- Chỉ đọc số dư sau khi cả A/B kết thúc để lấy kết quả cuối của ca.
go
