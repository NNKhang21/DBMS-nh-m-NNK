-- 10_SaoLuuCa.sql: bản sao từng bảng theo mã ca (mục 3.8.4).
-- Chạy SAU khi kết thúc TC02, TC03, TC03b và TRƯỚC TC07 (không reset).
-- SELECT ... INTO không sao chép khóa và ràng buộc, nên bản sao là bản không ràng buộc
-- dùng cho bước tiêm lỗi ở optional/TiemLoi_DoiSoat.sql.
-- Bảng bản sao thuộc schema kq, không phải bảy bảng nghiệp vụ.
-- Mỗi ca có đúng 5 bảng bản sao (TaiKhoan, PhuongTien, LuotQua, GiaoDichThanhToan, DoanhThu): 15 bảng cho SAO-01.
-- Tram và MucPhi là danh mục tĩnh, không đổi trong các ca nên không sao lưu.
-- Cuối file có bước xác nhận (THROW 51150–51152) nếu việc sao lưu bị ngắt giữa chừng.
use ETC_ThucNghiem;
go

if @@TRANCOUNT <> 0
begin
    raiserror(N'Hãy mở cửa sổ mới, không có giao tác đang mở.', 16, 1);
    return;
end;
set nocount on;
go

-- ===== Ca TC02 =====
if OBJECT_ID(N'kq.TaiKhoan_TC02', N'U') is not null drop table kq.TaiKhoan_TC02;
if OBJECT_ID(N'kq.PhuongTien_TC02', N'U') is not null drop table kq.PhuongTien_TC02;
if OBJECT_ID(N'kq.LuotQua_TC02', N'U') is not null drop table kq.LuotQua_TC02;
if OBJECT_ID(N'kq.GiaoDichThanhToan_TC02', N'U') is not null drop table kq.GiaoDichThanhToan_TC02;
if OBJECT_ID(N'kq.DoanhThu_TC02', N'U') is not null drop table kq.DoanhThu_TC02;
go

select * into kq.TaiKhoan_TC02
from dbo.TaiKhoan where MaTK = 'TK-TC02';

select * into kq.PhuongTien_TC02
from dbo.PhuongTien where MaTK = 'TK-TC02';

select L.* into kq.LuotQua_TC02
from dbo.LuotQua as L
    inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
where P.MaTK = 'TK-TC02';

select G.* into kq.GiaoDichThanhToan_TC02
from dbo.GiaoDichThanhToan as G
where G.MaTK = 'TK-TC02';

select D.* into kq.DoanhThu_TC02
from dbo.DoanhThu as D
    inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
where G.MaTK = 'TK-TC02';
go

-- Cập nhật bảng tóm tắt kq.KetQuaCa sau ca (số dư cuối, tổng thanh toán, tổng doanh thu).
update K
set SoDuHienTai = T.SoDuHienTai
  , TongThanhToan = ISNULL((select sum(G.SoTien) from dbo.GiaoDichThanhToan as G
                            where G.MaTK = T.MaTK), 0)
  , TongDoanhThu = ISNULL((select sum(D.SoTien)
                           from dbo.DoanhThu as D
                               inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
                           where G.MaTK = T.MaTK), 0)
  , ThoiDiem = SYSDATETIME()
from kq.KetQuaCa as K
    inner join dbo.TaiKhoan as T on T.MaTK = K.MaTK
where K.MaCa = 'TC02';
go

-- ===== Ca TC03 =====
if OBJECT_ID(N'kq.TaiKhoan_TC03', N'U') is not null drop table kq.TaiKhoan_TC03;
if OBJECT_ID(N'kq.PhuongTien_TC03', N'U') is not null drop table kq.PhuongTien_TC03;
if OBJECT_ID(N'kq.LuotQua_TC03', N'U') is not null drop table kq.LuotQua_TC03;
if OBJECT_ID(N'kq.GiaoDichThanhToan_TC03', N'U') is not null drop table kq.GiaoDichThanhToan_TC03;
if OBJECT_ID(N'kq.DoanhThu_TC03', N'U') is not null drop table kq.DoanhThu_TC03;
go

select * into kq.TaiKhoan_TC03
from dbo.TaiKhoan where MaTK = 'TK-TC03';

select * into kq.PhuongTien_TC03
from dbo.PhuongTien where MaTK = 'TK-TC03';

select L.* into kq.LuotQua_TC03
from dbo.LuotQua as L
    inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
where P.MaTK = 'TK-TC03';

select G.* into kq.GiaoDichThanhToan_TC03
from dbo.GiaoDichThanhToan as G
where G.MaTK = 'TK-TC03';

select D.* into kq.DoanhThu_TC03
from dbo.DoanhThu as D
    inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
where G.MaTK = 'TK-TC03';
go

-- Cập nhật bảng tóm tắt kq.KetQuaCa sau ca (số dư cuối, tổng thanh toán, tổng doanh thu).
update K
set SoDuHienTai = T.SoDuHienTai
  , TongThanhToan = ISNULL((select sum(G.SoTien) from dbo.GiaoDichThanhToan as G
                            where G.MaTK = T.MaTK), 0)
  , TongDoanhThu = ISNULL((select sum(D.SoTien)
                           from dbo.DoanhThu as D
                               inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
                           where G.MaTK = T.MaTK), 0)
  , ThoiDiem = SYSDATETIME()
from kq.KetQuaCa as K
    inner join dbo.TaiKhoan as T on T.MaTK = K.MaTK
where K.MaCa = 'TC03';
go

-- ===== Ca TC03b =====
if OBJECT_ID(N'kq.TaiKhoan_TC03b', N'U') is not null drop table kq.TaiKhoan_TC03b;
if OBJECT_ID(N'kq.PhuongTien_TC03b', N'U') is not null drop table kq.PhuongTien_TC03b;
if OBJECT_ID(N'kq.LuotQua_TC03b', N'U') is not null drop table kq.LuotQua_TC03b;
if OBJECT_ID(N'kq.GiaoDichThanhToan_TC03b', N'U') is not null drop table kq.GiaoDichThanhToan_TC03b;
if OBJECT_ID(N'kq.DoanhThu_TC03b', N'U') is not null drop table kq.DoanhThu_TC03b;
go

select * into kq.TaiKhoan_TC03b
from dbo.TaiKhoan where MaTK = 'TK-TC03b';

select * into kq.PhuongTien_TC03b
from dbo.PhuongTien where MaTK = 'TK-TC03b';

select L.* into kq.LuotQua_TC03b
from dbo.LuotQua as L
    inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
where P.MaTK = 'TK-TC03b';

select G.* into kq.GiaoDichThanhToan_TC03b
from dbo.GiaoDichThanhToan as G
where G.MaTK = 'TK-TC03b';

select D.* into kq.DoanhThu_TC03b
from dbo.DoanhThu as D
    inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
where G.MaTK = 'TK-TC03b';
go

-- Cập nhật bảng tóm tắt kq.KetQuaCa sau ca (số dư cuối, tổng thanh toán, tổng doanh thu).
update K
set SoDuHienTai = T.SoDuHienTai
  , TongThanhToan = ISNULL((select sum(G.SoTien) from dbo.GiaoDichThanhToan as G
                            where G.MaTK = T.MaTK), 0)
  , TongDoanhThu = ISNULL((select sum(D.SoTien)
                           from dbo.DoanhThu as D
                               inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
                           where G.MaTK = T.MaTK), 0)
  , ThoiDiem = SYSDATETIME()
from kq.KetQuaCa as K
    inner join dbo.TaiKhoan as T on T.MaTK = K.MaTK
where K.MaCa = 'TC03b';
go

-- Các khung đo phát hiện lỗi trên bản sao TC03 (dùng cho TiemLoi_DoiSoat.sql).
-- Mỗi cột là số dòng vi phạm; 0 nghĩa là không phát hiện lỗi.
if OBJECT_ID(N'kq.v_PhatHien_TC03', N'V') is not null drop view kq.v_PhatHien_TC03;
go
create view kq.v_PhatHien_TC03
as
with TongGD as
(
    select MaTK
         , sum(SoTien) as Tong
         , count(*) as SoKhoan
    from kq.GiaoDichThanhToan_TC03
    group by MaTK
), TongDT as
(
    select G.MaTK
         , sum(D.SoTien) as Tong
         , count(*) as SoKhoan
    from kq.DoanhThu_TC03 as D
        inner join kq.GiaoDichThanhToan_TC03 as G on G.MaGD = D.MaGD
    group by G.MaTK
)
select
    -- Q2: tổng thanh toán và tổng doanh thu theo tài khoản
    (select count(*)
     from (select coalesce(a.MaTK, b.MaTK) as MaTK
           from TongGD as a
               full join TongDT as b on b.MaTK = a.MaTK
           where isnull(a.Tong, 0) <> isnull(b.Tong, 0)
              or isnull(a.SoKhoan, 0) <> isnull(b.SoKhoan, 0)) as X) as Q2_SaiLechTongTien
    -- Q3: kiểm tra liên kết
  , (select count(*)
     from kq.GiaoDichThanhToan_TC03 as G
         left join kq.DoanhThu_TC03 as D on D.MaGD = G.MaGD
     where D.MaGD is null) as Q3_ThanhToanKhongDoanhThu
  , (select count(*)
     from kq.DoanhThu_TC03 as D
         left join kq.GiaoDichThanhToan_TC03 as G on G.MaGD = D.MaGD
     where G.MaGD is null) as Q3_DoanhThuKhongThanhToan
  , (select count(*)
     from (select MaLuotQua
           from kq.GiaoDichThanhToan_TC03
           group by MaLuotQua
           having count(*) > 1) as X) as Q3_ThanhToanTrungLuot
  , (select count(*)
     from kq.GiaoDichThanhToan_TC03 as G
         inner join kq.LuotQua_TC03 as L on L.MaLuotQua = G.MaLuotQua
         inner join kq.PhuongTien_TC03 as P on P.MaPT = L.MaPT
     where G.MaTK <> P.MaTK) as Q3_MaTKKhacPhuongTien
    -- Q4: tiền từng khoản theo lượt
  , (select count(*)
     from kq.LuotQua_TC03 as L
         inner join kq.PhuongTien_TC03 as P on P.MaPT = L.MaPT
         left join kq.GiaoDichThanhToan_TC03 as G on G.MaLuotQua = L.MaLuotQua
         left join kq.DoanhThu_TC03 as D on D.MaGD = G.MaGD
     where (L.TrangThai = 'DA_THU'
            and (G.MaGD is null or D.MaGD is null
                 or G.SoTien <> L.MucPhiApDung or D.SoTien <> G.SoTien
                 or G.MaTK <> P.MaTK))
        or (L.TrangThai in ('DANG_XU_LY', 'KHONG_DU_SO_DU') and G.MaGD is not null)) as Q4_SaiTienTheoLuot;
go

-- ===== Xác nhận sau khi sao lưu (không dựa vào việc các batch trên đã chạy trọn vẹn) =====
-- Các SELECT INTO và UPDATE kq.KetQuaCa nằm ở nhiều batch; nếu bị ngắt giữa chừng, bước này THROW.
-- (1) Đủ 15 bảng bản sao kq.<Bảng>_<MaCa>; (2) số dòng từng bản sao bằng dữ liệu sống của ca;
-- (3) kq.KetQuaCa đã cập nhật khớp số dư và tổng của dữ liệu sống.
if (
    select count(*)
    from sys.tables
    where schema_id = SCHEMA_ID(N'kq')
      and name in (N'TaiKhoan_TC02', N'PhuongTien_TC02', N'LuotQua_TC02', N'GiaoDichThanhToan_TC02', N'DoanhThu_TC02', N'TaiKhoan_TC03', N'PhuongTien_TC03', N'LuotQua_TC03', N'GiaoDichThanhToan_TC03', N'DoanhThu_TC03', N'TaiKhoan_TC03b', N'PhuongTien_TC03b', N'LuotQua_TC03b', N'GiaoDichThanhToan_TC03b', N'DoanhThu_TC03b')
) <> 15
    throw 51150, N'Chưa đủ 15 bảng bản sao theo mã ca; chạy lại 10_SaoLuuCa.sql.', 1;

if exists
(
    select 1
    from (values
        (N'TC02', N'TaiKhoan', (select count(*) from kq.TaiKhoan_TC02),
         (select count(*) from dbo.TaiKhoan where MaTK = 'TK-TC02')),
        (N'TC02', N'PhuongTien', (select count(*) from kq.PhuongTien_TC02),
         (select count(*) from dbo.PhuongTien where MaTK = 'TK-TC02')),
        (N'TC02', N'LuotQua', (select count(*) from kq.LuotQua_TC02),
         (select count(*) from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC02')),
        (N'TC02', N'GiaoDichThanhToan', (select count(*) from kq.GiaoDichThanhToan_TC02),
         (select count(*) from dbo.GiaoDichThanhToan where MaTK = 'TK-TC02')),
        (N'TC02', N'DoanhThu', (select count(*) from kq.DoanhThu_TC02),
         (select count(*) from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC02')),
        (N'TC03', N'TaiKhoan', (select count(*) from kq.TaiKhoan_TC03),
         (select count(*) from dbo.TaiKhoan where MaTK = 'TK-TC03')),
        (N'TC03', N'PhuongTien', (select count(*) from kq.PhuongTien_TC03),
         (select count(*) from dbo.PhuongTien where MaTK = 'TK-TC03')),
        (N'TC03', N'LuotQua', (select count(*) from kq.LuotQua_TC03),
         (select count(*) from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC03')),
        (N'TC03', N'GiaoDichThanhToan', (select count(*) from kq.GiaoDichThanhToan_TC03),
         (select count(*) from dbo.GiaoDichThanhToan where MaTK = 'TK-TC03')),
        (N'TC03', N'DoanhThu', (select count(*) from kq.DoanhThu_TC03),
         (select count(*) from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC03')),
        (N'TC03b', N'TaiKhoan', (select count(*) from kq.TaiKhoan_TC03b),
         (select count(*) from dbo.TaiKhoan where MaTK = 'TK-TC03b')),
        (N'TC03b', N'PhuongTien', (select count(*) from kq.PhuongTien_TC03b),
         (select count(*) from dbo.PhuongTien where MaTK = 'TK-TC03b')),
        (N'TC03b', N'LuotQua', (select count(*) from kq.LuotQua_TC03b),
         (select count(*) from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC03b')),
        (N'TC03b', N'GiaoDichThanhToan', (select count(*) from kq.GiaoDichThanhToan_TC03b),
         (select count(*) from dbo.GiaoDichThanhToan where MaTK = 'TK-TC03b')),
        (N'TC03b', N'DoanhThu', (select count(*) from kq.DoanhThu_TC03b),
         (select count(*) from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC03b'))
    ) as V(MaCa, Bang, SoDongBanSao, SoDongSong)
    where V.SoDongBanSao <> V.SoDongSong
)
    throw 51151, N'Số dòng bản sao theo mã ca khác dữ liệu sống; chạy lại 10_SaoLuuCa.sql.', 1;

if exists
(
    select 1
    from kq.KetQuaCa as K
        inner join dbo.TaiKhoan as T on T.MaTK = K.MaTK
    where K.MaCa in ('TC02', 'TC03', 'TC03b')
      and
      (
          K.SoDuHienTai <> T.SoDuHienTai
          or K.TongThanhToan <> ISNULL((select sum(G.SoTien) from dbo.GiaoDichThanhToan as G
                                        where G.MaTK = T.MaTK), 0)
          or K.TongDoanhThu <> ISNULL((select sum(D.SoTien)
                                       from dbo.DoanhThu as D
                                           inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
                                       where G.MaTK = T.MaTK), 0)
      )
)
    throw 51152, N'kq.KetQuaCa chưa cập nhật khớp dữ liệu sống sau ca; chạy lại 10_SaoLuuCa.sql.', 1;

print N'Đã xác nhận 15 bảng bản sao, số dòng và kq.KetQuaCa khớp dữ liệu sống.';
go
