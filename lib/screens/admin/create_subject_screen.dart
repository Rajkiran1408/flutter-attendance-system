import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/custom_input.dart';

class CreateSubjectScreen extends StatefulWidget {
  const CreateSubjectScreen({super.key});

  @override
  State<CreateSubjectScreen> createState() => _CreateSubjectScreenState();
}

class _CreateSubjectScreenState extends State<CreateSubjectScreen> {
  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  bool _loading = false;
  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _classCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final code = _codeCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final cls = _classCtrl.text.trim();

    if (code.isEmpty || name.isEmpty || cls.isEmpty) {
      _showToast('All fields are required', isError: true);
      return;
    }

    setState(() => _loading = true);

    final resp = await ApiClient.post('/create-subject/', {
      'subject_code': code,
      'subject_name': name,
      'class_name': cls,
    });

    setState(() => _loading = false);

    if (resp.success && resp.data != null) {
      final data = resp.data;
      setState(() {
        _result = data['subject'];
        _codeCtrl.clear();
        _nameCtrl.clear();
        _classCtrl.clear();
      });
      _showToast('Subject created successfully');
    } else {
      _showToast(resp.message ?? 'Failed to create subject', isError: true);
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
      currentRoute: '/admin/create-subject',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Create Subject', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Add a subject to a class', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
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
          CustomTextField(label: 'Subject Code', placeholder: 'e.g. CS301', controller: _codeCtrl),
          const SizedBox(height: 16),
          CustomTextField(label: 'Subject Name', placeholder: 'e.g. Database Systems', controller: _nameCtrl),
          const SizedBox(height: 16),
          CustomTextField(label: 'Class Name', placeholder: 'e.g. II IT A', controller: _classCtrl),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Create Subject',
            onPressed: _handleSubmit,
            loading: _loading,
            width: double.infinity,
          ),
          if (_result != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1B19),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF16A34A).withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_result!['subject_code']} · ${_result!['subject_name']} · ${_result!['class_name']}',
                      style: const TextStyle(color: Color(0xFFF1F5F9), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
              Text('Class subjects', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Subjects are grouped by class name. Staff select a class in their dashboard to see its subjects.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 10),
          const Text('Use the same class name format consistently — e.g. II IT A.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
        ],
      ),
    );
  }
}
