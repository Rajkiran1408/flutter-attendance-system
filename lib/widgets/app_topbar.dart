import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'badge_widget.dart';

class AppTopbar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopbar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF15201E),
        border: Border(
          bottom: BorderSide(color: Color(0xFF2C403E), width: 1),
        ),
      ),
      child: Row(
        children: [
          // If drawer can be opened, show hamburger icon
          if (Scaffold.of(context).hasDrawer)
            IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFFF1F5F9)),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          
          // Brand Logo & Title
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
                'Smart Attendance',
                style: TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),

          // User details and Logout
          if (user != null) ...[
            BadgeWidget(label: user.role),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                user.name ?? user.username,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.logout, size: 18, color: Color(0xFF94A3B8)),
              tooltip: 'Logout',
              onPressed: () async {
                await auth.logout();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Logged out successfully'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
