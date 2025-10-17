import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/contact.dart';
import '../services/api_service.dart';
import 'contact_form_page.dart';
import 'login_page.dart';

class ContactListPage extends StatefulWidget {
  const ContactListPage({super.key});

  @override
  State<ContactListPage> createState() => _ContactListPageState();
}

class _ContactListPageState extends State<ContactListPage> {
  final ApiService _api = ApiService();
  final _storage = const FlutterSecureStorage();
  final _searchController = TextEditingController();

  List<Contact> _allContacts = [];
  List<Contact> _filteredContacts = [];
  String? _userName;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _searchController.addListener(_filterContacts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- Logic Functions ---

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final token = await _storage.read(key: 'jwt_token');
      final name = await _storage.read(key: 'user_name');
      if (token == null) throw Exception('Authentication failed!');

      final contacts = await _api.getContacts(token);
      
      // --- ⬇️ จัดเรียงรายชื่อตามตัวอักษร ⬇️ ---
      contacts.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      setState(() {
        _userName = name;
        _allContacts = contacts;
        _filteredContacts = contacts;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredContacts = _allContacts.where((contact) {
        return contact.name.toLowerCase().contains(query) ||
            contact.phone.contains(query);
      }).toList();
    });
  }

  Future<void> _deleteContact(String id) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) return;
    await _api.deleteContact(id, token);
    _loadInitialData();
  }

  Future<void> _logout() async {
    await _storage.deleteAll();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (Route<dynamic> route) => false,
      );
    }
  }

  // --- UI Build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_userName != null ? 'Welcome, $_userName!' : 'My Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadInitialData,
        child: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ContactFormPage()),
          );
          _loadInitialData();
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // --- UI Helper Widgets ---

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search contacts...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[200],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error.isNotEmpty) {
      return Center(child: Text("Error: $_error"));
    }
    if (_allContacts.isEmpty) {
      return _buildEmptyState();
    }
    if (_filteredContacts.isEmpty) {
      return const Center(child: Text("No contacts match your search."));
    }
    // --- ⬇️ เรียกใช้ Widget สร้างลิสต์แบบกลุ่ม ⬇️ ---
    return _buildGroupedContactList(_filteredContacts);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'Your contact list is empty.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the "+" button to add a new contact.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // --- ⬇️ Widget ใหม่สำหรับสร้างลิสต์แบบกลุ่ม A-Z ⬇️ ---
  Widget _buildGroupedContactList(List<Contact> contacts) {
    // 1. จัดกลุ่มรายชื่อลงใน Map
    Map<String, List<Contact>> groupedContacts = {};
    for (var contact in contacts) {
      String firstLetter = contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '#';
      if (groupedContacts[firstLetter] == null) {
        groupedContacts[firstLetter] = [];
      }
      groupedContacts[firstLetter]!.add(contact);
    }

    // 2. สร้างรายการ Widget แบบเรียงลำดับ (Header, Contact, Header, Contact, ...)
    List<dynamic> items = [];
    groupedContacts.keys.toList()..sort();
    for (String key in groupedContacts.keys) {
      items.add(key); // เพิ่ม Header (ตัวอักษร)
      items.addAll(groupedContacts[key]!); // เพิ่มรายชื่อในกลุ่มนั้น
    }

    // 3. สร้าง ListView จากรายการ Widget
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80), // เว้นที่ให้ปุ่ม Floating Action Button
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is String) {
          // ถ้าเป็น String ให้สร้างเป็น Header
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Text(
              item,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColorDark,
              ),
            ),
          );
        } else if (item is Contact) {
          // ถ้าเป็น Contact ให้สร้างเป็น Card รายชื่อ
          return _buildContactListItem(item);
        }
        return const SizedBox.shrink();
      },
    );
  }

  // --- ⬇️ Widget ใหม่สำหรับสร้าง Card รายชื่อ ⬇️ ---
  Widget _buildContactListItem(Contact contact) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
          child: Text(
            contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        title: Text(contact.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(contact.phone, style: TextStyle(color: Colors.grey[600])),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit_outlined, color: Colors.blue[600]),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ContactFormPage(contact: contact)),
                );
                _loadInitialData();
              },
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red[600]),
              onPressed: () => _deleteContact(contact.id!),
            ),
          ],
        ),
      ),
    );
  }
}