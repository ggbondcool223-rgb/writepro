import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'writeflow_name_generator_logic.dart';

class WriteflowNameGeneratorView extends GetView<WriteflowNameGeneratorLogic> {
  const WriteflowNameGeneratorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      appBar: AppBar(
        title: Text('Name Generator'),
        actions: [
          IconButton(
            onPressed: controller.onRefreshTap,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.png'),
            fit: BoxFit.contain,
            opacity: 0.4,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2C1810), Color(0xFF3d2a1f)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildGenderTabs(),
              _buildCultureTabs(),
              Expanded(child: _buildNamesGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderTabs() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade800, width: 1),
        ),
      ),
      child: Obx(
        () => Row(
          children: [
            _buildTab(
              'Male',
              'male',
              controller.selectedGender.value == 'male',
              controller.onGenderChanged,
            ),
            SizedBox(width: 8.w),
            _buildTab(
              'Female',
              'female',
              controller.selectedGender.value == 'female',
              controller.onGenderChanged,
            ),
            SizedBox(width: 8.w),
            _buildTab(
              'Neutral',
              'neutral',
              controller.selectedGender.value == 'neutral',
              controller.onGenderChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCultureTabs() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade800, width: 1),
        ),
      ),
      child: Obx(
        () => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildTab(
                'Chinese',
                'chinese',
                controller.selectedCulture.value == 'chinese',
                controller.onCultureChanged,
              ),
              SizedBox(width: 8.w),
              _buildTab(
                'English',
                'english',
                controller.selectedCulture.value == 'english',
                controller.onCultureChanged,
              ),
              SizedBox(width: 8.w),
              _buildTab(
                'Japanese',
                'japanese',
                controller.selectedCulture.value == 'japanese',
                controller.onCultureChanged,
              ),
              SizedBox(width: 8.w),
              _buildTab(
                'Korean',
                'korean',
                controller.selectedCulture.value == 'korean',
                controller.onCultureChanged,
              ),
              SizedBox(width: 8.w),
              _buildTab(
                'Ancient',
                'ancient',
                controller.selectedCulture.value == 'ancient',
                controller.onCultureChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(
    String label,
    String value,
    bool isActive,
    Function(String) onTap,
  ) {
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFD4A574) : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isActive ? const Color(0xFFD4A574) : Colors.grey.shade700,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: isActive ? const Color(0xFF2C1810) : Colors.grey.shade400,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildNamesGrid() {
    return Obx(
      () => GridView.builder(
        padding: EdgeInsets.all(24.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 2.5,
        ),
        itemCount: controller.generatedNames.length,
        itemBuilder: (context, index) {
          return _buildNameCard(controller.generatedNames[index]);
        },
      ),
    );
  }

  Widget _buildNameCard(String name) {
    return GestureDetector(
      onTap: () => controller.onNameTap(name),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          border: Border.all(
            color: const Color(0xFFD4A574).withOpacity(0.2),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.copy,
              size: 16.sp,
              color: const Color(0xFFD4A574).withOpacity(0.6),
            ),
          ],
        ),
      ),
    );
  }
}
