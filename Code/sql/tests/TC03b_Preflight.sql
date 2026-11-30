-- Preflight TC03b: chạy ở cửa sổ/phiên RIÊNG (Session C) hoặc trước khi mở A/B; chỉ đọc, không ghi dữ liệu.
-- Mục đích: xác nhận fixture TC03b còn nguyên đầu kỳ rồi mới khởi chạy TC03b_P1_A/B.
-- Không đưa truy vấn đọc TaiKhoan vào Session B ngay trước EXEC: SELECT đó có thể chờ khóa và làm mất
-- bằng chứng rằng chính UPDATE của B bị chặn (mục 6.6 báo cáo rà soát).
-- Điều kiện: số dư 50.000; hai lượt LQ-TC03b-A, LQ-TC03b-B cùng DANG_XU_LY; chưa có thanh toán/doanh thu nào của tài khoản.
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

select N'Preflight TC03b' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;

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
    inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC03b'
where T.MaTK = 'TK-TC03b';

select L.MaLuotQua, L.TrangThai, L.MucPhiApDung
from dbo.LuotQua as L
where L.MaLuotQua in ('LQ-TC03b-A', 'LQ-TC03b-B')
order by L.MaLuotQua;

if not exists
(
    select 1
    from dbo.TaiKhoan as T
        inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC03b'
    where T.MaTK = 'TK-TC03b'
      and K.SoDuDauKy = 50000.00 and T.SoDuHienTai = 50000.00
)
or (
    select count(*) from dbo.LuotQua
    where MaLuotQua in ('LQ-TC03b-A', 'LQ-TC03b-B') and TrangThai = 'DANG_XU_LY'
) <> 2
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaTK = 'TK-TC03b' or MaLuotQua in ('LQ-TC03b-A', 'LQ-TC03b-B')
)
or exists
(
    select 1 from dbo.DoanhThu
    where MaGD in ('GD-LQ-TC03b-A', 'GD-LQ-TC03b-B')
)
    throw 51131, N'Preflight TC03b không đạt: fixture không còn ở trạng thái đầu; chạy 04_ResetFixture.sql khi đã lưu kết quả.', 1;

print N'Preflight TC03b đạt: có thể khởi chạy Session A rồi Session B.';
go
