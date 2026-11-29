import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_text_field.dart';
import 'forgot_ui.dart';

/// หน้าเข้าสู่ระบบ (Stateful เพราะต้องจำสถานะ ซ่อน/แสดง รหัสผ่าน)
class LoginUi extends StatefulWidget {
  const LoginUi({super.key});

  @override
  State<LoginUi> createState() => _LoginUiState();
}

class _LoginUiState extends State<LoginUi> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  // true = ซ่อนรหัสผ่าน, false = แสดงรหัสผ่าน
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _login() {
    if (_emailCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      _showMessage('Please enter your email and password');
      return;
    }
    // TODO: เชื่อมต่อระบบ Login จริง (เช่น API / Firebase)
    _showMessage('Login success');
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
                  // เนื้อหาหลักอยู่บน, "Register Now" อยู่ล่างสุด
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
                          'Welcome to SAU! Glad\nto see you, Again!',
                          style: TextStyle(
                            fontSize: 30,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: AppColors.dark,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // ช่องกรอกอีเมล
                        AppTextField(
                          controller: _emailCtrl,
                          hintText: 'Enter your email',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 15),
                        // ช่องกรอกรหัสผ่าน + ปุ่มรูปตา ซ่อน/แสดง
                        AppTextField(
                          controller: _passwordCtrl,
                          hintText: 'Enter your password',
                          obscureText: _hidePassword,
                          textInputAction: TextInputAction.done,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() => _hidePassword = !_hidePassword);
                            },
                            icon: Icon(
                              _hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                        // ลืมรหัสผ่าน (ชิดขวา)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              // ไปหน้าลืมรหัสผ่าน
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ForgotUi(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.greyDark,
                            ),
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // ปุ่ม Login
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.dark,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        // เส้นคั่น "Or Login with"
                        const Row(
                          children: [
                            Expanded(child: Divider(color: AppColors.border)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'Or Login with',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.greyDark,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: AppColors.border)),
                          ],
                        ),
                        const SizedBox(height: 22),
                        // ปุ่ม Login ด้วยโซเชียล
                        Row(
                          children: [
                            _socialButton(
                              const Icon(
                                Icons.facebook,
                                color: Color(0xFF1877F2),
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _socialButton(
                              Image.asset(
                                'assets/images/google.png',
                                width: 24,
                                height: 24,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _socialButton(
                              const Icon(
                                Icons.apple,
                                color: Colors.black,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // ลิงก์สมัครสมาชิก (ล่างสุด)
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
                              "Don't have an account?",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.dark,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                // TODO: ไปหน้า Register
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.teal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                              ),
                              child: const Text(
                                'Register Now',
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

  /// ปุ่มสี่เหลี่ยมขอบเทาสำหรับ Login ด้วย Facebook / Google / Apple
  Widget _socialButton(Widget icon) {
    return Expanded(
      child: SizedBox(
        height: 56,
        child: OutlinedButton(
          onPressed: () {
            // TODO: เชื่อมต่อ Social Login
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: icon,
        ),
      ),
    );
  }
}
