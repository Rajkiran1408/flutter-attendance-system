import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/custom_input.dart';

class StartSessionScreen extends StatefulWidget {
  const StartSessionScreen({super.key});

  @override
  State<StartSessionScreen> createState() => _StartSessionScreenState();
}

class _StartSessionScreenState extends State<StartSessionScreen> {
  List<String> _classes = [];
  List<Map<String, dynamic>> _subjects = [];
  String? _selectedClass;
  String? _selectedSubjectId;

  bool _starting = false;
  bool _saving = false;

  Map<String, dynamic>? _activeSession;
  List<Map<String, dynamic>> _students = [];

  final List<List<String>> _schedule = [
    ['1', '09:00', '09:50'],
    ['2', '09:50', '10:40'],
    ['3', '10:55', '11:45'],
    ['4', '11:45', '12:35'],
    ['5', '13:20', '14:10'],
    ['6', '14:10', '15:00'],
    ['7', '15:10', '15:55'],
    ['8', '15:55', '16:40'],
  ];

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  Future<void> _fetchClasses() async {
    final resp = await ApiClient.get('/staff/classes/');
    if (resp.success && resp.data != null && resp.data['classes'] is List) {
      if (mounted) {
        setState(() {
          _classes = List<String>.from(resp.data['classes']);
        });
      }
    }
  }

  Future<void> _onClassChanged(String? cls) async {
    setState(() {
      _selectedClass = cls;
      _selectedSubjectId = null;
      _subjects = [];
    });
    if (cls == null || cls.isEmpty) return;

    final resp = await ApiClient.get('/staff/class-subjects/?class_name=${Uri.encodeComponent(cls)}');
    if (resp.success && resp.data != null && resp.data['subjects'] is List) {
      if (mounted) {
        setState(() {
          _subjects = List<Map<String, dynamic>>.from(resp.data['subjects']);
        });
      }
    }
  }

  Future<void> _startSession() async {
    if (_selectedClass == null || _selectedSubjectId == null) {
      _showToast('Select a class and subject', isError: true);
      return;
    }

    setState(() => _starting = true);

    final resp = await ApiClient.post('/staff/start-session/', {
      'class_name': _selectedClass,
      'subject_id': int.parse(_selectedSubjectId!),
    });

    setState(() => _starting = false);

    if (resp.success && resp.data != null) {
      final data = resp.data;
      setState(() {
        _activeSession = {
          'id': data['session_id'],
          'period': data['period'],
          'class_name': data['class_name'],
          'subject': data['subject'],
        };
        _students = (data['students'] as List).map((s) {
          final map = Map<String, dynamic>.from(s);
          map['status'] = 'Present';
          return map;
        }).toList();
      });
      _showToast(data['message'] ?? 'Session started');
    } else {
      _showToast(resp.message ?? 'Failed to start session', isError: true);
    }
  }

  void _toggleStatus(int studentId, String status) {
    setState(() {
      _students = _students.map((s) {
        if (s['id'] == studentId) {
          final copy = Map<String, dynamic>.from(s);
          copy['status'] = status;
          return copy;
        }
        return s;
      }).toList();
    });
  }

  void _markAll(String status) {
    setState(() {
      _students = _students.map((s) {
        final copy = Map<String, dynamic>.from(s);
        copy['status'] = status;
        return copy;
      }).toList();
    });
  }

  Future<void> _saveAttendance() async {
    if (_activeSession == null) return;

    setState(() => _saving = true);

    final payload = {
      'session_id': _activeSession!['id'],
      'attendance': _students.map((s) => {
        'student_id': s['id'],
        'status': s['status'],
      }).toList(),
    };

    final resp = await ApiClient.post('/staff/save-attendance/', payload);

    setState(() => _saving = false);

    if (resp.success) {
      _showToast('Attendance saved successfully');
      setState(() {
        _activeSession = null;
        _students = [];
        _selectedClass = null;
        _selectedSubjectId = null;
        _subjects = [];
      });
    } else {
      _showToast(resp.message ?? 'Failed to save', isError: true);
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
    final presentCount = _students.where((s) => s['status'] == 'Present').length;
    final absentCount = _students.length - presentCount;

    return AppShell(
      currentRoute: '/staff/session',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Start Session', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Mark attendance for the current period', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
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
                        Expanded(child: _buildScheduleCard()),
                      ],
                    )
                  : Column(
                      children: [
                        _buildFormCard(),
                        const SizedBox(height: 24),
                        _buildScheduleCard(),
                      ],
                    );
            },
          ),

          if (_activeSession != null) ...[
            const SizedBox(height: 24),

            // Active Session Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF15201E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF4F6F6C), width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFF16A34A),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${_activeSession!['subject']} · ${_activeSession!['class_name']} (Period ${_activeSession!['period']})',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  Text('$presentCount Present', style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                  const Text(' / ', style: TextStyle(color: Color(0xFF94A3B8))),
                  Text('$absentCount Absent', style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Toolbar
            Row(
              children: [
                CustomButton(
                  label: 'Mark All Present',
                  variant: ButtonVariant.outline,
                  onPressed: () => _markAll('Present'),
                ),
                const SizedBox(width: 12),
                CustomButton(
                  label: 'Mark All Absent',
                  variant: ButtonVariant.outline,
                  onPressed: () => _markAll('Absent'),
                ),
                const Spacer(),
                CustomButton(
                  label: 'Save Attendance',
                  icon: Icons.check,
                  variant: ButtonVariant.success,
                  loading: _saving,
                  onPressed: _saveAttendance,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Student Table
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
                    DataColumn(label: Text('Status', style: TextStyle(color: Color(0xFF94A3B8)))),
                  ],
                  rows: List.generate(_students.length, (index) {
                    final st = _students[index];
                    final isPresent = st['status'] == 'Present';

                    return DataRow(
                      cells: [
                        DataCell(Text('${index + 1}', style: const TextStyle(color: Color(0xFF64748B)))),
                        DataCell(Text(st['register_no'] ?? '', style: const TextStyle(fontFamily: 'monospace', color: Colors.white))),
                        DataCell(Text(st['student_name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isPresent ? const Color(0xFF16A34A) : const Color(0xFF1E2D2B),
                                  foregroundColor: isPresent ? Colors.white : const Color(0xFF94A3B8),
                                  elevation: 0,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
                                  ),
                                ),
                                onPressed: () => _toggleStatus(st['id'], 'Present'),
                                child: const Text('Present', style: TextStyle(fontSize: 12)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: !isPresent ? const Color(0xFFDC2626) : const Color(0xFF1E2D2B),
                                  foregroundColor: !isPresent ? Colors.white : const Color(0xFF94A3B8),
                                  elevation: 0,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
                                  ),
                                ),
                                onPressed: () => _toggleStatus(st['id'], 'Absent'),
                                child: const Text('Absent', style: TextStyle(fontSize: 12)),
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
          CustomDropdown<String>(
            label: 'Class',
            value: _selectedClass,
            hintText: 'Select a class',
            items: _classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: _onClassChanged,
          ),
          const SizedBox(height: 16),
          CustomDropdown<String>(
            label: 'Subject',
            value: _selectedSubjectId,
            disabled: _subjects.isEmpty,
            hintText: _subjects.isNotEmpty ? 'Select a subject' : 'Select a class first',
            items: _subjects.map((s) {
              return DropdownMenuItem<String>(
                value: s['id'].toString(),
                child: Text('${s['subject_code']} · ${s['subject_name']}'),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedSubjectId = val),
          ),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Start Session',
            onPressed: _startSession,
            loading: _starting,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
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
          const Text('Period Schedule', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          Column(
            children: _schedule.map((row) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('P${row[0]}', style: const TextStyle(color: Color(0xFF4F6F6C), fontWeight: FontWeight.bold)),
                    Text('${row[1]} – ${row[2]}', style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
