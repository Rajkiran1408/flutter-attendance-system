import 'package:flutter/material.dart';
import '../../api/api_client.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/stat_card_widget.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    final resp = await ApiClient.get('/admin/dashboard/');
    if (resp.success && resp.data != null && resp.data['data'] != null) {
      if (mounted) {
        setState(() {
          _stats = resp.data['data'];
          _loading = false;
        });
      }
    } else {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = [
      {'label': 'Total Students', 'key': 'total_students', 'icon': Icons.people_outline, 'accent': const Color(0xFF304443), 'bg': const Color(0xFFEBF1F0)},
      {'label': 'Total Staff', 'key': 'total_staff', 'icon': Icons.badge_outlined, 'accent': const Color(0xFF46615F), 'bg': const Color(0xFFEEF3F2)},
      {'label': 'Subjects', 'key': 'total_subjects', 'icon': Icons.book_outlined, 'accent': const Color(0xFF5A7B77), 'bg': const Color(0xFFF0F5F4)},
      {'label': 'Active Batches', 'key': 'total_batches', 'icon': Icons.layers_outlined, 'accent': const Color(0xFFD97706), 'bg': const Color(0xFFFFFBEB)},
      {'label': "Today's Sessions", 'key': 'todays_sessions', 'icon': Icons.event_available, 'accent': const Color(0xFF16A34A), 'bg': const Color(0xFFF0FDF4)},
      {'label': 'Completed Today', 'key': 'todays_completed', 'icon': Icons.task_alt, 'accent': const Color(0xFF16A34A), 'bg': const Color(0xFFF0FDF4)},
    ];

    return AppShell(
      currentRoute: '/admin',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            "Overview of your institution's attendance data",
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
          ),
          const SizedBox(height: 24),
          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: Color(0xFF4F6F6C))))
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final count = constraints.maxWidth > 900
                    ? 3
                    : constraints.maxWidth > 600
                        ? 2
                        : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: count,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.2,
                  ),
                  itemCount: cards.length,
                  itemBuilder: (context, i) {
                    final item = cards[i];
                    final key = item['key'] as String;
                    return StatCardWidget(
                      label: item['label'] as String,
                      value: _stats?[key],
                      icon: item['icon'] as IconData,
                      accent: item['accent'] as Color,
                      iconBg: item['bg'] as Color,
                    );
                  },
                );
              },
            ),
          const SizedBox(height: 24),

          // Hint box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF15201E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2C403E)),
            ),
            child: Row(
              children: const [
                Icon(Icons.info_outline, color: Color(0xFF4F6F6C), size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Use the sidebar to manage students, staff, subjects and batches. Run bulk imports from Excel, CSV or PDF files. Download weekly attendance reports in the standard Excel template format.',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
