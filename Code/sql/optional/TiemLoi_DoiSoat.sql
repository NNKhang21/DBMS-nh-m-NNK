-- Tiêm lỗi trên BẢN SAO KHÔNG RÀNG BUỘC kq.*_TC03 (mục 4.5.3, 3.8.2). Chạy sau 10_SaoLuuCa.sql.
-- Mỗi tình huống nằm trong một giao tác và được ROLLBACK ngay sau khi đo, nên bản sao trở về trạng thái gốc.
-- Kỳ vọng: mỗi tình huống làm ít nhất một cột đo tương ứng khác 0.
use ETC_ThucNghiem;
go

set nocount on;
set implicit_transactions off;

if @@TRANCOUNT <> 0
    throw 51121, N'TiemLoi_DoiSoat cần @@TRANCOUNT = 0; mở cửa sổ mới.', 1;

if OBJECT_ID(N'kq.v_PhatHien_TC03', N'V') is null
    throw 51120, N'Chưa có kq.v_PhatHien_TC03; chạy 10_SaoLuuCa.sql trước.', 1;

select N'0. Không tiêm lỗi (đối chứng)' as TinhHuong, * from kq.v_PhatHien_TC03;

-- 1. Xóa một dòng doanh thu
begin try
    begin transaction;
    delete from kq.DoanhThu_TC03 where MaDT = 'DT-LQ-TC03-A';
    select N'1. Xóa một dòng doanh thu' as TinhHuong, * from kq.v_PhatHien_TC03;
    rollback transaction;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tiêm lỗi tình huống 1: ' + ERROR_MESSAGE();
    throw;
end catch;

-- 2. Đổi một số tiền doanh thu
begin try
    begin transaction;
    update kq.DoanhThu_TC03 set SoTien = 25000.00 where MaDT = 'DT-LQ-TC03-A';
    select N'2. Đổi một số tiền doanh thu' as TinhHuong, * from kq.v_PhatHien_TC03;
    rollback transaction;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tiêm lỗi tình huống 2: ' + ERROR_MESSAGE();
    throw;
end catch;

-- 3. Chèn thanh toán không có doanh thu (lượt LQ-TC03-A)
begin try
    begin transaction;
    insert into kq.GiaoDichThanhToan_TC03 (MaGD, MaLuotQua, MaTK, SoTien, ThoiDiem)
    values ('GD-TIEM-3', 'LQ-TC03-A', 'TK-TC03', 30000.00, SYSDATETIME());
    select N'3. Chèn thanh toán không có doanh thu' as TinhHuong, * from kq.v_PhatHien_TC03;
    rollback transaction;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tiêm lỗi tình huống 3: ' + ERROR_MESSAGE();
    throw;
end catch;

-- 4. Chèn doanh thu không có thanh toán
begin try
    begin transaction;
    insert into kq.DoanhThu_TC03 (MaDT, MaGD, SoTien, ThoiDiem)
    values ('DT-TIEM-4', 'GD-KHONG-CO', 30000.00, SYSDATETIME());
    select N'4. Chèn doanh thu không có thanh toán' as TinhHuong, * from kq.v_PhatHien_TC03;
    rollback transaction;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tiêm lỗi tình huống 4: ' + ERROR_MESSAGE();
    throw;
end catch;

-- 5. Chèn thanh toán thứ hai cho cùng một lượt, kèm doanh thu tương ứng
begin try
    begin transaction;
    insert into kq.GiaoDichThanhToan_TC03 (MaGD, MaLuotQua, MaTK, SoTien, ThoiDiem)
    values ('GD-TIEM-5', 'LQ-TC03-A', 'TK-TC03', 30000.00, SYSDATETIME());
    insert into kq.DoanhThu_TC03 (MaDT, MaGD, SoTien, ThoiDiem)
    values ('DT-TIEM-5', 'GD-TIEM-5', 30000.00, SYSDATETIME());
    select N'5. Thanh toán thứ hai cho cùng lượt' as TinhHuong, * from kq.v_PhatHien_TC03;
    rollback transaction;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tiêm lỗi tình huống 5: ' + ERROR_MESSAGE();
    throw;
end catch;

-- 6. Đổi MaTK của một thanh toán sang tài khoản khác với tài khoản của phương tiện
begin try
    begin transaction;
    update kq.GiaoDichThanhToan_TC03 set MaTK = 'TK-TC03b' where MaGD = 'GD-LQ-TC03-A';
    select N'6. Đổi MaTK của một thanh toán' as TinhHuong, * from kq.v_PhatHien_TC03;
    rollback transaction;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi tiêm lỗi tình huống 6: ' + ERROR_MESSAGE();
    throw;
end catch;

-- Bản sao phải trở về trạng thái gốc: không còn giao tác mở.
if @@TRANCOUNT <> 0
    throw 51122, N'Còn giao tác mở sau khi tiêm lỗi; kiểm tra và ROLLBACK thủ công.', 1;
go
