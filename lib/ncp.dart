import 'dart:math' show sqrt;
import 'dart:typed_data';

/// Đại diện cho một điểm mốc trên đường cong tùy chỉnh (Custom Tone Curve).
class CurvePoint {
  final int input;
  final int output;

  CurvePoint({required this.input, required this.output});

  @override
  String toString() => '($input, $output)';
}

/// Mã cấu hình gốc (Base Picture Control) trong trường 0x24 của file NCP.
class NcpBase {
  static const standard = 0x0001;
  static const neutral = 0x03C2;
  static const vivid = 0x00C3;
  static const portrait = 0x0486;
  static const landscape = 0x04C7;
  static const monochrome = 0x064D;
}

/// Giá trị đặc biệt dùng chung cho các thông số (mã hoá 0x80 + giá trị).
const int ncpNotApplicable = 0xFF; // n/a
const int ncpUserCurve = 0x01; // Contrast/Brightness do Custom Curve quyết định

/// Kính lọc màu cho Monochrome (FilterEffect).
class NcpFilter {
  static const off = 0x80;
  static const yellow = 0x81;
  static const orange = 0x82;
  static const red = 0x83;
  static const green = 0x84;
}

/// Hiệu ứng nhuộm màu cho Monochrome (ToningEffect).
class NcpToning {
  static const bw = 0x80;
  static const sepia = 0x81;
  static const cyanotype = 0x82;
  static const red = 0x83;
  static const yellow = 0x84;
  static const green = 0x85;
  static const blueGreen = 0x86;
  static const blue = 0x87;
  static const purpleBlue = 0x88;
  static const redPurple = 0x89;
}

/// Mã hoá một giá trị slider có dấu thành byte (0x80 = 0).
int ncpValue(int v) => 0x80 + v;

/// Lớp đại diện và phân tích cú pháp/sinh tệp tin Nikon NCP
class NcpFile {
  String version = "0100";
  String name = "";
  int baseProfileId = 0x03C2;
  int modifiedState = 2; // Mặc định là đã chỉnh sửa (cho các file sinh ra)

  int sharpening = 128;
  int contrast = 1;
  int brightness = 1;
  int saturation = 128;
  int hue = 128;
  int filter = 0xFF;
  int toning = 0xFF;
  int toningStrength = 0xFF;

  int inputBlackPoint = 0;
  int inputWhitePoint = 255;
  int outputMin = 0;
  int outputMax = 255;
  double halftone = 1.0;

  List<CurvePoint> curvePoints = [];
  List<int> lut = List.filled(256, 0);

  NcpFile();

  /// Phân tích cú pháp tệp tin NCP từ chuỗi byte nhị phân.
  factory NcpFile.fromBytes(Uint8List bytes) {
    if (bytes.length < 4 ||
        bytes[0] != 0x4E || // N
        bytes[1] != 0x43 || // C
        bytes[2] != 0x50 || // P
        bytes[3] != 0x00) {
      // \0
      throw FormatException("Chữ ký file không hợp lệ. Phải là 'NCP\\x00'.");
    }

    final ncp = NcpFile();
    final byteData = ByteData.sublistView(bytes);
    int offset = 4;

    while (offset + 8 <= bytes.length) {
      final recordId = byteData.getUint32(offset, Endian.big);
      final recordSize = byteData.getUint32(offset + 4, Endian.big);
      offset += 8;

      if (recordId == 0) {
        break; // EOF
      }

      if (offset + recordSize > bytes.length) {
        throw FormatException(
            "Bản ghi ID $recordId yêu cầu kích thước $recordSize vượt quá dung lượng file còn lại.");
      }

      final recordData =
          Uint8List.sublistView(bytes, offset, offset + recordSize);
      ncp._parseRecord(recordId, recordData);
      offset += recordSize;
    }

    return ncp;
  }

  void _parseRecord(int id, Uint8List data) {
    if (id == 1) {
      final bd = ByteData.sublistView(data);
      version = String.fromCharCodes(data.sublist(0, 4));

      int nameEnd = 4;
      while (nameEnd < 24 && data[nameEnd] != 0) {
        nameEnd++;
      }
      name = String.fromCharCodes(data.sublist(4, nameEnd));

      baseProfileId = bd.getUint16(24, Endian.big);
      modifiedState = data[26];

      if (data.length >= 36) {
        sharpening = data[28];
        contrast = data[29];
        brightness = data[30];
        saturation = data[31];
        hue = data[32];
        filter = data[33];
        toning = data[34];
        toningStrength = data[35];
      }
    } else if (id == 2) {
      inputBlackPoint = data[2];
      inputWhitePoint = data[3];
      outputMin = data[4];
      outputMax = data[5];
      halftone = data[6] + data[7] * 0.01;

      final numPoints = data[8];
      curvePoints = [];
      for (int i = 0; i < numPoints; i++) {
        final ptIdx = 9 + i * 2;
        if (ptIdx + 1 < data.length) {
          curvePoints.add(CurvePoint(
            input: data[ptIdx],
            output: data[ptIdx + 1],
          ));
        }
      }

      if (data.length >= 66 + 512) {
        final bd = ByteData.sublistView(data, 66);
        lut = List.generate(256, (i) => bd.getUint16(i * 2, Endian.big));
      }
    }
  }

  bool get isMonochrome => baseProfileId == NcpBase.monochrome;

  /// Kiểm tra các thông số nằm trong phạm vi Picture Control 1.0 cho phép.
  /// Ném [ArgumentError] nếu có giá trị sai chuẩn.
  void validate() {
    void check(bool ok, String msg) {
      if (!ok) throw ArgumentError('[$name] $msg');
    }

    bool signedIn(int b, int lo, int hi) => b >= 0x80 + lo && b <= 0x80 + hi;

    check(name.isNotEmpty && name.length <= 19,
        'Tên phải có 1–19 ký tự (hiện tại ${name.length}).');
    check(name.codeUnits.every((c) => c >= 0x20 && c <= 0x7E),
        'Tên chỉ được chứa ký tự ASCII in được.');
    check(
        const [
          NcpBase.standard,
          NcpBase.neutral,
          NcpBase.vivid,
          NcpBase.portrait,
          NcpBase.landscape,
          NcpBase.monochrome,
        ].contains(baseProfileId),
        'Base profile không hợp lệ: 0x${baseProfileId.toRadixString(16)}.');
    check(signedIn(sharpening, 0, 9), 'Sharpening phải trong khoảng 0..9.');
    check(contrast == ncpUserCurve || signedIn(contrast, -3, 3),
        'Contrast phải trong khoảng -3..+3 hoặc User (Custom Curve).');
    check(brightness == ncpUserCurve || signedIn(brightness, -1, 1),
        'Brightness phải trong khoảng -1..+1 hoặc User (Custom Curve).');

    if (isMonochrome) {
      check(saturation == ncpNotApplicable && hue == ncpNotApplicable,
          'Monochrome không dùng Saturation/Hue (phải là n/a 0xFF).');
      check(filter >= NcpFilter.off && filter <= NcpFilter.green,
          'Filter Effect không hợp lệ: 0x${filter.toRadixString(16)}.');
      check(toning >= NcpToning.bw && toning <= NcpToning.redPurple,
          'Toning không hợp lệ: 0x${toning.toRadixString(16)}.');
      if (toning == NcpToning.bw) {
        check(toningStrength == ncpNotApplicable,
            'Toning B&W không có cường độ (phải là n/a 0xFF).');
      } else {
        check(signedIn(toningStrength, 1, 7),
            'Cường độ Toning phải trong khoảng 1..7.');
      }
    } else {
      check(signedIn(saturation, -3, 3), 'Saturation phải trong khoảng -3..+3.');
      check(signedIn(hue, -3, 3), 'Hue phải trong khoảng -3..+3.');
      check(
          filter == ncpNotApplicable &&
              toning == ncpNotApplicable &&
              toningStrength == ncpNotApplicable,
          'Filter/Toning chỉ dùng cho Monochrome (phải là n/a 0xFF).');
    }

    check(curvePoints.length >= 2 && curvePoints.length <= 20,
        'Custom Curve cần 2–20 điểm mốc.');
    for (int i = 0; i < curvePoints.length; i++) {
      final p = curvePoints[i];
      check(p.input >= 0 && p.input <= 255 && p.output >= 0 && p.output <= 255,
          'Điểm curve $p nằm ngoài 0..255.');
      if (i > 0) {
        check(p.input > curvePoints[i - 1].input,
            'Các điểm curve phải có input tăng dần.');
      }
    }
  }

  /// Tính bảng tra cứu LUT 256 phần tử (0..32767) từ các điểm mốc curve.
  ///
  /// Dùng nội suy spline bậc ba đơn điệu (Fritsch–Carlson): đường cong mượt
  /// như trình chỉnh curve của Nikon nhưng không bị vọt lố (overshoot) giữa
  /// các điểm mốc. LUT luôn khớp đúng với các điểm mốc đã lưu trong file.
  void generateLut() {
    if (curvePoints.isEmpty) {
      for (int i = 0; i < 256; i++) {
        lut[i] = (i * 32767 / 255).round();
      }
      return;
    }

    final pts = List<CurvePoint>.from(curvePoints)
      ..sort((a, b) => a.input.compareTo(b.input));
    final n = pts.length;
    final xs = [for (final p in pts) p.input.toDouble()];
    final ys = [for (final p in pts) p.output.toDouble()];

    // Hệ số góc giữa các đoạn và tiếp tuyến tại điểm mốc.
    final d = List<double>.generate(
        n - 1, (k) => (ys[k + 1] - ys[k]) / (xs[k + 1] - xs[k]));
    final m = List<double>.filled(n, 0);
    m[0] = d.first;
    m[n - 1] = d.last;
    for (int k = 1; k < n - 1; k++) {
      m[k] = (d[k - 1] * d[k] <= 0) ? 0 : (d[k - 1] + d[k]) / 2;
    }
    for (int k = 0; k < n - 1; k++) {
      if (d[k] == 0) {
        m[k] = 0;
        m[k + 1] = 0;
        continue;
      }
      final a = m[k] / d[k];
      final b = m[k + 1] / d[k];
      final h = a * a + b * b;
      if (h > 9) {
        final t = 3 / sqrt(h);
        m[k] = t * a * d[k];
        m[k + 1] = t * b * d[k];
      }
    }

    double curveAt(double x) {
      if (x <= xs.first) return ys.first;
      if (x >= xs.last) return ys.last;
      int k = 0;
      while (x > xs[k + 1]) {
        k++;
      }
      final h = xs[k + 1] - xs[k];
      final t = (x - xs[k]) / h;
      final t2 = t * t, t3 = t2 * t;
      return (2 * t3 - 3 * t2 + 1) * ys[k] +
          (t3 - 2 * t2 + t) * h * m[k] +
          (-2 * t3 + 3 * t2) * ys[k + 1] +
          (t3 - t2) * h * m[k + 1];
    }

    for (int i = 0; i < 256; i++) {
      final out = curveAt(i.toDouble()).clamp(0.0, 255.0);
      lut[i] = (out * 32767 / 255).round().clamp(0, 32767);
    }
  }

  /// Xuất cấu trúc NcpFile ra mảng byte nhị phân chuẩn định dạng NCP.
  Uint8List toBytes() {
    final builder = BytesBuilder();
    builder.add([0x4E, 0x43, 0x50, 0x00]); // Chữ ký

    // Record 1 (ID = 1, size = 36)
    builder.add([0x00, 0x00, 0x00, 0x01]);
    builder.add([0x00, 0x00, 0x00, 0x24]);

    final r1Data = Uint8List(36);
    final r1Bd = ByteData.sublistView(r1Data);

    final versionBytes = version.codeUnits;
    for (int i = 0; i < 4; i++) {
      r1Data[i] = i < versionBytes.length ? versionBytes[i] : 0x30;
    }

    final nameBytes = name.codeUnits;
    for (int i = 0; i < 20; i++) {
      r1Data[4 + i] = i < nameBytes.length ? nameBytes[i] : 0x00;
    }

    r1Bd.setUint16(24, baseProfileId, Endian.big);
    r1Data[26] = modifiedState;
    r1Data[27] = 0xFF;

    r1Data[28] = sharpening;
    r1Data[29] = contrast;
    r1Data[30] = brightness;
    r1Data[31] = saturation;
    r1Data[32] = hue;
    r1Data[33] = filter;
    r1Data[34] = toning;
    r1Data[35] = toningStrength;
    builder.add(r1Data);

    // Record 2 (ID = 2, size = 578)
    builder.add([0x00, 0x00, 0x00, 0x02]);
    builder.add([0x00, 0x00, 0x02, 0x42]);

    final r2Data = Uint8List(578);
    final r2Bd = ByteData.sublistView(r2Data);

    r2Data[0] = 0x49; // I
    r2Data[1] = 0x30; // 0
    r2Data[2] = inputBlackPoint;
    r2Data[3] = inputWhitePoint;
    r2Data[4] = outputMin;
    r2Data[5] = outputMax;

    final haltInt = halftone.floor();
    final haltFrac = ((halftone - haltInt) * 100).round();
    r2Data[6] = haltInt;
    r2Data[7] = haltFrac;

    r2Data[8] = curvePoints.length;
    for (int i = 0; i < 28; i++) {
      final ptIdx = 9 + i * 2;
      if (i < curvePoints.length) {
        r2Data[ptIdx] = curvePoints[i].input;
        r2Data[ptIdx + 1] = curvePoints[i].output;
      } else {
        r2Data[ptIdx] = 0;
        r2Data[ptIdx + 1] = 0;
      }
    }

    for (int i = 0; i < 256; i++) {
      r2Bd.setUint16(66 + i * 2, lut[i], Endian.big);
    }
    builder.add(r2Data);

    // EOF
    builder.add([0x00, 0x00, 0x00, 0x00]);

    return builder.toBytes();
  }
}

/// Trả về tên hiển thị của cấu hình màu cơ bản dựa theo ID.
String getBaseProfileName(int id) {
  final profiles = {
    0x0001: 'STANDARD (Tieu chuan)',
    0x03C2: 'NEUTRAL (Trung tinh)',
    0x00C3: 'VIVID (Ruc ro)',
    0x0486: 'PORTRAIT (Chan dung)',
    0x04C7: 'LANDSCAPE (Phong canh)',
    0x064D: 'MONOCHROME (Don sac)',
    0x0014: 'D2XMODE1',
    0x03D5: 'D2XMODE2',
    0x00D6: 'D2XMODE3',
  };
  return profiles[id] ?? 'UNKNOWN (0x${id.toRadixString(16).toUpperCase()})';
}

/// Định dạng giá trị byte thông số slider thành dạng chuỗi dễ đọc.
String formatParam(int byteVal, {bool isCurve = false}) {
  if (byteVal == 0xFF) return "N/A";
  final val = byteVal - 128;
  if (val == -128) return "Auto (Tu dong)";
  if (val == -127 && isCurve) return "Custom Curve (Duong cong tuy chinh)";
  return (val >= 0) ? "+$val" : "$val";
}
