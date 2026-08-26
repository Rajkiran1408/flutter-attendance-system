import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/cred_box_widget.dart';
import '../../widgets/custom_input.dart';

class CreateStudentScreen extends StatefulWidget {
  const CreateStudentScreen({super.key});

  @override
  State<CreateStudentScreen> createState() => _CreateStudentScreenState();
}

class _CreateStudentScreenState extends State<CreateStudentScreen> {
  final _nameCtrl = TextEditingController();
  final _regCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  String? _selectedBatch;

  List<Map<String, dynamic>> _batches = [];
  bool _loading = false;
  Map<String, String>? _cred;

  @override
  void initState() {
    super.initState();
    _fetchBatches();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _regCtrl.dispose();
    _classCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchBatches() async {
    final resp = await ApiClient.get('/batches/');
    if (resp.success && resp.data is List) {
      if (mounted) {
        setState(() {
          _batches = List<Map<String, dynamic>>.from(resp.data);
        });
      }
    }
  }

  Future<void> _handleSubmit() async {
    final name = _nameCtrl.text.trim();
    final reg = _regCtrl.text.trim();
    final cls = _classCtrl.text.trim();

    if (name.isEmpty || reg.isEmpty || cls.isEmpty || _selectedBatch == null) {
      _showToast('All fields are required', isError: true);
      return;
    }

    setState(() => _loading = true);

    final resp = await ApiClient.post('/create-student/', {
      'student_name': name,
      'register_no': reg,
      'class_name': cls,
      'batch': _selectedBatch,
    });

    setState(() => _loading = false);

    if (resp.success && resp.data != null) {
      final data = resp.data;
      setState(() {
        _cred = {
          'username': data['username'] ?? '',
          'password': data['password'] ?? '',
          'message': data['message'] ?? 'Student created successfully',
        };
        _nameCtrl.clear();
        _regCtrl.clear();
        _classCtrl.clear();
        _selectedBatch = null;
      });
      _showToast('Student created successfully');
    } else {
      _showToast(resp.message ?? 'Failed to create student', isError: true);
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
      currentRoute: '/admin/create-student',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Create Student', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Create a new student account', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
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
          CustomTextField(label: 'Full Name', placeholder: 'e.g. Rajesh Kumar', controller: _nameCtrl),
          const SizedBox(height: 16),
          CustomTextField(label: 'Register No.', placeholder: 'e.g. 21CS001', controller: _regCtrl),
          const SizedBox(height: 16),
          CustomTextField(label: 'Class Name', placeholder: 'e.g. II IT A', controller: _classCtrl),
          const SizedBox(height: 16),
          CustomDropdown<String>(
            label: 'Batch',
            value: _selectedBatch,
            hintText: 'Select a batch',
            items: _batches.map((b) {
              return DropdownMenuItem<String>(
                value: b['id'].toString(),
                child: Text(b['name'].toString()),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedBatch = val),
          ),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Create Student',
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
          const Text("Fill in the student's details and click Create Student.", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 10),
          const Text("The system auto-generates a unique username and secure password for the student to log in.", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 10),
          const Text("Share the credentials with the student securely. They can be copied directly from the result box.", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
        ],
      ),
    );
  }
}
