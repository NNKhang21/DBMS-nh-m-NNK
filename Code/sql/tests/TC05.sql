-- TC05: chạy một cửa sổ SSMS. Kỳ vọng xem README/Bảng 4.1.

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
        inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC05'
    where T.MaTK = 'TK-TC05'
      and K.SoDuDauKy = 20000.00 and T.SoDuHienTai = 20000.00
)
or not exists
(
    select 1 from dbo.LuotQua
    where MaLuotQua = 'LQ-TC05' and TrangThai = 'DANG_XU_LY'
)
or exists
(
    select 1 from dbo.GiaoDichThanhToan
    where MaLuotQua = 'LQ-TC05'
)
    throw 51042, N'Fixture TC05 không ở trạng thái đầu; xem nguyên tắc reset.', 1;

select N'TC05 trước thu' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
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
    inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC05'
where T.MaTK = 'TK-TC05';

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
where P.MaTK = 'TK-TC05'
order by L.MaLuotQua;

exec dbo.usp_ThuPhi_P1 @MaLuotQua = 'LQ-TC05';

select N'TC05 sau thu' as MocDuLieu, SYSDATETIME() as ThoiDiem, @@SPID as SessionID;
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
    inner join kq.KetQuaCa as K on K.MaTK = T.MaTK and K.MaCa = 'TC05'
where T.MaTK = 'TK-TC05';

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
where P.MaTK = 'TK-TC05'
order by L.MaLuotQua;

go
