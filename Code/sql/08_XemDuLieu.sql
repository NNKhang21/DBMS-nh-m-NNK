-- Đọc toàn bộ fixture trước bộ chạy và sau mỗi ca; chỉ đọc, không reset.
-- Lưu kết quả trước khi mở các ca hai session, và sau khi cả hai đã kết thúc.
use ETC_ThucNghiem;
go
set nocount on;
select SYSDATETIMEOFFSET() as ThoiDiemGhiNhan, @@SPID as SessionID;
select MaTK, TenChuTK, SoDuHienTai from dbo.TaiKhoan order by MaTK;
select MaPT, BienSo, LoaiPhuongTien, MaTK from dbo.PhuongTien order by MaPT;
select MaTram, TenTram from dbo.Tram order by MaTram;
select MaTram, LoaiPhuongTien, SoTien from dbo.MucPhi order by MaTram, LoaiPhuongTien;
select MaLuotQua, MaPT, MaTram, ThoiDiem, MucPhiApDung, TrangThai
from dbo.LuotQua order by MaLuotQua;
select MaGD, MaLuotQua, MaTK, SoTien, ThoiDiem
from dbo.GiaoDichThanhToan order by MaGD;
select MaDT, MaGD, SoTien, ThoiDiem from dbo.DoanhThu order by MaDT;
select MaCa, MaTK, ThoiDiem, SoDuDauKy, SoDuHienTai, TongThanhToan, TongDoanhThu
from kq.KetQuaCa order by MaCa, MaTK;
go
