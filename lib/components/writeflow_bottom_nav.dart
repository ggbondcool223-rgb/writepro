import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WriteflowBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;

  const WriteflowBottomNav({super.key, this.currentIndex = 0, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2C1810),
        border: Border(top: BorderSide(color: Colors.grey.shade800, width: 1)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.book,
                label: 'Shelf',
                isActive: currentIndex == 0,
                onTap: () => onTap?.call(0),
              ),
              _buildNavItem(
                icon: Icons.search,
                label: 'Search',
                isActive: currentIndex == 1,
                onTap: () => onTap?.call(1),
              ),
              _buildNavItem(
                icon: Icons.settings,
                label: 'Settings',
                isActive: currentIndex == 2,
                onTap: () => onTap?.call(2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20.sp,
            color: isActive ? const Color(0xFFD4A574) : Colors.grey.shade500,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              color: isActive ? const Color(0xFFD4A574) : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
