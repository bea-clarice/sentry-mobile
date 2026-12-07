import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_envelope.dart';
import '../../core/theme/sentry_tokens.dart';
import '../../core/widgets/plate_badge.dart';
import '../../core/widgets/sentry_button.dart';
import '../../core/widgets/sentry_card.dart';
import '../../core/widgets/sentry_pill_badge.dart';
import '../../core/widgets/sentry_segmented_control.dart';
import '../../data/mock/app_providers.dart';
import '../../data/models/rfid_model.dart';
import '../../data/models/vehicle_model.dart';

class VehiclesScreen extends ConsumerStatefulWidget {
  const VehiclesScreen({super.key});

  @override
  ConsumerState<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends ConsumerState<VehiclesScreen> {
  String _tab = 'vehicles'; // 'vehicles' | 'rfid'

  void _showVehicleDialog({VehicleModel? editing}) {
    final t = context.tokens;
    bool isMoto = editing?.isMotorcycle ?? false;
    final plateCtrl = TextEditingController(text: editing?.plateNumber ?? '');
    final makeCtrl = TextEditingController(text: editing?.make ?? '');
    final modelCtrl = TextEditingController(text: editing?.model ?? '');
    final colorCtrl = TextEditingController(text: editing?.color ?? '');
    bool saving = false;
    String? dialogError;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: t.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          editing != null
                              ? 'Edit Pending Vehicle'
                              : 'Register Vehicle',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: t.text,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Select Vehicle Type',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => isMoto = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !isMoto ? t.crimsonTint : t.subtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: !isMoto ? t.crimson : t.line,
                                width: !isMoto ? 1.6 : 1.0,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.directions_car_outlined,
                                  size: 16,
                                  color: !isMoto ? t.crimsonAccent : t.muted,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Car / SUV',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: !isMoto ? t.crimsonAccent : t.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() {
                            isMoto = true;
                            plateCtrl.clear();
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isMoto ? t.crimsonTint : t.subtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isMoto ? t.crimson : t.line,
                                width: isMoto ? 1.6 : 1.0,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.two_wheeler_rounded,
                                  size: 16,
                                  color: isMoto ? t.crimsonAccent : t.muted,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Motorcycle',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isMoto ? t.crimsonAccent : t.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isMoto) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Plate Number *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: plateCtrl,
                      textCapitalization: TextCapitalization.characters,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: t.text,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'e.g. NAK 1234',
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.warnTint,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: t.warn.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.nfc_rounded,
                            size: 16,
                            color: t.warnText,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Motorcycles use UHF RFID tags (no plate required).',
                              style: TextStyle(
                                fontSize: 11,
                                color: t.warnText,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Make',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: makeCtrl,
                              style: TextStyle(fontSize: 13, color: t.text),
                              decoration: InputDecoration(
                                hintText: isMoto ? 'Yamaha' : 'Toyota',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Model',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: modelCtrl,
                              style: TextStyle(fontSize: 13, color: t.text),
                              decoration: InputDecoration(
                                hintText: isMoto ? 'NMAX' : 'Vios',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Color',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: colorCtrl,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: const InputDecoration(hintText: 'e.g. Silver'),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      dialogError!,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: t.errText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SentryButton(
                    label: saving
                        ? 'Submitting...'
                        : (editing != null
                            ? 'Save Pending Changes'
                            : 'Submit Registration Request'),
                    onPressed: saving
                        ? null
                        : () async {
                            final plate = isMoto ? null : plateCtrl.text.trim();
                            if (!isMoto && (plate == null || plate.isEmpty)) {
                              setDialogState(() {
                                dialogError =
                                    'Plate number is required for cars.';
                              });
                              return;
                            }
                            setDialogState(() {
                              saving = true;
                              dialogError = null;
                            });
                            try {
                              final repo = ref.read(vehicleRepositoryProvider);
                              if (editing != null) {
                                await repo.updatePendingVehicle(
                                  vehicleId: editing.id,
                                  vehicleType: isMoto ? 'motorcycle' : 'car',
                                  plate: plate,
                                  make: makeCtrl.text.trim(),
                                  model: modelCtrl.text.trim(),
                                  color: colorCtrl.text.trim(),
                                );
                              } else {
                                await repo.registerVehicle(
                                  vehicleType: isMoto ? 'motorcycle' : 'car',
                                  plate: plate,
                                  make: makeCtrl.text.trim(),
                                  model: modelCtrl.text.trim(),
                                  color: colorCtrl.text.trim(),
                                );
                              }
                              ref.invalidate(myVehiclesProvider);
                              if (ctx.mounted) Navigator.of(ctx).pop();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      editing != null
                                          ? 'Pending vehicle updated.'
                                          : 'Vehicle submitted for Admin verification.',
                                    ),
                                  ),
                                );
                              }
                            } on ApiException catch (e) {
                              setDialogState(() {
                                saving = false;
                                dialogError = e.message;
                              });
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showRfidLinkDialog(List<VehicleModel> vehicles) {
    final t = context.tokens;
    final eligibleMotos =
        vehicles.where((v) => v.isMotorcycle && !v.hasRfid).toList();
    String? selectedVehicleId = eligibleMotos.firstOrNull?.id;
    final noteCtrl = TextEditingController();
    bool submitting = false;
    String? error;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: t.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Request UHF RFID Link',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                  ),
                ),
                const SizedBox(height: 8),
                if (eligibleMotos.isEmpty) ...[
                  Text(
                    'All registered motorcycles already have an RFID tag linked, or you have not registered a motorcycle yet.',
                    style: TextStyle(fontSize: 12.5, color: t.muted, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  SentryButton(
                    label: 'Close',
                    variant: SentryButtonVariant.outline,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ] else ...[
                  Text(
                    'Select Motorcycle',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedVehicleId,
                    items: [
                      for (final v in eligibleMotos)
                        DropdownMenuItem(
                          value: v.id,
                          child: Text(v.title),
                        ),
                    ],
                    onChanged: (val) =>
                        setDialogState(() => selectedVehicleId = val),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Note (Optional)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: noteCtrl,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Please issue a sticker tag',
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error!,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: t.errText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SentryButton(
                    label: submitting ? 'Requesting...' : 'Submit Link Request',
                    onPressed: submitting || selectedVehicleId == null
                        ? null
                        : () async {
                            setDialogState(() => submitting = true);
                            try {
                              await ref
                                  .read(vehicleRepositoryProvider)
                                  .requestRfidLink(
                                    vehicleId: selectedVehicleId!,
                                    note: noteCtrl.text.trim(),
                                  );
                              ref.invalidate(myRfidProvider);
                              if (ctx.mounted) Navigator.of(ctx).pop();
                            } on ApiException catch (e) {
                              setDialogState(() {
                                submitting = false;
                                error = e.message;
                              });
                            }
                          },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showReportRfidDialog(RfidCredentialModel cred) {
    final t = context.tokens;
    String kind = 'lost';
    final noteCtrl = TextEditingController();
    bool submitting = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: t.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Report RFID Issue (${cred.rfidUid})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Reporting a lost or damaged tag deactivates it immediately at campus gates.',
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
                const SizedBox(height: 12),
                SentrySegmentedControl<String>(
                  compact: true,
                  items: const {
                    'lost': 'Lost Tag',
                    'damaged': 'Damaged Tag',
                  },
                  selectedValue: kind,
                  onChanged: (v) => setDialogState(() => kind = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  style: TextStyle(fontSize: 13, color: t.text),
                  decoration: const InputDecoration(
                    hintText: 'Optional details for security office',
                  ),
                ),
                const SizedBox(height: 16),
                SentryButton(
                  label: submitting ? 'Reporting...' : 'Deactivate & Report',
                  onPressed: submitting
                      ? null
                      : () async {
                          setDialogState(() => submitting = true);
                          try {
                            await ref
                                .read(vehicleRepositoryProvider)
                                .reportRfidIssue(
                                  credentialId: cred.credentialId,
                                  kind: kind,
                                  note: noteCtrl.text.trim(),
                                );
                            ref.invalidate(myRfidProvider);
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (_) {
                            setDialogState(() => submitting = false);
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final vehiclesAsync = ref.watch(myVehiclesProvider);
    final rfidAsync = ref.watch(myRfidProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Vehicles',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (_tab == 'vehicles') {
                    _showVehicleDialog();
                  } else {
                    _showRfidLinkDialog(vehiclesAsync.valueOrNull ?? const []);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: t.crimson,
                    borderRadius: BorderRadius.circular(t.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _tab == 'vehicles' ? 'Register' : 'Link RFID',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SentrySegmentedControl<String>(
            items: const {
              'vehicles': 'My Vehicles',
              'rfid': 'RFID Tags',
            },
            selectedValue: _tab,
            onChanged: (val) => setState(() => _tab = val),
          ),
          const SizedBox(height: 14),
          if (_tab == 'vehicles')
            vehiclesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => SentryCard(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Could not load registered vehicles.',
                  style: TextStyle(color: t.muted),
                ),
              ),
              data: (vehicles) {
                if (vehicles.isEmpty) {
                  return SentryCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.directions_car_outlined,
                          size: 36,
                          color: t.muted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No vehicles registered yet',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: t.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SentryButton(
                          label: 'Register First Vehicle',
                          onPressed: () => _showVehicleDialog(),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final v in vehicles) ...[
                      _VehicleCard(
                        vehicle: v,
                        onEditPending: v.isPending
                            ? () => _showVehicleDialog(editing: v)
                            : null,
                        onRequestRemoval: v.removalRequestedAt == null
                            ? () async {
                                await ref
                                    .read(vehicleRepositoryProvider)
                                    .requestVehicleRemoval(v.id);
                                ref.invalidate(myVehiclesProvider);
                              }
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            )
          else
            rfidAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => SentryCard(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Could not load RFID credentials.',
                  style: TextStyle(color: t.muted),
                ),
              ),
              data: (overview) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (overview.credentials.isEmpty)
                    SentryCard(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        'No RFID credentials linked yet.',
                        style: TextStyle(fontSize: 12.5, color: t.muted),
                      ),
                    )
                  else
                    for (final c in overview.credentials) ...[
                      _RfidCredentialCard(
                        cred: c,
                        onReport: c.isActive
                            ? () => _showReportRfidDialog(c)
                            : null,
                      ),
                      const SizedBox(height: 10),
                    ],
                  if (overview.requests.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'RFID REQUESTS',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: t.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final r in overview.requests) ...[
                      SentryCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Request: ${r.kind.toUpperCase()}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: t.text,
                                    ),
                                  ),
                                  if (r.note != null && r.note!.isNotEmpty)
                                    Text(
                                      r.note!,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: t.muted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SentryPillBadge(
                              label: r.status.toUpperCase(),
                              tone: r.status == 'open'
                                  ? SentryPillTone.warn
                                  : SentryPillTone.ok,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    this.onEditPending,
    this.onRequestRemoval,
  });

  final VehicleModel vehicle;
  final VoidCallback? onEditPending;
  final VoidCallback? onRequestRemoval;

  SentryPillTone _statusTone(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.approved:
        return SentryPillTone.ok;
      case VehicleStatus.pending:
        return SentryPillTone.warn;
      case VehicleStatus.rejected:
      case VehicleStatus.deactivated:
        return SentryPillTone.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return SentryCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: t.crimsonTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  vehicle.isMotorcycle
                      ? Icons.two_wheeler_rounded
                      : Icons.directions_car_outlined,
                  size: 22,
                  color: t.crimsonAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${vehicle.code} · ${vehicle.isMotorcycle ? 'UHF RFID Only (No Plate)' : 'LPR Plate + Face'}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: t.muted,
                      ),
                    ),
                  ],
                ),
              ),
              SentryPillBadge(
                label: vehicle.status.label,
                tone: _statusTone(vehicle.status),
                showDot: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (vehicle.plateNumber != null &&
                  vehicle.plateNumber!.isNotEmpty)
                PlateBadge(plate: vehicle.plateNumber!),
              if (vehicle.isMotorcycle)
                SentryPillBadge(
                  label: vehicle.hasRfid ? 'RFID Linked' : 'No RFID Tag',
                  tone: vehicle.hasRfid
                      ? SentryPillTone.ok
                      : SentryPillTone.warn,
                ),
              if (vehicle.countsAtGate)
                const SentryPillBadge(
                  label: 'Gate Active',
                  tone: SentryPillTone.info,
                ),
              if (vehicle.removalRequestedAt != null)
                const SentryPillBadge(
                  label: 'Removal Requested',
                  tone: SentryPillTone.warn,
                ),
            ],
          ),
          if (vehicle.decisionReason != null &&
              vehicle.decisionReason!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: t.errTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                vehicle.decisionReason!,
                style: TextStyle(fontSize: 11.5, color: t.errText),
              ),
            ),
          ],
          if (onEditPending != null || onRequestRemoval != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (onEditPending != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onEditPending,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: t.text,
                        side: BorderSide(color: t.line),
                      ),
                      child: const Text(
                        'Edit Pending',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                if (onEditPending != null && onRequestRemoval != null)
                  const SizedBox(width: 8),
                if (onRequestRemoval != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onRequestRemoval,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: t.errText,
                        side: BorderSide(
                          color: t.err.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Text(
                        'Request Removal',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RfidCredentialCard extends StatelessWidget {
  const _RfidCredentialCard({
    required this.cred,
    this.onReport,
  });

  final RfidCredentialModel cred;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SentryCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cred.isActive ? t.okTint : t.subtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.nfc_rounded,
                  size: 20,
                  color: cred.isActive ? t.okText : t.muted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UID: ${cred.rfidUid}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: t.text,
                      ),
                    ),
                    Text(
                      cred.countsAtGate
                          ? 'Authorized for gate access'
                          : 'Inactive (${cred.lossKind ?? cred.status})',
                      style: TextStyle(fontSize: 11.5, color: t.muted),
                    ),
                  ],
                ),
              ),
              SentryPillBadge(
                label: cred.status.toUpperCase(),
                tone: cred.isActive ? SentryPillTone.ok : SentryPillTone.danger,
              ),
            ],
          ),
          if (onReport != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReport,
                icon: Icon(
                  Icons.report_problem_outlined,
                  size: 16,
                  color: t.errText,
                ),
                label: Text(
                  'Report Lost / Damaged',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: t.errText,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
