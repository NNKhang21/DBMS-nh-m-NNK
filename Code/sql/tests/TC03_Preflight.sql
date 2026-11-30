-- Preflight TC03: chạy ở cửa sổ/phiên RIÊNG (Session C) hoặc trước khi mở A/B; chỉ đọc, không ghi dữ liệu.
-- Mục đích: xác nhận fixture TC03 còn nguyên đầu kỳ rồi mới khởi chạy TC03_P1_A/B.
-- Không đưa truy vấn đọc TaiKhoan vào Session B ngay trước EXEC: SELECT đó có thể chờ khóa và làm mất
-- bằng chứng rằng chính UPDATE của B bị chặn (mục 6.6 báo cáo rà soát).
-- Điều kiện: số dư 100.000; hai lượt LQ-TC03-A, LQ-TC03-B cùng DANG_XU_LY; chưa có thanh toán/doanh thu nào của tài khoản.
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

select N'Preflight TC03' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;

select T.MaTK
     , K.SoDuDauKy
     , T.SoDuHienTai
     , (select count(*) from dbo.LuotQua as L
            inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
        where P.MaTK = T.MaTK and L.TrangThai = 'DANG_XU_LY') as SoLuotDangXuLy
     , (select count(*) from dbo.GiaoDichThanhToan as G where G.MaTK = T.MaTK) as SoThanhToan
     , (select count(*) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaTK = T.MaTK) as SoDoanhThu
from dbo.TaiKhoan as T
    inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC03'
where T.MaTK = 'TK-TC03';

select L.MaLuotQua, L.TrangThai, L.MucPhiApDung
from dbo.LuotQua as L
where L.MaLuotQua in ('LQ-TC03-A', 'LQ-TC03-B')
order by L.MaLuotQua;

if not exists
(
    select 1
    from dbo.TaiKhoan as T
        inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC03'
    where T.MaTK = 'TK-TC03'
      and K.SoDuDauKy = 100000.00 and T.SoDuHienTai = 100000.00
)
or (
    select count(*) from dbo.LuotQua
    where MaLuotQua in ('LQ-TC03-A', 'LQ-TC03-B') and TrangThai = 'DANG_XU_LY'
) <> 2
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaTK = 'TK-TC03' or MaLuotQua in ('LQ-TC03-A', 'LQ-TC03-B')
)
or exists
(
    select 1 from dbo.DoanhThu
    where MaGD in ('GD-LQ-TC03-A', 'GD-LQ-TC03-B')
)
    throw 51130, N'Preflight TC03 không đạt: fixture không còn ở trạng thái đầu; chạy 04_ResetFixture.sql khi đã lưu kết quả.', 1;

print N'Preflight TC03 đạt: có thể khởi chạy Session A rồi Session B.';
go
