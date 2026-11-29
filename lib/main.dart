import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'constants/app_colors.dart';
import 'constants/app_sizes.dart';
import 'views/home_ui.dart';

void main() {
  runApp(const FlutterSauWelcomeApp());
}

class FlutterSauWelcomeApp extends StatelessWidget {
  const FlutterSauWelcomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAU Developer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.dark),
        scaffoldBackgroundColor: AppColors.white,
        // ฟอนต์หลักของแอป: Google Font "Urbanist"
        textTheme: GoogleFonts.urbanistTextTheme(),
        // ข้อความแจ้งเตือน (SnackBar) แบบลอย มุมมน
        // บนเว็บดันขึ้นให้พ้นแถบ Safari ด้านล่าง (ไม่งั้นจะถูกบังจนมองไม่เห็น)
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.dark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          insetPadding: const EdgeInsets.fromLTRB(
            22,
            0,
            22,
            16 + AppSizes.webBottomGap,
          ),
        ),
      ),
      home: const HomeUi(),
    );
  }
}
