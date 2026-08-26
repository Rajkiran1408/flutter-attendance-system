import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/badge_widget.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final role = auth.role;

    String dashboardPath = '/';
    if (role == 'ADMIN') dashboardPath = '/admin';
    if (role == 'STAFF') dashboardPath = '/staff';
    if (role == 'STUDENT') dashboardPath = '/student';

    return Scaffold(
      backgroundColor: const Color(0xFF0D1514),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Floating Navbar ──
            Container(
              margin: const EdgeInsets.only(top: 20, left: 20, right: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF15201E).withOpacity(0.9),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF2C403E)),
              ),
              child: Row(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F6F6C),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.school, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'AttendSync',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (auth.isAuthenticated)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F6F6C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pushReplacementNamed(dashboardPath),
                      icon: const Icon(Icons.dashboard, size: 16),
                      label: const Text('Dashboard'),
                    )
                  else ...[
                    TextButton(
                      onPressed: () => Navigator.of(context).pushNamed('/login'),
                      child: const Text('Sign In', style: TextStyle(color: Color(0xFFCBD5E1))),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F6F6C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pushNamed('/login'),
                      child: const Text('Get Started'),
                    ),
                  ],
                ],
              ),
            ),

            // ── Hero Section ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 800;
                  return isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildHeroLeft(context)),
                            const SizedBox(width: 40),
                            Expanded(child: _buildHeroPreviewCard()),
                          ],
                        )
                      : Column(
                          children: [
                            _buildHeroLeft(context),
                            const SizedBox(height: 40),
                            _buildHeroPreviewCard(),
                          ],
                        );
                },
              ),
            ),

            // ── Key Statistics Field ──
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              color: const Color(0xFF15201E),
              child: Wrap(
                spacing: 30,
                runSpacing: 20,
                alignment: WrapAlignment.spaceAround,
                children: [
                  _statCounter('10,000+', 'Attendance Records'),
                  _statCounter('50+', 'Classes Managed'),
                  _statCounter('Real-time', 'Live Tracking'),
                  _statCounter('3', 'User Roles'),
                ],
              ),
            ),

            // ── Role Experiences ──
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Text(
                    'One platform, three experiences',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      _roleCard('Admin', 'Manage students, staff, classes, and reports.', Icons.security, false),
                      _roleCard('Staff', 'Take attendance and manage live sessions.', Icons.qr_code_scanner, true),
                      _roleCard('Student', 'View attendance percentage and records.', Icons.school, false),
                    ],
                  ),
                ],
              ),
            ),

            // ── Workflow Steps ──
            Container(
              padding: const EdgeInsets.all(32),
              color: const Color(0xFF15201E),
              child: Column(
                children: [
                  const Text(
                    'From upload to insight, in five steps',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _flowStep('01', 'Upload', Icons.upload_file),
                        _flowArrow(),
                        _flowStep('02', 'Organize', Icons.layers),
                        _flowArrow(),
                        _flowStep('03', 'Track', Icons.track_changes),
                        _flowArrow(),
                        _flowStep('04', 'Analyze', Icons.insights),
                        _flowArrow(),
                        _flowStep('05', 'Export', Icons.download),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Footer ──
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              color: const Color(0xFF0A100F),
              alignment: Alignment.center,
              child: Text(
                '© ${DateTime.now().year} AttendSync · Smart Academic Attendance Management',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroLeft(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, height: 1.2),
            children: [
              TextSpan(text: 'Focus on ', style: TextStyle(color: Colors.white)),
              TextSpan(text: 'Learning,\n', style: TextStyle(color: Color(0xFF4F6F6C))),
              TextSpan(text: "We'll Handle the\n", style: TextStyle(color: Colors.white)),
              TextSpan(text: 'Attendance.', style: TextStyle(color: Color(0xFF4F6F6C))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'A modern, role-based platform to manage students, classes, staff, and attendance — all in one place.',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 16),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F6F6C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.of(context).pushNamed('/login'),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Start Free', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroPreviewCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15201E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C403E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF4F6F6C),
                child: const Text('RS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Good Morning, Faculty 👋', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('Tuesday · Period 3 in progress', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF2C403E)),
          const SizedBox(height: 8),
          _previewStudentRow('Arun Kumar', 'Present'),
          _previewStudentRow('Priya S', 'Present'),
          _previewStudentRow('Karthik R', 'Present'),
          _previewStudentRow('Rahul M', 'Late'),
          _previewStudentRow('Naveen K', 'Absent'),
        ],
      ),
    );
  }

  Widget _previewStudentRow(String name, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(color: Color(0xFFF1F5F9), fontSize: 14)),
          BadgeWidget(label: status, dot: true),
        ],
      ),
    );
  }

  Widget _statCounter(String num, String label) {
    return Column(
      children: [
        Text(
          num,
          style: const TextStyle(color: Color(0xFF4F6F6C), fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        ),
      ],
    );
  }

  Widget _roleCard(String title, String desc, IconData icon, bool isActive) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF1E2D2B) : const Color(0xFF15201E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF4F6F6C) : const Color(0xFF2C403E),
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28, color: const Color(0xFF4F6F6C)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(desc, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
        ],
      ),
    );
  }

  Widget _flowStep(String step, String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFF4F6F6C).withOpacity(0.2),
            child: Icon(icon, color: const Color(0xFF4F6F6C), size: 20),
          ),
          const SizedBox(height: 8),
          Text(step, style: const TextStyle(color: Color(0xFF4F6F6C), fontSize: 12, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _flowArrow() {
    return const Icon(Icons.chevron_right, color: Color(0xFF2C403E), size: 24);
  }
}
