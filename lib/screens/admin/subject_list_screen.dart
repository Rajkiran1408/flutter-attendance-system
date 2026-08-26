import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/custom_input.dart';
import '../../widgets/empty_state_widget.dart';

class SubjectListScreen extends StatefulWidget {
  const SubjectListScreen({super.key});

  @override
  State<SubjectListScreen> createState() => _SubjectListScreenState();
}

class _SubjectListScreenState extends State<SubjectListScreen> {
  final _classFilterCtrl = TextEditingController();
  List<Map<String, dynamic>>? _subjects;
  bool _loading = false;

  // Edit dialog state
  Map<String, dynamic>? _editingSubject;
  final _editCodeCtrl = TextEditingController();
  final _editNameCtrl = TextEditingController();
  final _editClassCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  @override
  void dispose() {
    _classFilterCtrl.dispose();
    _editCodeCtrl.dispose();
    _editNameCtrl.dispose();
    _editClassCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    setState(() => _loading = true);
    final cls = _classFilterCtrl.text.trim();
    final url = cls.isNotEmpty
        ? '/subject-list/?class_name=${Uri.encodeComponent(cls)}'
        : '/subject-list/';

    final resp = await ApiClient.get(url);
    setState(() => _loading = false);

    if (resp.success && resp.data != null && resp.data['subjects'] is List) {
      setState(() {
        _subjects = List<Map<String, dynamic>>.from(resp.data['subjects']);
      });
    } else {
      _showToast(resp.message ?? 'Failed to load subjects', isError: true);
    }
  }

  void _openEditDialog(Map<String, dynamic> subject) {
    _editingSubject = subject;
    _editCodeCtrl.text = subject['subject_code'] ?? '';
    _editNameCtrl.text = subject['subject_name'] ?? '';
    _editClassCtrl.text = subject['class_name'] ?? '';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF15201E),
              title: const Text('Edit Subject', style: TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(label: 'Subject Code', controller: _editCodeCtrl),
                      const SizedBox(height: 12),
                      CustomTextField(label: 'Subject Name', controller: _editNameCtrl),
                      const SizedBox(height: 12),
                      CustomTextField(label: 'Class Name', controller: _editClassCtrl),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Color(0xFF94A3B8))),
                ),
                CustomButton(
                  label: 'Save Changes',
                  loading: _saving,
                  onPressed: () async {
                    setModalState(() => _saving = true);
                    await _saveSubject();
                    setModalState(() => _saving = false);
                    if (mounted && ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveSubject() async {
    if (_editingSubject == null) return;
    final code = _editCodeCtrl.text.trim();
    final name = _editNameCtrl.text.trim();
    final cls = _editClassCtrl.text.trim();

    if (code.isEmpty || name.isEmpty || cls.isEmpty) {
      _showToast('All fields are required', isError: true);
      return;
    }

    final resp = await ApiClient.put('/update-subject/', {
      'id': _editingSubject!['id'],
      'subject_code': code,
      'subject_name': name,
      'class_name': cls,
    });

    if (resp.success) {
      _showToast('Subject updated successfully');
      _loadSubjects();
    } else {
      _showToast(resp.message ?? 'Update failed', isError: true);
    }
  }

  Future<void> _deleteSubject(int id, String code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15201E),
        title: const Text('Confirm Delete', style: TextStyle(color: Colors.white)),
        content: Text('Delete subject $code?', style: const TextStyle(color: Color(0xFF94A3B8))),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Color(0xFFDC2626))),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final resp = await ApiClient.delete('/delete-subject/', {'id': id});
    if (resp.success) {
      _showToast('Subject deleted');
      _loadSubjects();
    } else {
      _showToast(resp.message ?? 'Delete failed', isError: true);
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
      currentRoute: '/admin/subjects',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Subject List', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Search, edit and delete subjects', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          const SizedBox(height: 24),

          // Filter
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF15201E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF2C403E)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Filter by Class (optional)',
                    placeholder: 'e.g. II IT A — leave empty for all',
                    controller: _classFilterCtrl,
                  ),
                ),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: CustomButton(
                    label: 'Search',
                    icon: Icons.search,
                    onPressed: _loadSubjects,
                    loading: _loading,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: Color(0xFF4F6F6C))))
          else if (_subjects != null && _subjects!.isEmpty)
            const EmptyStateWidget(
              message: 'No subjects found.',
              sub: 'Try a different class name or clear the filter.',
            )
          else if (_subjects != null)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF15201E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2C403E)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('#', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Code', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Subject Name', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Class', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Actions', style: TextStyle(color: Color(0xFF94A3B8)))),
                  ],
                  rows: List.generate(_subjects!.length, (index) {
                    final s = _subjects![index];
                    return DataRow(
                      cells: [
                        DataCell(Text('${index + 1}', style: const TextStyle(color: Color(0xFF64748B)))),
                        DataCell(Text(s['subject_code'] ?? '', style: const TextStyle(fontFamily: 'monospace', color: Colors.white))),
                        DataCell(Text(s['subject_name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                        DataCell(Text(s['class_name'] ?? '', style: const TextStyle(color: Color(0xFFCBD5E1)))),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18, color: Color(0xFF4F6F6C)),
                                onPressed: () => _openEditDialog(s),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFDC2626)),
                                onPressed: () => _deleteSubject(s['id'], s['subject_code'] ?? ''),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
