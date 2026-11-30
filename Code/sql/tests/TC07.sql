-- TC07: phải giữ dữ liệu độc lập của TC02, TC03 và TC03b đến bước này.
-- Không UPDATE/DELETE/INSERT trên bảng nghiệp vụ/kq, không tự chạy lại giao tác hoặc reset (chỉ dùng bảng tạm #LechSaoLuu).
use ETC_ThucNghiem;
go
set nocount on;
select SYSDATETIMEOFFSET() as ThoiDiemTC07, @@SPID as SessionID;

-- Bước 0: bản sao theo mã ca (10_SaoLuuCa.sql) phải khớp dữ liệu sống; mọi cột phải = 0.
-- Bản sao theo mã ca (3.8.4) phải khớp dữ liệu sống trước khi đối soát; lệch khác 0 là chưa sẵn sàng TC07.
-- So sánh hai chiều bằng EXCEPT, chỉ trên các dòng thuộc ca tương ứng, đủ năm bảng bản sao
-- (GiaoDichThanhToan, DoanhThu, LuotQua, TaiKhoan, PhuongTien). Kết quả chỉ nằm trong bảng tạm #LechSaoLuu
-- của phiên này (không đụng bảng nghiệp vụ/kq); cuối file THROW nếu có độ lệch hoặc chưa đủ dữ liệu.
if OBJECT_ID(N'tempdb..#LechSaoLuu') is not null drop table #LechSaoLuu;

select * into #LechSaoLuu
from
(
select N'TC02' as MaCa
     , (select count(*) from (select * from kq.GiaoDichThanhToan_TC02 except select * from dbo.GiaoDichThanhToan where MaTK = 'TK-TC02') as X)
     + (select count(*) from (select * from dbo.GiaoDichThanhToan where MaTK = 'TK-TC02' except select * from kq.GiaoDichThanhToan_TC02) as Y) as LechGiaoDichThanhToan
     , (select count(*) from (select * from kq.DoanhThu_TC02 except select D.* from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC02') as X)
     + (select count(*) from (select D.* from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC02' except select * from kq.DoanhThu_TC02) as Y) as LechDoanhThu
     , (select count(*) from (select * from kq.LuotQua_TC02 except select L.* from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC02') as X)
     + (select count(*) from (select L.* from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC02' except select * from kq.LuotQua_TC02) as Y) as LechLuotQua
     , (select count(*) from (select * from kq.TaiKhoan_TC02 except select * from dbo.TaiKhoan where MaTK = 'TK-TC02') as X)
     + (select count(*) from (select * from dbo.TaiKhoan where MaTK = 'TK-TC02' except select * from kq.TaiKhoan_TC02) as Y) as LechTaiKhoan
     , (select count(*) from (select * from kq.PhuongTien_TC02 except select * from dbo.PhuongTien where MaTK = 'TK-TC02') as X)
     + (select count(*) from (select * from dbo.PhuongTien where MaTK = 'TK-TC02' except select * from kq.PhuongTien_TC02) as Y) as LechPhuongTien
    union all
select N'TC03' as MaCa
     , (select count(*) from (select * from kq.GiaoDichThanhToan_TC03 except select * from dbo.GiaoDichThanhToan where MaTK = 'TK-TC03') as X)
     + (select count(*) from (select * from dbo.GiaoDichThanhToan where MaTK = 'TK-TC03' except select * from kq.GiaoDichThanhToan_TC03) as Y) as LechGiaoDichThanhToan
     , (select count(*) from (select * from kq.DoanhThu_TC03 except select D.* from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC03') as X)
     + (select count(*) from (select D.* from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC03' except select * from kq.DoanhThu_TC03) as Y) as LechDoanhThu
     , (select count(*) from (select * from kq.LuotQua_TC03 except select L.* from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC03') as X)
     + (select count(*) from (select L.* from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC03' except select * from kq.LuotQua_TC03) as Y) as LechLuotQua
     , (select count(*) from (select * from kq.TaiKhoan_TC03 except select * from dbo.TaiKhoan where MaTK = 'TK-TC03') as X)
     + (select count(*) from (select * from dbo.TaiKhoan where MaTK = 'TK-TC03' except select * from kq.TaiKhoan_TC03) as Y) as LechTaiKhoan
     , (select count(*) from (select * from kq.PhuongTien_TC03 except select * from dbo.PhuongTien where MaTK = 'TK-TC03') as X)
     + (select count(*) from (select * from dbo.PhuongTien where MaTK = 'TK-TC03' except select * from kq.PhuongTien_TC03) as Y) as LechPhuongTien
    union all
select N'TC03b' as MaCa
     , (select count(*) from (select * from kq.GiaoDichThanhToan_TC03b except select * from dbo.GiaoDichThanhToan where MaTK = 'TK-TC03b') as X)
     + (select count(*) from (select * from dbo.GiaoDichThanhToan where MaTK = 'TK-TC03b' except select * from kq.GiaoDichThanhToan_TC03b) as Y) as LechGiaoDichThanhToan
     , (select count(*) from (select * from kq.DoanhThu_TC03b except select D.* from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC03b') as X)
     + (select count(*) from (select D.* from dbo.DoanhThu as D inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD where G.MaTK = 'TK-TC03b' except select * from kq.DoanhThu_TC03b) as Y) as LechDoanhThu
     , (select count(*) from (select * from kq.LuotQua_TC03b except select L.* from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC03b') as X)
     + (select count(*) from (select L.* from dbo.LuotQua as L inner join dbo.PhuongTien as P on P.MaPT = L.MaPT where P.MaTK = 'TK-TC03b' except select * from kq.LuotQua_TC03b) as Y) as LechLuotQua
     , (select count(*) from (select * from kq.TaiKhoan_TC03b except select * from dbo.TaiKhoan where MaTK = 'TK-TC03b') as X)
     + (select count(*) from (select * from dbo.TaiKhoan where MaTK = 'TK-TC03b' except select * from kq.TaiKhoan_TC03b) as Y) as LechTaiKhoan
     , (select count(*) from (select * from kq.PhuongTien_TC03b except select * from dbo.PhuongTien where MaTK = 'TK-TC03b') as X)
     + (select count(*) from (select * from dbo.PhuongTien where MaTK = 'TK-TC03b' except select * from kq.PhuongTien_TC03b) as Y) as LechPhuongTien
) as KetQua;

select * from #LechSaoLuu order by MaCa;

-- Kiểm tra tính sẵn có của bằng chứng; không coi fixture chưa chạy (0 = 0) là đạt.
select T.MaTK
     , count(L.MaLuotQua) as SoLuot
     , sum(case when L.TrangThai = 'DA_THU' then 1 else 0 end) as SoLuotDaThu
     , sum(case when L.TrangThai = 'KHONG_DU_SO_DU' then 1 else 0 end) as SoLuotThieuSoDu
     , sum(case when L.TrangThai = 'DANG_XU_LY' then 1 else 0 end) as SoLuotDangXuLy
     , case
           when T.MaTK in ('TK-TC02', 'TK-TC03')
                and count(L.MaLuotQua) = 2
                and sum(case when L.TrangThai = 'DA_THU' then 1 else 0 end) = 2
                then 'DU_LUOT_DA_XU_LY'
           when T.MaTK = 'TK-TC03b'
                and count(L.MaLuotQua) = 2
                and sum(case when L.TrangThai = 'DA_THU' then 1 else 0 end) = 1
                and sum(case when L.TrangThai = 'KHONG_DU_SO_DU' then 1 else 0 end) = 1
                then 'DU_LUOT_DA_XU_LY'
           else 'CHUA_DU_DU_LIEU_HOAC_SAI_TRANG_THAI'
       end as SanSangTC07
from dbo.TaiKhoan as T
    left join dbo.PhuongTien as P on P.MaTK = T.MaTK
    left join dbo.LuotQua as L on L.MaPT = P.MaPT
where T.MaTK in ('TK-TC02', 'TK-TC03', 'TK-TC03b')
group by T.MaTK
order by T.MaTK;

-- Nếu không đủ đúng ba dòng tài khoản hoặc có dòng chưa sẵn sàng, chưa kết luận TC07 đạt.
select count(*) as SoTaiKhoanDuocLuu
from dbo.TaiKhoan
where MaTK in ('TK-TC02', 'TK-TC03', 'TK-TC03b');

-- Q1: số dư; dấu dương nghĩa là số dư đang cao hơn số dư theo khoản thu.
-- Số dư đầu kỳ lấy ở bảng hỗ trợ kq.KetQuaCa; CAST tổng về decimal(18,2).
;with TongThanhToan as
(
    select G.MaTK
         , CAST(sum(G.SoTien) as decimal(18, 2)) as TongThanhToan
         , count(*) as SoThanhToan
    from dbo.GiaoDichThanhToan as G
    group by G.MaTK
), DauKy as
(
    select K.MaTK
         , CAST(sum(K.SoDuDauKy) as decimal(18, 2)) as SoDuDauKy
    from kq.KetQuaCa as K
    group by K.MaTK
)
select T.MaTK
     , D.SoDuDauKy
     , T.SoDuHienTai
     , ISNULL(G.TongThanhToan, 0) as TongThanhToan
     , ISNULL(G.SoThanhToan, 0) as SoThanhToan
     , D.SoDuDauKy - ISNULL(G.TongThanhToan, 0) as SoDuTheoThanhToan
     , T.SoDuHienTai - (D.SoDuDauKy - ISNULL(G.TongThanhToan, 0)) as ChenhLechSoDu
     , case when T.SoDuHienTai = D.SoDuDauKy - ISNULL(G.TongThanhToan, 0)
            then 'KHOP' else 'SAI_LECH' end as KetQuaQ1
from dbo.TaiKhoan as T
    left join DauKy as D on D.MaTK = T.MaTK
    left join TongThanhToan as G on G.MaTK = T.MaTK
where T.MaTK in ('TK-TC02', 'TK-TC03', 'TK-TC03b')

order by T.MaTK;

-- Q2: hai tổng được tính độc lập theo tài khoản, không SUM trên tích các JOIN.
;with TongThanhToan as
(
    select G.MaTK
         , CAST(sum(G.SoTien) as decimal(18, 2)) as TongThanhToan
         , count(*) as SoThanhToan
    from dbo.GiaoDichThanhToan as G
    group by G.MaTK
), TongDoanhThu as
(
    select G.MaTK
         , CAST(sum(D.SoTien) as decimal(18, 2)) as TongDoanhThu
         , count(*) as SoDoanhThu
    from dbo.DoanhThu as D
        inner join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
    group by G.MaTK
)
select T.MaTK
     , ISNULL(G.SoThanhToan, 0) as SoThanhToan
     , ISNULL(D.SoDoanhThu, 0) as SoDoanhThu
     , ISNULL(G.TongThanhToan, 0) as TongThanhToan
     , ISNULL(D.TongDoanhThu, 0) as TongDoanhThu
     , ISNULL(G.TongThanhToan, 0) - ISNULL(D.TongDoanhThu, 0) as ChenhLechKhoanThu
     , case when ISNULL(G.TongThanhToan, 0) = ISNULL(D.TongDoanhThu, 0)
                 and ISNULL(G.SoThanhToan, 0) = ISNULL(D.SoDoanhThu, 0)
            then 'KHOP' else 'SAI_LECH' end as KetQuaQ2
from dbo.TaiKhoan as T
    left join TongThanhToan as G on G.MaTK = T.MaTK
    left join TongDoanhThu as D on D.MaTK = T.MaTK
where T.MaTK in ('TK-TC02', 'TK-TC03', 'TK-TC03b')

order by T.MaTK;

-- Q3: kiểm tra phòng vệ trên toàn bộ 7 bảng; rỗng khi FK/UNIQUE/PK còn hợp lệ.
-- Lượt DANG_XU_LY hoặc KHONG_DU_SO_DU không có thanh toán KHÔNG phải bản ghi mồ côi.
select L.MaLuotQua, L.MaPT, L.MaTram
from dbo.LuotQua as L
    left join dbo.PhuongTien as P on P.MaPT = L.MaPT
    left join dbo.Tram as T on T.MaTram = L.MaTram
where P.MaPT is null or T.MaTram is null;

select G.MaGD, G.MaLuotQua, G.MaTK
from dbo.GiaoDichThanhToan as G
    left join dbo.LuotQua as L on L.MaLuotQua = G.MaLuotQua
    left join dbo.TaiKhoan as T on T.MaTK = G.MaTK
where L.MaLuotQua is null or T.MaTK is null;

select D.MaDT, D.MaGD
from dbo.DoanhThu as D
    left join dbo.GiaoDichThanhToan as G on G.MaGD = D.MaGD
where G.MaGD is null;

select P.MaPT, P.MaTK
from dbo.PhuongTien as P
    left join dbo.TaiKhoan as T on T.MaTK = P.MaTK
where T.MaTK is null;

select M.MaTram, M.LoaiPhuongTien
from dbo.MucPhi as M
    left join dbo.Tram as T on T.MaTram = M.MaTram
where T.MaTram is null;

select G.MaLuotQua, count(*) as SoThanhToan
from dbo.GiaoDichThanhToan as G
group by G.MaLuotQua
having count(*) > 1;

select D.MaGD, count(*) as SoDoanhThu
from dbo.DoanhThu as D
group by D.MaGD
having count(*) > 1;

-- Q3 (bổ sung theo 3.8.2): thanh toán không có doanh thu; MaTK của thanh toán khác MaTK của phương tiện.
select G.MaGD, G.MaLuotQua
from dbo.GiaoDichThanhToan as G
    left join dbo.DoanhThu as D on D.MaGD = G.MaGD
where D.MaGD is null;

select G.MaGD, G.MaLuotQua, G.MaTK, P.MaTK as TaiKhoanCuaPhuongTien
from dbo.GiaoDichThanhToan as G
    inner join dbo.LuotQua as L on L.MaLuotQua = G.MaLuotQua
    inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
where G.MaTK <> P.MaTK;

-- Q4: tiền từng khoản, tài khoản được thu và tính đầy đủ theo trạng thái.
-- FK chỉ kiểm tra cha tồn tại; FK không bắt buộc DA_THU phải có đủ hai bản ghi con.
select L.MaLuotQua
     , L.TrangThai
     , P.MaTK as TaiKhoanCuaXe
     , G.MaTK as TaiKhoanDaThu
     , L.MucPhiApDung
     , G.MaGD
     , G.SoTien as TienThanhToan
     , D.SoTien as TienDoanhThu
from dbo.LuotQua as L
    inner join dbo.PhuongTien as P on P.MaPT = L.MaPT
    left join dbo.GiaoDichThanhToan as G on G.MaLuotQua = L.MaLuotQua
    left join dbo.DoanhThu as D on D.MaGD = G.MaGD
where
(
    (L.TrangThai = 'DA_THU'
     and (G.MaGD is null or D.MaGD is null
          or G.SoTien <> L.MucPhiApDung or D.SoTien <> G.SoTien
          or G.MaTK <> P.MaTK))
    or
    (L.TrangThai in ('DANG_XU_LY', 'KHONG_DU_SO_DU')
     and (G.MaGD is not null or D.MaGD is not null))
)
and P.MaTK in ('TK-TC02', 'TK-TC03', 'TK-TC03b')

order by L.MaLuotQua;

-- Kiểm tra bắt buộc cuối TC07 (sau khi mọi Results đã xuất): THROW nếu chưa đủ điều kiện kết luận.
-- Q1 của TK-TC02 lệch +30.000 là kết quả CHỦ ĐÍCH của P0, không bị chặn ở đây.
if (select count(*) from dbo.TaiKhoan where MaTK in ('TK-TC02', 'TK-TC03', 'TK-TC03b')) <> 3
    throw 51140, N'TC07: không đủ ba tài khoản TK-TC02, TK-TC03, TK-TC03b.', 1;

if (
    select count(*)
    from
    (
        select T.MaTK
        from dbo.TaiKhoan as T
            left join dbo.PhuongTien as P on P.MaTK = T.MaTK
            left join dbo.LuotQua as L on L.MaPT = P.MaPT
        where T.MaTK in ('TK-TC02', 'TK-TC03', 'TK-TC03b')
        group by T.MaTK
        having (T.MaTK in ('TK-TC02', 'TK-TC03')
                and count(L.MaLuotQua) = 2
                and sum(case when L.TrangThai = 'DA_THU' then 1 else 0 end) = 2)
            or (T.MaTK = 'TK-TC03b'
                and count(L.MaLuotQua) = 2
                and sum(case when L.TrangThai = 'DA_THU' then 1 else 0 end) = 1
                and sum(case when L.TrangThai = 'KHONG_DU_SO_DU' then 1 else 0 end) = 1)
    ) as SanSang
) <> 3
    throw 51141, N'TC07: chưa đủ lượt hoặc sai trạng thái lượt (SanSangTC07 không đạt cả ba tài khoản).', 1;

if exists
(
    select 1 from #LechSaoLuu
    where LechGiaoDichThanhToan <> 0 or LechDoanhThu <> 0 or LechLuotQua <> 0
       or LechTaiKhoan <> 0 or LechPhuongTien <> 0
)
    throw 51142, N'TC07: bản sao theo mã ca lệch dữ liệu sống; chạy lại 10_SaoLuuCa.sql khi chưa có thay đổi.', 1;

print N'TC07: bản sao khớp dữ liệu sống và đủ dữ liệu để đối soát.';

-- Kỳ vọng theo thiết kế, không phải số liệu được điền sẵn:
-- Q1 phát hiện P0; Q1 của P1/TC03b khớp; Q2 khớp cho cả ba bộ dữ liệu.
-- Q3 và Q4 rỗng; 3 tài khoản đều sẵn sàng. Đối chiếu thêm log hai session.
go
