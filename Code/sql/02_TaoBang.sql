-- Tạo đúng 7 bảng nghiệp vụ theo Chương 3 với bộ tên chuẩn đã chốt:
-- MaTK, MaPT, LoaiPhuongTien, MucPhiApDung, MaDT, ThoiDiem.
-- DoanhThu có MaDT làm PK; MaGD là UQ + FK + NOT NULL.
-- TaiKhoan không chứa SoDuDauKy; số đầu kỳ được chụp ở bảng hỗ trợ kq.KetQuaCa (xem 06).
-- Chỉ chạy lần đầu trên database chưa có bảng người dùng.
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

if exists (select 1 from sys.tables where is_ms_shipped = 0)
    throw 51000, N'Database đã có bảng. Không tự xóa bảng; xem README.', 1;

begin try
    begin transaction;

    create table dbo.TaiKhoan
    (
        MaTK varchar(20) not null
        , TenChuTK nvarchar(100) not null
        , SoDuHienTai decimal(18, 2) not null
        , constraint PK_TaiKhoan primary key (MaTK)
        , constraint CK_TaiKhoan_SoDuHienTai check (SoDuHienTai >= 0)
    );

    create table dbo.PhuongTien
    (
        MaPT varchar(20) not null
        , BienSo varchar(15) not null
        , LoaiPhuongTien varchar(20) not null
        , MaTK varchar(20) not null
        , constraint PK_PhuongTien primary key (MaPT)
        , constraint UQ_PhuongTien_BienSo unique (BienSo)
        , constraint FK_PhuongTien_TaiKhoan
            foreign key (MaTK) references dbo.TaiKhoan(MaTK)
    );

    create table dbo.Tram
    (
        MaTram varchar(10) not null
        , TenTram nvarchar(100) not null
        , constraint PK_Tram primary key (MaTram)
    );

    create table dbo.MucPhi
    (
        MaTram varchar(10) not null
        , LoaiPhuongTien varchar(20) not null
        , SoTien decimal(18, 2) not null
        , constraint PK_MucPhi primary key (MaTram, LoaiPhuongTien)
        , constraint FK_MucPhi_Tram
            foreign key (MaTram) references dbo.Tram(MaTram)
        , constraint CK_MucPhi_SoTien check (SoTien > 0)
    );

    create table dbo.LuotQua
    (
        MaLuotQua varchar(30) not null
        , MaPT varchar(20) not null
        , MaTram varchar(10) not null
        , ThoiDiem datetime2(0) not null
        , MucPhiApDung decimal(18, 2) not null
        , TrangThai varchar(20) not null
            constraint DF_LuotQua_TrangThai default ('DANG_XU_LY')
        , constraint PK_LuotQua primary key (MaLuotQua)
        , constraint FK_LuotQua_PhuongTien
            foreign key (MaPT) references dbo.PhuongTien(MaPT)
        , constraint FK_LuotQua_Tram
            foreign key (MaTram) references dbo.Tram(MaTram)
        , constraint CK_LuotQua_MucPhiApDung check (MucPhiApDung > 0)
        , constraint CK_LuotQua_TrangThai check
            (TrangThai in ('DANG_XU_LY', 'DA_THU', 'KHONG_DU_SO_DU'))
    );

    create table dbo.GiaoDichThanhToan
    (
        MaGD varchar(33) not null
        , MaLuotQua varchar(30) not null
        , MaTK varchar(20) not null
        , SoTien decimal(18, 2) not null
        , ThoiDiem datetime2(0) not null
        , constraint PK_GiaoDichThanhToan primary key (MaGD)
        , constraint UQ_GiaoDichThanhToan_MaLuotQua unique (MaLuotQua)
        , constraint FK_GiaoDichThanhToan_LuotQua
            foreign key (MaLuotQua) references dbo.LuotQua(MaLuotQua)
        , constraint FK_GiaoDichThanhToan_TaiKhoan
            foreign key (MaTK) references dbo.TaiKhoan(MaTK)
        , constraint CK_GiaoDichThanhToan_SoTien check (SoTien > 0)
    );

    create table dbo.DoanhThu
    (
        MaDT varchar(33) not null
        , MaGD varchar(33) not null
        , SoTien decimal(18, 2) not null
        , ThoiDiem datetime2(0) not null
        , constraint PK_DoanhThu primary key (MaDT)
        , constraint UQ_DoanhThu_MaGD unique (MaGD)
        , constraint FK_DoanhThu_GiaoDichThanhToan
            foreign key (MaGD) references dbo.GiaoDichThanhToan(MaGD)
        , constraint CK_DoanhThu_SoTien check (SoTien > 0)
    );

    commit transaction;
    print N'Đã tạo lược đồ. Chạy 07_KiemTraCauTruc.sql để kiểm tra trên instance.';
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tạo lược đồ: ' + ERROR_MESSAGE();
    throw;
end catch;
go
