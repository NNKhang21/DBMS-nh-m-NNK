-- Bước phụ sau TC03b, không phải TC08 và không thay cho TC03b.
-- Cố ý ghi số dư âm để kiểm chứng riêng CK_TaiKhoan_SoDuHienTai.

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
    select 1 from dbo.TaiKhoan
    where MaTK = 'TK-TC03b' and SoDuHienTai = 20000.00
)
    throw 51080, N'Chỉ làm bước phụ CHECK sau khi đã ghi nhận kết quả TC03b.', 1;

declare @SoDong int;
begin try
    begin transaction;
    update dbo.TaiKhoan
    set SoDuHienTai = -1.00
    where MaTK = 'TK-TC03b';
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 1
        throw 51081, N'Bước phụ CHECK không tác động đúng một dòng.', 1;
    rollback transaction;
    throw 51082, N'UPDATE âm không bị từ chối; đã hoàn tác, cần kiểm tra CHECK.', 1;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    select ERROR_NUMBER() as MaLoiThucTe
         , ERROR_MESSAGE() as ThongBaoLoiThucTe
         , @@TRANCOUNT as SoGiaoTacConMo;
    if ERROR_NUMBER() <> 547
       or CHARINDEX(N'CK_TaiKhoan_SoDuHienTai', ERROR_MESSAGE()) = 0
        throw;
end catch;
select MaTK, SoDuHienTai from dbo.TaiKhoan where MaTK = 'TK-TC03b';
go
