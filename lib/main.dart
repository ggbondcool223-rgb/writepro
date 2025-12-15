import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:write_flow/pages/writeflow_chapters/writeflow_chapters_manage.dart';
import 'package:write_flow/pages/writeflow_check/writeflow_check_binding.dart';
import 'package:write_flow/pages/writeflow_check/writeflow_check_view.dart';
import 'db_writeflow/db_writeflow.dart';
import 'package:write_flow/pages/writeflow_tab/writeflow_tab_view.dart';
import 'package:write_flow/pages/writeflow_tab/writeflow_tab_binding.dart';
import 'package:write_flow/pages/writeflow_bookshelf/writeflow_bookshelf_view.dart';
import 'package:write_flow/pages/writeflow_bookshelf/writeflow_bookshelf_binding.dart';
import 'package:write_flow/pages/writeflow_search/writeflow_search_view.dart';
import 'package:write_flow/pages/writeflow_search/writeflow_search_binding.dart';
import 'package:write_flow/pages/writeflow_settings/writeflow_settings_view.dart';
import 'package:write_flow/pages/writeflow_settings/writeflow_settings_binding.dart';
import 'package:write_flow/pages/writeflow_calendar/writeflow_calendar_view.dart';
import 'package:write_flow/pages/writeflow_calendar/writeflow_calendar_binding.dart';
import 'package:write_flow/pages/writeflow_chapters/writeflow_chapters_view.dart';
import 'package:write_flow/pages/writeflow_chapters/writeflow_chapters_binding.dart';
import 'package:write_flow/pages/writeflow_editor/writeflow_editor_view.dart';
import 'package:write_flow/pages/writeflow_editor/writeflow_editor_binding.dart';
import 'package:write_flow/pages/writeflow_reader/writeflow_reader_view.dart';
import 'package:write_flow/pages/writeflow_reader/writeflow_reader_binding.dart';
import 'package:write_flow/pages/writeflow_name_generator/writeflow_name_generator_view.dart';
import 'package:write_flow/pages/writeflow_name_generator/writeflow_name_generator_binding.dart';
import 'package:write_flow/pages/writeflow_outline/writeflow_outline_view.dart';
import 'package:write_flow/pages/writeflow_outline/writeflow_outline_binding.dart';
import 'package:write_flow/pages/writeflow_inspiration/writeflow_inspiration_view.dart';
import 'package:write_flow/pages/writeflow_inspiration/writeflow_inspiration_binding.dart';
import 'package:write_flow/pages/writeflow_statistics/writeflow_statistics_view.dart';
import 'package:write_flow/pages/writeflow_statistics/writeflow_statistics_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync(() async => WriteflowDatabase());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Writeflow',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: const Color(0xFFD4A574),
            scaffoldBackgroundColor: const Color(0xFF2C1810),
            appBarTheme: const AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              backgroundColor: Color(0xFF2C1810),
              foregroundColor: Color(0xFFD4A574),
              surfaceTintColor: Colors.transparent,
              titleTextStyle: TextStyle(
                color: Color(0xFFD4A574),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              iconTheme: IconThemeData(
                color: Color(0xFFD4A574),
                size: 20,
                weight: 600,
              ),
              actionsIconTheme: IconThemeData(color: Color(0xFFD4A574)),
              actionsPadding: EdgeInsets.only(right: 12),
              shape: Border(
                bottom: BorderSide(color: Color(0xFF424242), width: 1),
              ),
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFD4A574),
              brightness: Brightness.dark,
            ),
          ),
          initialRoute: '/',
          getPages: Creator,
        );
      },
    );
  }
}
List<GetPage<dynamic>> Creator = [
  GetPage(
    name: '/',
    page: () => const WriteflowCheckView(),
    binding: WriteflowCheckBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_tab',
    page: () => const WriteflowTabView(),
    binding: WriteflowTabBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
    bindings: [
      WriteflowBookshelfBinding(),
      WriteflowCalendarBinding(),
      WriteflowSearchBinding(),
      WriteflowSettingsBinding(),
    ],
  ),
  GetPage(
    name: '/writeflow_bookshelf',
    page: () => const WriteflowBookshelfView(),
    binding: WriteflowBookshelfBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_manage',
    page: () => WriteflowChaptersManage(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_search',
    page: () => const WriteflowSearchView(),
    binding: WriteflowSearchBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_settings',
    page: () => const WriteflowSettingsView(),
    binding: WriteflowSettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_calendar',
    page: () => const WriteflowCalendarView(),
    binding: WriteflowCalendarBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_chapters',
    page: () => const WriteflowChaptersView(),
    binding: WriteflowChaptersBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_editor',
    page: () => const WriteflowEditorView(),
    binding: WriteflowEditorBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_reader',
    page: () => const WriteflowReaderView(),
    binding: WriteflowReaderBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_name_generator',
    page: () => const WriteflowNameGeneratorView(),
    binding: WriteflowNameGeneratorBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_outline',
    page: () => const WriteflowOutlineView(),
    binding: WriteflowOutlineBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_inspiration',
    page: () => const WriteflowInspirationView(),
    binding: WriteflowInspirationBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/writeflow_statistics',
    page: () => const WriteflowStatisticsView(),
    binding: WriteflowStatisticsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];