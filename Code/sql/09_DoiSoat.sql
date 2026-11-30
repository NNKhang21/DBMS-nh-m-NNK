-- Chỉ đọc; chạy khi các session thu phí đã kết thúc.
-- Không có nạp/hoàn/điều chỉnh số dư trong bộ fixture.
use ETC_ThucNghiem;
go
set nocount on;
select SYSDATETIMEOFFSET() as ThoiDiemDoiSoat, @@SPID as SessionID;

-- Đầu vào của 3.8.1: bảng chỉ lưu thanh toán thành công.
select G.MaTK
     , sum(G.SoTien) as TongThanhToan
from dbo.GiaoDichThanhToan as G
group by G.MaTK;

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

order by L.MaLuotQua;

-- KHOP ở một truy vấn chỉ là kết quả của truy vấn đó, không tự suy ra cả ca đạt.
-- Đối soát P0 có thể KHOP ở Q2/Q3/Q4 nhưng SAI_LECH ở Q1.
-- Lưu file Results và kiểm tra số lượt đã hoàn tất trước khi điền Chương 5.
go
