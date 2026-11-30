-- RESET CẢ BỘ: xóa kết quả các ca và nạp lại đúng fixture ban đầu.
-- Chỉ chạy khi A/B đã kết thúc và mọi Results/Messages đã được lưu ra ngoài.
-- KHÔNG reset giữa TC02/TC03/TC03b và TC07.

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

-- Không xóa dữ liệu lạ ngoài bộ fixture đã xác định.
if exists
(
    select 1 from dbo.TaiKhoan
    where MaTK not in
        ('TK-TC01','TK-TC02','TK-TC03','TK-TC03b','TK-TC04','TK-TC05','TK-TC06')
)
or exists
(
    select 1 from dbo.PhuongTien
    where MaPT not in
        ('PT-TC01','PT-TC02','PT-TC03','PT-TC03b','PT-TC04','PT-TC05','PT-TC06')
)
or exists (select 1 from dbo.Tram where MaTram <> 'TR01')
or exists (select 1 from dbo.MucPhi where MaTram <> 'TR01' or LoaiPhuongTien <> 'XE_CON')
or exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua not in
        ('LQ-TC01','LQ-TC02-A','LQ-TC02-B','LQ-TC03-A','LQ-TC03-B'
        ,'LQ-TC03b-A','LQ-TC03b-B','LQ-TC04','LQ-TC05','LQ-TC06')
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua not in
        ('LQ-TC01','LQ-TC02-A','LQ-TC02-B','LQ-TC03-A','LQ-TC03-B'
        ,'LQ-TC03b-A','LQ-TC03b-B','LQ-TC04','LQ-TC05','LQ-TC06')
)
or exists
(
    -- Khoản thu: cả mã giao dịch phải đúng quy tắc 'GD-' + MaLuotQua của fixture.
    select 1 from dbo.GiaoDichThanhToan
    where MaGD not in
        ('GD-LQ-TC01', 'GD-LQ-TC02-A', 'GD-LQ-TC02-B', 'GD-LQ-TC03-A', 'GD-LQ-TC03-B'
        ,'GD-LQ-TC03b-A', 'GD-LQ-TC03b-B', 'GD-LQ-TC04', 'GD-LQ-TC05', 'GD-LQ-TC06')
)
or exists
(
    -- Doanh thu: MaDT và MaGD phải thuộc fixture ('DT-' + MaLuotQua, 'GD-' + MaLuotQua).
    select 1 from dbo.DoanhThu
    where MaDT not in
        ('DT-LQ-TC01', 'DT-LQ-TC02-A', 'DT-LQ-TC02-B', 'DT-LQ-TC03-A', 'DT-LQ-TC03-B'
        ,'DT-LQ-TC03b-A', 'DT-LQ-TC03b-B', 'DT-LQ-TC04', 'DT-LQ-TC05', 'DT-LQ-TC06')
       or MaGD not in
        ('GD-LQ-TC01', 'GD-LQ-TC02-A', 'GD-LQ-TC02-B', 'GD-LQ-TC03-A', 'GD-LQ-TC03-B'
        ,'GD-LQ-TC03b-A', 'GD-LQ-TC03b-B', 'GD-LQ-TC04', 'GD-LQ-TC05', 'GD-LQ-TC06')
)
or exists
(
    -- kq.KetQuaCa chỉ gồm 7 cặp (MaCa, MaTK) của fixture.
    select 1 from kq.KetQuaCa
    where not
    (
        (MaCa = 'TC01' and MaTK = 'TK-TC01') or (MaCa = 'TC02' and MaTK = 'TK-TC02')
        or (MaCa = 'TC03' and MaTK = 'TK-TC03') or (MaCa = 'TC03b' and MaTK = 'TK-TC03b')
        or (MaCa = 'TC04' and MaTK = 'TK-TC04') or (MaCa = 'TC05' and MaTK = 'TK-TC05')
        or (MaCa = 'TC06' and MaTK = 'TK-TC06')
    )
)
    throw 51032, N'Có dữ liệu ngoài fixture. Dừng reset để không xóa nhầm.', 1;

declare @SoDong int;
begin try
    begin transaction;
    -- Xóa con trước cha theo FK, không DROP database hoặc bảng.
    delete from kq.KetQuaCa;
    delete from dbo.DoanhThu;
    delete from dbo.GiaoDichThanhToan;
    delete from dbo.LuotQua;
    delete from dbo.MucPhi;
    delete from dbo.PhuongTien;
    delete from dbo.Tram;
    delete from dbo.TaiKhoan;

    insert into dbo.TaiKhoan (MaTK, TenChuTK, SoDuHienTai)
    values ('TK-TC01', N'Chủ tài khoản ca 01', 100000.00)
         , ('TK-TC02', N'Chủ tài khoản ca 02', 100000.00)
         , ('TK-TC03', N'Chủ tài khoản ca 03', 100000.00)
         , ('TK-TC03b', N'Chủ tài khoản ca 03b', 50000.00)
         , ('TK-TC04', N'Chủ tài khoản ca 04', 100000.00)
         , ('TK-TC05', N'Chủ tài khoản ca 05', 20000.00)
         , ('TK-TC06', N'Chủ tài khoản ca 06', 100000.00);

    insert into dbo.PhuongTien (MaPT, BienSo, LoaiPhuongTien, MaTK)
    values ('PT-TC01', 'DEMO-001', 'XE_CON', 'TK-TC01')
         , ('PT-TC02', 'DEMO-002', 'XE_CON', 'TK-TC02')
         , ('PT-TC03', 'DEMO-003', 'XE_CON', 'TK-TC03')
         , ('PT-TC03b', 'DEMO-003B', 'XE_CON', 'TK-TC03b')
         , ('PT-TC04', 'DEMO-004', 'XE_CON', 'TK-TC04')
         , ('PT-TC05', 'DEMO-005', 'XE_CON', 'TK-TC05')
         , ('PT-TC06', 'DEMO-006', 'XE_CON', 'TK-TC06');

    insert into dbo.Tram (MaTram, TenTram)
    values ('TR01', N'Trạm mô phỏng ETC');

    insert into dbo.MucPhi (MaTram, LoaiPhuongTien, SoTien)
    values ('TR01', 'XE_CON', 30000.00);

    -- Tra phí bằng (trạm, loại xe), sao chép thành MucPhiApDung lịch sử.
    -- Ngày giờ dưới đây là dữ liệu mô phỏng, không phải ngày chạy thật.
    insert into dbo.LuotQua
        (MaLuotQua, MaPT, MaTram, ThoiDiem, MucPhiApDung)
    select V.MaLuotQua
         , V.MaPT
         , V.MaTram
         , CONVERT(datetime2(0), V.ThoiDiem, 126)
         , M.SoTien
    from
    (
        values ('LQ-TC01', 'PT-TC01', 'TR01', '2026-01-01T08:00:00')
             , ('LQ-TC02-A', 'PT-TC02', 'TR01', '2026-01-01T08:01:00')
             , ('LQ-TC02-B', 'PT-TC02', 'TR01', '2026-01-01T08:01:01')
             , ('LQ-TC03-A', 'PT-TC03', 'TR01', '2026-01-01T08:02:00')
             , ('LQ-TC03-B', 'PT-TC03', 'TR01', '2026-01-01T08:02:01')
             , ('LQ-TC03b-A', 'PT-TC03b', 'TR01', '2026-01-01T08:03:00')
             , ('LQ-TC03b-B', 'PT-TC03b', 'TR01', '2026-01-01T08:03:01')
             , ('LQ-TC04', 'PT-TC04', 'TR01', '2026-01-01T08:04:00')
             , ('LQ-TC05', 'PT-TC05', 'TR01', '2026-01-01T08:05:00')
             , ('LQ-TC06', 'PT-TC06', 'TR01', '2026-01-01T08:06:00')
    ) as V(MaLuotQua, MaPT, MaTram, ThoiDiem)
        inner join dbo.PhuongTien as P on P.MaPT = V.MaPT
        inner join dbo.MucPhi as M
            on M.MaTram = V.MaTram and M.LoaiPhuongTien = P.LoaiPhuongTien;
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 10
        throw 51033, N'Dữ liệu mồi không tạo đủ 10 lượt qua; kiểm tra giá/xe.', 1;

    -- Chụp số dư đầu kỳ của từng ca; cập nhật SoDuHienTai/TongThanhToan/TongDoanhThu sau ca.
    insert into kq.KetQuaCa
        (MaCa, MaTK, ThoiDiem, SoDuDauKy, SoDuHienTai, TongThanhToan, TongDoanhThu)
    values ('TC01', 'TK-TC01', SYSDATETIME(), 100000.00, 100000.00, 0.00, 0.00)
         , ('TC02', 'TK-TC02', SYSDATETIME(), 100000.00, 100000.00, 0.00, 0.00)
         , ('TC03', 'TK-TC03', SYSDATETIME(), 100000.00, 100000.00, 0.00, 0.00)
         , ('TC03b', 'TK-TC03b', SYSDATETIME(), 50000.00, 50000.00, 0.00, 0.00)
         , ('TC04', 'TK-TC04', SYSDATETIME(), 100000.00, 100000.00, 0.00, 0.00)
         , ('TC05', 'TK-TC05', SYSDATETIME(), 20000.00, 20000.00, 0.00, 0.00)
         , ('TC06', 'TK-TC06', SYSDATETIME(), 100000.00, 100000.00, 0.00, 0.00);
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 7
        throw 51034, N'Không chụp đủ 7 dòng kq.KetQuaCa cho các ca.', 1;

    commit transaction;
    print N'Đã committed.';
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi reset fixture: ' + ERROR_MESSAGE();
    throw;
end catch;

select N'TaiKhoan' as Bang, count(*) as SoDong from dbo.TaiKhoan
union all select N'PhuongTien', count(*) from dbo.PhuongTien
union all select N'Tram', count(*) from dbo.Tram
union all select N'MucPhi', count(*) from dbo.MucPhi
union all select N'LuotQua', count(*) from dbo.LuotQua
union all select N'GiaoDichThanhToan', count(*) from dbo.GiaoDichThanhToan
union all select N'DoanhThu', count(*) from dbo.DoanhThu
union all select N'KetQuaCa', count(*) from kq.KetQuaCa;

go
