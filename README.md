# 📸 Nikon Custom Picture Control (NCP) Film Recipe Collection

Kho lưu trữ các bộ lọc màu tùy chỉnh chuyên dụng dành cho máy ảnh Nikon (hỗ trợ cả các dòng Mirrorless Z-series và DSLR). Các bộ lọc màu được mô phỏng từ các cấu hình màu giả lập phim của **Honor** và nghệ thuật ánh sáng của **Studio Harcourt** (phát triển dựa trên các thuật toán xử lý màu sắc của Fujifilm, Kodak và Harcourt).

---

## 🎨 Danh sách 9 Bộ Lọc Màu Honor & Harcourt (Profile Directory)

Dưới đây là danh sách các cấu hình màu đã được thiết lập sẵn. Bạn có thể tải nhanh toàn bộ bộ lọc màu tại đây: [📥 Tải về toàn bộ (CUSTOMPC.zip)](https://github.com/dyno-nexsoft/npc/releases/latest/download/CUSTOMPC.zip). Hoặc chọn tải riêng từng bộ lọc màu dưới bảng sau:

| Ảnh xem trước | Tên bộ lọc | Profile gốc | WB gợi ý | Phong cách mô phỏng | Tải |
| :---: | :--- | :--- | :---: | :--- | :---: |
| <img src="doc/KP160_CLEAR_NEG.jpg" width="160"> | **Clear Neg KP160** | `PORTRAIT` | B1, G1 | Kodak Portra 160: shadow nâng mờ sương, highlight nén, màu pastel mát | [📥](CUSTOMPC/KP160_CLEAR_NEG.NCP) |
| <img src="doc/KE100_RICH_NEG.jpg" width="160"> | **Rich Neg KE100** | `VIVID` | A1 | Kodak Ektar 100: tương phản mạnh, màu đậm, highlight ấm | [📥](CUSTOMPC/KE100_RICH_NEG.NCP) |
| <img src="doc/KG200_WARM_NEG.jpg" width="160"> | **Warm Neg KG200** | `STANDARD` | A2 | Kodak Gold 200: midtone sáng như nắng, màu đậm, tông hổ phách | [📥](CUSTOMPC/KG200_WARM_NEG.NCP) |
| <img src="doc/NC100_CLASSIC_NEG.jpg" width="160"> | **Classic Neg NC100** | `STANDARD` | A1 | Fujifilm Classic Neg: đen sâu, tương phản cứng, xanh lá ngả teal | [📥](CUSTOMPC/NC100_CLASSIC_NEG.NCP) |
| <img src="doc/CC200_CLASSIC_POS.jpg" width="160"> | **Classic Pos CC200** | `NEUTRAL` | B1 | Fujifilm Classic Positive: high-key trong trẻo, ít bão hòa, trời cyan | [📥](CUSTOMPC/CC200_CLASSIC_POS.NCP) |
| <img src="doc/NN400_NOSTALGIC_NEG.jpg" width="160"> | **Nostalgic Neg NN400** | `NEUTRAL` | A1 | Fujifilm Nostalgic Neg: đen sâu, midtone ấm, highlight nén dịu | [📥](CUSTOMPC/NN400_NOSTALGIC_NEG.NCP) |
| <img src="doc/HARCOURT_VIBRANT.jpg" width="160"> | **Harcourt Vibrant** | `PORTRAIT` | — | Chân dung sáng sạch, phát sáng, màu tươi tự nhiên | [📥](CUSTOMPC/HARCOURT_VIBRANT.NCP) |
| <img src="doc/HARCOURT_CLASSIC.jpg" width="160"> | **Harcourt Classic** | `MONOCHROME` | — | Trắng đen studio tương phản cao, highlight kiểu spotlight | [📥](CUSTOMPC/HARCOURT_CLASSIC.NCP) |
| <img src="doc/HARCOURT_COLOUR.jpg" width="160"> | **Harcourt Colour** | `PORTRAIT` | A2 | Low-key, đen sâu, highlight mềm (soft glow), giảm bão hòa, tông ấm | [📥](CUSTOMPC/HARCOURT_COLOUR.NCP) |

> **Về cột "WB gợi ý"**: file `.NCP` chỉ lưu được đường cong độ sáng, Sharpening, Saturation và Hue. Nó **không lưu được ám màu ấm/lạnh**. Để ra đúng tông như ảnh mẫu, hãy chỉnh thêm White Balance fine-tune trên máy (menu White Balance → chọn chế độ WB → dịch trục **A** (Amber, ấm) / **B** (Blue, lạnh) / **G** (Green) / **M** (Magenta)). Ảnh xem trước trong bảng chỉ mô phỏng phần do file `.NCP` tạo ra, chưa tính WB.

---

## 💾 Hướng dẫn cài đặt lên máy ảnh Nikon

Để sử dụng bộ lọc màu trực tiếp khi chụp (áp dụng cho cả ảnh JPEG ăn liền và lưu trong file RAW), hãy làm theo các bước sau:

### Bước 1: Chuẩn bị thẻ nhớ SD

1. Cắm thẻ nhớ SD của máy ảnh vào máy tính.
2. Tại thư mục gốc của thẻ nhớ, tạo một thư mục tên là **`NIKON`** (chữ in hoa).
3. Bên trong thư mục `NIKON`, tiếp tục tạo một thư mục con tên là **`CUSTOMPC`** (chữ in hoa).

> Cấu trúc thư mục đúng sẽ là:
>
> ```text
> 📁 [Thẻ nhớ SD] (Thư mục gốc)
>  └── 📁 NIKON
>       └── 📁 CUSTOMPC
>            └── 📄 [Copy các tệp *.NCP vào đây]
> ```

### Bước 2: Sao chép tệp cấu hình màu

Tải các tệp cấu hình `.NCP` mong muốn từ bảng danh sách phía trên, hoặc tải toàn bộ từ tệp [CUSTOMPC.zip](CUSTOMPC.zip) rồi giải nén, sau đó sao chép chúng vào thư mục **`CUSTOMPC`** vừa tạo trên thẻ nhớ.

### Bước 3: Nạp vào máy ảnh Nikon

1. Lắp thẻ nhớ SD vào máy ảnh Nikon của bạn và bật máy lên.
2. Bấm nút **Menu**, tìm đến menu chụp ảnh (Photo Shooting Menu).
3. Chọn mục **Manage Picture Control** (Quản lý Picture Control).
4. Chọn **Load/Save** (Nạp/Ghi đè) -> chọn tiếp **Copy to Camera** (Sao chép vào máy ảnh).
5. Chọn bộ lọc màu bạn muốn lưu và gán vào một trong các ô nhớ trống từ **`C-1`** đến **`C-9`** trên máy ảnh.
6. Đặt tên hiển thị tùy ý hoặc giữ nguyên và lưu lại. Giờ đây bạn đã có thể chọn bộ lọc màu này trong danh sách Picture Control khi chụp ảnh!

---

## 💻 Hướng dẫn sử dụng trên máy tính với NX Studio

Nếu bạn chụp ảnh RAW (`.NEF`), bạn có thể áp dụng các bộ lọc này trong quá trình hậu kỳ:

1. Mở phần mềm **NX Studio** của Nikon trên máy tính.
2. Ở bảng chỉnh sửa bên phải, tìm thẻ **Picture Control**.
3. Chọn danh sách thả xuống và bấm vào **Import Custom Picture Control file...**.
4. Trỏ tới tệp `.NCP` bạn đã tải về để nạp vào phần mềm và áp dụng lên các ảnh RAW.

---

## 🛠️ Công cụ phát triển (For Developers)

Repository này tích hợp sẵn bộ mã nguồn bằng ngôn ngữ Dart để tự động tính toán bảng LUT 256 phần tử bằng spline bậc ba đơn điệu (khớp đúng các điểm mốc Custom Curve), kiểm tra các thông số đúng phạm vi Picture Control 1.0 (Saturation/Hue −3..+3, Sharpening 0..9, mã Filter/Toning Monochrome) và xuất ra file nhị phân `.NCP` chuẩn xác:

- **Môi trường yêu cầu**: Đã cài đặt [Dart SDK](https://dart.dev/get-dart).
- **Cài đặt thư viện**:
  ```bash
  dart pub get
  ```
- **Sinh lại toàn bộ bộ lọc, ảnh xem trước và file zip**:
  ```bash
  dart run bin/generate_filters.dart
  ```
- **Kiểm tra thông số cấu trúc tệp `.NCP` bất kỳ**:
  ```bash
  dart run bin/view_ncp.dart <đường_dẫn_file_NCP>
  ```
