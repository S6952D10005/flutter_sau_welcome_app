import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

/// ช่องกรอกข้อมูลพื้นสีเทาอ่อน ขอบมน (ใช้ซ้ำได้ทุกหน้า)
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.suffixIcon,
  });

  final String hintText;
  final TextEditingController? controller;
  final bool obscureText; // true = ซ่อนตัวอักษร (ใช้กับรหัสผ่าน)
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? suffixIcon; // ไอคอนด้านขวา เช่น รูปตา

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color),
    );

    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      style: const TextStyle(fontSize: 15, color: AppColors.dark),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 15, color: AppColors.grey),
        filled: true,
        fillColor: AppColors.fieldFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        suffixIcon: suffixIcon,
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.dark),
      ),
    );
  }
}
