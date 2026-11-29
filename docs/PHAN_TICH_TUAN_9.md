# TÀI LIỆU PHÂN TÍCH & ĐẶC TẢ YÊU CẦU NGHIỆP VỤ (BRD)
**Hệ thống Quản lý Phòng tập Gym – Yoga**

| Thuộc tính tài liệu | Thông tin chi tiết |
| :--- | :--- |
| **Mã đề tài & Học phần** | Đề tài 19 — Phát triển ứng dụng di động và phân tán (INT4211) |
| **Đơn vị thực hiện** | **Nhóm bốc đầu xe lăn** (4 thành viên) |
| **Kho mã nguồn (GitHub)** | `https://github.com/hinhgiahieu-byte/int4211-boc-dau-xe-lan` *(các nhánh: `backend`, `client-flutter`, `admin-android`)* |
| **API Production (Render)** | `https://int4211-gym-yoga-api.onrender.com` *(kiểm tra trạng thái: `/api/health`)* |
| **Phiên bản tài liệu** | v2.0 — Chuẩn hóa đặc tả nghiệp vụ & luồng xử lý |
| **Trạng thái** | Đã chốt phân tích (Mốc Tuần 9) |
| **Phạm vi sản phẩm** | Ứng dụng Hội viên (Flutter), Ứng dụng Quản trị & Nhân viên phòng tập (Android), Hệ thống máy chủ Node.js & CSDL tập trung PostgreSQL (Supabase) |

---

## Mục lục điều hướng
1. [Bối cảnh bài toán & Mục tiêu nghiệp vụ](#1-bối-cảnh-bài-toán--mục-tiêu-nghiệp-vụ)
2. [Danh sách thành viên & Phân công nhiệm vụ chính thức](#2-danh-sách-thành-viên--phân-công-nhiệm-vụ-chính-thức)
3. [Danh mục Quy tắc nghiệp vụ cốt lõi (Business Rules)](#3-danh-mục-quy-tắc-nghiệp-vụ-cốt-lõi-business-rules)
4. [Mô hình hóa chức năng (Use Case) & Đặc tả chi tiết](#4-mô-hình-hóa-chức-năng-use-case--đặc-tả-chi-tiết)
5. [Mô hình dữ liệu nghiệp vụ (ERD Các Bảng Nghiệp Vụ)](#5-mô-hình-dữ-liệu-nghiệp-vụ-erd-các-bảng-nghiệp-vụ)
6. [Tóm tắt giải pháp kỹ thuật chính](#6-tóm-tắt-giải-pháp-kỹ-thuật-chính)

---

## 1. Bối cảnh bài toán & Mục tiêu nghiệp vụ

Hoạt động vận hành phòng tập **Gym – Yoga** có đặc thù các lớp học diễn ra theo lịch tuần cố định, mỗi phòng tập có giới hạn sức chứa nghiêm ngặt (`suc_chua`) và quyền lợi hội viên được quản lý theo thời hạn gói tập hoặc số buổi còn lại. Việc quản lý thủ công bằng sổ sách hoặc thẻ cứng rời rạc dễ dẫn đến tình trạng đặt vượt quá sức chứa phòng tập (overbooking), khó kiểm soát chính xác điều kiện gói tập khi hội viên ra vào quầy lễ tân và thiếu công cụ theo dõi tiến độ tập luyện cá nhân.

> [!IMPORTANT]
> **Mục tiêu cốt lõi của hệ thống:** Số hóa trọn vẹn quy trình vận hành phòng tập Gym – Yoga trên hai ứng dụng di động đồng bộ thời gian thực với máy chủ tập trung — giúp **Hội viên (`HOI_VIEN`)** chủ động tra cứu lịch lớp tuần, đặt chỗ (hoặc tham gia danh sách chờ tự động), xuất mã QR check-in, theo dõi gói tập và ghi nhật ký tập luyện; đồng thời giúp **Quản trị viên (`QUAN_TRI`)** quản lý hạ tầng lớp học, quét mã QR check-in chính xác, nhận cảnh báo chăm sóc hội viên tự động và theo dõi báo cáo doanh thu, tỷ lệ lấp đầy.

### Phạm vi người dùng hệ thống
- **`HOI_VIEN` (Hội viên / Khách hàng):** Đăng ký/đăng nhập tài khoản, tra cứu lịch lớp tuần và lọc theo bộ môn/HLV, đặt chỗ lớp học (hoặc vào danh sách chờ), hủy đặt chỗ, hiển thị mã QR check-in cá nhân, quản lý thông tin gói tập (thời hạn/số buổi), viết nhật ký tập luyện và theo dõi chỉ số cơ thể.
- **`QUAN_TRI` (Quản trị viên / Nhân viên phòng tập):** Đăng nhập hệ thống, quản lý cơ sở, phòng tập, HLV và gói tập, quản lý lịch lớp tuần, quét mã QR check-in hội viên tại quầy lễ tân, theo dõi cảnh báo chăm sóc hội viên tự động và xem báo cáo doanh thu/tỷ lệ lấp đầy.

---

## 2. Danh sách thành viên & Phân công nhiệm vụ chính thức (Nhóm bốc đầu xe lăn)

| STT | Họ và tên | MSSV | GitHub Username | Vai trò & Phạm vi phụ trách chính |
| :---: | :--- | :---: | :--- | :--- |
| **1** | **Huỳnh Ngọc Lâm** | `221A010237` | `L1ly` | **Backend & Admin Lead:**<br>• Xây dựng API xác thực JWT và quản lý hệ thống.<br>• Lập trình API đặt chỗ lớp học áp dụng Transaction xử lý danh sách chờ tự động.<br>• Xây dựng API quét mã QR check-in và báo cáo thống kê.<br>• Triển khai hạ tầng Backend lên Render (`https://int4211-gym-yoga-api.onrender.com`). |
| **2** | **Huỳnh Ngọc Hiếu** | `241A010537` | `hinhgiahieu-byte` | **Client Mobile Dev (Flutter):**<br>• Xây dựng module Đăng nhập / Đăng ký tài khoản.<br>• Phát triển giao diện xem lịch lớp học theo tuần & lọc theo bộ môn/HLV.<br>• Xây dựng tính năng đặt chỗ lớp học và tham gia danh sách chờ.<br>• Lập trình tính năng hiển thị mã QR check-in cá nhân và quản lý thông tin gói tập. |
| **3** | **Lương Văn Đô** | `241A010541` | `luongvando100-dotcom` | **Client Mobile Dev (Flutter):**<br>• Xây dựng module Đăng nhập / Đăng ký tài khoản.<br>• Phát triển giao diện xem lịch lớp học theo tuần.<br>• Xây dựng tính năng đặt chỗ lớp học và tham gia danh sách chờ.<br>• Lập trình tính năng hiển thị mã QR check-in cá nhân và quản lý thông tin gói tập. |
| **4** | **Trần Nguyễn Đức Anh** | `241A010625` | `DucAnh53` | **Client Mobile Dev (Flutter):**<br>• Xây dựng màn hình Nhật ký tập luyện (ghi chú bài tập, số set, rep, mức tạ).<br>• Phát triển tính năng theo dõi chỉ số cơ thể (cân nặng, tỷ lệ mỡ,...).<br>• Xây dựng màn hình quản lý lịch sử tập luyện.<br>• Lập trình tính năng tra cứu và thao tác hủy đặt chỗ lớp học. |

---

## 3. Danh mục Quy tắc nghiệp vụ cốt lõi (Business Rules)

Toàn bộ hoạt động vận hành trên cả hai ứng dụng phải tuân thủ nghiêm ngặt 4 nhóm quy tắc nghiệp vụ sau:

| Mã quy tắc | Tên quy tắc nghiệp vụ | Nội dung áp dụng & Xử lý của hệ thống |
| :---: | :--- | :--- |
| **BR-01** | **Chống vượt sức chứa lớp học & Danh sách chờ tự động (Overbooking Prevention)** | Sức chứa tối đa của phòng tập (`suc_chua`) là hữu hạn. Khi nhiều hội viên bấm đặt chỗ cùng thời điểm, máy chủ mở **Transaction trong PostgreSQL** với khóa hàng `SELECT suc_chua FROM phong_tap WHERE id = $1 FOR UPDATE` và đếm số chỗ hợp lệ bằng `SELECT COUNT(*) FROM dat_cho WHERE buoi_hoc_id = $1 AND trang_thai = 'DA_DAT'`:<br>• **Còn chỗ trống:** Hệ thống ghi nhận phiếu đặt chỗ ở trạng thái `DA_DAT`.<br>• **Đã đạt tối đa sức chứa:** Hệ thống tự động đưa hội viên vào danh sách chờ ở trạng thái `CHO`.<br>• **Khi có hội viên hủy chỗ (`HUY`):** Người đứng đầu danh sách chờ (`CHO`) được tự động đôn lên thành `DA_DAT` trong cùng một Transaction. |
| **BR-02** | **Kiểm soát Check-in qua Mã QR & Hiệu lực Gói tập** | Mỗi hội viên sở hữu một mã QR định dạng chuẩn duy nhất gắn liền với tài khoản. Khi quét mã tại quầy lễ tân trên App Admin, máy chủ tự động kiểm tra bảng `dang_ky_goi`:<br>• Gói tập phải còn hạn sử dụng (`ket_thuc >= hiện tại`) và còn số buổi tập (`so_buoi_con > 0`).<br>• **Hợp lệ:** Ghi nhận lượt vào bảng `check_in` (và cập nhật số buổi còn lại nếu gói tính theo buổi).<br>• **Không hợp lệ (hết hạn / hết buổi / mã sai):** Hệ thống từ chối check-in ngay lập tức kèm cảnh báo trên màn hình quầy lễ tân. |
| **BR-03** | **Phân quyền truy cập theo 2 nhóm tác nhân** | • **Hội viên (`HOI_VIEN`):** Chỉ thao tác trên ứng dụng Khách hàng (Flutter) và chỉ xem/hủy các phiếu đặt chỗ, gói tập, nhật ký và chỉ số cơ thể của chính mình.<br>• **Quản trị viên (`QUAN_TRI`):** Truy cập phân hệ Quản trị để quản lý cơ sở, phòng tập, HLV, gói tập, lịch lớp tuần, quét QR check-in và xem báo cáo thống kê. |
| **BR-04** | **Cảnh báo chăm sóc hội viên tự động** | Máy chủ tự động truy vấn và tổng hợp danh sách hội viên cần chăm sóc trên phân hệ Quản trị theo 2 điều kiện:<br>• **Nguy cơ bỏ tập:** Hội viên không phát sinh lượt đến phòng tập quá **14 ngày** dựa trên lịch sử bảng `check_in`.<br>• **Sắp hết hạn gói tập:** Hội viên có gói tập sắp hết hạn trong vòng **7 ngày tới** dựa trên bảng `dang_ky_goi`. |

---

## 4. Mô hình hóa chức năng (Use Case) & Đặc tả chi tiết

### 4.1. Sơ đồ Use Case tổng thể (10 Use Case — Đề 19)

```mermaid
flowchart LR
    subgraph TacNhan["Tác nhân"]
        HOI_VIEN["Hội viên\n(HOI_VIEN)"]
        QUAN_TRI["Quản trị viên / Admin\n(QUAN_TRI)"]
    end

    subgraph HeThongGymYoga["Hệ thống Quản lý Phòng tập Gym - Yoga"]
        UC01["UC01: Đăng ký / Đăng nhập / Quản lý tài khoản"]
        UC02["UC02: Tra cứu lịch lớp & lọc theo bộ môn/HLV"]
        UC03["UC03: Đặt chỗ lớp học & tham gia danh sách chờ"]
        UC04["UC04: Hủy đặt chỗ lớp học"]
        UC05["UC05: Hiển thị mã QR check-in cá nhân"]
        UC06["UC06: Quản lý gói tập cá nhân (thời hạn/số buổi)"]
        UC07["UC07: Viết nhật ký tập luyện & theo dõi chỉ số cơ thể"]
        UC08["UC08: Quản lý cơ sở, phòng tập, HLV & gói tập"]
        UC09["UC09: Quản lý lịch lớp tuần & quét QR check-in hội viên"]
        UC10["UC10: Cảnh báo chăm sóc hội viên & báo cáo doanh thu/lấp đầy"]
    end

    %% Tác nhân Hội viên
    HOI_VIEN --> UC01
    HOI_VIEN --> UC02
    HOI_VIEN --> UC03
    HOI_VIEN --> UC04
    HOI_VIEN --> UC05
    HOI_VIEN --> UC06
    HOI_VIEN --> UC07

    %% Tác nhân Quản trị viên
    QUAN_TRI --> UC01
    QUAN_TRI --> UC08
    QUAN_TRI --> UC09
    QUAN_TRI --> UC10
```
### 4.2. Đặc tả chi tiết 6 Use Case trọng tâm

#### UC01 — Đăng ký, Đăng nhập và Phân quyền tài khoản

| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Hội viên (`HOI_VIEN`), Quản trị viên / Admin (`QUAN_TRI`) |
| **Mục tiêu nghiệp vụ** | Xác thực danh tính người dùng bằng JWT và điều hướng vào đúng phân hệ chức năng theo vai trò. |
| **Điều kiện tiên quyết** | Người dùng có kết nối Internet; đã có tài khoản (hoặc thực hiện đăng ký tài khoản hội viên mới). |
| **Luồng xử lý chính** | **1.** Người dùng mở ứng dụng, nhập thông tin đăng nhập (email và mật khẩu) rồi nhấn **Đăng nhập**.<br>**2.** Ứng dụng kiểm tra sơ bộ dữ liệu đầu vào (không bỏ trống, đúng định dạng email).<br>**3.** Máy chủ đối chiếu thông tin với dữ liệu tài khoản trong bảng `nguoi_dung`.<br>**4.** Khi hợp lệ, máy chủ trả về mã xác thực **JWT** kèm thông tin người dùng và vai trò (`HOI_VIEN` hoặc `QUAN_TRI`).<br>**5.** Ứng dụng lưu token trên thiết bị và mở màn hình chính tương ứng với quyền hạn của người dùng. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Nhập thiếu hoặc sai định dạng:** Hiển thị cảnh báo ngay tại ô nhập liệu bị lỗi trước khi gửi yêu cầu.<br>• **E1 — Sai email hoặc mật khẩu:** Máy chủ trả lỗi xác thực và thông báo *"Email hoặc mật khẩu không chính xác"* để bảo mật tài khoản.<br>• **E2 — Hội viên đăng nhập nhầm vào App Admin:** Hệ thống chặn truy cập và thông báo không đủ quyền quản trị.<br>• **E3 — Phiên đăng nhập (token) hết hạn:** Ứng dụng tự động xóa token cũ và điều hướng về màn đăng nhập. |
| **Kết quả đầu ra** | Người dùng truy cập thành công vào đúng phân hệ; mọi yêu cầu API sau đó đều đính kèm token xác thực. |

#### UC02 — Tra cứu lịch lớp tuần và Lọc theo bộ môn / HLV

| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Hội viên (`HOI_VIEN`) |
| **Mục tiêu nghiệp vụ** | Giúp hội viên xem danh sách các buổi học trong tuần, lọc nhanh theo bộ môn Gym/Yoga hoặc huấn luyện viên và biết số chỗ trống hiện tại. |
| **Điều kiện tiên quyết** | Hội viên đã mở ứng dụng Flutter trên thiết bị có kết nối mạng. |
| **Luồng xử lý chính** | **1.** Hội viên mở màn hình **Lịch lớp tuần** trên ứng dụng.<br>**2.** Hệ thống tải danh sách các buổi học (`buoi_hoc`) kèm thông tin lớp học, phòng tập, sức chứa, bộ môn và HLV phụ trách.<br>**3.** Hội viên chọn ngày trong tuần hoặc lọc theo **Bộ môn** (Gym, Yoga...) / **Huấn luyện viên**.<br>**4.** Hệ thống hiển thị danh sách buổi học khớp điều kiện lọc cùng số lượng đã đặt (`DA_DAT`) so với sức chứa phòng (`suc_chua`). |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Không có lớp học phù hợp điều kiện lọc:** Hiển thị thông báo trống kèm nút **Xóa bộ lọc** để xem lại toàn bộ lịch tuần.<br>• **E1 — Mất kết nối máy chủ:** Hiển thị thông báo lỗi mạng kèm nút **Thử lại**. |
| **Kết quả đầu ra** | Hội viên nắm rõ thời gian, địa điểm, HLV và tình trạng chỗ trống/hàng chờ của từng buổi học. |

#### UC03 — Đặt chỗ lớp học và Tham gia danh sách chờ tự động

| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Hội viên (`HOI_VIEN`) |
| **Mục tiêu nghiệp vụ** | Cho phép hội viên đăng ký tham gia buổi học hoặc tự động xếp vào danh sách chờ khi phòng đã đầy mà không bao giờ vượt quá sức chứa. |
| **Điều kiện tiên quyết** | Hội viên đã đăng nhập, có gói tập còn hiệu lực và buổi học chưa diễn ra. |
| **Luồng xử lý chính** | **1.** Từ danh sách lịch lớp tuần, hội viên chọn một buổi học và nhấn **Đặt chỗ**.<br>**2.** Máy chủ áp dụng quy tắc **BR-01**: mở Transaction trong PostgreSQL và khóa bản ghi phòng tập bằng `SELECT suc_chua FROM phong_tap WHERE id = $1 FOR UPDATE`.<br>**3.** Máy chủ đếm số lượng hội viên đã đặt hợp lệ bằng `SELECT COUNT(*) FROM dat_cho WHERE buoi_hoc_id = $1 AND trang_thai = 'DA_DAT'`.<br>**4.** Nếu số chỗ đã đặt nhỏ hơn `suc_chua`, máy chủ lưu bản ghi `dat_cho` với `trang_thai = 'DA_DAT'`; nếu đã đạt tối đa sức chứa, máy chủ lưu `trang_thai = 'CHO'` (danh sách chờ).<br>**5.** Hoàn tất Transaction và trả kết quả trạng thái đặt chỗ về ứng dụng Flutter. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Lớp đã đầy chỗ khi bấm đặt:** Hội viên được xếp vào danh sách chờ (`CHO`) và nhận thông báo vị trí chờ.<br>• **E1 — Hội viên đặt trùng buổi học đã đăng ký trước đó:** Hệ thống từ chối yêu cầu trùng lặp và thông báo cho hội viên.<br>• **E2 — Gói tập hết hạn hoặc hết số buổi:** Máy chủ từ chối đặt chỗ và nhắc hội viên gia hạn gói tập. |
| **Kết quả đầu ra** | Phiếu đặt chỗ (`DA_DAT`) hoặc phiếu chờ (`CHO`) được ghi nhận nhất quán, đảm bảo tuyệt đối không xảy ra overbooking. |

#### UC04 — Hủy đặt chỗ lớp học và Tự động đôn danh sách chờ

| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Hội viên (`HOI_VIEN`) |
| **Mục tiêu nghiệp vụ** | Hủy suất đã đặt khi hội viên thay đổi lịch cá nhân và tự động đôn người đứng đầu danh sách chờ lên suất chính thức. |
| **Điều kiện tiên quyết** | Hội viên có phiếu đặt chỗ đang ở trạng thái `DA_DAT` hoặc `CHO` và buổi học chưa bắt đầu. |
| **Luồng xử lý chính** | **1.** Hội viên mở danh sách **Lịch sử / Lớp đã đặt**, chọn buổi học muốn hủy và nhấn **Hủy đặt chỗ**.<br>**2.** Ứng dụng hiển thị hộp thoại xác nhận thao tác hủy.<br>**3.** Khi hội viên xác nhận, máy chủ mở Transaction: cập nhật trạng thái phiếu hiện tại sang `HUY`.<br>**4.** Nếu phiếu vừa hủy trước đó có trạng thái `DA_DAT`, máy chủ tìm hội viên ở đầu danh sách chờ (`trang_thai = 'CHO'`) của buổi học đó và cập nhật ngay lên `DA_DAT` trong cùng một Transaction.<br>**5.** Hoàn tất Transaction và thông báo hủy chỗ thành công. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Hội viên hủy thao tác trên hộp thoại:** Giữ nguyên phiếu đặt chỗ.<br>• **E1 — Buổi học đã diễn ra hoặc đã hủy trước đó:** Hệ thống ẩn nút hủy và từ chối thao tác không hợp lệ.<br>• **E2 — Không có hội viên nào trong hàng chờ:** Suất trống được mở lại để các hội viên khác tiếp tục đặt mới. |
| **Kết quả đầu ra** | Phiếu chuyển sang trạng thái `HUY`, người đứng đầu hàng chờ được đôn lên `DA_DAT` tự động và chính xác. |

#### UC05 — Hiển thị mã QR cá nhân & Quét QR Check-in tại quầy lễ tân

| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Hội viên (`HOI_VIEN`), Quản trị viên / Admin (`QUAN_TRI`) |
| **Mục tiêu nghiệp vụ** | Xác thực hội viên vào phòng tập bằng mã QR định danh cá nhân gắn với kiểm tra hiệu lực gói tập theo thời gian thực. |
| **Điều kiện tiên quyết** | Hội viên mở mã QR trên ứng dụng Flutter; Quản trị viên đăng nhập App Admin và cấp quyền camera. |
| **Luồng xử lý chính** | **1.** Hội viên mở màn hình **Mã QR check-in** trên ứng dụng Flutter để hiển thị mã QR định danh duy nhất.<br>**2.** Tại quầy lễ tân, Quản trị viên mở chức năng **Quét QR check-in** trên App Admin và quét mã của hội viên.<br>**3.** Máy chủ áp dụng quy tắc **BR-02**: kiểm tra bảng `dang_ky_goi` của hội viên (ngày hết hạn `ket_thuc` và số buổi còn `so_buoi_con > 0`).<br>**4.** Khi gói tập hợp lệ, máy chủ ghi nhận lịch sử vào bảng `check_in` (kèm cơ sở và buổi học tương ứng nếu có).<br>**5.** Màn hình App Admin hiển thị thông báo **Check-in thành công** cùng thông tin hội viên và gói tập đang sử dụng. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **A1 — Camera khó nhận diện mã QR:** Nhân viên nhập mã định danh thủ công để thực hiện kiểm tra.<br>• **E1 — Gói tập đã hết hạn (`ket_thuc` đã qua) hoặc `so_buoi_con <= 0`:** Hệ thống từ chối check-in ngay lập tức và cảnh báo hết hạn gói tập.<br>• **E2 — Mã QR không hợp lệ:** Hệ thống báo không tìm thấy dữ liệu hội viên. |
| **Kết quả đầu ra** | Lượt check-in được lưu chính xác vào bảng `check_in`, ngăn chặn hoàn toàn việc sử dụng gói tập đã hết hiệu lực. |

#### UC06 — Viết nhật ký tập luyện & Theo dõi chỉ số cơ thể

| Hạng mục | Nội dung chi tiết |
| :--- | :--- |
| **Tác nhân chính** | Hội viên (`HOI_VIEN`) |
| **Mục tiêu nghiệp vụ** | Giúp hội viên ghi chép chi tiết từng bài tập và theo dõi sự thay đổi các chỉ số cơ thể qua từng giai đoạn tập luyện. |
| **Điều kiện tiên quyết** | Hội viên đã đăng nhập vào ứng dụng Flutter. |
| **Luồng xử lý chính** | **1.** Hội viên mở phân hệ **Nhật ký tập luyện** hoặc **Chỉ số cơ thể** trên ứng dụng.<br>**2.** Để ghi nhật ký: nhập thông tin bài tập, số hiệp (`set`), số lần lặp (`rep`), mức tạ (`kg`) và ghi chú buổi tập rồi nhấn **Lưu**.<br>**3.** Để cập nhật chỉ số cơ thể: nhập cân nặng, tỷ lệ mỡ cơ thể... theo ngày đo và nhấn **Lưu**.<br>**4.** Hệ thống lưu dữ liệu vào bảng `nhat_ky_tap` / `chi_so_co_the` và hiển thị lịch sử tập luyện cùng tiến độ thay đổi chỉ số. |
| **Luồng rẽ nhánh & Ngoại lệ** | • **E1 — Nhập thông số không hợp lệ (giá trị âm hoặc bằng 0):** Ứng dụng cảnh báo ngay tại ô nhập liệu và không gửi dữ liệu.<br>• **A1 — Chỉnh sửa hoặc xóa bản ghi nhập nhầm:** Cho phép cập nhật lại thông tin trong danh sách lịch sử cá nhân. |
| **Kết quả đầu ra** | Lịch sử bài tập và biến thiên chỉ số cơ thể của hội viên được lưu trữ đầy đủ để đánh giá hiệu quả tập luyện. |

---

## 5. Mô hình dữ liệu nghiệp vụ (ERD Các Bảng Nghiệp Vụ)

Cơ sở dữ liệu nghiệp vụ của hệ thống gồm **13 thực thể** được tổ chức thành 4 cụm chức năng liên kết chặt chẽ:

- **Cụm 1 — Tài khoản & Hồ sơ (3 bảng):** `nguoi_dung` (tài khoản đăng nhập và phân quyền `HOI_VIEN`, `QUAN_TRI`), `hoi_vien` (hồ sơ hội viên và mã QR định danh) và `hlv` (hồ sơ chuyên môn huấn luyện viên).
- **Cụm 2 — Hạ tầng Phòng tập & Gói tập (4 bảng):** `co_so` (chi nhánh phòng tập), `phong_tap` (phòng tập kèm sức chứa `suc_chua`), `bo_mon` (phân loại Gym, Yoga...) và `goi_tap` (danh mục gói tập).
- **Cụm 3 — Gói đăng ký, Lịch lớp & Check-in (4 bảng):** `dang_ky_goi` (lịch sử mua gói của hội viên với `ket_thuc` và `so_buoi_con`), `lop_hoc` (lịch lớp định kỳ), `buoi_hoc` (các buổi học cụ thể), `dat_cho` (phiếu đặt chỗ `DA_DAT`, `CHO`, `HUY`) và `check_in` (lịch sử quét mã QR vào phòng tập).
- **Cụm 4 — Theo dõi tập luyện cá nhân (2 bảng):** `nhat_ky_tap` (ghi chép bài tập, set, rep, mức tạ) và `chi_so_co_the` (theo dõi cân nặng, tỷ lệ mỡ theo thời gian).

> [!NOTE]
> **Tính toàn vẹn dữ liệu:** Các thực thể được liên kết qua khóa chính (`PK`), khóa ngoại (`FK`) và khóa duy nhất (`UK`), đảm bảo tính nhất quán khi thực hiện Transaction đặt chỗ/hàng chờ và kiểm tra điều kiện gói tập khi check-in.

```mermaid
erDiagram
    nguoi_dung ||--o| hlv : "thong_tin"
    nguoi_dung ||--o{ hoi_vien : "thong_tin"

    co_so ||--o{ phong_tap : "co_phong"
    phong_tap ||--o{ lop_hoc : "dien_ra_tai_phong"
    
    hlv ||--o{ lop_hoc : "day_lop"
    bo_mon ||--o{ lop_hoc : "phan_loai_mon"

    goi_tap ||--o{ dang_ky_goi : "la_goi"
    hoi_vien ||--o{ dang_ky_goi : "so_huu_goi"

    lop_hoc ||--o{ buoi_hoc : "sinh_buoi"
    buoi_hoc ||--o{ dat_cho : "dat_cho_buoi"
    hoi_vien ||--o{ dat_cho : "hoi_vien_dat"

    hoi_vien ||--o{ check_in : "thuc_hien_checkin"
    co_so ||--o{ check_in : "checkin_tai_co_so"
    buoi_hoc ||--o{ check_in : "checkin_buoi"

    hoi_vien ||--o{ nhat_ky_tap : "ghi_nhat_ky"
    hoi_vien ||--o{ chi_so_co_the : "theo_doi_chi_so"

    nguoi_dung {
        int id PK
        string email UK
        string mat_khau_hash
        string ho_ten
        string sdt
        string vai_tro
        timestamp tao_luc
    }

    hoi_vien {
        int id PK
        int nguoi_dung_id FK
        string ma_qr UK
        date ngay_sinh
        string gioi_tinh
        string trang_thai
    }

    hlv {
        int id PK
        int nguoi_dung_id FK
        string chuyen_mon
        string chung_chi
        int kinh_nghiem_nam
    }

    co_so {
        int id PK
        string ten
        string dia_chi
        string sdt
    }

    phong_tap {
        int id PK
        int co_so_id FK
        string ten_phong
        int suc_chua
    }

    bo_mon {
        int id PK
        string ten
        text mo_ta
    }

    goi_tap {
        int id PK
        string ten
        int thoi_han_ngay
        int tong_so_buoi
        numeric gia_tien
        string trang_thai
    }

    dang_ky_goi {
        int id PK
        int hoi_vien_id FK
        int goi_tap_id FK
        date bat_dau
        date ket_thuc
        int so_buoi_con
        string trang_thai
    }

    lop_hoc {
        int id PK
        int phong_tap_id FK
        int hlv_id FK
        int bo_mon_id FK
        string ten_lop
        int thu_trong_tuan
        string gio_bat_dau
        string gio_ket_thuc
    }

    buoi_hoc {
        int id PK
        int lop_hoc_id FK
        date ngay_hoc
        string trang_thai
    }

    dat_cho {
        int id PK
        int buoi_hoc_id FK
        int hoi_vien_id FK
        string trang_thai
        timestamp dat_luc
    }

    check_in {
        int id PK
        int hoi_vien_id FK
        int co_so_id FK
        int buoi_hoc_id FK
        timestamp thoi_diem
        string trang_thai
    }

    nhat_ky_tap {
        int id PK
        int hoi_vien_id FK
        date ngay_tap
        string ten_bai_tap
        int so_set
        int so_rep
        numeric muc_ta_kg
        text ghi_chu
    }

    chi_so_co_the {
        int id PK
        int hoi_vien_id FK
        date ngay_do
        numeric chieu_cao_cm
        numeric can_nang_kg
        numeric ty_le_mo
        numeric bmi
    }
