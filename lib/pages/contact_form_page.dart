import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/contact.dart';
import '../services/api_service.dart';
import '../widgets/custom_widgets.dart';

class ContactFormPage extends StatefulWidget {
  final Contact? contact;
  const ContactFormPage({super.key, this.contact});

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  final _storage = const FlutterSecureStorage();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.contact?.name ?? '');
    _phoneCtrl = TextEditingController(text: widget.contact?.phone ?? '');
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final token = await _storage.read(key: 'jwt_token');
      if (token == null) return;

      final contact = Contact(name: _nameCtrl.text, phone: _phoneCtrl.text);
      
      try {
        if (widget.contact == null) {
          await _api.addContact(contact, token);
        } else {
          await _api.updateContact(widget.contact!.id!, contact, token);
        }
        if (mounted) Navigator.pop(context);
      } catch (e) {
        // Handle error
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.contact == null ? "Add Contact" : "Edit Contact")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              CustomTextField(
                controller: _nameCtrl,
                labelText: "Name",
                prefixIcon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? "Please enter a name" : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneCtrl,
                labelText: "Phone Number",
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? "Please enter a phone number" : null,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: 'Save Contact',
                onPressed: _save,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}