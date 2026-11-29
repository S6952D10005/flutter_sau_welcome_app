import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import 'login_ui.dart';

/// หน้าจอแรกของแอป (Stateless)
class HomeUi extends StatelessWidget {
  const HomeUi({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        // LayoutBuilder + ScrollView: จอสูงพอ → จัดเต็มจอ, จอเตี้ย → เลื่อนได้ ไม่ล้น
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  // พื้นที่ว่างที่เหลือ แบ่งไว้ด้านบนและด้านล่างของเนื้อหาหลัก
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(height: 16),
                    // รูป + โลโก้ + ชื่อแอป + ปุ่ม (อยู่ติดกันเป็นกลุ่มเดียว)
                    Column(
                      children: [
                        // รูปภาพทีมนักพัฒนา
                        Image.asset(
                          'assets/images/welcome.png',
                          width: screenWidth * 0.6,
                          fit: BoxFit.contain,
                        ),
                        // ระยะห่างระหว่างรูปกับโลโก้ (ปรับตัวเลขนี้ได้)
                        const SizedBox(height: 32),
                        Image.asset('assets/images/logo.png', width: 64),
                        const SizedBox(height: 8),
                        const Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'SAU',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              TextSpan(text: 'Developer'),
                            ],
                          ),
                          style: TextStyle(fontSize: 26, color: AppColors.dark),
                        ),
                        const SizedBox(height: 40),
                        // ปุ่ม Login
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () {
                              // ไปหน้า Login
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginUi(),
                                ),
                              );
                            },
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
                        const SizedBox(height: 15),
                        // ปุ่ม Register
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton(
                            onPressed: () {
                              // TODO: ไปหน้า Register
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.dark,
                              side: const BorderSide(color: AppColors.dark),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // เครดิตด้านล่าง
                    const Padding(
                      padding: EdgeInsets.only(
                        top: 24,
                        bottom: 20 + AppSizes.webBottomGap,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Created by SAU Dev Team',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.teal,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'มหาวิทยาลัยเอเชียอาคเนย์',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.teal,
                            ),
                          ),
                        ],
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
