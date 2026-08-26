import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'providers/auth_provider.dart';

// Screens
import 'screens/landing_screen.dart';
import 'screens/login_screen.dart';

// Admin Screens
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/bulk_import_screen.dart';
import 'screens/admin/create_batch_screen.dart';
import 'screens/admin/create_staff_screen.dart';
import 'screens/admin/create_student_screen.dart';
import 'screens/admin/create_subject_screen.dart';
import 'screens/admin/staff_list_screen.dart';
import 'screens/admin/student_list_screen.dart';
import 'screens/admin/subject_list_screen.dart';
import 'screens/admin/weekly_report_screen.dart';

// Staff Screens
import 'screens/staff/staff_dashboard_screen.dart';
import 'screens/staff/staff_profile_screen.dart';
import 'screens/staff/start_session_screen.dart';

// Student Screens
import 'screens/student/student_attendance_screen.dart';
import 'screens/student/student_profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const SmartAttendanceApp(),
    ),
  );
}

class SmartAttendanceApp extends StatelessWidget {
  const SmartAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Attendance System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final auth = Provider.of<AuthProvider>(context, listen: false);

        Widget screen;
        final name = settings.name ?? '/';

        // Protected routes check
        if (name.startsWith('/admin')) {
          if (!auth.isAuthenticated) {
            screen = const LoginScreen();
          } else if (auth.role != 'ADMIN') {
            screen = _redirectForRole(auth.role);
          } else {
            screen = _getAdminScreen(name);
          }
        } else if (name.startsWith('/staff')) {
          if (!auth.isAuthenticated) {
            screen = const LoginScreen();
          } else if (auth.role != 'STAFF') {
            screen = _redirectForRole(auth.role);
          } else {
            screen = _getStaffScreen(name);
          }
        } else if (name.startsWith('/student')) {
          if (!auth.isAuthenticated) {
            screen = const LoginScreen();
          } else if (auth.role != 'STUDENT') {
            screen = _redirectForRole(auth.role);
          } else {
            screen = _getStudentScreen(name);
          }
        } else if (name == '/login') {
          if (auth.isAuthenticated) {
            screen = _redirectForRole(auth.role);
          } else {
            screen = const LoginScreen();
          }
        } else {
          screen = const LandingScreen();
        }

        return MaterialPageRoute(
          builder: (_) => screen,
          settings: settings,
        );
      },
    );
  }

  Widget _redirectForRole(String? role) {
    if (role == 'ADMIN') return const AdminDashboardScreen();
    if (role == 'STAFF') return const StaffDashboardScreen();
    if (role == 'STUDENT') return const StudentAttendanceScreen();
    return const LoginScreen();
  }

  Widget _getAdminScreen(String route) {
    switch (route) {
      case '/admin/students':
        return const StudentListScreen();
      case '/admin/create-student':
        return const CreateStudentScreen();
      case '/admin/staff':
        return const StaffListScreen();
      case '/admin/create-staff':
        return const CreateStaffScreen();
      case '/admin/subjects':
        return const SubjectListScreen();
      case '/admin/create-subject':
        return const CreateSubjectScreen();
      case '/admin/batches':
        return const CreateBatchScreen();
      case '/admin/bulk-import':
        return const BulkImportScreen();
      case '/admin/report':
        return const WeeklyReportScreen();
      case '/admin':
      default:
        return const AdminDashboardScreen();
    }
  }

  Widget _getStaffScreen(String route) {
    switch (route) {
      case '/staff/session':
        return const StartSessionScreen();
      case '/staff/profile':
        return const StaffProfileScreen();
      case '/staff':
      default:
        return const StaffDashboardScreen();
    }
  }

  Widget _getStudentScreen(String route) {
    switch (route) {
      case '/student/profile':
        return const StudentProfileScreen();
      case '/student':
      default:
        return const StudentAttendanceScreen();
    }
  }
}
