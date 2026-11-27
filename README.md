# Quản lý cho thuê phòng họp trên 1C:Enterprise

Bài dự thi vòng phụ của Hackathon Xây dựng Giải pháp ERP trên nền tảng 1C, cuộc thi do 1C Việt Nam phối hợp với Đại học Kinh tế Quốc dân (NEU) tổ chức. Sản phẩm là một configuration 1C:Enterprise 8.3 quản lý việc cho thuê phòng họp theo giờ: danh mục phòng và khách hàng, phiếu đặt phòng, ghi nhận doanh thu và hai báo cáo doanh thu.

Video demo: [demo/demo.mp4](demo/demo.mp4)

## Về cuộc thi

Hackathon mời sinh viên tự xây dựng một phần hệ thống quản trị doanh nghiệp trên nền tảng low-code 1C, thay vì chỉ học ERP trên lý thuyết. Các đội phân tích nghiệp vụ của một doanh nghiệp mô phỏng (bán hàng, mua hàng, kế toán, nhân sự...) rồi dựng giải pháp chạy được. Bên cạnh phần kỹ thuật, cuộc thi chấm cả tư duy hệ thống, làm việc nhóm, thuyết trình và phản biện.

## Đề bài vòng phụ

Một công ty cho thuê phòng họp theo giờ. Mỗi phòng có sức chứa, loại phòng và giá thuê mỗi giờ riêng. Khách hàng đặt phòng bằng một phiếu, trong đó có thể đặt nhiều phòng với số giờ khác nhau. Công ty cần theo dõi doanh thu thuê phòng và xem báo cáo theo kỳ.

Phần A (bắt buộc, 100 điểm):

| Yêu cầu | Nội dung | Điểm |
|---|---|---|
| A1 | Catalog Phòng, Enum Loại phòng (Nhỏ, Vừa, Lớn), Catalog Khách hàng | 30 |
| A2 | Document Phiếu đặt phòng có bảng các dòng thuê và tính thành tiền | 25 |
| A3 | Accumulation register ghi doanh thu; hủy post thì xóa, post lại không nhân đôi | 20 |
| A4 | Báo cáo doanh thu theo phòng và theo khách | 20 |
| A5 | Dữ liệu thử: ít nhất 3 phòng, 2 khách, 5 phiếu đã post, có phiếu dùng quy tắc tính tiền riêng của nhóm | 5 |

Phần B (điểm cộng, tối đa 20 điểm) yêu cầu lưu giá thuê theo ngày hiệu lực trong một information register, tính tiền theo giá có hiệu lực tại ngày của phiếu, và chặn post phiếu có phòng chưa có giá.

## Những gì đã làm

Bài này hoàn thành phần A. Phần B chưa làm.

| Yêu cầu | Đối tượng trong configuration |
|---|---|
| A1 | `Catalogs.Rooms` (mã, tên, sức chứa, loại phòng, giá/giờ), `Enums.RoomTypes`, `Catalogs.Customers` (mã, tên, số điện thoại) |
| A2 | `Documents.Booking` với bảng `Rooms` gồm phòng, giờ bắt đầu, số giờ, đơn giá, thành tiền; module dùng chung `Pricing` chứa quy tắc tính tiền |
| A3 | `AccumulationRegisters.Revenue` kiểu Turnovers, chiều Phòng và Khách hàng, tài nguyên Số giờ và Số tiền |
| A4 | `Reports.RevenueByRoom` (có chọn kỳ) và `Reports.RevenueByCustomer`, dựng bằng Data Composition System |
| A5 | Dữ liệu mẫu nằm trong file `data/QuanLiPhongHop.dt` |

### Quy tắc tính tiền của nhóm

Thành tiền mỗi dòng bằng giá thuê mỗi giờ nhân số giờ, sau đó áp hai điều chỉnh:

1. Thuê từ 4 giờ trở lên được giảm 10%.
2. Giờ bắt đầu rơi vào thứ 7 hoặc Chủ nhật thì phụ thu 20%.

Hai điều chỉnh cộng dồn được với nhau. Ví dụ phòng 400.000 đồng/giờ thuê 4 giờ vào Chủ nhật: 1.600.000, giảm 10% còn 1.440.000, phụ thu 20% thành 1.728.000.

Code nằm trong [`src/CommonModules/Pricing/Ext/Module.bsl`](src/CommonModules/Pricing/Ext/Module.bsl). Form phiếu gọi hàm này mỗi khi người dùng đổi phòng, giờ bắt đầu hoặc số giờ, nên đơn giá và thành tiền cập nhật ngay trên màn hình.

### Ghi doanh thu

Thủ tục `Posting` của phiếu ([`src/Documents/Booking/Ext/ObjectModule.bsl`](src/Documents/Booking/Ext/ObjectModule.bsl)) ghi mỗi dòng phòng thành một bản ghi trong register `Revenue`. Bộ bản ghi được ghi đè theo phiếu (`RegisterRecords.Revenue.Write = True`), vì vậy post lại một phiếu không sinh thêm dòng. Phiếu đặt chế độ tự xóa bản ghi khi hủy post, nên doanh thu của phiếu bị hủy sẽ biến mất khỏi register.

## Dữ liệu demo

Ba phòng:

| Mã | Tên | Sức chứa | Loại | Giá/giờ |
|---|---|---|---|---|
| P101 | Phòng 101 | 6 | Nhỏ | 100.000 |
| P201 | Phòng 201 | 12 | Vừa | 200.000 |
| P301 | Phòng 301 | 30 | Lớn | 400.000 |

Hai khách hàng là Công ty An Phát và Công ty Bình Minh. Năm phiếu đã post:

| Số phiếu | Ngày | Khách | Dòng thuê | Thành tiền | Quy tắc áp dụng |
|---|---|---|---|---|---|
| 000000001 | 20/11/2026 | An Phát | P101, 2 giờ | 200.000 | không |
| 000000002 | 21/11/2026 (thứ 7) | Bình Minh | P201, 3 giờ | 720.000 | phụ thu cuối tuần |
| 000000003 | 23/11/2026 | An Phát | P301, 5 giờ | 1.800.000 | giảm 10% |
| 000000004 | 24/11/2026 | Bình Minh | P101 2 giờ và P201 1 giờ | 400.000 | không (một phiếu, hai phòng) |
| 000000005 | 29/11/2026 (Chủ nhật) | An Phát | P301, 4 giờ | 1.728.000 | cả hai |

Kết quả báo cáo trên bộ dữ liệu này:

| Phòng | Số giờ | Doanh thu |
|---|---|---|
| Phòng 101 | 4 | 400.000 |
| Phòng 201 | 4 | 920.000 |
| Phòng 301 | 9 | 3.528.000 |
| Tổng | 17 | 4.848.000 |

| Khách hàng | Số giờ | Doanh thu |
|---|---|---|
| Công ty An Phát | 11 | 3.728.000 |
| Công ty Bình Minh | 6 | 1.120.000 |

## Cách chạy

Cần 1C:Enterprise 8.3 (bản học tập miễn phí là đủ). Bài được làm trên bản 8.3.27.

Cách 1, có sẵn dữ liệu demo:

1. Mở 1C:Enterprise, chọn Add, tạo một infobase trống (Create an infobase without configuration).
2. Mở infobase đó bằng Designer, vào Administration > Load infobase... và chọn `data/QuanLiPhongHop.dt`.
3. Bấm F5 để chạy. Mọi chức năng nằm trong mục Phòng Họp.

Cách 2, chỉ lấy cấu hình: trong Designer của một infobase trống, chọn Configuration > Load configuration from file... với file `build/QuanLiPhongHop.cf`, rồi bấm F7 để cập nhật cơ sở dữ liệu.

Thư mục `src` là cùng cấu hình đó ở dạng XML và `.bsl`, xuất bằng Configuration > Dump configuration to files. Thư mục này để đọc code và theo dõi thay đổi trên GitHub. Muốn nạp lại thì dùng Configuration > Load configuration from files.

## Cấu trúc repo

```
build/QuanLiPhongHop.cf    file cấu hình
data/QuanLiPhongHop.dt     infobase kèm dữ liệu demo
demo/demo.mp4              video demo
src/                       mã nguồn cấu hình (XML + BSL)
```

## Hạn chế và việc còn lại

- Thành tiền được tính trên form phiếu. Nếu phiếu được tạo bằng code hoặc nhập dữ liệu thì không có bước tính lại khi ghi. Nên thêm `BeforeWrite` vào module phiếu để tính lại ở phía server.
- Giá đang lấy trực tiếp từ phòng, nên đổi giá phòng thì các phiếu tạo sau sẽ dùng giá mới nhưng không có lịch sử giá. Phần B (information register giá theo ngày, tính theo giá hiệu lực, chặn phiếu thiếu giá) chưa làm. Hàm `Pricing.PricesOnDate` đã nhận sẵn tham số ngày để sau này chỉ cần thay phần thân hàm.
- Giá trị `Large` của enum đang hiển thị là "Rộng", trong khi đề ghi "Lớn".

## Tác giả

[nguyenquocmanh12012008-tech](https://github.com/nguyenquocmanh12012008-tech)
