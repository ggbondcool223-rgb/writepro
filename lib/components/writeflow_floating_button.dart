import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WriteflowFloatingButton extends StatelessWidget {
  final VoidCallback onPressed;

  const WriteflowFloatingButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 8.h,
      right: 8.w,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 56.w,
          height: 56.w,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
            ),
            borderRadius: BorderRadius.circular(28.w),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(Icons.add, color: Colors.white, size: 24.sp),
        ),
      ),
    );
  }
}
