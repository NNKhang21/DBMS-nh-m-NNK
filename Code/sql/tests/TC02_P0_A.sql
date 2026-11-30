-- TC02 P0, Session A: đối chứng Lost Update, KHÔNG dùng làm nghiệp vụ P1.
-- Execute toàn bộ file. Đọc, biến, WAITFOR và ghi nằm cùng một batch.
-- Chạy A trước; chạy B trong 10 giây sau khi A bắt đầu đọc (mục 4.3.2).
-- A chờ 10 giây, B chờ 15 giây sau khi đọc; đối chiếu timestamp thực tế.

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

declare @MaLuotQua varchar(30);
declare @MaTK varchar(20);
declare @TrangThai varchar(20);
declare @Phi decimal(18, 2);
declare @SoDuCu decimal(18, 2);
declare @SoDuMoi decimal(18, 2);
declare @MaGD varchar(33);
declare @MaDT varchar(33);
declare @SoDong int;
declare @ThoiDiemThu datetime2(0);
set @MaLuotQua = 'LQ-TC02-A';

begin try
    begin transaction;
    select @MaTK = P.MaTK
         , @TrangThai = L.TrangThai
         , @Phi = L.MucPhiApDung
    from dbo.LuotQua as L
        inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
    where L.MaLuotQua = @MaLuotQua;

    if @TrangThai is null or @TrangThai <> 'DANG_XU_LY'
        throw 51070, N'Fixture P0 không còn DANG_XU_LY; cần kiểm tra bộ chạy.', 1;
    if @MaTK is null or @MaTK <> 'TK-TC02'
       or @Phi is null or @Phi <> 30000.00
        throw 51071, N'Fixture P0 không đúng tài khoản hoặc mức phí.', 1;

    -- ĐỌC: khóa đọc của READ COMMITTED không được cố ý giữ bằng UPDLOCK.
    select @SoDuCu = SoDuHienTai
    from dbo.TaiKhoan
    where MaTK = @MaTK;

    if @SoDuCu is null or @SoDuCu <> 100000.00
        throw 51072, N'P0 chưa cùng đọc 100000; lịch không đúng hoặc fixture đã dùng.', 1;

    -- KIỂM TRA đủ tiền trên bản đọc cũ (mẫu check-then-act, mục 3.7.2).
    -- Không đủ thì ghi KHONG_DU_SO_DU như P1, không ghi số dư.
    if @SoDuCu < @Phi
    begin
        update dbo.LuotQua
        set TrangThai = 'KHONG_DU_SO_DU'
        where MaLuotQua = @MaLuotQua and TrangThai = 'DANG_XU_LY';
        set @SoDong = @@ROWCOUNT;
        if @SoDong <> 1
            throw 51078, N'P0 không cập nhật được trạng thái thiếu số dư.', 1;
        commit transaction;
        print N'Đã committed (KHONG_DU_SO_DU).';
        select @@SPID as SessionID, @MaLuotQua as MaLuotQua, N'KHONG_DU_SO_DU' as TrangThai;
        return;
    end;

    -- TÍNH dựa trên bản đọc cũ; đây chính là điểm sai cần minh họa.
    set @SoDuMoi = @SoDuCu - @Phi;
    select @@SPID as SessionID
         , N'Session A: đã đọc, đang chờ trước ghi' as MocThucHien
         , SYSDATETIME() as ThoiDiem
         , @MaLuotQua as MaLuotQua
         , @SoDuCu as SoDuDaDoc
         , @SoDuMoi as SoDuDaTinh;
    waitfor delay '00:00:10';

    -- GHI lại giá trị đã tính, không trừ trên số dư hiện hành như P1.
    update dbo.TaiKhoan
    set SoDuHienTai = @SoDuMoi
    where MaTK = @MaTK;
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 1
        throw 51073, N'P0 không ghi được đúng một tài khoản.', 1;

    select @@SPID as SessionID
         , N'Session A: đã ghi số dư tính từ bản đọc cũ' as MocThucHien
         , SYSDATETIME() as ThoiDiem
         , @SoDuMoi as GiaTriDaGhi;

    set @MaGD = 'GD-' + @MaLuotQua;
    set @MaDT = 'DT-' + @MaLuotQua;
    set @ThoiDiemThu = SYSDATETIME();
    insert into dbo.GiaoDichThanhToan
        (MaGD, MaLuotQua, MaTK, SoTien, ThoiDiem)
    values (@MaGD, @MaLuotQua, @MaTK, @Phi, @ThoiDiemThu);
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 1
        throw 51074, N'P0 không ghi được thanh toán.', 1;

    insert into dbo.DoanhThu (MaDT, MaGD, SoTien, ThoiDiem)
    values (@MaDT, @MaGD, @Phi, @ThoiDiemThu);
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 1
        throw 51075, N'P0 không ghi được doanh thu.', 1;

    update dbo.LuotQua
    set TrangThai = 'DA_THU'
    where MaLuotQua = @MaLuotQua and TrangThai = 'DANG_XU_LY';
    set @SoDong = @@ROWCOUNT;
    if @SoDong <> 1
        throw 51076, N'P0 không cập nhật được trạng thái lượt qua.', 1;

    commit transaction;
    print N'Đã committed.';
    select @@SPID as SessionID
         , N'Session A: COMMIT' as MocThucHien
         , SYSDATETIME() as ThoiDiem
         , @MaGD as MaGD;
end try
begin catch
    if XACT_STATE() <> 0
        rollback transaction;
    print N'Lỗi P0 Session A: ' + ERROR_MESSAGE();
    throw;
end catch;
go
