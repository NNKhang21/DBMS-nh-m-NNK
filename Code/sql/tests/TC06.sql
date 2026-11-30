-- TC06: lỗi kiểm thử giữa giao tác, bốn lần chạy (mục 4.5.3 và 5.1.1):
--   điểm 1 = sau UPDATE trừ tiền (51006); điểm 2 = sau INSERT thanh toán, trước INSERT doanh thu (51022);
--   mỗi điểm chạy với SET XACT_ABORT ON và OFF.
-- Sau mỗi lần lỗi phải ROLLBACK: số dư và trạng thái trở về như trước, nên bốn lần chạy dùng chung LQ-TC06.
-- Mỗi lần chỉ chấp nhận ĐÚNG mã lỗi của điểm tiêm; mã khác bị THROW lại để đánh dấu lần chạy thất bại.
-- XACT_STATE/@@TRANCOUNT trước và sau ROLLBACK do dbo.usp_ThuPhi_P1 xuất trong CATCH (05_ThuTucThuPhi_P1.sql);
-- wrapper này chạy sau khi thủ tục đã rollback nên chỉ ghi lại trạng thái sau rollback.
-- Sau mỗi lần có kiểm tra bất biến (51065–51068): số dư 100.000, LQ-TC06 DANG_XU_LY, 0 thanh toán, 0 doanh thu.
use ETC_ThucNghiem;
go

if @@TRANCOUNT <> 0
begin
    raiserror(N'Hãy mở cửa sổ mới, không có giao tác đang mở.', 16, 1);
    return;
end;

set implicit_transactions off;
set nocount on;
set transaction isolation level read committed;

if not exists
(
    select 1
    from dbo.TaiKhoan as T
        inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC06'
    where T.MaTK = 'TK-TC06'
      and K.SoDuDauKy = 100000.00 and T.SoDuHienTai = 100000.00
)
or not exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua = 'LQ-TC06' and TrangThai = 'DANG_XU_LY'
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua = 'LQ-TC06'
)
    throw 51043, N'Fixture TC06 không ở trạng thái đầu; xem nguyên tắc reset.', 1;

select N'TC06 trước các lần gây lỗi' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
select T.MaTK, T.SoDuHienTai
     , (select count(*) from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC06') as SoThanhToan
     , (select TrangThai from dbo.LuotQua where MaLuotQua = 'LQ-TC06') as TrangThaiLuot
from dbo.TaiKhoan as T
where T.MaTK = 'TK-TC06';
go

-- Lần 1: lỗi điểm 1 (sau UPDATE trừ tiền); XACT_ABORT ON.
begin try
    exec dbo.usp_ThuPhi_P1
        @MaLuotQua = 'LQ-TC06'
        , @GiuKhoaGiay = 0
        , @GayLoiSauTru = 1
        , @GayLoiSauThanhToan = 0
        , @XactAbort = 1;
    throw 51061, N'TC06 lần 1 không phát sinh lỗi kiểm thử như đã yêu cầu.', 1;
end try
begin catch
    select N'TC06 lần 1' as LanChay
         , ERROR_NUMBER() as MaLoiThucTe
         , ERROR_MESSAGE() as ThongBaoLoiThucTe
         , XACT_STATE() as XACT_STATE_SauRollbackCuaThuTuc
         , @@TRANCOUNT as SoGiaoTacConMo;
    if ERROR_NUMBER() <> 51006
        throw;
end catch;
go

select N'TC06 lần 1 sau ROLLBACK' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
select T.MaTK, T.SoDuHienTai
     , (select count(*) from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC06') as SoThanhToan
     , (select count(*) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaLuotQua = 'LQ-TC06') as SoDoanhThu
     , (select TrangThai from dbo.LuotQua where MaLuotQua = 'LQ-TC06') as TrangThaiLuot
     , XACT_STATE() as XACT_STATE_SauRollback
     , @@TRANCOUNT as TranCountSauRollback
from dbo.TaiKhoan as T
where T.MaTK = 'TK-TC06';

if not exists
(
    select 1 from dbo.TaiKhoan
    where MaTK = 'TK-TC06' and SoDuHienTai = 100000.00
)
or not exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua = 'LQ-TC06' and TrangThai = 'DANG_XU_LY'
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua = 'LQ-TC06'
)
or exists
(
    select 1 from dbo.DoanhThu
    where MaGD = 'GD-LQ-TC06'
)
or XACT_STATE() <> 0
or @@TRANCOUNT <> 0
    throw 51065, N'TC06 lần 1: sau ROLLBACK dữ liệu hoặc giao tác không trở về trạng thái đầu.', 1;
print N'TC06 lần 1: bất biến sau ROLLBACK đạt.';
go

-- Lần 2: lỗi điểm 1 (sau UPDATE trừ tiền); XACT_ABORT OFF.
begin try
    exec dbo.usp_ThuPhi_P1
        @MaLuotQua = 'LQ-TC06'
        , @GiuKhoaGiay = 0
        , @GayLoiSauTru = 1
        , @GayLoiSauThanhToan = 0
        , @XactAbort = 0;
    throw 51062, N'TC06 lần 2 không phát sinh lỗi kiểm thử như đã yêu cầu.', 1;
end try
begin catch
    select N'TC06 lần 2' as LanChay
         , ERROR_NUMBER() as MaLoiThucTe
         , ERROR_MESSAGE() as ThongBaoLoiThucTe
         , XACT_STATE() as XACT_STATE_SauRollbackCuaThuTuc
         , @@TRANCOUNT as SoGiaoTacConMo;
    if ERROR_NUMBER() <> 51006
        throw;
end catch;
go

select N'TC06 lần 2 sau ROLLBACK' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
select T.MaTK, T.SoDuHienTai
     , (select count(*) from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC06') as SoThanhToan
     , (select count(*) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaLuotQua = 'LQ-TC06') as SoDoanhThu
     , (select TrangThai from dbo.LuotQua where MaLuotQua = 'LQ-TC06') as TrangThaiLuot
     , XACT_STATE() as XACT_STATE_SauRollback
     , @@TRANCOUNT as TranCountSauRollback
from dbo.TaiKhoan as T
where T.MaTK = 'TK-TC06';

if not exists
(
    select 1 from dbo.TaiKhoan
    where MaTK = 'TK-TC06' and SoDuHienTai = 100000.00
)
or not exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua = 'LQ-TC06' and TrangThai = 'DANG_XU_LY'
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua = 'LQ-TC06'
)
or exists
(
    select 1 from dbo.DoanhThu
    where MaGD = 'GD-LQ-TC06'
)
or XACT_STATE() <> 0
or @@TRANCOUNT <> 0
    throw 51066, N'TC06 lần 2: sau ROLLBACK dữ liệu hoặc giao tác không trở về trạng thái đầu.', 1;
print N'TC06 lần 2: bất biến sau ROLLBACK đạt.';
go

-- Lần 3: lỗi điểm 2 (sau INSERT thanh toán, trước INSERT doanh thu); XACT_ABORT ON.
begin try
    exec dbo.usp_ThuPhi_P1
        @MaLuotQua = 'LQ-TC06'
        , @GiuKhoaGiay = 0
        , @GayLoiSauTru = 0
        , @GayLoiSauThanhToan = 1
        , @XactAbort = 1;
    throw 51063, N'TC06 lần 3 không phát sinh lỗi kiểm thử như đã yêu cầu.', 1;
end try
begin catch
    select N'TC06 lần 3' as LanChay
         , ERROR_NUMBER() as MaLoiThucTe
         , ERROR_MESSAGE() as ThongBaoLoiThucTe
         , XACT_STATE() as XACT_STATE_SauRollbackCuaThuTuc
         , @@TRANCOUNT as SoGiaoTacConMo;
    if ERROR_NUMBER() <> 51022
        throw;
end catch;
go

select N'TC06 lần 3 sau ROLLBACK' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
select T.MaTK, T.SoDuHienTai
     , (select count(*) from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC06') as SoThanhToan
     , (select count(*) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaLuotQua = 'LQ-TC06') as SoDoanhThu
     , (select TrangThai from dbo.LuotQua where MaLuotQua = 'LQ-TC06') as TrangThaiLuot
     , XACT_STATE() as XACT_STATE_SauRollback
     , @@TRANCOUNT as TranCountSauRollback
from dbo.TaiKhoan as T
where T.MaTK = 'TK-TC06';

if not exists
(
    select 1 from dbo.TaiKhoan
    where MaTK = 'TK-TC06' and SoDuHienTai = 100000.00
)
or not exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua = 'LQ-TC06' and TrangThai = 'DANG_XU_LY'
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua = 'LQ-TC06'
)
or exists
(
    select 1 from dbo.DoanhThu
    where MaGD = 'GD-LQ-TC06'
)
or XACT_STATE() <> 0
or @@TRANCOUNT <> 0
    throw 51067, N'TC06 lần 3: sau ROLLBACK dữ liệu hoặc giao tác không trở về trạng thái đầu.', 1;
print N'TC06 lần 3: bất biến sau ROLLBACK đạt.';
go

-- Lần 4: lỗi điểm 2 (sau INSERT thanh toán, trước INSERT doanh thu); XACT_ABORT OFF.
begin try
    exec dbo.usp_ThuPhi_P1
        @MaLuotQua = 'LQ-TC06'
        , @GiuKhoaGiay = 0
        , @GayLoiSauTru = 0
        , @GayLoiSauThanhToan = 1
        , @XactAbort = 0;
    throw 51064, N'TC06 lần 4 không phát sinh lỗi kiểm thử như đã yêu cầu.', 1;
end try
begin catch
    select N'TC06 lần 4' as LanChay
         , ERROR_NUMBER() as MaLoiThucTe
         , ERROR_MESSAGE() as ThongBaoLoiThucTe
         , XACT_STATE() as XACT_STATE_SauRollbackCuaThuTuc
         , @@TRANCOUNT as SoGiaoTacConMo;
    if ERROR_NUMBER() <> 51022
        throw;
end catch;
go

select N'TC06 lần 4 sau ROLLBACK' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
select T.MaTK, T.SoDuHienTai
     , (select count(*) from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC06') as SoThanhToan
     , (select count(*) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaLuotQua = 'LQ-TC06') as SoDoanhThu
     , (select TrangThai from dbo.LuotQua where MaLuotQua = 'LQ-TC06') as TrangThaiLuot
     , XACT_STATE() as XACT_STATE_SauRollback
     , @@TRANCOUNT as TranCountSauRollback
from dbo.TaiKhoan as T
where T.MaTK = 'TK-TC06';

if not exists
(
    select 1 from dbo.TaiKhoan
    where MaTK = 'TK-TC06' and SoDuHienTai = 100000.00
)
or not exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua = 'LQ-TC06' and TrangThai = 'DANG_XU_LY'
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua = 'LQ-TC06'
)
or exists
(
    select 1 from dbo.DoanhThu
    where MaGD = 'GD-LQ-TC06'
)
or XACT_STATE() <> 0
or @@TRANCOUNT <> 0
    throw 51068, N'TC06 lần 4: sau ROLLBACK dữ liệu hoặc giao tác không trở về trạng thái đầu.', 1;
print N'TC06 lần 4: bất biến sau ROLLBACK đạt.';
go
