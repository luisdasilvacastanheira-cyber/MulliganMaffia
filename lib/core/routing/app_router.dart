import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/widgets/home_shell.dart';
import '../../features/events/presentation/screens/agenda_screen.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';
import '../../features/groups/presentation/providers/group_providers.dart';
import '../../features/groups/presentation/screens/group_selection_screen.dart';
import '../../features/members/presentation/screens/members_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/polls/presentation/screens/poll_detail_screen.dart';
import '../../features/polls/presentation/screens/poll_overview_screen.dart';
import 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Trigger re-evaluatie van redirects bij auth- of groepswijziging.
  final refresh = ValueNotifier<int>(0);
  ref.listen(currentUserProvider, (_, __) => refresh.value++);
  ref.listen(selectedGroupOverrideProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final userAsync = ref.read(currentUserProvider);
      final loc = state.matchedLocation;
      final atSplash = loc == '/';
      final atLogin = loc == AppRoutes.login;

      // Nog aan het laden -> toon splash.
      if (userAsync.isLoading) return atSplash ? null : '/';

      final user = userAsync.valueOrNull;
      if (user == null) {
        return atLogin ? null : AppRoutes.login;
      }

      // Ingelogd maar (nog) geen actieve groep -> groepskeuze.
      final groupId = ref.read(activeGroupIdProvider);
      if (groupId == null) {
        return loc == AppRoutes.groupSelection ? null : AppRoutes.groupSelection;
      }

      // Ingelogd met groep: stuur weg van splash/login.
      if (atSplash || atLogin) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const _SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.groupSelection,
        builder: (_, __) => const GroupSelectionScreen(),
      ),

      // Hoofdschermen met gedeelde bottom navigation.
      ShellRoute(
        builder: (_, __, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.agenda,
            builder: (_, __) => const AgendaScreen(),
          ),
          GoRoute(
            path: AppRoutes.polls,
            builder: (_, __) => const PollOverviewScreen(),
          ),
          GoRoute(
            path: AppRoutes.members,
            builder: (_, __) => const MembersScreen(),
          ),
        ],
      ),

      // Detail-/volledig-scherm routes (buiten de shell).
      GoRoute(
        path: AppRoutes.eventDetail,
        builder: (_, state) =>
            EventDetailScreen(eventId: state.pathParameters['eventId']!),
      ),
      GoRoute(
        path: AppRoutes.pollDetail,
        builder: (_, state) =>
            PollDetailScreen(pollId: state.pathParameters['pollId']!),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
    ],
  );
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
