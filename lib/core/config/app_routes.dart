import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/register_screen.dart';
import '../../presentation/screens/verify_otp_screen.dart';
import '../../presentation/screens/forgot_password_screen.dart';
import '../../presentation/screens/reset_password_screen.dart';
import '../../presentation/screens/dashboard_screen.dart';
import '../../presentation/screens/medical_profile_screen.dart';
import '../../presentation/screens/contacts_screen.dart';
import '../../presentation/screens/incidents_screen.dart';
import '../../presentation/screens/settings_screen.dart';
import '../../presentation/screens/emergency_portal_screen.dart';
import '../../presentation/screens/not_found_screen.dart';
import '../../presentation/screens/profile_screen.dart';
import '../../presentation/screens/chatbot_screen.dart';
import '../../presentation/screens/doctor_portal_screen.dart';
import '../../presentation/widgets/top_app_bar.dart';
import '../../presentation/widgets/bottom_nav_bar.dart';
import '../config/app_colors.dart';

// A ChangeNotifier that listens to auth state changes for GoRouter refresh
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    errorBuilder: (context, state) => const NotFoundScreen(),
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isAuth = authState.isAuthenticated;
      final isGuest = authState.isGuest;
      final path = state.uri.path;

      // Public routes that don't require auth
      final publicRoutes = ['/', '/login', '/register', '/forgot-password', '/emergency'];
      final isPublic = publicRoutes.contains(path) || path.startsWith('/reset-password') || path.startsWith('/verify-otp');

      if (!authState.isInitialized) return null;

      // Not authenticated → redirect to login (unless on public route)
      if (!isAuth && !isPublic) return '/login';

      final isDoctor = authState.user?.role == 'doctor';

      // Authenticated → redirect away from auth pages
      if (isAuth && (path == '/' || path == '/login' || path == '/register')) {
        if (isGuest) return '/medical';
        if (isDoctor) return '/doctor';
        return '/dashboard';
      }

      // Guest → only allowed on /medical
      if (isGuest && !isPublic && path != '/medical') {
        return '/medical';
      }

      // Doctor → only allowed on /doctor
      if (isDoctor && !isPublic && path != '/doctor') {
        return '/doctor';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          return VerifyOtpScreen(email: email);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password/:token',
        builder: (context, state) {
          final token = state.pathParameters['token'] ?? '';
          return ResetPasswordScreen(token: token);
        },
      ),
      GoRoute(
        path: '/emergency',
        builder: (context, state) => const EmergencyPortalScreen(),
      ),
      // Authenticated shell
      ShellRoute(
        builder: (context, state, child) {
          return _AppShell(state: state, child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/medical',
            builder: (context, state) => const MedicalProfileScreen(),
          ),
          GoRoute(
            path: '/contacts',
            builder: (context, state) => const ContactsScreen(),
          ),
          GoRoute(
            path: '/incidents',
            builder: (context, state) => const IncidentsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/chatbot',
            builder: (context, state) => const ChatbotScreen(),
          ),
          GoRoute(
            path: '/doctor',
            builder: (context, state) => const DoctorPortalScreen(),
          ),
        ],
      ),
    ],
  );
});

class _AppShell extends ConsumerStatefulWidget {
  final GoRouterState state;
  final Widget child;

  const _AppShell({required this.state, required this.child});

  @override
  ConsumerState<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<_AppShell> {
  int _currentIndex = 0;

  static const _routes = ['/dashboard', '/medical', '/contacts', '/incidents', '/settings'];
  static const _guestRoutes = ['/medical'];
  static const _doctorRoutes = ['/doctor'];

  @override
  void didUpdateWidget(covariant _AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateIndex();
  }

  @override
  void initState() {
    super.initState();
    _updateIndex();
  }

  void _updateIndex() {
    final auth = ref.read(authProvider);
    final isGuest = auth.isGuest;
    final isDoctor = auth.user?.role == 'doctor';
    final routes = isDoctor ? _doctorRoutes : (isGuest ? _guestRoutes : _routes);
    final path = widget.state.uri.path;
    final idx = routes.indexOf(path);
    if (idx >= 0 && idx != _currentIndex) {
      setState(() => _currentIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final isGuest = auth.isGuest;
    final isDoctor = auth.user?.role == 'doctor';
    final routes = isDoctor ? _doctorRoutes : (isGuest ? _guestRoutes : _routes);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: const TopAppBarWidget(),
      body: widget.child,
      bottomNavigationBar: isDoctor
          ? null
          : BottomNavBarWidget(
              currentIndex: _currentIndex,
              onTap: (index) {
                if (index < routes.length) {
                  setState(() => _currentIndex = index);
                  context.go(routes[index]);
                }
              },
            ),
    );
  }
}
