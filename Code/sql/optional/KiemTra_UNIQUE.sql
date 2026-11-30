-- Bước phụ sau TC04; độc lập với kiểm tra kết quả đã lưu của procedure.
-- MaGD MỚI nhưng MaLuotQua CŨ: nhắm đúng UNIQUE(MaLuotQua), không chỉ PK(MaGD).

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

if not exists
(
    select 1 from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC04'
)
    throw 51083, N'Cần hoàn thành và lưu kết quả TC04 trước bước phụ UNIQUE.', 1;
if exists
(
    select 1 from dbo.GiaoDichThanhToan where MaGD = 'GD-THU-TRUNG-TC04'
)
    throw 51084, N'Mã GD thử đã tồn tại; không thể tách bằng chứng PK và UNIQUE.', 1;

declare @SoDong int;
begin try
    begin transaction;
    insert into dbo.GiaoDichThanhToan
        (MaGD, MaLuotQua, MaTK, SoTien, ThoiDiem)
    values ('GD-THU-TRUNG-TC04', 'LQ-TC04', 'TK-TC04', 30000.00, SYSDATETIME());
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 1
        throw 51085, N'Bước phụ UNIQUE không thử đúng một INSERT.', 1;
    rollback transaction;
    throw 51086, N'INSERT trùng không bị từ chối; đã hoàn tác, cần kiểm tra UNIQUE.', 1;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    select ERROR_NUMBER() as MaLoiThucTe
         , ERROR_MESSAGE() as ThongBaoLoiThucTe
         , @@TRANCOUNT as SoGiaoTacConMo;
    if ERROR_NUMBER() not in (2601, 2627)
       or CHARINDEX(N'UQ_GiaoDichThanhToan_MaLuotQua', ERROR_MESSAGE()) = 0
        throw;
end catch;
select MaGD, MaLuotQua, SoTien
from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC04';
go

-- Bước phụ UNIQUE thứ hai (mục 4.5.3): INSERT doanh thu lần hai cho cùng MaGD, MaDT MỚI.
-- Nhắm đúng UQ_DoanhThu_MaGD; PK(MaDT) không bị vi phạm vì MaDT mới.
if not exists
(
    select 1 from dbo.DoanhThu where MaGD = 'GD-LQ-TC04'
)
    throw 51087, N'Cần có doanh thu của GD-LQ-TC04 (TC04) trước bước phụ UNIQUE doanh thu.', 1;

begin try
    begin transaction;
    insert into dbo.DoanhThu (MaDT, MaGD, SoTien, ThoiDiem)
    values ('DT-THU-TRUNG-TC04', 'GD-LQ-TC04', 30000.00, SYSDATETIME());
    rollback transaction;
    throw 51088, N'INSERT doanh thu trùng MaGD không bị từ chối; đã hoàn tác, cần kiểm tra UNIQUE.', 1;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    select ERROR_NUMBER() as MaLoiThucTe
         , ERROR_MESSAGE() as ThongBaoLoiThucTe
         , @@TRANCOUNT as SoGiaoTacConMo;
    if ERROR_NUMBER() not in (2601, 2627)
       or CHARINDEX(N'UQ_DoanhThu_MaGD', ERROR_MESSAGE()) = 0
        throw;
end catch;
select MaDT, MaGD, SoTien from dbo.DoanhThu where MaGD = 'GD-LQ-TC04';
go
