import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'show_product.dart'; 

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isLoading = false;
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 🌊 กำหนดโทนสีฟ้าน้ำทะเลให้ตรงกับธีมหลัก
  final Color oceanDeep = const Color(0xFF0077B6);
  final Color oceanMist = const Color(0xFFF0F9FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // เปลี่ยนพื้นหลังเป็นไล่เฉดสีน้ำทะเลจางๆ
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [oceanMist, Colors.white],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLogo(),
                  const SizedBox(height: 24),
                  Text(
                    "BOOKSTORE",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: oceanDeep, // ใช้สีฟ้าน้ำทะเลหลัก
                      letterSpacing: 2.0,
                    ),
                  ),
                  const Text(
                    "Sign in to access your library",
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 50),

                  // ส่วนของ Input Fields
                  _buildTextField(
                    controller: _usernameController,
                    hint: "Username",
                    icon: Icons.person_rounded,
                  ),
                  const SizedBox(height: 20),

                  _buildTextField(
                    controller: _passwordController,
                    hint: "Password",
                    icon: Icons.lock_rounded,
                    isPassword: true,
                  ),
                  const SizedBox(height: 40),

                  _buildLoginButton(),
                  const SizedBox(height: 24),

                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    child: Text(
                      "Don't have an account? Sign Up",
                      style: TextStyle(color: oceanDeep, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: oceanDeep.withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: 8,
          ),
        ],
      ),
      child: Icon(Icons.auto_stories_rounded, size: 80, color: oceanDeep),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // เพิ่มความโค้งมน
        border: Border.all(color: oceanDeep.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword ? _isObscure : false,
        validator: (value) => (value == null || value.isEmpty) ? "Field required" : null,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: oceanDeep),
          suffixIcon: isPassword 
            ? IconButton(
                icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _isObscure = !_isObscure),
                color: oceanDeep.withOpacity(0.5),
              )
            : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: oceanDeep.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: oceanDeep,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        onPressed: _isLoading ? null : _handleLogin,
        child: _isLoading 
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Text("SIGN IN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
    );
  }

  // ฟังก์ชันล็อกอินยังคงเดิมเพื่อเชื่อมต่อกับ Backend
  Future<void> _handleLogin() async {
     if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        var response = await http.post(
          Uri.parse("http://10.0.2.2:3000/api/auth/login"),
          body: jsonEncode({"username": _usernameController.text, "password": _passwordController.text}),
          headers: {HttpHeaders.contentTypeHeader: "application/json"}
        );

        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setStringList('user', [data['payload']['username'] ?? "", data['payload']['tel'] ?? ""]);
          await prefs.setString('token', data['accessToken']);

          if (mounted) {
            Navigator.pushReplacement(
              context, 
              MaterialPageRoute(
                builder: (context) => const ShowProducts(),
                settings: RouteSettings(arguments: {'name': data['payload']['username'], 'token': data['accessToken']}),
              ),
            );
          }
        } else {
          _showError("Invalid username or password");
        }
      } catch (e) {
        _showError("Connection failed");
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String m) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(m), behavior: SnackBarBehavior.floating, backgroundColor: Colors.redAccent)
  );
}