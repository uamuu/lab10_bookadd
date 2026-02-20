import 'package:flutter/material.dart';
import 'package:lab10_bookadd/page/login_page.dart';
import 'package:lab10_bookadd/page/show_product.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 🌊 กำหนดชุดสีฟ้าน้ำทะเล (Deep Ocean Color Palette)
    const Color oceanDeep = Color(0xFF0077B6);
    const Color oceanMid = Color(0xFF00B4D8);
    const Color oceanSky = Color(0xFF90E0EF);
    const Color oceanMist = Color(0xFFF0F9FF);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ITM Book Store',
      theme: ThemeData(
        useMaterial3: true,
        // กำหนด ColorScheme หลักให้เป็นโทนน้ำทะเลทั้งหมด
        colorScheme: ColorScheme.fromSeed(
          seedColor: oceanDeep,
          primary: oceanDeep,
          secondary: oceanMid,
          surface: Colors.white,
          background: oceanMist,
        ),
        
        // 1. ส่วนหัวแอป (AppBar) สไตล์น้ำทะเลพรีเมียม
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: oceanDeep,
          foregroundColor: Colors.white,
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.w900, 
            fontSize: 22, 
            letterSpacing: 1.5,
            color: Colors.white,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),

        // 2. การ์ดหนังสือ (Card) แก้ไขปัญหาเส้นแดงด้วย CardThemeData
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: oceanSky.withOpacity(0.5), width: 1),
          ),
        ),

        // 3. ปุ่มกด (ElevatedButton) สไตล์ Deep Ocean
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: oceanDeep,
            foregroundColor: Colors.white,
            elevation: 8,
            shadowColor: oceanDeep.withOpacity(0.4),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1.2,
            ),
          ),
        ),

        // 4. ช่องกรอกข้อมูล (Input Fields) สำหรับหน้า Login และ Add Book
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          prefixIconColor: oceanDeep,
          suffixIconColor: oceanDeep,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: oceanSky.withOpacity(0.5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: oceanSky.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: oceanDeep, width: 2),
          ),
        ),

        // 5. ปุ่มเพิ่มหนังสือลอยตัว (Floating Action Button)
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: oceanDeep,
          foregroundColor: Colors.white,
          elevation: 4,
          extendedTextStyle: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),

        scaffoldBackgroundColor: oceanMist, // พื้นหลังฟ้าน้ำทะเลจางๆ ทั่วทั้งแอป
      ),
      
      initialRoute: '/', 
      routes: {
        '/': (context) => const LoginPage(),
        '/show-product': (context) => const ShowProducts(), 
      },
    );
  }
}