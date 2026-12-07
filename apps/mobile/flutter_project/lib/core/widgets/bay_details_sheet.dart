import 'package:flutter/material.dart';
import '../../data/models/bay_slot_model.dart';
import '../theme/sentry_tokens.dart';
import 'sentry_button.dart';
import 'sentry_pill_badge.dart';

class BayDetailsSheet extends StatelessWidget {
  const BayDetailsSheet({
    super.key,
    required this.bay,
    required this.lotName,
  });

  final BaySlotModel bay;
  final String lotName;

  static Future<void> show(
    BuildContext context, {
    required BaySlotModel bay,
    required String lotName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BayDetailsSheet(bay: bay, lotName: lotName),
    );
  }

  SentryPillTone _resolveTone(BayStatus status) {
    switch (status) {
      case BayStatus.mine:
        return SentryPillTone.danger;
      case BayStatus.available:
        return SentryPillTone.ok;
      case BayStatus.held:
      case BayStatus.reserved:
      case BayStatus.maintenance:
        return SentryPillTone.warn;
      case BayStatus.occupied:
      case BayStatus.unknown:
        return SentryPillTone.neutral;
    }
  }

  String _resolveStatusLabel(BayStatus status) {
    switch (status) {
      case BayStatus.mine:
        return 'Your Assigned Bay';
      case BayStatus.available:
        return 'Available Now';
      case BayStatus.held:
        return 'Held';
      case BayStatus.reserved:
        return 'Reserved';
      case BayStatus.occupied:
        return 'Occupied';
      case BayStatus.unknown:
        return 'Status Unknown';
      case BayStatus.maintenance:
        return 'Under Maintenance';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x47000000),
            blurRadius: 40,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: t.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Slot ${bay.code}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: t.text,
                            ),
                          ),
                          if (bay.isPwd) ...[
                            const SizedBox(width: 8),
                            const SentryPillBadge(
                              label: 'PWD',
                              tone: SentryPillTone.info,
                              icon: Icons.accessible_rounded,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$lotName · ${bay.displaySpaceCode} · ${bay.isMotorcycle ? 'Motorcycle Only' : 'Car Only'}',
                        style: TextStyle(
                          fontSize: 14,
                          color: t.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                SentryPillBadge(
                  label: _resolveStatusLabel(bay.status),
                  tone: _resolveTone(bay.status),
                  showDot: true,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.subtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.line),
              ),
              child: Column(
                children: [
                  _TelemetryRow(
                    label: 'AI Camera Telemetry',
                    value: bay.cameraOffline
                        ? 'Camera offline · awaiting signal'
                        : 'Sensed · Live occupancy',
                  ),
                  const SizedBox(height: 6),
                  _TelemetryRow(
                    label: 'Compatibility',
                    value: bay.isMotorcycle ? 'Motorcycle Only' : 'Car Only',
                  ),
                  const SizedBox(height: 6),
                  _TelemetryRow(
                    label: 'Category',
                    value: bay.isPwd ? 'Accessible PWD Bay' : 'Standard Bay',
                  ),
                  if ((bay.status == BayStatus.occupied ||
                          bay.status == BayStatus.mine) &&
                      (bay.vehicleMake != null || bay.vehicleModel != null)) ...[
                    const SizedBox(height: 6),
                    _TelemetryRow(
                      label: 'Parked Vehicle',
                      value: '${[
                        if (bay.vehicleMake != null) bay.vehicleMake,
                        if (bay.vehicleModel != null) bay.vehicleModel,
                      ].join(' ')} · ${bay.vehicleColor}',
                    ),
                  ],
                ],
              ),
            ),
            if (bay.cameraOffline) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: t.warnTint,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: t.warn.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.videocam_off_outlined, size: 16, color: t.warnText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lot camera is currently offline. Physical availability is reported as unknown.',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: t.warnText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            SentryButton(
              label: 'Close',
              variant: SentryButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryRow extends StatelessWidget {
  const _TelemetryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: t.muted,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: t.text,
            ),
          ),
        ),
      ],
    );
  }
}
