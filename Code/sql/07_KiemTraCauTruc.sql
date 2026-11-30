-- Kiểm tra cấu trúc thật của database sau 02_TaoBang.sql và 06_TaoBangHoTro.sql.
-- Script chỉ đọc catalog; bảng biến/VALUES không tạo bảng nghiệp vụ thứ tám.
use ETC_ThucNghiem;
go
set nocount on;

-- Bảy bảng nghiệp vụ nằm ở schema dbo; bảng hỗ trợ kq.KetQuaCa kiểm ở cuối.
if (select count(*) from sys.tables where is_ms_shipped = 0 and SCHEMA_NAME(schema_id) = 'dbo') <> 7
    throw 51090, N'Số bảng nghiệp vụ (schema dbo) khác 7.', 1;
if exists
(
    select 1 from sys.tables
    where is_ms_shipped = 0
      and SCHEMA_NAME(schema_id) = 'dbo'
      and name not in ('TaiKhoan','PhuongTien','Tram','MucPhi','LuotQua','GiaoDichThanhToan','DoanhThu')
)
    throw 51091, N'Tên bảng nghiệp vụ khác thiết kế.', 1;

if
(
    select count(*)
    from sys.columns as C
        inner join sys.tables as T on T.object_id = C.object_id
    where T.is_ms_shipped = 0 and SCHEMA_NAME(T.schema_id) = 'dbo'
) <> 27
    throw 51092, N'Tổng số cột nghiệp vụ khác 27.', 1;

-- Mỗi cột dự kiến phải có đúng tên, kiểu, độ dài/precision/scale và NOT NULL.
if exists
(
    select 1
    from
    (
        values ('TaiKhoan','MaTK','varchar',20,0,0)
             , ('TaiKhoan','TenChuTK','nvarchar',200,0,0)
             , ('TaiKhoan','SoDuHienTai','decimal',0,18,2)
             , ('PhuongTien','MaPT','varchar',20,0,0)
             , ('PhuongTien','BienSo','varchar',15,0,0)
             , ('PhuongTien','LoaiPhuongTien','varchar',20,0,0)
             , ('PhuongTien','MaTK','varchar',20,0,0)
             , ('Tram','MaTram','varchar',10,0,0)
             , ('Tram','TenTram','nvarchar',200,0,0)
             , ('MucPhi','MaTram','varchar',10,0,0)
             , ('MucPhi','LoaiPhuongTien','varchar',20,0,0)
             , ('MucPhi','SoTien','decimal',0,18,2)
             , ('LuotQua','MaLuotQua','varchar',30,0,0)
             , ('LuotQua','MaPT','varchar',20,0,0)
             , ('LuotQua','MaTram','varchar',10,0,0)
             , ('LuotQua','ThoiDiem','datetime2',0,0,0)
             , ('LuotQua','MucPhiApDung','decimal',0,18,2)
             , ('LuotQua','TrangThai','varchar',20,0,0)
             , ('GiaoDichThanhToan','MaGD','varchar',33,0,0)
             , ('GiaoDichThanhToan','MaLuotQua','varchar',30,0,0)
             , ('GiaoDichThanhToan','MaTK','varchar',20,0,0)
             , ('GiaoDichThanhToan','SoTien','decimal',0,18,2)
             , ('GiaoDichThanhToan','ThoiDiem','datetime2',0,0,0)
             , ('DoanhThu','MaDT','varchar',33,0,0)
             , ('DoanhThu','MaGD','varchar',33,0,0)
             , ('DoanhThu','SoTien','decimal',0,18,2)
             , ('DoanhThu','ThoiDiem','datetime2',0,0,0)
    ) as E(TenBang, TenCot, Kieu, DoDaiByte, DoChinhXac, SoLe)
        left join sys.tables as T on T.name = E.TenBang and SCHEMA_NAME(T.schema_id) = 'dbo'
        left join sys.columns as C on C.object_id = T.object_id and C.name = E.TenCot
        left join sys.types as Y on Y.user_type_id = C.user_type_id
    where C.column_id is null or Y.name <> E.Kieu or C.is_nullable <> 0
       or (E.DoDaiByte > 0 and C.max_length <> E.DoDaiByte)
       or (E.Kieu = 'decimal' and (C.precision <> E.DoChinhXac or C.scale <> E.SoLe))
       or (E.Kieu = 'datetime2' and C.scale <> 0)
)
    throw 51093, N'Cột/kiểu dữ liệu/NULL không khớp từ điển.', 1;

if (select count(*) from sys.key_constraints where type = 'PK' and OBJECT_SCHEMA_NAME(parent_object_id) = 'dbo') <> 7
   or (select count(*) from sys.key_constraints where type = 'UQ' and OBJECT_SCHEMA_NAME(parent_object_id) = 'dbo') <> 3
    throw 51094, N'Số PK hoặc UNIQUE của bảy bảng nghiệp vụ không đúng thiết kế.', 1;

if exists
(
    select 1 from sys.key_constraints as K
        inner join sys.indexes as I
            on I.object_id = K.parent_object_id and I.index_id = K.unique_index_id
    where I.is_disabled = 1 or I.is_unique <> 1
)
    throw 51095, N'Index bảo vệ PK/UNIQUE bị vô hiệu hoặc không còn duy nhất.', 1;

if exists
(
    select 1
    from
    (
        values ('PK_TaiKhoan','PK','TaiKhoan','MaTK',1)
             , ('PK_PhuongTien','PK','PhuongTien','MaPT',1)
             , ('PK_Tram','PK','Tram','MaTram',1)
             , ('PK_MucPhi','PK','MucPhi','MaTram',1)
             , ('PK_MucPhi','PK','MucPhi','LoaiPhuongTien',2)
             , ('PK_LuotQua','PK','LuotQua','MaLuotQua',1)
             , ('PK_GiaoDichThanhToan','PK','GiaoDichThanhToan','MaGD',1)
             , ('PK_DoanhThu','PK','DoanhThu','MaDT',1)
             , ('UQ_PhuongTien_BienSo','UQ','PhuongTien','BienSo',1)
             , ('UQ_GiaoDichThanhToan_MaLuotQua','UQ','GiaoDichThanhToan','MaLuotQua',1)
             , ('UQ_DoanhThu_MaGD','UQ','DoanhThu','MaGD',1)
    ) as E(TenKhoa, LoaiKhoa, TenBang, TenCot, ThuTu)
        left join sys.key_constraints as K
            on K.name = E.TenKhoa and K.type = E.LoaiKhoa
        left join sys.index_columns as IC
            on IC.object_id = K.parent_object_id and IC.index_id = K.unique_index_id
            and IC.key_ordinal = E.ThuTu
        left join sys.columns as C
            on C.object_id = IC.object_id and C.column_id = IC.column_id
    where K.object_id is null or OBJECT_NAME(K.parent_object_id) <> E.TenBang
       or C.name is null or C.name <> E.TenCot
)
or
(
    select count(*)
    from sys.key_constraints as K
        inner join sys.index_columns as IC
            on IC.object_id = K.parent_object_id and IC.index_id = K.unique_index_id
    where IC.key_ordinal > 0 and OBJECT_SCHEMA_NAME(K.parent_object_id) = 'dbo'
) <> 11
    throw 51099, N'Tên PK/UNIQUE hoặc cột trong khóa không khớp thiết kế.', 1;

if (select count(*) from sys.foreign_keys where OBJECT_SCHEMA_NAME(parent_object_id) = 'dbo') <> 7
   or exists (select 1 from sys.foreign_keys where is_disabled = 1 or is_not_trusted = 1)
    throw 51096, N'FK thiếu hoặc chưa enabled/trusted.', 1;

if exists
(
    select 1
    from
    (
        values ('FK_PhuongTien_TaiKhoan','PhuongTien','MaTK','TaiKhoan','MaTK')
             , ('FK_MucPhi_Tram','MucPhi','MaTram','Tram','MaTram')
             , ('FK_LuotQua_PhuongTien','LuotQua','MaPT','PhuongTien','MaPT')
             , ('FK_LuotQua_Tram','LuotQua','MaTram','Tram','MaTram')
             , ('FK_GiaoDichThanhToan_LuotQua','GiaoDichThanhToan','MaLuotQua','LuotQua','MaLuotQua')
             , ('FK_GiaoDichThanhToan_TaiKhoan','GiaoDichThanhToan','MaTK','TaiKhoan','MaTK')
             , ('FK_DoanhThu_GiaoDichThanhToan','DoanhThu','MaGD','GiaoDichThanhToan','MaGD')
    ) as E(TenFK, BangCon, CotCon, BangCha, CotCha)
        left join sys.foreign_keys as F on F.name = E.TenFK
        left join sys.foreign_key_columns as FC on FC.constraint_object_id = F.object_id
        left join sys.columns as C
            on C.object_id = FC.parent_object_id and C.column_id = FC.parent_column_id
        left join sys.columns as R
            on R.object_id = FC.referenced_object_id and R.column_id = FC.referenced_column_id
    where F.object_id is null
       or OBJECT_NAME(F.parent_object_id) <> E.BangCon or C.name <> E.CotCon
       or OBJECT_NAME(F.referenced_object_id) <> E.BangCha or R.name <> E.CotCha
       or F.delete_referential_action <> 0 or F.update_referential_action <> 0
)
    throw 51100, N'Tên/cột tham chiếu hoặc hành vi FK khác thiết kế.', 1;

if (select count(*) from sys.check_constraints where OBJECT_SCHEMA_NAME(parent_object_id) = 'dbo') <> 6
   or exists (select 1 from sys.check_constraints where is_disabled = 1 or is_not_trusted = 1)
    throw 51097, N'CHECK thiếu hoặc chưa enabled/trusted.', 1;

if exists
(
    select 1
    from
    (
        values ('CK_TaiKhoan_SoDuHienTai','TaiKhoan')
             , ('CK_MucPhi_SoTien','MucPhi')
             , ('CK_LuotQua_MucPhiApDung','LuotQua')
             , ('CK_LuotQua_TrangThai','LuotQua')
             , ('CK_GiaoDichThanhToan_SoTien','GiaoDichThanhToan')
             , ('CK_DoanhThu_SoTien','DoanhThu')
    ) as E(TenCHECK, TenBang)
        left join sys.check_constraints as C on C.name = E.TenCHECK
    where C.object_id is null or OBJECT_NAME(C.parent_object_id) <> E.TenBang
)
    throw 51101, N'Tên CHECK hoặc bảng chứa CHECK khác thiết kế.', 1;

if (select count(*) from sys.default_constraints) <> 1
   or not exists
   (
       select 1 from sys.default_constraints as D
           inner join sys.columns as C
               on C.object_id = D.parent_object_id and C.column_id = D.parent_column_id
       where D.name = 'DF_LuotQua_TrangThai'
         and OBJECT_NAME(D.parent_object_id) = 'LuotQua'
         and C.name = 'TrangThai'
         and D.definition like '%DANG_XU_LY%'
   )
    throw 51098, N'DEFAULT trạng thái lượt qua khác thiết kế.', 1;

-- Bảng hỗ trợ kq.KetQuaCa: bảy cột, PK ghép (MaCa, MaTK), một FK về TaiKhoan, hai CHECK.
if not exists
(
    select 1 from sys.tables
    where is_ms_shipped = 0 and SCHEMA_NAME(schema_id) = 'kq' and name = 'KetQuaCa'
)
    throw 51110, N'Thiếu bảng hỗ trợ kq.KetQuaCa.', 1;
if exists
(
    select 1 from sys.tables
    where is_ms_shipped = 0 and SCHEMA_NAME(schema_id) = 'kq' and name <> 'KetQuaCa'
)
    throw 51111, N'Có bảng ngoài thiết kế trong schema kq.', 1;

if
(
    select count(*)
    from sys.columns as C
        inner join sys.tables as T on T.object_id = C.object_id
    where T.is_ms_shipped = 0 and SCHEMA_NAME(T.schema_id) = 'kq'
) <> 7
    throw 51112, N'Số cột của kq.KetQuaCa khác 7.', 1;

if exists
(
    select 1
    from
    (
        values ('KetQuaCa','MaCa','varchar',10,0,0)
             , ('KetQuaCa','MaTK','varchar',20,0,0)
             , ('KetQuaCa','ThoiDiem','datetime2',0,0,0)
             , ('KetQuaCa','SoDuDauKy','decimal',0,18,2)
             , ('KetQuaCa','SoDuHienTai','decimal',0,18,2)
             , ('KetQuaCa','TongThanhToan','decimal',0,18,2)
             , ('KetQuaCa','TongDoanhThu','decimal',0,18,2)
    ) as E(TenBang, TenCot, Kieu, DoDaiByte, DoChinhXac, SoLe)
        left join sys.tables as T on T.name = E.TenBang and SCHEMA_NAME(T.schema_id) = 'kq'
        left join sys.columns as C on C.object_id = T.object_id and C.name = E.TenCot
        left join sys.types as Y on Y.user_type_id = C.user_type_id
    where C.column_id is null or Y.name <> E.Kieu or C.is_nullable <> 0
       or (E.DoDaiByte > 0 and C.max_length <> E.DoDaiByte)
       or (E.Kieu = 'decimal' and (C.precision <> E.DoChinhXac or C.scale <> E.SoLe))
       or (E.Kieu = 'datetime2' and C.scale <> 0)
)
    throw 51113, N'Cột/kiểu dữ liệu/NULL của kq.KetQuaCa không khớp từ điển.', 1;

if (select count(*) from sys.key_constraints where OBJECT_SCHEMA_NAME(parent_object_id) = 'kq') <> 1
   or not exists
   (
       select 1
       from sys.key_constraints as K
           inner join sys.index_columns as IC
               on IC.object_id = K.parent_object_id and IC.index_id = K.unique_index_id
           inner join sys.columns as C
               on C.object_id = IC.object_id and C.column_id = IC.column_id
       where K.name = 'PK_KetQuaCa' and K.type = 'PK' and C.name = 'MaCa' and IC.key_ordinal = 1
   )
   or (select count(*) from sys.foreign_keys where OBJECT_SCHEMA_NAME(parent_object_id) = 'kq') <> 1
   or not exists (select 1 from sys.foreign_keys where name = 'FK_KetQuaCa_TaiKhoan')
   or (select count(*) from sys.check_constraints where OBJECT_SCHEMA_NAME(parent_object_id) = 'kq') <> 2
   or not exists (select 1 from sys.check_constraints where name = 'CK_KetQuaCa_SoDuDauKy')
   or not exists (select 1 from sys.check_constraints where name = 'CK_KetQuaCa_SoDuHienTai')
    throw 51114, N'Khóa/FK/CHECK của kq.KetQuaCa khác thiết kế.', 1;

-- Lưu các Results này để đối chiếu từng tên khóa/cột với Chương 3.
select T.name as TenBang
     , C.column_id as ThuTuCot
     , C.name as TenCot
     , Y.name as KieuDuLieu
     , C.max_length as DoDaiByte
     , C.precision as DoChinhXac
     , C.scale as SoChuSoLe
     , C.is_nullable as ChoPhepNull
from sys.tables as T
    inner join sys.columns as C on C.object_id = T.object_id
    inner join sys.types as Y on Y.user_type_id = C.user_type_id
where T.is_ms_shipped = 0
order by SCHEMA_NAME(T.schema_id), T.name, C.column_id;

select OBJECT_NAME(K.parent_object_id) as TenBang
     , K.name as TenKhoa
     , K.type_desc as LoaiKhoa
     , C.name as TenCot
     , IC.key_ordinal as ThuTuTrongKhoa
from sys.key_constraints as K
    inner join sys.index_columns as IC
        on IC.object_id = K.parent_object_id and IC.index_id = K.unique_index_id
    inner join sys.columns as C
        on C.object_id = IC.object_id and C.column_id = IC.column_id
order by SCHEMA_NAME(K.parent_object_id), TenBang, TenKhoa, IC.key_ordinal;

select F.name as TenFK
     , OBJECT_NAME(F.parent_object_id) as BangCon
     , C.name as CotCon
     , OBJECT_NAME(F.referenced_object_id) as BangCha
     , R.name as CotCha
     , F.is_disabled as BiVoHieu
     , F.is_not_trusted as ChuaDuocTinCay
from sys.foreign_keys as F
    inner join sys.foreign_key_columns as FC on FC.constraint_object_id = F.object_id
    inner join sys.columns as C
        on C.object_id = FC.parent_object_id and C.column_id = FC.parent_column_id
    inner join sys.columns as R
        on R.object_id = FC.referenced_object_id and R.column_id = FC.referenced_column_id
order by F.name;

select name as TenCHECK, definition as BieuThuc, is_disabled, is_not_trusted
from sys.check_constraints order by name;

select N'Cấu trúc thỏa các điều kiện kiểm tra trong script này.' as KetLuanCauTruc;
-- Đây không thay cho bằng chứng lỗi CHECK/UNIQUE ở hai bước phụ hoặc kiểm thử giao tác.
go
