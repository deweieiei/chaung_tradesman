import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/reset_password_screen.dart';
import '../../features/shell/shell_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/jobs/job_detail_screen.dart';
import '../../features/matches/match_detail_screen.dart';
import '../../features/tickets/tickets_screen.dart';
import '../../features/tickets/packages_screen.dart';
import '../../features/chat/chat_list_screen.dart';
import '../../features/chat/chat_room_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/skills_screen.dart';
import '../../features/profile/areas_screen.dart';
import '../../features/verify/verify_screen.dart';

class AppRouter {
  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/home',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuthed  = authProvider.isAuthed;
        final isLoading = authProvider.isLoading;
        if (isLoading) return '/splash';

        final onAuth = state.matchedLocation.startsWith('/login') ||
            state.matchedLocation.startsWith('/register') ||
            state.matchedLocation.startsWith('/forgot') ||
            state.matchedLocation.startsWith('/otp');

        if (!isAuthed && !onAuth) return '/login';
        if (isAuthed && onAuth)   return '/home';
        return null;
      },
      routes: [
        // Splash
        GoRoute(
          path: '/splash',
          builder: (_, __) => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        ),

        // Auth
        GoRoute(path: '/login',    builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
        GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
        GoRoute(
          path: '/otp',
          builder: (_, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return OtpScreen(
              purpose:    extra['purpose']    as String? ?? 'reset_password',
              identifier: extra['identifier'] as String? ?? '',
            );
          },
        ),
        GoRoute(
          path: '/reset-password',
          builder: (_, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return ResetPasswordScreen(
              identifier: extra['identifier'] as String? ?? '',
              code:       extra['code']       as String? ?? '',
            );
          },
        ),

        // Main shell (bottom nav)
        ShellRoute(
          builder: (context, state, child) => ShellScreen(child: child),
          routes: [
            GoRoute(path: '/home',          builder: (_, __) => const HomeScreen()),
            GoRoute(path: '/tickets',       builder: (_, __) => const TicketsScreen()),
            GoRoute(path: '/chat',          builder: (_, __) => const ChatListScreen()),
            GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
            GoRoute(path: '/profile',       builder: (_, __) => const ProfileScreen()),
          ],
        ),

        // Job Detail
        GoRoute(
          path: '/jobs/:id',
          builder: (_, state) => JobDetailScreen(
            jobId: int.parse(state.pathParameters['id']!),
          ),
        ),

        // Match Detail
        GoRoute(
          path: '/matches/:id',
          builder: (_, state) => MatchDetailScreen(
            matchId: int.parse(state.pathParameters['id']!),
          ),
        ),

        // Ticket Packages
        GoRoute(path: '/tickets/packages', builder: (_, __) => const PackagesScreen()),

        // Chat Room
        GoRoute(
          path: '/chat/:roomId',
          builder: (_, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return ChatRoomScreen(
              roomId:    int.parse(state.pathParameters['roomId']!),
              otherName: extra['otherName'] as String? ?? '',
            );
          },
        ),

        // Profile sub-pages
        GoRoute(path: '/profile/edit',   builder: (_, __) => const EditProfileScreen()),
        GoRoute(path: '/profile/skills', builder: (_, __) => const SkillsScreen()),
        GoRoute(path: '/profile/areas',  builder: (_, __) => const AreasScreen()),
        GoRoute(path: '/verify',         builder: (_, __) => const VerifyScreen()),
      ],
    );
  }
}
