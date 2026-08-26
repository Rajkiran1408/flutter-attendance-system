import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/badge_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/stat_card_widget.dart';

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({super.key});

  @override
  State<StudentAttendanceScreen> createState() => _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    final resp = await ApiClient.get('/student/attendance/');
    if (resp.success && resp.data != null) {
      if (mounted) {
        setState(() {
          _data = Map<String, dynamic>.from(resp.data);
          _loading = false;
        });
      }
    } else {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = (_data?['attendance_percentage'] ?? 0.0) as num;
    final isBelow75 = pct < 75.0;

    final records = (_data?['attendance'] as List?) ?? [];

    return AppShell(
      currentRoute: '/student',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My Attendance', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Your attendance record and percentage overview', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
          const SizedBox(height: 24),

          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: Color(0xFF4F6F6C))))
          else ...[
            // Stat Cards Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final count = constraints.maxWidth > 800 ? 4 : 2;
                return GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: count,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.0,
                  ),
                  children: [
                    StatCardWidget(label: 'Total Classes', value: _data?['total_classes'], icon: Icons.class_outlined, accent: const Color(0xFF304443)),
                    StatCardWidget(label: 'Present', value: _data?['present'], icon: Icons.check_circle_outline, accent: const Color(0xFF16A34A), iconBg: const Color(0xFFF0FDF4)),
                    StatCardWidget(label: 'Absent', value: _data?['absent'], icon: Icons.cancel_outlined, accent: const Color(0xFFDC2626), iconBg: const Color(0xFFFEF2F2)),
                    StatCardWidget(label: 'Percentage', value: '${pct.toStringAsFixed(1)}%', icon: Icons.percent, accent: isBelow75 ? const Color(0xFFDC2626) : const Color(0xFF16A34A)),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // Progress bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF15201E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2C403E)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Overall Progress', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text(
                        '${pct.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: isBelow75 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (pct / 100).clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: const Color(0xFF1E2D2B),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isBelow75 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (isBelow75) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF381414),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFDC2626)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Warning: Your attendance percentage is below the required 75% minimum threshold. Please meet your academic advisor.',
                        style: TextStyle(color: Color(0xFFFEF2F2), fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Attendance list
            if (records.isEmpty)
              const EmptyStateWidget(message: 'No attendance records recorded yet.')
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
                      DataColumn(label: Text('Period', style: TextStyle(color: Color(0xFF94A3B8)))),
                      DataColumn(label: Text('Subject', style: TextStyle(color: Color(0xFF94A3B8)))),
                      DataColumn(label: Text('Status', style: TextStyle(color: Color(0xFF94A3B8)))),
                    ],
                    rows: List.generate(records.length, (index) {
                      final r = records[index];
                      return DataRow(
                        cells: [
                          DataCell(Text('Period ${r['period']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500))),
                          DataCell(Text(r['subject'] ?? '', style: const TextStyle(color: Color(0xFFCBD5E1)))),
                          DataCell(BadgeWidget(label: r['status'] ?? 'Present', dot: true)),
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
}
