import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/user_model.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/pending_campaigns_screen.dart';
import '../../features/admin/screens/user_management_screen.dart';
import '../../features/analytics/screens/analytics_dashboard_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/campaigns/screens/campaign_detail_screen.dart';
import '../../features/campaigns/screens/campaign_list_screen.dart';
import '../../features/campaigns/screens/create_campaign_screen.dart';
import '../../features/donations/screens/donate_screen.dart';
import '../../features/donations/screens/donation_history_screen.dart';
import '../../features/messaging/screens/chat_screen.dart';
import '../../features/messaging/screens/inbox_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import 'main_scaffold.dart';

GoRouter createAppRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;
      final guestOk = path == '/splash' || path == '/login' || path == '/register';
      if (!auth.isLoggedIn && !guestOk) return '/login';
      if (auth.isLoggedIn && (path == '/login' || path == '/register')) return '/campaigns';
      if (auth.isLoggedIn && path == '/splash') return '/campaigns';

      if (path.startsWith('/analytics') && auth.user?.role == UserRole.donor) return '/campaigns';
      if (path.startsWith('/admin') && auth.user?.role != UserRole.admin) return '/campaigns';

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/campaigns',
        builder: (c, s) => MainScaffold(
          currentPath: s.uri.path,
          role: auth.user?.role ?? UserRole.donor,
          body: const CampaignListScreen(),
        ),
      ),
      GoRoute(
        path: '/messages',
        builder: (c, s) => MainScaffold(
          currentPath: s.uri.path,
          role: auth.user?.role ?? UserRole.donor,
          body: const InboxScreen(),
        ),
      ),
      GoRoute(
        path: '/donations',
        builder: (c, s) => MainScaffold(
          currentPath: s.uri.path,
          role: auth.user?.role ?? UserRole.donor,
          body: const DonationHistoryScreen(),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (c, s) => MainScaffold(
          currentPath: s.uri.path,
          role: auth.user?.role ?? UserRole.donor,
          body: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/analytics',
        builder: (c, s) => MainScaffold(
          currentPath: s.uri.path,
          role: auth.user?.role ?? UserRole.donor,
          body: const AnalyticsDashboardScreen(),
        ),
      ),
      GoRoute(
        path: '/admin',
        builder: (c, s) => MainScaffold(
          currentPath: s.uri.path,
          role: auth.user?.role ?? UserRole.donor,
          body: const AdminDashboardScreen(),
        ),
      ),
      GoRoute(
        path: '/campaigns/:id',
        builder: (c, s) => CampaignDetailScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/campaigns/create',
        builder: (_, __) => const CreateCampaignScreen(),
      ),
      GoRoute(
        path: '/campaigns/:id/edit',
        builder: (c, s) => CreateCampaignScreen(editId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/donate/:id',
        builder: (c, s) => DonateScreen(campaignId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/messages/:userId',
        builder: (c, s) => ChatScreen(userId: s.pathParameters['userId']!),
      ),
      GoRoute(
        path: '/admin/campaigns/pending',
        builder: (_, __) => const PendingCampaignsScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (_, __) => const UserManagementScreen(),
      ),
    ],
  );
}
