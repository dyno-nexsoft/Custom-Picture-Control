import 'dart:io';
import 'package:image/image.dart' as img_lib;
import 'package:archive/archive_io.dart';
import 'package:npc_tools/ncp.dart';

List<double> rgbToHsv(int r, int g, int b) {
  double rd = r / 255.0;
  double gd = g / 255.0;
  double bd = b / 255.0;

  double max = rd;
  if (gd > max) max = gd;
  if (bd > max) max = bd;

  double min = rd;
  if (gd < min) min = gd;
  if (bd < min) min = bd;

  double h = 0.0;
  double s = 0.0;
  double v = max;

  double d = max - min;
  s = max == 0.0 ? 0.0 : d / max;

  if (max != min) {
    if (max == rd) {
      h = (gd - bd) / d + (gd < bd ? 6.0 : 0.0);
    } else if (max == gd) {
      h = (bd - rd) / d + 2.0;
    } else if (max == bd) {
      h = (rd - gd) / d + 4.0;
    }
    h /= 6.0;
  }

  return [h * 360.0, s, v];
}

List<int> hsvToRgb(double h, double s, double v) {
  double hd = h / 360.0;
  int i = (hd * 6.0).floor();
  double f = hd * 6.0 - i;
  double p = v * (1.0 - s);
  double q = v * (1.0 - f * s);
  double t = v * (1.0 - (1.0 - f) * s);

  double r = 0.0;
  double g = 0.0;
  double b = 0.0;

  switch (i % 6) {
    case 0:
      r = v;
      g = t;
      b = p;
      break;
    case 1:
      r = q;
      g = v;
      b = p;
      break;
    case 2:
      r = p;
      g = v;
      b = t;
      break;
    case 3:
      r = p;
      g = q;
      b = v;
      break;
    case 4:
      r = t;
      g = p;
      b = v;
      break;
    case 5:
      r = v;
      g = p;
      b = q;
      break;
  }

  return [
    (r * 255.0).round().clamp(0, 255),
    (g * 255.0).round().clamp(0, 255),
    (b * 255.0).round().clamp(0, 255),
  ];
}

/// Ảnh thử màu 16:9 (960x540): lưới 24 ô Macbeth ColorChecker bên trái và
/// 4 thanh chuyển sắc dọc (xám, đỏ, lục, lam; sáng ở trên, tối ở dưới) bên phải.
img_lib.Image createColorChecker() {
  final img = img_lib.Image(width: 960, height: 540);
  // Tô nền màu xám than (Charcoal)
  img_lib.fill(img, color: img_lib.ColorRgb8(32, 32, 32));

  const patchColors = [
    // Hàng 1
    [115, 82, 68], [194, 150, 130], [98, 122, 157], [87, 108, 67],
    [129, 128, 174], [103, 189, 170],
    // Hàng 2
    [223, 124, 47], [73, 91, 166], [193, 81, 95], [91, 59, 114], [180, 189, 64],
    [238, 162, 52],
    // Hàng 3
    [35, 63, 147], [67, 149, 74], [175, 46, 53], [231, 189, 52], [187, 82, 149],
    [8, 133, 161],
    // Hàng 4
    [243, 243, 242], [200, 200, 200], [160, 160, 160], [122, 122, 121],
    [85, 85, 85], [52, 52, 52]
  ];

  const patchSize = 110;
  const gap = 12;
  const startX = 28;
  const startY = 32;
  const gridHeight = 4 * patchSize + 3 * gap; // 476

  void box(int x1, int y1, int x2, int y2, int r, int g, int b) =>
      img_lib.fillRect(img,
          x1: x1, y1: y1, x2: x2, y2: y2, color: img_lib.ColorRgb8(r, g, b));

  // Lưới ô màu Macbeth
  for (int row = 0; row < 4; row++) {
    for (int col = 0; col < 6; col++) {
      final c = patchColors[row * 6 + col];
      final x = startX + col * (patchSize + gap);
      final y = startY + row * (patchSize + gap);
      box(x - 2, y - 2, x + patchSize + 1, y + patchSize + 1, 0, 0, 0); // viền
      box(x, y, x + patchSize - 1, y + patchSize - 1, c[0], c[1], c[2]);
    }
  }

  // 4 thanh chuyển sắc dọc: xám, đỏ, lục, lam
  const barStartX = startX + 6 * patchSize + 5 * gap + 30; // 778
  const barWidth = 30;
  const barGap = 12;
  const channels = [
    [1, 1, 1],
    [1, 0, 0],
    [0, 1, 0],
    [0, 0, 1],
  ];
  for (int i = 0; i < channels.length; i++) {
    final x = barStartX + i * (barWidth + barGap);
    box(x - 2, startY - 2, x + barWidth + 1, startY + gridHeight + 1, 0, 0, 0);
    for (int dy = 0; dy < gridHeight; dy++) {
      final v = (255 - dy * 255 ~/ (gridHeight - 1)).clamp(0, 255);
      final ch = channels[i];
      box(x, startY + dy, x + barWidth - 1, startY + dy, v * ch[0], v * ch[1],
          v * ch[2]);
    }
  }

  return img;
}

/// Mô phỏng ảnh qua bộ lọc: White Balance fine-tune (tuỳ chọn) -> Custom
/// Curve (LUT) -> Saturation -> Hue -> Monochrome.
///
/// [wbA]: số nấc trục A–B (dương = Amber/ấm, âm = Blue/lạnh).
/// [wbG]: số nấc trục G–M (dương = Green, âm = Magenta).
/// Mỗi nấc ≈ 5 mired, mô phỏng gần đúng bằng hệ số nhân kênh màu.
img_lib.Image applyNcpToImage(img_lib.Image source, NcpFile ncp,
    {int wbA = 0, int wbG = 0}) {
  final output = source.clone();
  final double gainR = 1.0 + 0.04 * wbA;
  final double gainB = 1.0 - 0.04 * wbA;
  final double gainG = 1.0 + 0.03 * wbG;
  final bool hasWb = wbA != 0 || wbG != 0;

  final bool mono = ncp.isMonochrome;
  final double sFactor = mono ? 1.0 : 1.0 + 0.15 * (ncp.saturation - 0x80);
  final double hShift = mono ? 0.0 : 3.0 * (ncp.hue - 0x80);

  for (final pixel in output) {
    int r = pixel.r.toInt();
    int g = pixel.g.toInt();
    int b = pixel.b.toInt();

    // 0. White Balance fine-tune (máy ảnh áp WB trước tone curve)
    if (hasWb) {
      r = (r * gainR).round().clamp(0, 255);
      g = (g * gainG).round().clamp(0, 255);
      b = (b * gainB).round().clamp(0, 255);
    }

    // 1. Áp dụng bảng tra cứu LUT (Luminance mapping)
    int rLut = (ncp.lut[r] * 255 / 32767).round().clamp(0, 255);
    int gLut = (ncp.lut[g] * 255 / 32767).round().clamp(0, 255);
    int bLut = (ncp.lut[b] * 255 / 32767).round().clamp(0, 255);

    // 2. Áp dụng Saturation (độ bão hòa màu)
    final double y = 0.299 * rLut + 0.587 * gLut + 0.114 * bLut;
    int rSat = (y + sFactor * (rLut - y)).round().clamp(0, 255);
    int gSat = (y + sFactor * (gLut - y)).round().clamp(0, 255);
    int bSat = (y + sFactor * (bLut - y)).round().clamp(0, 255);

    // 3. Áp dụng Hue shift (xoay vòng màu sắc)
    if (hShift != 0.0) {
      final hsv = rgbToHsv(rSat, gSat, bSat);
      double newH = (hsv[0] + hShift) % 360.0;
      if (newH < 0) newH += 360.0;
      final rgb = hsvToRgb(newH, hsv[1], hsv[2]);
      rSat = rgb[0];
      gSat = rgb[1];
      bSat = rgb[2];
    }

    // 4. Monochrome Filter & Toning (nếu là Monochrome)
    if (mono) {
      // Chuyển ảnh về đen trắng (grayscale) dựa trên kính lọc màu
      double lum;
      if (ncp.filter == NcpFilter.yellow) {
        lum = 0.35 * rSat + 0.55 * gSat + 0.10 * bSat;
      } else if (ncp.filter == NcpFilter.orange) {
        lum = 0.45 * rSat + 0.50 * gSat + 0.05 * bSat;
      } else if (ncp.filter == NcpFilter.red) {
        lum = 0.65 * rSat + 0.30 * gSat + 0.05 * bSat;
      } else if (ncp.filter == NcpFilter.green) {
        // GREEN
        lum = 0.20 * rSat + 0.70 * gSat + 0.10 * bSat;
      } else {
        // OFF hoặc khác
        lum = 0.299 * rSat + 0.587 * gSat + 0.114 * bSat;
      }

      int gray = lum.round().clamp(0, 255);

      // Áp dụng Toning màu nếu được bật
      if (ncp.toning != ncpNotApplicable && ncp.toning != NcpToning.bw) {
        // Nhuộm tông màu đơn sắc (xem trước gần đúng Sepia / Cyanotype)
        double tr = 1.0, tg = 1.0, tb = 1.0;
        if (ncp.toning == NcpToning.sepia) {
          // SEPIA
          tr = 1.15;
          tg = 1.0;
          tb = 0.85;
        } else if (ncp.toning == NcpToning.cyanotype) {
          // CYANOTYPE
          tr = 0.85;
          tg = 1.0;
          tb = 1.15;
        }

        // Cường độ Toning 1..7 (mã hoá 0x80 + giá trị)
        final double str = (ncp.toningStrength - 0x80) / 4.0;
        rSat = (gray + (gray * (tr - 1.0)) * str).round().clamp(0, 255);
        gSat = (gray + (gray * (tg - 1.0)) * str).round().clamp(0, 255);
        bSat = (gray + (gray * (tb - 1.0)) * str).round().clamp(0, 255);
      } else {
        rSat = gSat = bSat = gray;
      }
    }

    pixel.r = rSat;
    pixel.g = gSat;
    pixel.b = bSat;
  }

  return output;
}

/// Ảnh ColorChecker gốc, sinh trong bộ nhớ (không đọc lại JPEG để tránh
/// nhiễu nén chồng lên ảnh xem trước).
final img_lib.Image originalChecker = createColorChecker();

/// Ghi file NCP và ảnh xem trước.
///
/// [wbA]/[wbG]: White Balance fine-tune gợi ý (xem [applyNcpToImage]). Giá trị
/// này KHÔNG nằm trong file NCP, chỉ dùng để ảnh xem trước giống kết quả khi
/// người dùng chỉnh WB trên máy theo cột "WB gợi ý" trong README.
void writeProfile(NcpFile ncp, String baseName, {int wbA = 0, int wbG = 0}) {
  ncp.validate();
  ncp.generateLut();
  final bytes = ncp.toBytes();

  Directory('CUSTOMPC').createSync(recursive: true);
  Directory('doc/preview').createSync(recursive: true);

  // Luôn ghi lại ảnh gốc để luôn khớp với bố cục createColorChecker hiện tại.
  File('doc/preview/ORIGINAL.jpg')
      .writeAsBytesSync(img_lib.encodeJpg(originalChecker, quality: 92));

  final previewImage =
      applyNcpToImage(originalChecker, ncp, wbA: wbA, wbG: wbG);
  final previewFile = File('doc/preview/$baseName.jpg');
  previewFile.writeAsBytesSync(img_lib.encodeJpg(previewImage, quality: 92));
  print("Đã tạo hình ảnh xem trước: ${previewFile.path} "
      "(WB A/B ${wbA >= 0 ? 'A$wbA' : 'B${-wbA}'}, G/M ${wbG >= 0 ? 'G$wbG' : 'M${-wbG}'})");

  final ncpFile = File('CUSTOMPC/$baseName.NCP');
  ncpFile.writeAsBytesSync(bytes);
  print("Đã tạo tệp tin Picture Control: ${ncpFile.path}");
  print("------------------------------------------------------------");
}

void createZipArchive() {
  print("=============================================================");
  print(" ĐANG TẠO TỆP TIN ZIP: CUSTOMPC.zip");
  print("=============================================================");
  try {
    final encoder = ZipFileEncoder();
    encoder.create('CUSTOMPC.zip');
    encoder.addDirectory(Directory('CUSTOMPC'));
    encoder.close();
    print("Đã tạo thành công file: CUSTOMPC.zip");
  } catch (e) {
    print("Lỗi khi tạo file zip: $e");
  }
}

void main() {
  print("=============================================================");
  print(" BẮT ĐẦU TẠO CÁC BỘ LỌC MÀU CHUYÊN BIỆT (NIKON PICTURE CONTROL)");
  print("=============================================================\n");

  // GHI CHÚ CHUNG
  // File NCP (Picture Control 1.0) chỉ chứa: 1 đường cong độ sáng (Custom
  // Curve), Sharpening, Saturation và Hue toàn cục. Nó KHÔNG lưu được ám màu
  // ấm/lạnh (amber, mint...). Phần ám màu của ảnh mẫu trong doc/ cần chỉnh
  // White Balance fine-tune trên máy (gợi ý "WB" ở từng bộ lọc + README;
  // ảnh xem trước doc/preview/ đã mô phỏng sẵn WB gợi ý này).
  //
  // Quy ước Hue của Nikon: (+) đỏ -> cam, xanh lá -> xanh dương, xanh dương -> tím
  //                        (-) đỏ -> tím, xanh lá -> vàng,     xanh dương -> lục
  // Thông số curve dưới đây được đo từ ảnh mẫu doc/reference/<TÊN>.jpg và
  // <TÊN>_2.jpg: điểm đen (p1), điểm trắng (p99), độ sáng trung vị, độ bão
  // hòa trung bình và ám màu của vùng sáng trung tính. Ảnh mẫu là ảnh chụp
  // màn hình: CHỈ đo trên 2 khung ảnh, bỏ nền UI xám tối (≈26) và chữ, nếu
  // không mọi phân vị tối đều bị kéo về 26.
  // Ảnh mẫu chỉ là màu đích để đo, không phải ảnh đầu vào của bộ lọc.
  // Lưu ý: ảnh mẫu 1 lưu ở hệ màu Display P3; phải chuyển về sRGB trước khi
  // đo, nếu không độ bão hòa bị đo thấp đi ~15-20%. Ảnh mẫu 2 đã là sRGB.
  // doc/reference/<TÊN>_2.jpg là bộ ảnh mẫu thứ hai (phong cảnh, nhiều trời
  // xanh) dùng để đối chiếu; chỉ số màu của bộ này lệch theo nội dung cảnh.

  // 1. KP160 (Clear Negative - Kodak Portra 160)
  // 4 ảnh mẫu: shadow nâng (p1 24–37, ≈30), highlight nén (p99 232–240),
  // bão hòa thấp (0.13–0.23). Vùng tối ngả xanh mint (G +14..+28) nhưng vùng
  // sáng trung tính gần như không lệch R–B (−6..+4), chỉ hơi xanh lá (+2..+6)
  // -> chỉ cần G1, bỏ B1 (B1 làm trắng bị lạnh). WB gợi ý: G1.
  final kp160 = NcpFile()
    ..name = "Clear Neg KP160"
    ..baseProfileId = NcpBase.portrait
    ..sharpening = ncpValue(2)
    ..saturation = ncpValue(-3) // màu pastel nhạt
    ..hue = ncpValue(2) // xanh lá ngả cyan/mint, da hơi ấm
    ..curvePoints = [
      CurvePoint(input: 0, output: 28), // nâng điểm đen: mờ sương kiểu film
      CurvePoint(input: 64, output: 84), // shadow sáng, mềm
      CurvePoint(input: 128, output: 150), // midtone sáng trong trẻo
      CurvePoint(input: 192, output: 206), // bắt đầu nén highlight
      CurvePoint(input: 255, output: 236), // điểm trắng thấp, không cháy
    ];
  writeProfile(kp160, "KP160_CLEAR_NEG", wbG: 1);

  // 2. KE100 (Rich Negative - Kodak Ektar 100)
  // Ảnh mẫu: đen sâu nhưng không bết (p1≈13), tương phản mạnh (p25≈64,
  // p75≈207), bão hòa cao (0.31 sau khi đổi P3 -> sRGB), highlight ấm.
  // Ảnh mẫu 2 (hải đăng, xe đỏ): đỏ tươi, trời xanh đậm, rất rực (0.43) ->
  // tăng Saturation lên +2. Điểm trắng cả 4 ảnh chỉ 229–242 (≈238): Ektar
  // nén highlight chứ không trắng đầy. Trắng trung tính hơi ấm (R–B +9..+12).
  // WB gợi ý: A1.
  final ke100 = NcpFile()
    ..name = "Rich Neg KE100"
    ..baseProfileId = NcpBase.vivid
    ..sharpening = ncpValue(4)
    ..saturation = ncpValue(2) // Vivid + 2: màu đậm, rực như Ektar
    ..hue = ncpValue(0)
    ..curvePoints = [
      CurvePoint(input: 0, output: 12),
      CurvePoint(input: 64, output: 52), // dìm shadow tạo khối
      CurvePoint(input: 128, output: 130),
      CurvePoint(input: 192, output: 210), // kéo highlight: tương phản cao
      CurvePoint(input: 255, output: 240), // nén trắng như Ektar
    ];
  writeProfile(ke100, "KE100_RICH_NEG", wbA: 1);

  // 3. KG200 (Warm Negative - Kodak Gold 200)
  // Ảnh mẫu: sáng, nắng (trung vị ≈157), đen hơi nâng (p1≈12), trắng ≈244,
  // bão hòa cao (0.31), ám vàng hổ phách rất rõ.
  // Ảnh mẫu 2 (doc/reference/KG200_WARM_NEG_2.jpg, phố nắng): bão hòa 0.59,
  // ám hổ phách mạnh cả ở vùng sáng (R-B ≈+93) lẫn vùng tối (R-B ≈+39,
  // "amber shadows"). Bộ ảnh 2 là cảnh nắng chiều nên phần lớn ám đó đến từ
  // cảnh. Bộ ảnh 1 (trong nhà) có trắng R–B +32..+44 ≈ A2, vùng tối trung
  // tính. WB là phép nhân kênh nên không tô được riêng vùng tối; A3 chỉ làm
  // trắng ngả vàng quá. Điểm trắng p99 215–245 (≈242). WB gợi ý: A2.
  final kg200 = NcpFile()
    ..name = "Warm Neg KG200"
    ..baseProfileId = NcpBase.standard
    ..sharpening = ncpValue(2)
    ..saturation = ncpValue(3) // màu nắng rất đậm
    ..hue = ncpValue(0) // giữ da tự nhiên; độ ấm lấy từ WB
    ..curvePoints = [
      CurvePoint(input: 0, output: 10),
      CurvePoint(input: 64, output: 64),
      CurvePoint(input: 128, output: 140), // midtone sáng, cảm giác nắng
      CurvePoint(input: 192, output: 206),
      CurvePoint(input: 255, output: 242),
    ];
  writeProfile(kg200, "KG200_WARM_NEG", wbA: 2);

  // 4. NC100 (Classic Negative - Fujifilm Classic Neg)
  // Ảnh mẫu: đen sâu (p1≈2), trắng đầy (p99≈250), tương phản cứng, màu đậm
  // (0.40 sau khi đổi P3 -> sRGB), xanh lá ngả teal, đỏ gạch trầm.
  // Ảnh mẫu 2 (cáp treo, hải đăng): trắng/trời trung tính hơi lạnh -> độ ấm
  // ở ảnh mẫu 1 là do nắng chiều, không phải bộ lọc. WB gợi ý: không chỉnh.
  final nc100 = NcpFile()
    ..name = "Classic Neg NC100"
    ..baseProfileId = NcpBase.standard
    ..sharpening = ncpValue(3)
    ..saturation = ncpValue(0)
    ..hue = ncpValue(1) // xanh lá ngả teal đặc trưng Fuji
    ..curvePoints = [
      CurvePoint(input: 0, output: 0),
      CurvePoint(input: 50, output: 34), // ép shadow: tương phản cứng
      CurvePoint(input: 128, output: 124), // midtone hơi trầm
      CurvePoint(input: 192, output: 206),
      CurvePoint(input: 255, output: 252),
    ];
  writeProfile(nc100, "NC100_CLASSIC_NEG");

  // 5. CC200 (Classic Positive - Fujifilm positive film)
  // Ảnh mẫu: high-key, rất sáng (trung vị ≈206), shadow nâng (p1≈21), trắng
  // sạch (≈249), bão hòa thấp (0.19), trời xanh cyan mát (hue 197–207).
  // Đo lại cả 4 ảnh: p1 18–33 (≈22), p99 214–250 (≈246), trắng trung tính
  // R–B −20..−28; riêng điểm trắng thật (Y>185, bão hòa <0.10) −13..−17.
  // Saturation −2 làm yếu ám WB (B1 chỉ còn ≈ −7 trên ô xám) -> cần B2.
  // WB gợi ý: B2.
  final cc200 = NcpFile()
    ..name = "Classic Pos CC200"
    ..baseProfileId = NcpBase.neutral
    ..sharpening = ncpValue(3)
    ..saturation = ncpValue(-2) // nhạt, trong trẻo
    ..hue = ncpValue(-1) // xanh dương ngả cyan, da hồng nhẹ
    ..curvePoints = [
      CurvePoint(input: 0, output: 22), // nâng shadow: trong, thoáng
      CurvePoint(input: 64, output: 82),
      CurvePoint(input: 128, output: 154), // đẩy midtone: high-key
      CurvePoint(input: 192, output: 214),
      CurvePoint(input: 255, output: 246),
    ];
  writeProfile(cc200, "CC200_CLASSIC_POS", wbA: -2);

  // 6. NN400 (Nostalgic Negative - Fujifilm Nostalgic Neg)
  // Ảnh mẫu: đen sâu (p1≈1), midtone sáng ấm (trung vị ≈197), highlight
  // nén mềm (p99≈246), màu vừa phải (0.26 sau khi đổi P3 -> sRGB).
  // Cả 2 bộ ảnh mẫu: trời xanh cyan ngọc, trắng sạch, vùng giữa hơi ngả
  // xanh (G+17 / G+30), chỉ cam và da là ấm -> bỏ WB ấm và Hue +1 (Hue +
  // đẩy xanh dương sang tím, ngược với trời cyan). Đo trên khung ảnh: trời
  // hue ≈189 (trời thường ≈205–215) trong khi cam/da hue 21–22 giống mọi
  // bộ lọc khác -> Hue −1 kéo trời về cyan, cam chỉ lệch ~3°.
  // Trắng trung tính R–B −11..+10 (≈0). WB gợi ý: không chỉnh.
  final nn400 = NcpFile()
    ..name = "Nostalgic Neg NN400"
    ..baseProfileId = NcpBase.neutral
    ..sharpening = ncpValue(2)
    ..saturation = ncpValue(1)
    ..hue = ncpValue(-1) // trời xanh dương ngả cyan ngọc
    ..curvePoints = [
      CurvePoint(input: 0, output: 2), // giữ shadow sâu (không matte), p1≈1
      CurvePoint(input: 64, output: 60),
      CurvePoint(input: 128, output: 138), // midtone sáng ấm
      CurvePoint(input: 192, output: 204),
      CurvePoint(input: 255, output: 242), // nén highlight dịu
    ];
  writeProfile(nn400, "NN400_NOSTALGIC_NEG");

  // 7. HARCOURT_VIBRANT (chân dung rực rỡ, phát sáng)
  // Ảnh mẫu: sáng sạch, đen hơi nâng (p1 13–26, ≈18), trắng gần đầy
  // (p99 238–253), trung vị sáng (172–178), màu tươi tự nhiên. Trắng trung
  // tính R–B −17 (cảnh hồ) / +1 (phố) -> trung tính. WB gợi ý: giữ nguyên.
  final harcourtVibrant = NcpFile()
    ..name = "Harcourt Vibrant"
    ..baseProfileId = NcpBase.portrait
    ..sharpening = ncpValue(4)
    ..saturation = ncpValue(1)
    ..hue = ncpValue(0)
    ..curvePoints = [
      CurvePoint(input: 0, output: 16), // đen hơi nâng, sạch
      CurvePoint(input: 64, output: 68),
      CurvePoint(input: 128, output: 146), // da sáng
      CurvePoint(input: 192, output: 214), // highlight phát sáng (luminous)
      CurvePoint(input: 255, output: 250),
    ];
  writeProfile(harcourtVibrant, "HARCOURT_VIBRANT");

  // 8. HARCOURT_CLASSIC (trắng đen studio tương phản)
  // Ảnh mẫu: đen sâu (p1≈5), trắng đầy (≈254), tương phản cao (p25≈45,
  // p75≈214), da sáng mịn, giữ chi tiết vân da.
  final harcourtClassic = NcpFile()
    ..name = "Harcourt Classic"
    ..baseProfileId = NcpBase.monochrome
    ..sharpening = ncpValue(5) // làm rõ vân da và khối mặt
    ..saturation = ncpNotApplicable
    ..hue = ncpNotApplicable
    ..filter = NcpFilter.off
    ..toning = NcpToning.bw
    ..toningStrength = ncpNotApplicable
    ..curvePoints = [
      CurvePoint(input: 0, output: 2),
      CurvePoint(input: 48, output: 30), // dìm nền tối
      CurvePoint(input: 128, output: 128),
      CurvePoint(input: 192, output: 220), // highlight kiểu spotlight
      CurvePoint(input: 255, output: 254),
    ];
  writeProfile(harcourtClassic, "HARCOURT_CLASSIC");

  // 9. HARCOURT_COLOUR (low-key ấm, glow mềm)
  // Ảnh mẫu: low-key, đen sâu (p1 4–14), highlight rất mềm (p99 186–218,
  // trắng áo sơ mi chỉ ≈215), bão hòa giảm, tông ấm. Ám màu đo trên cả 2
  // ảnh: R–B +18..+68 (ấm) và G −2..−8 (ngả hồng) -> thêm M1.
  // WB gợi ý: A2, M1.
  final harcourtColour = NcpFile()
    ..name = "Harcourt Colour"
    ..baseProfileId = NcpBase.portrait
    ..sharpening = ncpValue(1) // mềm mại
    ..saturation = ncpValue(-2) // giảm bão hòa
    ..hue = ncpValue(1) // da ngả ấm
    ..curvePoints = [
      CurvePoint(input: 0, output: 2), // giữ đen sâu low-key
      CurvePoint(input: 64, output: 50),
      CurvePoint(input: 128, output: 120), // midtone trầm
      CurvePoint(input: 192, output: 180), // nén highlight: soft glow
      CurvePoint(input: 255, output: 220), // trắng không đầy, glow mềm
    ];
  writeProfile(harcourtColour, "HARCOURT_COLOUR", wbA: 2, wbG: -1);

  // Tạo file zip cho thư mục CUSTOMPC
  createZipArchive();

  print("TẤT CẢ CÁC FILE ĐÃ ĐƯỢC TẠO THÀNH CÔNG!");
}
