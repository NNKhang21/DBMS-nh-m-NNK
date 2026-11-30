-- Bảng hỗ trợ ngoài bảy bảng nghiệp vụ: chụp số dư đầu kỳ/cuối ca theo từng ca.
-- Đặt trong schema riêng kq để không lẫn với bảy bảng nghiệp vụ ở dbo.
-- Chạy sau 02_TaoBang.sql và trước 03_DuLieuMoi.sql.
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

if OBJECT_ID(N'kq.KetQuaCa', N'U') is not null
    throw 51102, N'kq.KetQuaCa đã tồn tại; không tự xóa. Xem README.', 1;

if SCHEMA_ID(N'kq') is null
    exec (N'create schema kq');

begin try
    begin transaction;

    create table kq.KetQuaCa
    (
        MaCa varchar(10) not null
        , MaTK varchar(20) not null
        , ThoiDiem datetime2(0) not null
        , SoDuDauKy decimal(18, 2) not null
        , SoDuHienTai decimal(18, 2) not null
        , TongThanhToan decimal(18, 2) not null
        , TongDoanhThu decimal(18, 2) not null
        , constraint PK_KetQuaCa primary key (MaCa, MaTK)
        , constraint FK_KetQuaCa_TaiKhoan
            foreign key (MaTK) references dbo.TaiKhoan(MaTK)
        , constraint CK_KetQuaCa_SoDuDauKy check (SoDuDauKy >= 0)
        , constraint CK_KetQuaCa_SoDuHienTai check (SoDuHienTai >= 0)
    );

    commit transaction;
    print N'Đã tạo bảng hỗ trợ kq.KetQuaCa.';
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tạo bảng hỗ trợ: ' + ERROR_MESSAGE();
    throw;
end catch;
go
