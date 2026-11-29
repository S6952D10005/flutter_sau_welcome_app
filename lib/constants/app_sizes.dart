import 'package:flutter/foundation.dart';

/// ขนาด / ระยะที่ใช้ร่วมกันทั้งแอป
class AppSizes {
  AppSizes._();

  /// ระยะเว้นด้านล่างเพิ่ม เฉพาะตอนเปิดเป็น "เว็บ"
  ///
  /// บน iPhone แถบเครื่องมือของ Safari (ช่อง URL, ปุ่ม <, •••) จะลอยทับ
  /// ขอบล่างของหน้าเว็บ ทำให้ข้อความล่างสุดถูกบัง จึงดันขึ้นมาให้พ้นแถบ
  /// ส่วนแอปจริงบน Android / iOS ไม่มีแถบนี้ จึงเป็น 0
  static const double webBottomGap = kIsWeb ? 90 : 0;
}
