import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'writeflow_settings_logic.dart';

class WriteflowSettingsView extends GetView<WriteflowSettingsLogic> {
  const WriteflowSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.png'),
            fit: BoxFit.contain,
            opacity: 0.8,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2C1810), Color(0xFF3d2a1f)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(left: 24.w, right: 24.w, top: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  SizedBox(height: 24.h),
                  _buildSection('Tools', [
                    _buildSettingItem(
                      icon: Icons.bar_chart,
                      title: 'Statistics',
                      subtitle: 'View your writing statistics',
                      onTap: controller.onStatisticsTap,
                    ),
                    _buildSettingItem(
                      icon: Icons.delete,
                      title: 'Delete All Data',
                      subtitle: 'Delete all your data',
                      onTap: controller.onDeleteAllDataTap,
                    ),
                    _buildSettingItem(
                      icon: Icons.upload,
                      title: 'Export',
                      subtitle: 'Export your data',
                      onTap: controller.onExportTap,
                    ),
                  ]),
                  SizedBox(height: 12.h),
                  _buildSection('About', [
                    _buildSettingItem(
                      icon: Icons.info,
                      title: 'About Writeflow',
                      subtitle: 'Version 1.0.0',
                      onTap: () {},
                      hasIcon: false,
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
      ).createShader(bounds),
      child: Text(
        'Settings',
        style: TextStyle(
          fontSize: 24.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        SizedBox(height: 12.h),
        ...items,
      ],
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    hasIcon = true,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Color(0xFF3d2a1f).withOpacity(0.8),
          border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.4)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: const Color(0xFFD4A574).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: const Color(0xFFD4A574), size: 24.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            if (hasIcon)
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
                size: 20.sp,
              ),
          ],
        ),
      ),
    );
  }
}
