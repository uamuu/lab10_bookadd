// This is a basic Flutter widget test for the Login screen.
import 'package:flutter_test/flutter_test.dart';
import 'package:lab10_bookadd/main.dart'; // ตรวจสอบว่าใน main.dart ของคุณมีคลาส MyApp

void main() {
  testWidgets('Login page smoke test', (WidgetTester tester) async {
    // 1. สั่งให้รันแอป (ใช้ MyApp() ซึ่งเป็นจุดเริ่มต้นใน main.dart)
    await tester.pumpWidget(const MyApp());

    // 2. ตรวจสอบว่ามีคำว่า LOGIN ปรากฏบนหน้าจอหรือไม่
    // (เพราะเราเปลี่ยนชื่อหัวข้อจาก ITM LOGIN เป็น LOGIN แล้ว)
    expect(find.text('LOGIN'), findsWidgets);

    // 3. ตรวจสอบว่ามีช่องกรอก Email ปรากฏอยู่หรือไม่
    expect(find.text('Email'), findsOneWidget);
  });
}