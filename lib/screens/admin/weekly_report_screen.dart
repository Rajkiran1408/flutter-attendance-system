import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../api/api_client.dart';
import '../../utils/download_helper.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/custom_input.dart';

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  final _classCtrl = TextEditingController();
  String? _selectedBatch;
  final _startDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();

  List<Map<String, dynamic>> _batches = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchBatches();
  }

  @override
  void dispose() {
    _classCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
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

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4F6F6C),
              surface: Color(0xFF15201E),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _downloadReport() async {
    final cls = _classCtrl.text.trim();
    final start = _startDateCtrl.text.trim();
    final end = _endDateCtrl.text.trim();

    if (cls.isEmpty || _selectedBatch == null || start.isEmpty || end.isEmpty) {
      _showToast('All fields are required', isError: true);
      return;
    }
    if (start.compareTo(end) > 0) {
      _showToast('Start date must be before end date', isError: true);
      return;
    }

    setState(() => _loading = true);

    final query = 'class_name=${Uri.encodeComponent(cls)}&batch=${Uri.encodeComponent(_selectedBatch!)}&start_date=$start&end_date=$end';
    final endpoint = '/weekly-report/excel/?$query';

    final resp = await ApiClient.getBytes(endpoint);

    if (resp.success && resp.data != null) {
      final List<int> bytes = resp.data is List<int> ? resp.data as List<int> : List<int>.from(resp.data);
      final fileName = 'Weekly_Report_${cls.replaceAll(' ', '_')}_$start.xlsx';
      await downloadFile(bytes, fileName);
      _showToast('Weekly report downloaded successfully!');
    } else {
      _showToast(resp.message ?? 'Failed to download weekly report', isError: true);
    }

    setState(() => _loading = false);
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
      currentRoute: '/admin/report',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weekly Report', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Download weekly attendance in Excel format', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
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
          CustomTextField(label: 'Class Name', placeholder: 'e.g. III IT B', controller: _classCtrl),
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
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Start Date',
            placeholder: 'YYYY-MM-DD',
            controller: _startDateCtrl,
            readOnly: true,
            onTap: () => _pickDate(_startDateCtrl),
            suffixIcon: const Icon(Icons.calendar_today, size: 18, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'End Date',
            placeholder: 'YYYY-MM-DD',
            controller: _endDateCtrl,
            readOnly: true,
            onTap: () => _pickDate(_endDateCtrl),
            suffixIcon: const Icon(Icons.calendar_today, size: 18, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Download Excel Report',
            icon: Icons.download,
            onPressed: _downloadReport,
            loading: _loading,
            variant: ButtonVariant.success,
            width: double.infinity,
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
              Text('Report limits', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 16),
          const Text('The report checks every period across the selected date range.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 10),
          const Text('Template supports up to 6 dates and 71 students. Requests exceeding these limits return an error.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          const SizedBox(height: 10),
          const Text('Unmarked periods are shown as N/C. Sessions that exist but the student has no record show as M.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
        ],
      ),
    );
  }
}
