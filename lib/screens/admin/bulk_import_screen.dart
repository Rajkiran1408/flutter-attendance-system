import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/custom_input.dart';

class BulkImportScreen extends StatefulWidget {
  const BulkImportScreen({super.key});

  @override
  State<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends State<BulkImportScreen> {
  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: '/admin/bulk-import',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bulk Import', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Import multiple records from a spreadsheet or PDF', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 800;
              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Expanded(child: ImportCardWidget(type: 'student', label: 'Student')),
                        SizedBox(width: 24),
                        Expanded(child: ImportCardWidget(type: 'staff', label: 'Staff')),
                      ],
                    )
                  : Column(
                      children: const [
                        ImportCardWidget(type: 'student', label: 'Student'),
                        SizedBox(height: 24),
                        ImportCardWidget(type: 'staff', label: 'Staff'),
                      ],
                    );
            },
          ),
          const SizedBox(height: 24),

          // Supported columns guide
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF15201E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF2C403E)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Supported column names', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(height: 8),
                Text(
                  'Students: Register No, Student Name, Class Name, Batch.\nStaff: Staff Name / Teacher Name / Faculty Name · Staff ID / Employee ID.\nColumn headers are detected automatically using fuzzy matching — minor spelling variations are handled.',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ImportCardWidget extends StatefulWidget {
  final String type; // 'student' or 'staff'
  final String label;

  const ImportCardWidget({
    super.key,
    required this.type,
    required this.label,
  });

  @override
  State<ImportCardWidget> createState() => _ImportCardWidgetState();
}

class _ImportCardWidgetState extends State<ImportCardWidget> {
  PlatformFile? _selectedFile;
  bool _loading = false;
  Map<String, dynamic>? _result;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'csv', 'pdf'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _selectedFile = result.files.first);
    }
  }

  Future<void> _upload() async {
    if (_selectedFile == null || _selectedFile!.path == null) {
      _showToast('Choose a ${widget.label} file first', isError: true);
      return;
    }

    setState(() => _loading = true);

    final endpoint = widget.type == 'student' ? '/students/bulk-upload/' : '/staff/bulk-upload/';
    final resp = await ApiClient.uploadFile(endpoint, _selectedFile!.path!);

    setState(() => _loading = false);

    if (resp.success && resp.data != null) {
      setState(() => _result = Map<String, dynamic>.from(resp.data));
      _showToast('${widget.label} import completed');
    } else {
      _showToast(resp.message ?? 'Import failed', isError: true);
    }
  }

  Future<void> _downloadResult() async {
    final token = _result?['download_token'];
    if (token == null) {
      _showToast('No download token available', isError: true);
      return;
    }

    final ep = widget.type == 'student'
        ? '/students/bulk-upload/download/$token/'
        : '/staff/bulk-upload/download/$token/';

    final url = '${ApiClient.baseUrl}$ep';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      _showToast('Downloading result...');
    } else {
      _showToast('Could not open download link', isError: true);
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
            children: [
              CircleAvatar(
                backgroundColor: widget.type == 'student' ? const Color(0xFF3B82F6) : const Color(0xFFD97706),
                radius: 18,
                child: Text(
                  widget.type == 'student' ? 'ST' : 'SF',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${widget.label} Import', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const Text('XLSX · CSV · PDF supported', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Dropzone / File Picker Button
          InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1B19),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2C403E), width: 1.5),
              ),
              child: Column(
                children: [
                  const Icon(Icons.cloud_upload_outlined, size: 32, color: Color(0xFF4F6F6C)),
                  const SizedBox(height: 8),
                  Text(
                    _selectedFile != null ? _selectedFile!.name : 'Choose ${widget.label} file',
                    style: const TextStyle(color: Color(0xFFF1F5F9), fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: 'Upload ${widget.label}s',
                  onPressed: _upload,
                  loading: _loading,
                ),
              ),
              if (_result?['download_token'] != null) ...[
                const SizedBox(width: 8),
                CustomButton(
                  label: '',
                  icon: Icons.download,
                  variant: ButtonVariant.outline,
                  onPressed: _downloadResult,
                ),
              ],
            ],
          ),

          if (_result != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1B19),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2C403E)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_result!['source_file'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statItem('${_result!['created_count'] ?? 0}', 'Created', const Color(0xFF16A34A)),
                      _statItem('${_result!['ignored_count'] ?? 0}', 'Ignored', const Color(0xFFD97706)),
                      _statItem('${_result!['failed_count'] ?? 0}', 'Failed', const Color(0xFFDC2626)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statItem(String count, String label, Color color) {
    return Column(
      children: [
        Text(count, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
      ],
    );
  }
}
