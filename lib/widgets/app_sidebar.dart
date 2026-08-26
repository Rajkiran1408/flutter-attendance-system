import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class NavItemData {
  final String route;
  final String label;
  final IconData icon;

  const NavItemData({
    required this.route,
    required this.label,
    required this.icon,
  });
}

class AppSidebar extends StatelessWidget {
  final String currentRoute;
  final Function(String route)? onSelectRoute;

  const AppSidebar({
    super.key,
    required this.currentRoute,
    this.onSelectRoute,
  });

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final role = auth.role ?? 'ADMIN';

    final Map<String, List<NavItemData>> sections = _getNavSections(role);

    return Container(
      width: 240,
      color: const Color(0xFF15201E),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                for (final entry in sections.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 12, bottom: 6),
                    child: Text(
                      entry.key.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  for (final item in entry.value)
                    _buildNavItem(context, item, currentRoute),
                  const Divider(color: Color(0xFF2C403E), height: 16),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, NavItemData item, String activeRoute) {
    final isActive = activeRoute == item.route;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF4F6F6C).withOpacity(0.25) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isActive
            ? Border.all(color: const Color(0xFF4F6F6C).withOpacity(0.5), width: 1)
            : null,
      ),
      child: ListTile(
        dense: true,
        horizontalTitleGap: 0,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        leading: Icon(
          item.icon,
          size: 18,
          color: isActive ? const Color(0xFF4F6F6C) : const Color(0xFF94A3B8),
        ),
        title: Text(
          item.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            color: isActive ? const Color(0xFFF1F5F9) : const Color(0xFFCBD5E1),
          ),
        ),
        onTap: () {
          if (onSelectRoute != null) {
            onSelectRoute!(item.route);
          } else {
            Navigator.of(context).pushReplacementNamed(item.route);
          }
        },
      ),
    );
  }

  Map<String, List<NavItemData>> _getNavSections(String role) {
    if (role == 'STAFF') {
      return {
        'Main': [
          const NavItemData(route: '/staff', label: 'History', icon: Icons.history),
          const NavItemData(route: '/staff/session', label: 'Start Session', icon: Icons.play_circle_outline),
          const NavItemData(route: '/staff/profile', label: 'Profile', icon: Icons.person_outline),
        ],
      };
    } else if (role == 'STUDENT') {
      return {
        'Main': [
          const NavItemData(route: '/student', label: 'Attendance', icon: Icons.calendar_month_outlined),
          const NavItemData(route: '/student/profile', label: 'Profile', icon: Icons.person_outline),
        ],
      };
    } else {
      // ADMIN
      return {
        'Overview': [
          const NavItemData(route: '/admin', label: 'Dashboard', icon: Icons.dashboard_outlined),
        ],
        'Students': [
          const NavItemData(route: '/admin/students', label: 'Student List', icon: Icons.people_outline),
          const NavItemData(route: '/admin/create-student', label: 'Add Student', icon: Icons.person_add_alt),
        ],
        'Staff': [
          const NavItemData(route: '/admin/staff', label: 'Staff List', icon: Icons.badge_outlined),
          const NavItemData(route: '/admin/create-staff', label: 'Add Staff', icon: Icons.person_add_outlined),
        ],
        'Academics': [
          const NavItemData(route: '/admin/subjects', label: 'Subject List', icon: Icons.book_outlined),
          const NavItemData(route: '/admin/create-subject', label: 'Add Subject', icon: Icons.post_add),
          const NavItemData(route: '/admin/batches', label: 'Batches', icon: Icons.layers_outlined),
        ],
        'Tools': [
          const NavItemData(route: '/admin/bulk-import', label: 'Bulk Import', icon: Icons.upload_file_outlined),
          const NavItemData(route: '/admin/report', label: 'Weekly Report', icon: Icons.assessment_outlined),
        ],
      };
    }
  }
}
