import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_envelope.dart';
import '../../core/theme/sentry_tokens.dart';
import '../../core/widgets/sentry_button.dart';
import '../../core/widgets/sentry_card.dart';
import '../../core/widgets/sentry_pill_badge.dart';
import '../../data/mock/app_providers.dart';
import '../../data/models/parking_assignment_model.dart';
import 'widgets/parking_timer_ring.dart';

class MyParkingScreen extends ConsumerWidget {
  const MyParkingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final nowUtc = ref.watch(liveClockProvider);
    final liveAsync = ref.watch(liveAssignmentProvider);
    final historyAsync = ref.watch(assignmentHistoryProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Assignment',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: t.text,
                  letterSpacing: -0.4,
                ),
              ),
              IconButton(
                onPressed: () {
                  ref.invalidate(liveAssignmentProvider);
                  ref.invalidate(assignmentHistoryProvider);
                },
                icon: Icon(Icons.refresh_rounded, color: t.muted, size: 20),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 10),
          liveAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => SentryCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(
                    err is ApiException
                        ? err.message
                        : 'Could not load live assignment',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700, color: t.text),
                  ),
                  const SizedBox(height: 10),
                  SentryButton(
                    label: 'Retry',
                    onPressed: () => ref.invalidate(liveAssignmentProvider),
                  ),
                ],
              ),
            ),
            data: (assignment) {
              if (assignment == null) {
                return SentryCard(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: t.subtle,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.timer_off_outlined,
                          size: 26,
                          color: t.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Active Slot',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: t.text,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SentryButton(
                        label: 'View Lot Maps',
                        onPressed: () => context.go('/availability'),
                      ),
                    ],
                  ),
                );
              }

              final timer = computeParkingTimer(assignment, nowUtc);
              final statusLabel = timer.isExpired
                  ? 'EXPIRED'
                  : assignment.status.toUpperCase();
              final statusTone = timer.isExpired
                  ? SentryPillTone.danger
                  : (assignment.isHeld ? SentryPillTone.warn : SentryPillTone.ok);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SentryCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              assignment.spaceCode != null
                                  ? assignment.displaySpaceCode
                                  : 'UNASSIGNED',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: t.crimsonAccent,
                                letterSpacing: -0.7,
                                height: 1.05,
                              ),
                            ),
                            SentryPillBadge(
                              label: statusLabel,
                              tone: statusTone,
                              showDot: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ParkingTimerRing(
                          progress: timer.progress,
                          plate: assignment.plate,
                          isExpired: timer.isExpired,
                          isWarning: timer.isWarning,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          timer.formattedFull,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: timer.isExpired
                                ? t.errText
                                : (timer.isWarning ? t.warnText : t.text),
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          timer.isCountdown
                              ? (timer.isExpired ? 'Hold expired' : 'Hold remaining')
                              : 'Parked duration',
                          style: TextStyle(fontSize: 14.5, color: t.muted),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: t.subtle,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: t.line),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _SessionMetric(
                                  label: 'LOT',
                                  value: 'Lot ${assignment.lotCode}',
                                ),
                              ),
                              Expanded(
                                child: _SessionMetric(
                                  label: 'GATE AUTH',
                                  value: '3-Way AI',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SentryButton(
                    label: 'See Lot ${assignment.lotCode} Map',
                    icon: Icons.grid_view_rounded,
                    onPressed: () {
                      ref.read(currentLotTabProvider.notifier).state =
                          assignment.lotCode;
                      ref.read(availViewModeProvider.notifier).state = 'live';
                      context.go('/availability');
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            'HISTORY',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: t.muted,
            ),
          ),
          const SizedBox(height: 8),
          historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Text(
              err is ApiException
                  ? err.message
                  : 'Unable to load assignment history',
              style: TextStyle(fontSize: 12, color: t.errText),
            ),
            data: (items) {
              if (items.isEmpty) {
                return SentryCard(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No past assignments',
                    style: TextStyle(fontSize: 12.5, color: t.muted),
                  ),
                );
              }
              return Column(
                children: [
                  for (final item in items) ...[
                    _AssignmentHistoryCard(item: item),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AssignmentHistoryCard extends StatelessWidget {
  const _AssignmentHistoryCard({required this.item});

  final ParkingAssignmentModel item;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SentryCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: item.isActive ? t.okTint : t.subtle,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.local_parking_rounded,
              size: 19,
              color: item.isActive ? t.okText : t.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lot ${item.lotCode} · ${item.spaceCode != null ? item.displaySpaceCode : 'N/A'}',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                  ),
                ),
                if (item.plate != null && item.plate!.isNotEmpty)
                  Text(
                    item.plate!,
                    style: TextStyle(fontSize: 13.5, color: t.muted),
                  ),
              ],
            ),
          ),
          SentryPillBadge(
            label: item.status.toUpperCase(),
            tone: item.isActive ? SentryPillTone.ok : SentryPillTone.neutral,
          ),
        ],
      ),
    );
  }
}

class _SessionMetric extends StatelessWidget {
  const _SessionMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: t.muted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: t.text,
          ),
        ),
      ],
    );
  }
}
