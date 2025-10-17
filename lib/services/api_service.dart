import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact.dart';
import '../models/user.dart';

// ❗️❗️ **สำคัญ**:
// - ใช้ 'http://10.0.2.2:5000' สำหรับ Android Emulator
// - ใช้ 'http://localhost:5000' สำหรับ iOS Simulator/Web
const String _baseUrl = "http://10.0.2.2:3000/api";

class ApiService {
  // ฟังก์ชันสำหรับ Login
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body); // คืนค่า { token, user }
    }
    return null;
  }

  Future<User?> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );
    if (response.statusCode == 201) {
      return User.fromJson(json.decode(response.body));
    }
    return null;
  }

  // ทุกฟังก์ชันด้านล่างต้องใช้ token
  Future<List<Contact>> getContacts(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/contacts'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Contact.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load contacts');
    }
  }

  Future<void> addContact(Contact contact, String token) async {
    await http.post(
      Uri.parse('$_baseUrl/contacts'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(contact.toJson()),
    );
  }

  Future<void> updateContact(String id, Contact contact, String token) async {
    await http.put(
      Uri.parse('$_baseUrl/contacts/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(contact.toJson()),
    );
  }

  Future<void> deleteContact(String id, String token) async {
    await http.delete(
      Uri.parse('$_baseUrl/contacts/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }
  
}