import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resource_provider.dart';
import '../../providers/library_provider.dart';
import '../../providers/notification_provider.dart';
import '../home/home_screen.dart';
import '../admin/admin_home_screen.dart';
import 'login_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildSplashScreen();
        }

        if (snapshot.hasData && snapshot.data != null) {
          // User is logged in — initialize providers & route by role
          if (!_initialized) {
            _initialized = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final authProvider = context.read<AuthProvider>();
              authProvider.initialize().then((_) {
                // Initialize other providers
                final uid = snapshot.data!.uid;
                context.read<ResourceProvider>().loadResources();
                context.read<ResourceProvider>().loadTrending();
                context.read<ResourceProvider>().loadRecent();
                context.read<LibraryProvider>().initializeForUser(uid);
                context.read<NotificationProvider>().initializeForUser(uid);
              });
            });
          }

          // Watch the AuthProvider to react to role changes
          final authProvider = context.watch<AuthProvider>();

          // Show loading while user data is being fetched
          if (authProvider.user == null) {
            return _buildSplashScreen();
          }

          // Route based on role
          if (authProvider.isAdmin) {
            return const AdminHomeScreen();
          } else {
            return const HomeScreen();
          }
        }

        // Not logged in — reset state
        _initialized = false;
        return const LoginScreen();
      },
    );
  }

  Widget _buildSplashScreen() {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryBlue,
              AppTheme.primaryBlue.withValues(alpha: 0.8),
              AppTheme.accentTeal,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.local_library_rounded,
                  size: 56,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'E library',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your Digital Academic Library',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 40),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
