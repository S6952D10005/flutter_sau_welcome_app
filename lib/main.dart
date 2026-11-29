import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'constants/app_colors.dart';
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
      ),
      home: const HomeUi(),
    );
  }
}
