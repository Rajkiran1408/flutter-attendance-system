import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/custom_input.dart';
import '../../widgets/empty_state_widget.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final _classCtrl = TextEditingController();
  String? _selectedBatch;

  List<Map<String, dynamic>> _batches = [];
  List<Map<String, dynamic>>? _students;
  bool _loading = false;

  // Edit dialog state
  Map<String, dynamic>? _editingStudent;
  final _editNameCtrl = TextEditingController();
  final _editRegCtrl = TextEditingController();
  final _editClassCtrl = TextEditingController();
  String? _editBatch;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fetchBatches();
  }

  @override
  void dispose() {
    _classCtrl.dispose();
    _editNameCtrl.dispose();
    _editRegCtrl.dispose();
    _editClassCtrl.dispose();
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

  Future<void> _search() async {
    final cls = _classCtrl.text.trim();
    if (cls.isEmpty || _selectedBatch == null) {
      _showToast('Class name and batch are required', isError: true);
      return;
    }

    setState(() => _loading = true);

    final endpoint = '/student-list/?class_name=${Uri.encodeComponent(cls)}&batch=${Uri.encodeComponent(_selectedBatch!)}';
    final resp = await ApiClient.get(endpoint);

    setState(() => _loading = false);

    if (resp.success && resp.data != null && resp.data['students'] is List) {
      setState(() {
        _students = List<Map<String, dynamic>>.from(resp.data['students']);
      });
    } else {
      _showToast(resp.message ?? 'Failed to load students', isError: true);
    }
  }

  void _openEditDialog(Map<String, dynamic> student) {
    _editingStudent = student;
    _editNameCtrl.text = student['student_name'] ?? '';
    _editRegCtrl.text = student['register_no'] ?? '';
    _editClassCtrl.text = student['class_name'] ?? '';
    _editBatch = student['batch_id']?.toString() ?? student['batch']?.toString();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF15201E),
              title: const Text('Edit Student', style: TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(label: 'Student Name', controller: _editNameCtrl),
                      const SizedBox(height: 12),
                      CustomTextField(label: 'Register No.', controller: _editRegCtrl),
                      const SizedBox(height: 12),
                      CustomTextField(label: 'Class Name', controller: _editClassCtrl),
                      const SizedBox(height: 12),
                      CustomDropdown<String>(
                        label: 'Batch',
                        value: _editBatch,
                        items: _batches.map((b) {
                          return DropdownMenuItem<String>(
                            value: b['id'].toString(),
                            child: Text(b['name'].toString()),
                          );
                        }).toList(),
                        onChanged: (val) => setModalState(() => _editBatch = val),
                      ),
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
                    await _saveStudent();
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

  Future<void> _saveStudent() async {
    if (_editingStudent == null) return;
    final name = _editNameCtrl.text.trim();
    final reg = _editRegCtrl.text.trim();
    final cls = _editClassCtrl.text.trim();

    if (name.isEmpty || reg.isEmpty || cls.isEmpty || _editBatch == null) {
      _showToast('All fields are required', isError: true);
      return;
    }

    final resp = await ApiClient.put('/update-student/', {
      'id': _editingStudent!['id'],
      'student_name': name,
      'register_no': reg,
      'class_name': cls,
      'batch': _editBatch,
    });

    if (resp.success) {
      _showToast('Student updated successfully');
      _search();
    } else {
      _showToast(resp.message ?? 'Update failed', isError: true);
    }
  }

  Future<void> _deleteStudent(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15201E),
        title: const Text('Confirm Delete', style: TextStyle(color: Colors.white)),
        content: const Text('Delete this student and their login account?', style: TextStyle(color: Color(0xFF94A3B8))),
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

    final resp = await ApiClient.delete('/delete-student/', {'id': id});
    if (resp.success) {
      _showToast('Student deleted');
      _search();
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
      currentRoute: '/admin/students',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Student List', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Search and manage student accounts', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          const SizedBox(height: 24),

          // Filter card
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
                    label: 'Class Name',
                    placeholder: 'e.g. II IT A',
                    controller: _classCtrl,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomDropdown<String>(
                    label: 'Batch',
                    value: _selectedBatch,
                    hintText: 'Select batch',
                    items: _batches.map((b) {
                      return DropdownMenuItem<String>(
                        value: b['id'].toString(),
                        child: Text(b['name'].toString()),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedBatch = val),
                  ),
                ),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: CustomButton(
                    label: 'Search',
                    icon: Icons.search,
                    onPressed: _search,
                    loading: _loading,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Results section
          if (_students == null && !_loading)
            const EmptyStateWidget(
              message: 'Enter a class name and batch to search.',
              sub: 'Results will appear here.',
            )
          else if (_students != null && _students!.isEmpty)
            const EmptyStateWidget(
              message: 'No students found.',
              sub: 'Try a different class name or batch.',
            )
          else if (_students != null)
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
                    DataColumn(label: Text('Register No.', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Student Name', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Class', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Batch', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Actions', style: TextStyle(color: Color(0xFF94A3B8)))),
                  ],
                  rows: List.generate(_students!.length, (index) {
                    final s = _students![index];
                    return DataRow(
                      cells: [
                        DataCell(Text('${index + 1}', style: const TextStyle(color: Color(0xFF64748B)))),
                        DataCell(Text(s['register_no'] ?? '', style: const TextStyle(fontFamily: 'monospace', color: Colors.white))),
                        DataCell(Text(s['student_name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                        DataCell(Text(s['class_name'] ?? '', style: const TextStyle(color: Color(0xFFCBD5E1)))),
                        DataCell(Text(s['batch'] ?? '—', style: const TextStyle(color: Color(0xFFCBD5E1)))),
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
                                onPressed: () => _deleteStudent(s['id']),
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
