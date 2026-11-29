import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../widgets/app_back_button.dart';
import 'new_password_ui.dart';

/// หน้ายืนยันรหัส OTP 4 หลักที่ส่งไปทางอีเมล (Stateful)
class OtpUi extends StatefulWidget {
  const OtpUi({super.key});

  @override
  State<OtpUi> createState() => _OtpUiState();
}

class _OtpUiState extends State<OtpUi> {
  static const int _codeLength = 4;

  // แต่ละช่องมี controller (เก็บตัวเลข) และ focusNode (ควบคุมเคอร์เซอร์) ของตัวเอง
  final _controllers = List.generate(
    _codeLength,
    (_) => TextEditingController(),
  );
  final _focusNodes = List.generate(_codeLength, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    // เมื่อช่องไหนได้โฟกัส ให้เลือกตัวเลขเดิมทั้งหมด → พิมพ์ทับได้ทันที
    for (var i = 0; i < _codeLength; i++) {
      _focusNodes[i].addListener(() {
        if (_focusNodes[i].hasFocus) {
          final c = _controllers[i];
          c.selection = TextSelection(
            baseOffset: 0,
            extentOffset: c.text.length,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  /// พิมพ์ตัวเลขแล้วเลื่อนไปช่องถัดไป / ลบแล้วถอยกลับช่องก่อนหน้า
  void _onCodeChanged(int index, String value) {
    if (value.isEmpty) {
      if (index > 0) _focusNodes[index - 1].requestFocus();
      return;
    }

    // ถ้าได้มาหลายตัว (พิมพ์เร็ว หรือวางรหัสทั้งชุด) → กระจายไปช่องถัดๆ ไป
    final digits = value.split('');
    var last = index;
    for (var j = 0; j < digits.length && index + j < _codeLength; j++) {
      _controllers[index + j].value = TextEditingValue(
        text: digits[j],
        selection: const TextSelection.collapsed(offset: 1),
      );
      last = index + j;
    }

    if (last < _codeLength - 1) {
      _focusNodes[last + 1].requestFocus();
    } else {
      _focusNodes[last].unfocus(); // ครบทุกช่อง → ปิดคีย์บอร์ด
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _verify() {
    final code = _controllers.map((c) => c.text).join();
    if (code.length < _codeLength) {
      _showMessage('Please enter the $_codeLength-digit code');
      return;
    }
    // TODO: ตรวจรหัส OTP กับระบบจริง (ตอนนี้ยอมรับทุกรหัสที่ครบ 4 หลัก)
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NewPasswordUi()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const AppBackButton(),
              const SizedBox(height: 28),
              // หัวข้อ
              const Text(
                'OTP Verification',
                style: TextStyle(
                  fontSize: 30,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 10),
              // คำอธิบาย
              const Text(
                'Enter the verification code we just sent on your '
                'email address.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey,
                ),
              ),
              const SizedBox(height: 32),
              // ช่องกรอกรหัส 4 ช่อง
              Row(
                children: [
                  for (var i = 0; i < _codeLength; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _codeBox(i)),
                  ],
                ],
              ),
              const SizedBox(height: 38),
              // ปุ่ม Verify
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dark,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Verify',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ช่องกรอกตัวเลข 1 หลัก
  Widget _codeBox(int index) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color),
    );

    return SizedBox(
      height: 64,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        autofocus: index == 0, // เปิดหน้ามาแล้วพร้อมพิมพ์ช่องแรกทันที
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        textInputAction: index < _codeLength - 1
            ? TextInputAction.next
            : TextInputAction.done,
        // รับเฉพาะตัวเลข (ถ้าเกิน 1 ตัว _onCodeChanged จะกระจายไปช่องถัดไป)
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.dark,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.fieldFill,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.teal),
        ),
        onChanged: (value) => _onCodeChanged(index, value),
      ),
    );
  }
}
