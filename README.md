# 📸 Nikon Custom Picture Control (NCP) Film Recipe Collection

Kho lưu trữ các bộ lọc màu tùy chỉnh chuyên dụng dành cho máy ảnh Nikon (hỗ trợ cả các dòng Mirrorless Z-series và DSLR). Các bộ lọc màu được mô phỏng từ các cấu hình màu giả lập phim của **Honor** và nghệ thuật ánh sáng của **Studio Harcourt** (phát triển dựa trên các thuật toán xử lý màu sắc của Fujifilm, Kodak và Harcourt).

---

## 🎨 Danh sách 9 Bộ Lọc Màu Honor & Harcourt (Profile Directory)

Dưới đây là danh sách các cấu hình màu đã được thiết lập sẵn. Tải toàn bộ bộ lọc màu tại đây: [📥 CUSTOMPC.zip](https://github.com/dyno-nexsoft/Custom-Picture-Control/releases/latest/download/CUSTOMPC.zip). Muốn tải riêng một bộ lọc, bấm vào tên của nó trong bảng.

- **Ảnh mẫu**: màu mục tiêu mà bộ lọc hướng tới (trích từ ảnh tham chiếu trong `doc/reference/`; các file `*_2.jpg` là bộ ảnh mẫu thứ hai dùng để đối chiếu).
- **Xem trước**: mô phỏng bộ lọc trên bảng màu ColorChecker, **đã cộng WB gợi ý**. So sánh với [ảnh gốc chưa áp bộ lọc](doc/preview/ORIGINAL.jpg).

| Ảnh mẫu | Xem trước | Tên bộ lọc | Profile gốc | WB gợi ý | Phong cách mô phỏng |
| :---: | :---: | :--- | :--- | :---: | :--- |
| <img src="doc/sample/KP160_CLEAR_NEG.jpg" width="200"> | <img src="doc/preview/KP160_CLEAR_NEG.jpg" width="200"> | [**Clear Neg KP160**](CUSTOMPC/KP160_CLEAR_NEG.NCP) | `PORTRAIT` | G1 | Kodak Portra 160: shadow nâng mờ sương, highlight nén, màu pastel, vùng tối ngả mint |
| <img src="doc/sample/KE100_RICH_NEG.jpg" width="200"> | <img src="doc/preview/KE100_RICH_NEG.jpg" width="200"> | [**Rich Neg KE100**](CUSTOMPC/KE100_RICH_NEG.NCP) | `VIVID` | A1 | Kodak Ektar 100: tương phản mạnh, màu rất đậm và rực, highlight ấm và nén |
| <img src="doc/sample/KG200_WARM_NEG.jpg" width="200"> | <img src="doc/preview/KG200_WARM_NEG.jpg" width="200"> | [**Warm Neg KG200**](CUSTOMPC/KG200_WARM_NEG.NCP) | `STANDARD` | A2 | Kodak Gold 200: midtone sáng như nắng, màu rất đậm, tông hổ phách nắng ấm |
| <img src="doc/sample/NC100_CLASSIC_NEG.jpg" width="200"> | <img src="doc/preview/NC100_CLASSIC_NEG.jpg" width="200"> | [**Classic Neg NC100**](CUSTOMPC/NC100_CLASSIC_NEG.NCP) | `STANDARD` | — | Fujifilm Classic Neg: đen sâu, tương phản cứng, xanh lá ngả teal, đỏ gạch trầm |
| <img src="doc/sample/CC200_CLASSIC_POS.jpg" width="200"> | <img src="doc/preview/CC200_CLASSIC_POS.jpg" width="200"> | [**Classic Pos CC200**](CUSTOMPC/CC200_CLASSIC_POS.NCP) | `NEUTRAL` | B2 | Fujifilm Classic Positive: high-key trong trẻo, ít bão hòa, trời cyan |
| <img src="doc/sample/NN400_NOSTALGIC_NEG.jpg" width="200"> | <img src="doc/preview/NN400_NOSTALGIC_NEG.jpg" width="200"> | [**Nostalgic Neg NN400**](CUSTOMPC/NN400_NOSTALGIC_NEG.NCP) | `NEUTRAL` | — | Fujifilm Nostalgic Neg: đen sâu, sáng mềm, trời xanh cyan ngọc, highlight nén dịu |
| <img src="doc/sample/HARCOURT_VIBRANT.jpg" width="200"> | <img src="doc/preview/HARCOURT_VIBRANT.jpg" width="200"> | [**Harcourt Vibrant**](CUSTOMPC/HARCOURT_VIBRANT.NCP) | `PORTRAIT` | — | Chân dung sáng sạch, phát sáng, màu tươi tự nhiên |
| <img src="doc/sample/HARCOURT_CLASSIC.jpg" width="200"> | <img src="doc/preview/HARCOURT_CLASSIC.jpg" width="200"> | [**Harcourt Classic**](CUSTOMPC/HARCOURT_CLASSIC.NCP) | `MONOCHROME` | — | Trắng đen studio tương phản cao, highlight kiểu spotlight |
| <img src="doc/sample/HARCOURT_COLOUR.jpg" width="200"> | <img src="doc/preview/HARCOURT_COLOUR.jpg" width="200"> | [**Harcourt Colour**](CUSTOMPC/HARCOURT_COLOUR.NCP) | `PORTRAIT` | A2, M1 | Low-key, đen sâu, highlight mềm (soft glow), giảm bão hòa, tông ấm |

> **Về cột "WB gợi ý"**: file `.NCP` chỉ lưu được đường cong độ sáng, Sharpening, Saturation và Hue. Nó **không lưu được ám màu ấm/lạnh**. Để ra đúng tông như ảnh mẫu, hãy chỉnh thêm White Balance fine-tune trên máy theo cột này. Xem cách làm ở [Bước 4: Chỉnh White Balance fine-tune](#bước-4-chỉnh-white-balance-fine-tune). Ảnh xem trước đã mô phỏng gần đúng phần WB này.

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

Tải các tệp cấu hình `.NCP` mong muốn bằng cách bấm vào tên bộ lọc trong bảng phía trên, hoặc tải toàn bộ từ tệp [CUSTOMPC.zip](https://github.com/dyno-nexsoft/Custom-Picture-Control/releases/latest/download/CUSTOMPC.zip) rồi giải nén, sau đó sao chép chúng vào thư mục **`CUSTOMPC`** vừa tạo trên thẻ nhớ.

### Bước 3: Nạp vào máy ảnh Nikon

1. Lắp thẻ nhớ SD vào máy ảnh Nikon của bạn và bật máy lên.
2. Bấm nút **Menu**, tìm đến menu chụp ảnh (Photo Shooting Menu).
3. Chọn mục **Manage Picture Control** (Quản lý Picture Control).
4. Chọn **Load/Save** (Nạp/Ghi đè) -> chọn tiếp **Copy to Camera** (Sao chép vào máy ảnh).
5. Chọn bộ lọc màu bạn muốn lưu và gán vào một trong các ô nhớ trống từ **`C-1`** đến **`C-9`** trên máy ảnh.
6. Đặt tên hiển thị tùy ý hoặc giữ nguyên và lưu lại. Giờ đây bạn đã có thể chọn bộ lọc màu này trong danh sách Picture Control khi chụp ảnh!

### Bước 4: Chỉnh White Balance fine-tune

File `.NCP` không lưu được ám màu, nên muốn ra đúng tông ấm/lạnh như ảnh mẫu thì cần dịch White Balance (WB) theo cột **WB gợi ý** ở bảng trên.

**Ý nghĩa các trục chỉnh:**

| Trục | Hướng | Tác dụng |
| :--: | :---- | :------- |
| **A** | Amber (sang phải) | Ảnh ấm hơn, ngả vàng cam |
| **B** | Blue (sang trái) | Ảnh lạnh hơn, ngả xanh dương |
| **G** | Green (lên trên) | Ảnh ngả xanh lá / mint |
| **M** | Magenta (xuống dưới) | Ảnh ngả hồng tím |

Mỗi nấc trên trục A–B tương đương khoảng 5 mired. Ví dụ `A2` nghĩa là dịch 2 nấc về phía Amber, `B1, G1` nghĩa là dịch 1 nấc về Blue và 1 nấc về Green.

**Các bước trên máy (Z-series và DSLR đời mới):**

1. Bấm **Menu** → vào **Photo Shooting Menu** (menu chụp ảnh) → chọn **White balance**.
2. Chọn chế độ WB bạn hay dùng (ví dụ **Auto** hoặc **Direct sunlight**), rồi bấm **phải** trên nút đa hướng (multi-selector) để mở lưới tinh chỉnh (fine-tune).
3. Dùng nút đa hướng di chuyển con trỏ trên lưới: **trái/phải** cho trục B–A, **lên/xuống** cho trục G–M, tới đúng giá trị gợi ý.
4. Bấm **OK** để lưu. Biểu tượng WB trên màn hình sẽ có thêm dấu hiệu đã tinh chỉnh.

**Lưu ý:**

- Giá trị tinh chỉnh gắn với **chế độ WB**, không gắn với Picture Control. Khi đổi sang bộ lọc khác, nhớ chỉnh lại WB theo bộ lọc đó (hoặc đưa về `0` với các bộ lọc ghi `—`).
- Nếu máy có chế độ **U1/U2/U3** (User Settings), bạn có thể lưu cả Picture Control lẫn WB đã tinh chỉnh vào một chế độ U để đổi bộ lọc chỉ bằng một lần xoay dial.
- Với **Harcourt Classic** (trắng đen), WB gần như không ảnh hưởng nên không cần chỉnh.
- Nếu chụp RAW, bạn vẫn có thể chỉnh lại WB sau trong NX Studio (xem mục bên dưới), nên không cần quá chính xác lúc chụp.

---

## 💻 Hướng dẫn sử dụng trên máy tính với NX Studio

Nếu bạn chụp ảnh RAW (`.NEF`), bạn có thể áp dụng các bộ lọc này trong quá trình hậu kỳ:

1. Mở phần mềm **NX Studio** của Nikon trên máy tính.
2. Ở bảng chỉnh sửa bên phải, tìm thẻ **Picture Control**.
3. Chọn danh sách thả xuống và bấm vào **Import Custom Picture Control file...**.
4. Trỏ tới tệp `.NCP` bạn đã tải về để nạp vào phần mềm và áp dụng lên các ảnh RAW.
5. Để ra đúng tông như ảnh mẫu, chỉnh thêm **White balance** của ảnh theo cột **WB gợi ý**: kéo về phía ấm (Amber) với các giá trị `A`, về phía lạnh (Blue) với các giá trị `B`.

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
