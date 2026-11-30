-- P1: UPDATE số dư hiện hành có điều kiện; không đọc số dư vào biến để trừ.
-- Bộ tên chuẩn: TaiKhoan.MaTK, LuotQua.MucPhiApDung, GiaoDichThanhToan.MaTK/ThoiDiem,
-- DoanhThu.MaDT (PK) + MaGD (UQ/FK).
-- Theo mục 3.7.3: UPDATE không cập nhật dòng nào nghĩa là không đủ số dư; không có truy vấn chẩn đoán.
-- Chạy lại file này thay định nghĩa procedure, không xóa dữ liệu fixture.
-- CATCH xuất XACT_STATE/@@TRANCOUNT trước và sau ROLLBACK rồi THROW lại lỗi gốc (TC06-1..TC06-4).
use ETC_ThucNghiem;
go

if OBJECT_ID(N'dbo.usp_ThuPhi_P1', N'P') is not null
    drop procedure dbo.usp_ThuPhi_P1;
go

create procedure dbo.usp_ThuPhi_P1
    @MaLuotQua varchar(30)
    , @GiuKhoaGiay int = 0           -- demo: giữ giao tác sau UPDATE, 0-59 giây
    , @TreTruocUpdate int = 0        -- demo: chờ trước UPDATE, 0-59 giây (biến thể quan sát)
    , @GayLoiSauTru bit = 0          -- TC06 điểm 1: lỗi sau UPDATE trừ tiền
    , @GayLoiSauThanhToan bit = 0    -- TC06 điểm 2: lỗi sau INSERT thanh toán, trước INSERT doanh thu
    , @XactAbort bit = 1             -- TC06: bật (1) hoặc tắt (0) SET XACT_ABORT
as
begin
    set nocount on;

    -- Thủ tục tự quản lý giao tác, không nhận một giao tác đang mở của caller.
    -- RAISERROR ở guard này không chịu XACT_ABORT, tránh hủy giao tác bên ngoài.
    if @@TRANCOUNT <> 0
    begin
        raiserror(N'usp_ThuPhi_P1 yêu cầu @@TRANCOUNT = 0 trước khi gọi.', 16, 1);
        return 1;
    end;

    set implicit_transactions off;

    if @XactAbort is null
        throw 51004, N'Tham số XACT_ABORT phải là 0 hoặc 1.', 1;
    if @XactAbort = 1
    begin
        set xact_abort on;
    end
    else
    begin
        set xact_abort off;
    end

    if @MaLuotQua is null or LEN(@MaLuotQua) = 0
        throw 51001, N'Mã lượt qua không hợp lệ.', 1;
    if @GiuKhoaGiay is null or @GiuKhoaGiay < 0 or @GiuKhoaGiay > 59
        throw 51002, N'Tham số demo giữ khóa phải từ 0 đến 59 giây.', 1;
    if @TreTruocUpdate is null or @TreTruocUpdate < 0 or @TreTruocUpdate > 59
        throw 51005, N'Tham số demo độ trễ trước UPDATE phải từ 0 đến 59 giây.', 1;
    if @GayLoiSauTru is null
        throw 51003, N'Tham số gây lỗi điểm 1 phải là 0 hoặc 1.', 1;
    if @GayLoiSauThanhToan is null
        throw 51007, N'Tham số gây lỗi điểm 2 phải là 0 hoặc 1.', 1;

    declare @MaTK varchar(20);
    declare @TrangThai varchar(20);
    declare @Phi decimal(18, 2);
    declare @MaGD varchar(33);
    declare @MaDT varchar(33);
    declare @SoDong int;
    declare @ThoiDiemThu datetime2(0);
    declare @ThoiGianCho char(8);

    begin try
        begin transaction;

        -- Đọc tài khoản gắn với xe (xác thực tài khoản và mức phí, mục 3.7.1).
        -- FK đang bật bảo đảm mã tài khoản này tham chiếu tài khoản tồn tại.
        -- MucPhiApDung là giá lịch sử; không so lại với MucPhi hiện hành.
        select @TrangThai = L.TrangThai
             , @MaTK = P.MaTK
             , @Phi = L.MucPhiApDung
        from dbo.LuotQua as L
            inner join dbo.PhuongTien as P
                on P.MaPT = L.MaPT
        where L.MaLuotQua = @MaLuotQua;

        if @TrangThai is null
            throw 51010, N'Không tìm thấy lượt qua hoặc phương tiện hợp lệ.', 1;
        if @MaTK is null or @Phi is null or @Phi <= 0
            throw 51011, N'Tài khoản liên kết hoặc mức phí áp dụng không hợp lệ.', 1;

        set @MaGD = 'GD-' + @MaLuotQua;
        set @MaDT = 'DT-' + @MaLuotQua;

        -- Gửi lại tuần tự: trả khoản thu đã lưu, trước mọi INSERT/UPDATE tiền.
        if @TrangThai = 'DA_THU'
        begin
            if not exists
            (
                select 1
                from dbo.GiaoDichThanhToan as G
                    inner join dbo.DoanhThu as D on D.MaGD = G.MaGD
                where G.MaLuotQua = @MaLuotQua
                  and G.MaGD = @MaGD
                  and G.MaTK = @MaTK
                  and G.SoTien = @Phi
                  and D.MaDT = @MaDT
                  and D.SoTien = G.SoTien
            )
                throw 51012, N'Lượt DA_THU thiếu hoặc sai dữ liệu khoản thu đã lưu.', 1;

            commit transaction;
            print N'Trả lại kết quả DA_THU đã lưu; không thu phí lần hai.';
            select L.MaLuotQua
                 , L.TrangThai
                 , G.MaGD
                 , G.SoTien
                 , G.ThoiDiem
            from dbo.LuotQua as L
                inner join dbo.GiaoDichThanhToan as G
                    on G.MaLuotQua = L.MaLuotQua
            where L.MaLuotQua = @MaLuotQua;
            return 0;
        end;

        if exists
        (
            select 1
            from dbo.GiaoDichThanhToan
            where MaLuotQua = @MaLuotQua
        )
            throw 51013, N'Lượt chưa DA_THU nhưng đã có thanh toán; cần đối soát.', 1;

        if @TrangThai = 'KHONG_DU_SO_DU'
        begin
            commit transaction;
            print N'Trả lại kết quả KHONG_DU_SO_DU đã lưu.';
            select @MaLuotQua as MaLuotQua
                 , @TrangThai as TrangThai
                 , CAST(null as varchar(33)) as MaGD
                 , CAST(0 as decimal(18, 2)) as SoTien
                 , CAST(null as datetime2(0)) as ThoiDiem;
            return 0;
        end;

        if @TrangThai <> 'DANG_XU_LY'
            throw 51014, N'Trạng thái lượt qua không hợp lệ.', 1;

        -- Biến thể quan sát: chờ trước UPDATE (mục 4.4.2).
        if @TreTruocUpdate > 0
        begin
            set @ThoiGianCho = '00:00:'
                + RIGHT('00' + CAST(@TreTruocUpdate as varchar(2)), 2);
            waitfor delay @ThoiGianCho;
        end;

        select @@SPID as SessionID
             , SYSDATETIME() as ThoiDiem
             , @MaLuotQua as MaLuotQua
             , N'P1: trước UPDATE có điều kiện' as MocThucHien;

        update dbo.TaiKhoan
        set SoDuHienTai = SoDuHienTai - @Phi
        where MaTK = @MaTK
          and SoDuHienTai >= @Phi;
        set @SoDong = @@ROWCOUNT;

        -- Phải lưu @@ROWCOUNT ngay; SELECT/PRINT phía dưới không làm mất nó.
        select @@SPID as SessionID
             , SYSDATETIME() as ThoiDiem
             , @MaLuotQua as MaLuotQua
             , @SoDong as SoDongUpdate
             , N'P1: sau UPDATE có điều kiện' as MocThucHien;

        -- UPDATE 0 dòng = không đủ số dư (mục 3.7.3): chuyển KHONG_DU_SO_DU, không chẩn đoán thêm.
        if @SoDong = 0
        begin
            update dbo.LuotQua
            set TrangThai = 'KHONG_DU_SO_DU'
            where MaLuotQua = @MaLuotQua
              and TrangThai = 'DANG_XU_LY';
            set @SoDong = @@ROWCOUNT;
            if @SoDong <> 1
                throw 51017, N'Không cập nhật được trạng thái thiếu số dư.', 1;

            commit transaction;
            print N'Đã committed.';
            select @MaLuotQua as MaLuotQua
                 , CAST('KHONG_DU_SO_DU' as varchar(20)) as TrangThai
                 , CAST(null as varchar(33)) as MaGD
                 , CAST(0 as decimal(18, 2)) as SoTien
                 , CAST(null as datetime2(0)) as ThoiDiem;
            return 0;
        end;

        if @SoDong <> 1
            throw 51018, N'Số dòng tài khoản cập nhật khác một.', 1;

        -- Chỉ phục vụ quan sát blocking trong TC03/TC03b; mặc định bằng 0.
        if @GiuKhoaGiay > 0
        begin
            set @ThoiGianCho = '00:00:'
                + RIGHT('00' + CAST(@GiuKhoaGiay as varchar(2)), 2);
            print N'P1 đang giữ giao tác sau UPDATE để quan sát chờ khóa.';
            waitfor delay @ThoiGianCho;
        end;

        -- TC06 điểm 1: lỗi sau trừ tiền, trước khi ghi thanh toán.
        if @GayLoiSauTru = 1
            throw 51006, N'Lỗi kiểm thử TC06 sau bước trừ tiền.', 1;

        set @ThoiDiemThu = SYSDATETIME();

        insert into dbo.GiaoDichThanhToan
            (MaGD, MaLuotQua, MaTK, SoTien, ThoiDiem)
        values
            (@MaGD, @MaLuotQua, @MaTK, @Phi, @ThoiDiemThu);
        set @SoDong = @@ROWCOUNT;
        if @SoDong <> 1
            throw 51019, N'Không ghi được đúng một thanh toán.', 1;

        -- TC06 điểm 2: lỗi sau INSERT thanh toán, trước INSERT doanh thu.
        if @GayLoiSauThanhToan = 1
            throw 51022, N'Lỗi kiểm thử TC06 sau INSERT thanh toán, trước doanh thu.', 1;

        insert into dbo.DoanhThu (MaDT, MaGD, SoTien, ThoiDiem)
        values (@MaDT, @MaGD, @Phi, @ThoiDiemThu);
        set @SoDong = @@ROWCOUNT;
        if @SoDong <> 1
            throw 51020, N'Không ghi được đúng một doanh thu.', 1;

        update dbo.LuotQua
        set TrangThai = 'DA_THU'
        where MaLuotQua = @MaLuotQua
          and TrangThai = 'DANG_XU_LY';
        set @SoDong = @@ROWCOUNT;
        if @SoDong <> 1
            throw 51021, N'Không cập nhật được trạng thái đã thu.', 1;

        commit transaction;
        print N'Đã committed.';

        select L.MaLuotQua
             , L.TrangThai
             , G.MaGD
             , G.SoTien
             , G.ThoiDiem
        from dbo.LuotQua as L
            inner join dbo.GiaoDichThanhToan as G
                on G.MaLuotQua = L.MaLuotQua
        where L.MaLuotQua = @MaLuotQua;
    end try
    begin catch
        -- Lưu và xuất trạng thái TRƯỚC khi ROLLBACK (TC06): mã lỗi, XACT_STATE, @@TRANCOUNT.
        -- Giá trị trước rollback phụ thuộc lỗi và XACT_ABORT thực tế; không ghi cứng kỳ vọng.
        declare @MaLoi int = ERROR_NUMBER();
        declare @ThongBaoLoi nvarchar(4000) = ERROR_MESSAGE();
        declare @XactStateTruoc int = XACT_STATE();
        declare @TranCountTruoc int = @@TRANCOUNT;

        select @@SPID as SessionID
             , SYSDATETIME() as ThoiDiem
             , @MaLuotQua as MaLuotQua
             , @XactAbort as XactAbort
             , @MaLoi as MaLoi
             , @ThongBaoLoi as ThongBaoLoi
             , @XactStateTruoc as XACT_STATE_TruocRollback
             , @TranCountTruoc as TranCountTruocRollback
             , N'P1: CATCH, trước ROLLBACK' as MocThucHien;

        if XACT_STATE() <> 0
            rollback transaction;

        select @@SPID as SessionID
             , SYSDATETIME() as ThoiDiem
             , @MaLuotQua as MaLuotQua
             , XACT_STATE() as XACT_STATE_SauRollback
             , @@TRANCOUNT as TranCountSauRollback
             , N'P1: CATCH, sau ROLLBACK' as MocThucHien;

        print N'Lỗi thu phí P1: ' + @ThongBaoLoi;
        throw;
    end catch;
end;
go
