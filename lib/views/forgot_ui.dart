import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_text_field.dart';
import 'otp_ui.dart';

/// หน้าลืมรหัสผ่าน: กรอกอีเมลเพื่อรับรหัส OTP (Stateful)
class ForgotUi extends StatefulWidget {
  const ForgotUi({super.key});

  @override
  State<ForgotUi> createState() => _ForgotUiState();
}

class _ForgotUiState extends State<ForgotUi> {
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _sendCode() {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      _showMessage('Please enter your email');
      return;
    }
    // ตรวจรูปแบบอีเมลแบบง่ายๆ เช่น name@domain.com
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showMessage('Please enter a valid email');
      return;
    }
    // TODO: ส่งรหัส OTP ไปที่อีเมลจริง (เช่น API / Firebase)
    _showMessage('Code sent to $email');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OtpUi()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  // เนื้อหาหลักอยู่บน, "Remember Password? Login" อยู่ล่างสุด
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        const AppBackButton(),
                        const SizedBox(height: 28),
                        // หัวข้อ
                        const Text(
                          'Forgot Password?',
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
                          "Don't worry! It occurs. Please enter the email "
                          'address linked with your account.',
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // ช่องกรอกอีเมล
                        AppTextField(
                          controller: _emailCtrl,
                          hintText: 'Enter your email',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 38),
                        // ปุ่ม Send Code
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _sendCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.dark,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Send Code',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // กลับไปหน้า Login (ล่างสุด)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 24,
                        bottom: 12 + AppSizes.webBottomGap,
                      ),
                      // Wrap: ถ้าจอแคบจนไม่พอ จะขึ้นบรรทัดใหม่ให้เอง ไม่ล้นจอ
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Remember Password?',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.dark,
                              ),
                            ),
                            TextButton(
                              // ย้อนกลับไปหน้า Login ที่เปิดหน้านี้มา
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.teal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                              ),
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
