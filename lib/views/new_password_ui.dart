import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_text_field.dart';
import 'password_change_ui.dart';

/// หน้าตั้งรหัสผ่านใหม่ (Stateful: จำค่าที่กรอก + สถานะ ซ่อน/แสดง รหัส)
class NewPasswordUi extends StatefulWidget {
  const NewPasswordUi({super.key});

  @override
  State<NewPasswordUi> createState() => _NewPasswordUiState();
}

class _NewPasswordUiState extends State<NewPasswordUi> {
  static const int _minLength = 6;

  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  // true = ซ่อนรหัสผ่าน (แยกกันแต่ละช่อง)
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _resetPassword() {
    final newPassword = _newPasswordCtrl.text;
    final confirmPassword = _confirmPasswordCtrl.text;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showMessage('Please enter and confirm your new password');
      return;
    }
    if (newPassword.length < _minLength) {
      _showMessage('Password must be at least $_minLength characters');
      return;
    }
    if (newPassword != confirmPassword) {
      _showMessage('Passwords do not match');
      return;
    }

    // TODO: บันทึกรหัสผ่านใหม่จริง (เช่น API / Firebase)
    // ไปหน้า "Password Changed!" และล้างหน้า Login / Forgot / OTP / New Password
    // ออก เหลือแค่ Home → Password Changed (กดย้อนกลับจะไม่วนกลับมาหน้านี้)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const PasswordChangeUi()),
      (route) => route.isFirst,
    );
  }

  /// ปุ่มรูปตา สำหรับ ซ่อน/แสดง รหัสผ่าน
  Widget _eyeButton(bool hidden, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: AppColors.grey,
      ),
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
                'Create new password',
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
                'Your new password must be unique from those previously used.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey,
                ),
              ),
              const SizedBox(height: 32),
              // รหัสผ่านใหม่
              AppTextField(
                controller: _newPasswordCtrl,
                hintText: 'New Password',
                obscureText: _hideNew,
                textInputAction: TextInputAction.next,
                suffixIcon: _eyeButton(
                  _hideNew,
                  () => setState(() => _hideNew = !_hideNew),
                ),
              ),
              const SizedBox(height: 15),
              // ยืนยันรหัสผ่าน
              AppTextField(
                controller: _confirmPasswordCtrl,
                hintText: 'Confirm Password',
                obscureText: _hideConfirm,
                textInputAction: TextInputAction.done,
                suffixIcon: _eyeButton(
                  _hideConfirm,
                  () => setState(() => _hideConfirm = !_hideConfirm),
                ),
              ),
              const SizedBox(height: 38),
              // ปุ่ม Reset Password
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _resetPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dark,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Reset Password',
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
}
