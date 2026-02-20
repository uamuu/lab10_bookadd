import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lab10_bookadd/models/BookModel.dart'; 
import 'package:shared_preferences/shared_preferences.dart';

class ShowProducts extends StatefulWidget {
  const ShowProducts({super.key});

  @override
  State<ShowProducts> createState() => _ShowProductsState();
}

class _ShowProductsState extends State<ShowProducts> {
  List<BookModel>? books;
  bool isLoading = true; 
  String? userName;

  @override
  void initState() {
    super.initState();
    _loadUser(); 
    getList();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getStringList('user');
    if (userData != null && userData.isNotEmpty) {
      setState(() => userName = userData[0]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // พื้นหลังไล่สีอ่อนๆ ให้เข้ากับหน้า Login
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: const Text("ITM BOOK STORE", 
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(), // ส่วนหัวต้อนรับแบบใหม่
          Expanded(
            child: isLoading
                ? _buildLoadingState()
                : RefreshIndicator(
                    onRefresh: getList,
                    color: const Color(0xFF4A90E2),
                    child: books == null || books!.isEmpty
                        ? _buildEmptyState() 
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                            itemCount: books!.length,
                            itemBuilder: (context, index) => _buildModernBookCard(books![index]),
                          ),
                  ),
          ),
        ],
      ),
      // ปุ่มเพิ่มหนังสือแบบลอยตัว (Floating Action Button)
      floatingActionButton: _buildCustomFAB(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hello,", style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
              Text(userName ?? "Guest User", 
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, color: Color(0xFF2C3E50))),
            ],
          ),
          const Spacer(),
          // สถานะจำนวนหนังสือปัจจุบัน
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF4A90E2).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "${books?.length ?? 0} Books",
              style: const TextStyle(color: Color(0xFF4A90E2), fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildModernBookCard(BookModel book) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {}, // สำหรับดูรายละเอียดในอนาคต
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // ไอคอนหนังสือพร้อมพื้นหลังสไตล์พาสเทล
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F7FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: Color(0xFF4A90E2), size: 30),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF2C3E50)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text("Author: ${book.author}", 
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text("Published: ${book.publishedYear}", 
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ),
                  // ปุ่มลบหนังสือสไตล์ Minimal
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                    ),
                    onPressed: () => _confirmDelete(book.id),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomFAB() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90E2).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add-book').then((_) => getList()),
        backgroundColor: const Color(0xFF4A90E2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text("ADD NEW BOOK", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8)),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator(strokeWidth: 3));
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Icon(Icons.auto_stories_outlined, size: 100, color: Colors.grey.shade300),
          const SizedBox(height: 24),
          Text("No Books Found", style: TextStyle(color: Colors.grey.shade400, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text("Pull down to refresh or add a new one", style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }

  // ฟังก์ชัน getList และการลบใช้ตามเดิมที่แก้ไขเรื่อง payload แล้ว
  Future<void> getList() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";
      var response = await http.get(
        Uri.parse("http://10.0.2.2:3000/api/books"),
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final dynamic data = jsonResponse['payload']; // แก้จุดนี้ตามเดิมเพื่อดึง List

        if (data is List) {
          setState(() {
            books = data.map((item) => BookModel.fromJson(item)).toList();
            isLoading = false;
          });
        }
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error: $e");
    }
  }

  Future<void> _confirmDelete(int? id) async {
    if (id == null) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Delete Book?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("This action cannot be undone. Are you sure?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteBook(id); 
            }, 
            child: const Text("DELETE", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );
  }

  Future<void> _deleteBook(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    var response = await http.delete(
      Uri.parse("http://10.0.2.2:3000/api/books/$id"),
      headers: {HttpHeaders.authorizationHeader: 'Bearer $token'},
    );
    if (response.statusCode == 200) getList();
  }
}