import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/sentry_tokens.dart';
import '../../core/widgets/fluid_wave_bottom_nav.dart';
import '../../core/widgets/sentry_app_header.dart';
import '../../data/mock/app_providers.dart';
import '../../data/models/user_model.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.currentPath,
    required this.activeTabId,
    required this.child,
  });

  final String currentPath;
  final String activeTabId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final role = ref.watch(appRoleProvider);
    final isOffline = ref.watch(isOfflineProvider);

    ref.listen<int>(sessionExpiredSignalProvider, (prev, next) {
      if (prev != null && next > prev) {
        ref.read(appRoleProvider.notifier).state = AppRole.student;
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Session expired. Please sign in again.'),
            ),
          );
          context.go('/login');
        }
      }
    });

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            if (isOffline)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: t.warnTint,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: t.warn.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 15, color: t.warnText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Offline — showing cached campus state',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: t.warnText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SentryAppHeader(),
            Expanded(child: child),
            FluidWaveBottomNav(
              role: role,
              activeId: activeTabId,
              onSelectTab: (spec) => context.go(spec.route),
            ),
          ],
        ),
      ),
    );
  }
}
