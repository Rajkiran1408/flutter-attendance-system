import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/cred_box_widget.dart';
import '../../widgets/custom_input.dart';

class CreateStaffScreen extends StatefulWidget {
  const CreateStaffScreen({super.key});

  @override
  State<CreateStaffScreen> createState() => _CreateStaffScreenState();
}

class _CreateStaffScreenState extends State<CreateStaffScreen> {
  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  bool _loading = false;
  Map<String, String>? _cred;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final name = _nameCtrl.text.trim();
    final staffId = _idCtrl.text.trim();

    if (name.isEmpty || staffId.isEmpty) {
      _showToast('All fields are required', isError: true);
      return;
    }

    setState(() => _loading = true);

    final resp = await ApiClient.post('/create-staff/', {
      'staff_name': name,
      'staff_id': staffId,
    });

    setState(() => _loading = false);

    if (resp.success && resp.data != null) {
      final data = resp.data;
      setState(() {
        _cred = {
          'username': data['username'] ?? '',
          'password': data['password'] ?? '',
          'message': data['message'] ?? 'Staff created successfully',
        };
        _nameCtrl.clear();
        _idCtrl.clear();
      });
      _showToast('Staff created successfully');
    } else {
      _showToast(resp.message ?? 'Failed to create staff', isError: true);
    }
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: '/admin/create-staff',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Create Staff', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Create a new staff account', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 800;
              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildFormCard()),
                        const SizedBox(width: 24),
                        Expanded(child: _buildHelpCard()),
                      ],
                    )
                  : Column(
                      children: [
                        _buildFormCard(),
                        const SizedBox(height: 24),
                        _buildHelpCard(),
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15201E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C403E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(label: 'Full Name', placeholder: 'e.g. Dr. Meena S', controller: _nameCtrl),
          const SizedBox(height: 16),
          CustomTextField(label: 'Staff ID', placeholder: 'e.g. STF2024001', controller: _idCtrl),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Create Staff',
            onPressed: _handleSubmit,
            loading: _loading,
            width: double.infinity,
          ),
          if (_cred != null)
            CredBoxWidget(
              username: _cred!['username']!,
              password: _cred!['password']!,
              message: _cred!['message'],
            ),
        ],
      ),
    );
  }

  Widget _buildHelpCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15201E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C403E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.info_outline, color: Color(0xFF4F6F6C), size: 18),
              SizedBox(width: 8),
              Text('How it works', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 16),
          const Text("Enter the staff member's name and unique Staff ID.", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 10),
          const Text("Credentials are auto-generated and can be shared securely from the result box.", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
        ],
      ),
    );
  }
}
