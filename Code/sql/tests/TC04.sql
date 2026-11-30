-- TC04: thu lần đầu COMMIT, rồi gửi lại TUẦN TỰ cùng MaLuotQua.
-- Hai lần EXEC trong cùng cửa sổ, không BEGIN TRANSACTION bao bên ngoài.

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
    select 1
    from dbo.TaiKhoan as T
        inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC04'
    where T.MaTK = 'TK-TC04'
      and K.SoDuDauKy = 100000.00 and T.SoDuHienTai = 100000.00
)
or not exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua = 'LQ-TC04' and TrangThai = 'DANG_XU_LY'
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua = 'LQ-TC04'
)
    throw 51041, N'Fixture TC04 không ở trạng thái đầu; xem nguyên tắc reset.', 1;

exec dbo.usp_ThuPhi_P1 @MaLuotQua = 'LQ-TC04';

declare @SoDuTruoc decimal(18, 2);
declare @ThanhToanTruoc int;
declare @DoanhThuTruoc int;
declare @MaGDTruoc varchar(33);
declare @ThoiDiemThuTruoc datetime2(0);

select @SoDuTruoc = SoDuHienTai from dbo.TaiKhoan where MaTK = 'TK-TC04';
select @ThanhToanTruoc = count(*) from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC04';
select @DoanhThuTruoc = count(*)
from dbo.DoanhThu as D
    inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
where G.MaLuotQua = 'LQ-TC04';
select @MaGDTruoc = MaGD, @ThoiDiemThuTruoc = ThoiDiem
from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC04';

select N'TC04 trước gửi lại' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
select K.MaCa
     , T.MaTK
     , K.SoDuDauKy
     , T.SoDuHienTai
     , (select count(*) from dbo.GiaoDichThanhToan as G
        where G.MaTK = T.MaTK) as SoThanhToan
     , ISNULL((select sum(G.SoTien) from dbo.GiaoDichThanhToan as G
               where G.MaTK = T.MaTK), 0) as TongThanhToan
     , (select count(*) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaTK = T.MaTK) as SoDoanhThu
     , ISNULL((select sum(D.SoTien) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaTK = T.MaTK), 0) as TongDoanhThu
from dbo.TaiKhoan as T
    inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC04'
where T.MaTK = 'TK-TC04';

select L.MaLuotQua
     , L.TrangThai
     , L.MucPhiApDung
     , G.MaGD
     , G.MaTK
     , G.SoTien as TienThanhToan
     , G.ThoiDiem
     , D.SoTien as TienDoanhThu
     , D.ThoiDiem
from dbo.LuotQua as L
    inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
    left join dbo.GiaoDichThanhToan as G on G.MaLuotQua = L.MaLuotQua
    left join dbo.DoanhThu as D on D.MaGD = G.MaGD
where P.MaTK = 'TK-TC04'
order by L.MaLuotQua;

exec dbo.usp_ThuPhi_P1 @MaLuotQua = 'LQ-TC04';

select N'TC04 sau gửi lại' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
select K.MaCa
     , T.MaTK
     , K.SoDuDauKy
     , T.SoDuHienTai
     , (select count(*) from dbo.GiaoDichThanhToan as G
        where G.MaTK = T.MaTK) as SoThanhToan
     , ISNULL((select sum(G.SoTien) from dbo.GiaoDichThanhToan as G
               where G.MaTK = T.MaTK), 0) as TongThanhToan
     , (select count(*) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaTK = T.MaTK) as SoDoanhThu
     , ISNULL((select sum(D.SoTien) from dbo.DoanhThu as D
            inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
        where G.MaTK = T.MaTK), 0) as TongDoanhThu
from dbo.TaiKhoan as T
    inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC04'
where T.MaTK = 'TK-TC04';

select L.MaLuotQua
     , L.TrangThai
     , L.MucPhiApDung
     , G.MaGD
     , G.MaTK
     , G.SoTien as TienThanhToan
     , G.ThoiDiem
     , D.SoTien as TienDoanhThu
     , D.ThoiDiem
from dbo.LuotQua as L
    inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
    left join dbo.GiaoDichThanhToan as G on G.MaLuotQua = L.MaLuotQua
    left join dbo.DoanhThu as D on D.MaGD = G.MaGD
where P.MaTK = 'TK-TC04'
order by L.MaLuotQua;

select @SoDuTruoc as SoDuTruocGuiLai
     , T.SoDuHienTai as SoDuSauGuiLai
     , @ThanhToanTruoc as ThanhToanTruocGuiLai
     , (select count(*) from dbo.GiaoDichThanhToan where MaLuotQua = 'LQ-TC04')
         as ThanhToanSauGuiLai
     , @DoanhThuTruoc as DoanhThuTruocGuiLai
     , (select count(*) from dbo.DoanhThu where MaGD = @MaGDTruoc) as DoanhThuSauGuiLai
     , @MaGDTruoc as MaGDTruocGuiLai
     , G.MaGD as MaGDSauGuiLai
     , @ThoiDiemThuTruoc as ThoiDiemThuTruocGuiLai
     , G.ThoiDiem as ThoiDiemThuSauGuiLai
from dbo.TaiKhoan as T
    inner join dbo.GiaoDichThanhToan as G on G.MaTK = T.MaTK
where T.MaTK = 'TK-TC04' and G.MaLuotQua = 'LQ-TC04';
go
