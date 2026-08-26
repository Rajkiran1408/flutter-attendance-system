import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/custom_input.dart';
import '../../widgets/empty_state_widget.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  List<Map<String, dynamic>> _staff = [];
  bool _loading = true;

  // Edit dialog state
  Map<String, dynamic>? _editingStaff;
  final _editNameCtrl = TextEditingController();
  final _editIdCtrl = TextEditingController();
  final _editPasswordCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  @override
  void dispose() {
    _editNameCtrl.dispose();
    _editIdCtrl.dispose();
    _editPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStaff() async {
    setState(() => _loading = true);
    final resp = await ApiClient.get('/staff-list/');
    setState(() => _loading = false);

    if (resp.success && resp.data != null && resp.data['staff'] is List) {
      setState(() {
        _staff = List<Map<String, dynamic>>.from(resp.data['staff']);
      });
    } else {
      _showToast(resp.message ?? 'Failed to load staff', isError: true);
    }
  }

  void _openEditDialog(Map<String, dynamic> staff) {
    _editingStaff = staff;
    _editNameCtrl.text = staff['staff_name'] ?? '';
    _editIdCtrl.text = staff['staff_id'] ?? '';
    _editPasswordCtrl.clear();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF15201E),
              title: const Text('Edit Staff Member', style: TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(label: 'Staff Name', controller: _editNameCtrl),
                      const SizedBox(height: 12),
                      CustomTextField(label: 'Staff ID', controller: _editIdCtrl),
                      const SizedBox(height: 12),
                      CustomTextField(
                        label: 'New Password',
                        placeholder: 'Leave blank to keep current password',
                        controller: _editPasswordCtrl,
                        obscureText: true,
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
                    await _saveStaff();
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

  Future<void> _saveStaff() async {
    if (_editingStaff == null) return;
    final name = _editNameCtrl.text.trim();
    final staffId = _editIdCtrl.text.trim();
    final password = _editPasswordCtrl.text.trim();

    if (name.isEmpty || staffId.isEmpty) {
      _showToast('Name and Staff ID are required', isError: true);
      return;
    }

    final body = <String, dynamic>{
      'id': _editingStaff!['id'],
      'staff_name': name,
      'staff_id': staffId,
    };
    if (password.isNotEmpty) {
      body['password'] = password;
    }

    final resp = await ApiClient.put('/update-staff/', body);

    if (resp.success) {
      _showToast('Staff updated successfully');
      _loadStaff();
    } else {
      _showToast(resp.message ?? 'Update failed', isError: true);
    }
  }

  Future<void> _deleteStaff(int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15201E),
        title: const Text('Confirm Delete', style: TextStyle(color: Colors.white)),
        content: Text('Delete $name and their login account?', style: const TextStyle(color: Color(0xFF94A3B8))),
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

    final resp = await ApiClient.delete('/delete-staff/', {'id': id});
    if (resp.success) {
      _showToast('Staff deleted');
      _loadStaff();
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
      currentRoute: '/admin/staff',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Staff List', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Manage staff accounts', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
                ],
              ),
              CustomButton(
                label: 'Refresh',
                icon: Icons.refresh,
                variant: ButtonVariant.outline,
                onPressed: _loadStaff,
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: Color(0xFF4F6F6C))))
          else if (_staff.isEmpty)
            const EmptyStateWidget(message: 'No staff members found.')
          else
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
                    DataColumn(label: Text('Staff ID', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Staff Name', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Username', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Actions', style: TextStyle(color: Color(0xFF94A3B8)))),
                  ],
                  rows: List.generate(_staff.length, (index) {
                    final s = _staff[index];
                    return DataRow(
                      cells: [
                        DataCell(Text('${index + 1}', style: const TextStyle(color: Color(0xFF64748B)))),
                        DataCell(Text(s['staff_id'] ?? '', style: const TextStyle(fontFamily: 'monospace', color: Colors.white))),
                        DataCell(Text(s['staff_name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                        DataCell(Text(s['username'] ?? '', style: const TextStyle(color: Color(0xFFCBD5E1)))),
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
                                onPressed: () => _deleteStaff(s['id'], s['staff_name'] ?? 'Staff'),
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
