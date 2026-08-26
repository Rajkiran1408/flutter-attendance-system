import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/badge_widget.dart';
import '../../widgets/empty_state_widget.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  List<Map<String, dynamic>>? _sessions;
  Map<String, dynamic>? _detail;
  bool _loadingDetail = false;

  @override
  void initState() {
    super.initState();
    _fetchSessions();
  }

  Future<void> _fetchSessions() async {
    final resp = await ApiClient.get('/staff/session-list/');
    if (resp.success && resp.data != null && resp.data['sessions'] is List) {
      if (mounted) {
        setState(() {
          _sessions = List<Map<String, dynamic>>.from(resp.data['sessions']);
        });
      }
    } else {
      if (mounted) setState(() => _sessions = []);
    }
  }

  Future<void> _viewSessionDetail(int id) async {
    setState(() => _loadingDetail = true);
    final resp = await ApiClient.get('/staff/session-attendance/?session_id=$id');
    setState(() => _loadingDetail = false);

    if (resp.success && resp.data != null) {
      setState(() => _detail = Map<String, dynamic>.from(resp.data));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: '/staff',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Attendance History', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Your past attendance sessions', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          const SizedBox(height: 24),

          if (_sessions == null)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: Color(0xFF4F6F6C))))
          else if (_sessions!.isEmpty)
            const EmptyStateWidget(
              message: 'No sessions recorded yet.',
              sub: 'Start a session to see history here.',
            )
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
                    DataColumn(label: Text('Date', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Period', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Class', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Subject', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('Status', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('P / A', style: TextStyle(color: Color(0xFF94A3B8)))),
                    DataColumn(label: Text('', style: TextStyle(color: Color(0xFF94A3B8)))),
                  ],
                  rows: List.generate(_sessions!.length, (index) {
                    final s = _sessions![index];
                    return DataRow(
                      cells: [
                        DataCell(Text(s['date'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                        DataCell(Text('P${s['period']}', style: const TextStyle(color: Color(0xFFCBD5E1)))),
                        DataCell(Text(s['class_name'] ?? '', style: const TextStyle(color: Color(0xFFCBD5E1)))),
                        DataCell(Text(s['subject'] ?? '', style: const TextStyle(color: Color(0xFFCBD5E1)))),
                        DataCell(BadgeWidget(label: s['status'] ?? 'Completed', dot: true)),
                        DataCell(
                          Row(
                            children: [
                              Text('${s['present_count']}', style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                              const Text(' / ', style: TextStyle(color: Color(0xFF94A3B8))),
                              Text('${s['absent_count']}', style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.remove_red_eye_outlined, size: 18, color: Color(0xFF4F6F6C)),
                            onPressed: _loadingDetail ? null : () => _viewSessionDetail(s['id']),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),

          if (_detail != null) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF15201E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2C403E)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Period ${_detail!['session']?['period']} · ${_detail!['session']?['class_name']} · ${_detail!['session']?['subject']} · ${_detail!['session']?['date']}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('#', style: TextStyle(color: Color(0xFF94A3B8)))),
                        DataColumn(label: Text('Reg No.', style: TextStyle(color: Color(0xFF94A3B8)))),
                        DataColumn(label: Text('Student Name', style: TextStyle(color: Color(0xFF94A3B8)))),
                        DataColumn(label: Text('Status', style: TextStyle(color: Color(0xFF94A3B8)))),
                      ],
                      rows: List.generate((_detail!['students'] as List).length, (index) {
                        final st = _detail!['students'][index];
                        return DataRow(
                          cells: [
                            DataCell(Text('${index + 1}', style: const TextStyle(color: Color(0xFF64748B)))),
                            DataCell(Text(st['register_no'] ?? '', style: const TextStyle(fontFamily: 'monospace', color: Colors.white))),
                            DataCell(Text(st['student_name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                            DataCell(BadgeWidget(label: st['status'] ?? 'Present')),
                          ],
                        );
                      }),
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
}
