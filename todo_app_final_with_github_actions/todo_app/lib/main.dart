import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  await initializeDateFormatting('zh_TW', null);
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskProvider(),
      child: MaterialApp(
        title: '我的待辦',
        debugShowCheckedModeBanner: false,
        // 淺色模式主題
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'SF Pro Display',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF007AFF),
            brightness: Brightness.light,
            surface: const Color(0xFFF2F2F7),
          ),
          scaffoldBackgroundColor: const Color(0xFFF2F2F7),
          cardColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF2F2F7),
            elevation: 0,
            centerTitle: true,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
          ),
          dividerColor: const Color(0xFFF2F2F7),
        ),
        // 深色模式主題
        darkTheme: ThemeData(
          useMaterial3: true,
          fontFamily: 'SF Pro Display',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0A84FF),
            brightness: Brightness.dark,
            surface: const Color(0xFF000000),
          ),
          scaffoldBackgroundColor: const Color(0xFF000000),
          cardColor: const Color(0xFF1C1C1E),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF000000),
            elevation: 0,
            centerTitle: true,
            systemOverlayStyle: SystemUiOverlayStyle.light,
          ),
          dividerColor: const Color(0xFF38383A),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white),
            bodyMedium: TextStyle(color: Color(0xFFEBEBF5)),
          ),
        ),
        // 跟隨系統設定
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}
