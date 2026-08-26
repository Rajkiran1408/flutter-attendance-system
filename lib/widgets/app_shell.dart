import 'package:flutter/material.dart';
import 'app_topbar.dart';
import 'app_sidebar.dart';

class AppShell extends StatelessWidget {
  final Widget body;
  final String currentRoute;

  const AppShell({
    super.key,
    required this.body,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        return Scaffold(
          appBar: const AppTopbar(),
          drawer: isDesktop
              ? null
              : Drawer(
                  backgroundColor: const Color(0xFF15201E),
                  child: AppSidebar(
                    currentRoute: currentRoute,
                    onSelectRoute: (route) {
                      Navigator.of(context).pop(); // Close drawer
                      Navigator.of(context).pushReplacementNamed(route);
                    },
                  ),
                ),
          body: Row(
            children: [
              if (isDesktop)
                AppSidebar(
                  currentRoute: currentRoute,
                  onSelectRoute: (route) {
                    Navigator.of(context).pushReplacementNamed(route);
                  },
                ),
              Expanded(
                child: Container(
                  color: const Color(0xFF0D1514),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: body,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
