import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/network/api_envelope.dart';
import '../../core/theme/sentry_tokens.dart';
import '../../core/widgets/sentry_button.dart';
import '../../core/widgets/sentry_card.dart';
import '../../core/widgets/sentry_pill_badge.dart';
import '../../core/widgets/sentry_segmented_control.dart';
import '../../data/mock/app_providers.dart';
import '../../data/models/visitor_pass_model.dart';

class VisitorFormScreen extends ConsumerStatefulWidget {
  const VisitorFormScreen({super.key});

  @override
  ConsumerState<VisitorFormScreen> createState() => _VisitorFormScreenState();
}

class _VisitorFormScreenState extends ConsumerState<VisitorFormScreen> {
  static const _uuid = Uuid();

  String _viewTab = 'list'; // 'list' | 'form'
  GuestVisitModel? _editingVisit;

  late DateTime _visitDate;
  int _arrivalHour = 8;
  int _durationHours = 4;
  bool _withVehicle = true;
  String _vehicleType = 'car';
  String? _selectedSavedVehicleId;

  final _hostCtrl = TextEditingController(text: 'CEAFA Dean Office');
  final _purposeCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();

  bool _submitting = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visitDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    _purposeCtrl.dispose();
    _plateCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  void _startNewVisit() {
    setState(() {
      _editingVisit = null;
      _errorMsg = null;
      _purposeCtrl.clear();
      _plateCtrl.clear();
      _detailsCtrl.clear();
      _withVehicle = true;
      _selectedSavedVehicleId = null;
      _viewTab = 'form';
    });
  }

  void _startEditVisit(GuestVisitModel visit) {
    setState(() {
      _editingVisit = visit;
      _errorMsg = null;
      _visitDate = DateTime.tryParse(visit.visitDate) ?? _visitDate;
      _arrivalHour = visit.arrivalAt.toLocal().hour;
      _durationHours =
          visit.departureAt.difference(visit.arrivalAt).inHours.clamp(1, 10);
      _hostCtrl.text = visit.host;
      _purposeCtrl.text = visit.purpose;
      _withVehicle = visit.withVehicle;
      _selectedSavedVehicleId = null;
      if (visit.vehicle != null) {
        _vehicleType = visit.vehicle!.vehicleType;
        _plateCtrl.text = visit.vehicle!.plate;
        _detailsCtrl.text = visit.vehicle!.details ?? '';
      }
      _viewTab = 'form';
    });
  }

  String _formatIsoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year, now.month, now.day).add(
        const Duration(days: 30),
      ),
    );
    if (picked != null) {
      setState(() => _visitDate = picked);
    }
  }

  Future<void> _submitVisit() async {
    if (_submitting) return;
    final host = _hostCtrl.text.trim();
    final purpose = _purposeCtrl.text.trim();
    if (host.isEmpty || purpose.isEmpty) {
      setState(() => _errorMsg = 'Host and purpose are required.');
      return;
    }

    GuestVisitVehicleInfo? inlineVehicle;
    String? vehicleId;
    if (_withVehicle) {
      if (_selectedSavedVehicleId != null) {
        vehicleId = _selectedSavedVehicleId;
      } else {
        final plate = _plateCtrl.text.trim();
        if (plate.isEmpty) {
          setState(
            () => _errorMsg =
                'Enter your vehicle plate number or select a saved vehicle.',
          );
          return;
        }
        inlineVehicle = GuestVisitVehicleInfo(
          vehicleType: _vehicleType,
          plate: plate.toUpperCase(),
          details: _detailsCtrl.text.trim().isEmpty
              ? null
              : _detailsCtrl.text.trim(),
        );
      }
    }

    final arrival = DateTime(
      _visitDate.year,
      _visitDate.month,
      _visitDate.day,
      _arrivalHour,
      0,
    );
    final departure = arrival.add(Duration(hours: _durationHours));
    final visitDateStr = _formatIsoDate(_visitDate);

    setState(() {
      _submitting = true;
      _errorMsg = null;
    });

    try {
      final repo = ref.read(visitorRepositoryProvider);
      if (_editingVisit != null) {
        await repo.editGuestVisit(
          visitId: _editingVisit!.visitId,
          visitDate: visitDateStr,
          arrivalAt: arrival,
          departureAt: departure,
          purpose: purpose,
          host: host,
          withVehicle: _withVehicle,
          vehicle: inlineVehicle,
          vehicleId: vehicleId,
        );
      } else {
        await repo.createGuestVisit(
          requestId: _uuid.v4(),
          visitDate: visitDateStr,
          arrivalAt: arrival,
          departureAt: departure,
          purpose: purpose,
          host: host,
          withVehicle: _withVehicle,
          vehicle: inlineVehicle,
          vehicleId: vehicleId,
        );
      }

      ref.invalidate(guestVisitsProvider);
      ref.invalidate(guestParkingAccessProvider);
      ref.invalidate(activeGuestPassProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editingVisit != null
                ? 'Pending visit updated.'
                : 'Visit request submitted for Admin review.',
          ),
        ),
      );
      setState(() {
        _editingVisit = null;
        _viewTab = 'list';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showVisitHistoryDialog(GuestVisitModel visit) {
    final t = context.tokens;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => FutureBuilder<GuestVisitModel>(
        future: ref.read(visitorRepositoryProvider).getGuestVisitDetail(visit.visitId),
        initialData: visit,
        builder: (ctx, snap) {
          final detail = snap.data ?? visit;
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                  Text(
                    'Visit Timeline',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${detail.visitDate} · ${detail.host}',
                    style: TextStyle(fontSize: 12, color: t.muted),
                  ),
                  const SizedBox(height: 12),
                  for (final h in detail.history)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.fiber_manual_record_rounded,
                            size: 10,
                            color: t.crimsonAccent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${h.action.toUpperCase()} (${h.to})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: t.text,
                                  ),
                                ),
                                if (h.reason != null && h.reason!.isNotEmpty)
                                  Text(
                                    h.reason!,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: t.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  SentryButton(
                    label: 'Close',
                    variant: SentryButtonVariant.outline,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final visitsAsync = ref.watch(guestVisitsProvider);
    final savedVehicles = ref.watch(guestVehiclesProvider).valueOrNull ?? const [];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Campus Visits',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: t.text,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Request, edit, cancel, and track approvals',
                      style: TextStyle(fontSize: 12, color: t.muted),
                    ),
                  ],
                ),
              ),
              if (_viewTab == 'list')
                GestureDetector(
                  onTap: _startNewVisit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: t.crimson,
                      borderRadius: BorderRadius.circular(t.radiusPill),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 16, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'New Visit',
                          style: TextStyle(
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
            items: {
              'list': 'My Visits',
              'form': _editingVisit != null ? 'Edit Visit' : 'Request Visit',
            },
            selectedValue: _viewTab,
            onChanged: (val) => setState(() => _viewTab = val),
          ),
          const SizedBox(height: 14),
          if (_viewTab == 'list')
            visitsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => SentryCard(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Unable to load visits.',
                  style: TextStyle(color: t.muted),
                ),
              ),
              data: (visits) {
                if (visits.isEmpty) {
                  return SentryCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.event_note_outlined, size: 34, color: t.muted),
                        const SizedBox(height: 10),
                        Text(
                          'No visit requests yet',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: t.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SentryButton(
                          label: 'Request Campus Visit',
                          onPressed: _startNewVisit,
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final v in visits) ...[
                      _VisitCard(
                        visit: v,
                        onViewHistory: () => _showVisitHistoryDialog(v),
                        onEdit: v.canEdit ? () => _startEditVisit(v) : null,
                        onCancel: v.canCancel
                            ? () async {
                                try {
                                  await ref
                                      .read(visitorRepositoryProvider)
                                      .cancelGuestVisit(v.visitId);
                                  ref.invalidate(guestVisitsProvider);
                                  ref.invalidate(guestParkingAccessProvider);
                                  ref.invalidate(activeGuestPassProvider);
                                } on ApiException catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.message)),
                                    );
                                  }
                                }
                              }
                            : null,
                        onOpenPass: v.status == GuestVisitStatus.approved
                            ? () {
                                ref
                                    .read(selectedVisitIdProvider.notifier)
                                    .state = v.visitId;
                                ref.invalidate(activeGuestPassProvider);
                                context.go('/visitor-pass');
                              }
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            )
          else ...[
            if (_errorMsg != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: t.errTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMsg!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: t.errText,
                  ),
                ),
              ),
            SentryCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Visit Date',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(_formatIsoDate(_visitDate)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Arrival Hour',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<int>(
                              initialValue: _arrivalHour,
                              items: [
                                for (int h = 7; h <= 17; h++)
                                  DropdownMenuItem(
                                    value: h,
                                    child: Text(
                                      '${h > 12 ? h - 12 : h}:00 ${h >= 12 ? 'PM' : 'AM'}',
                                    ),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _arrivalHour = v);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Duration',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<int>(
                              initialValue: _durationHours,
                              items: const [
                                DropdownMenuItem(value: 2, child: Text('2 hours')),
                                DropdownMenuItem(value: 4, child: Text('4 hours')),
                                DropdownMenuItem(value: 6, child: Text('6 hours')),
                                DropdownMenuItem(value: 8, child: Text('8 hours')),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _durationHours = v);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Host Office / Person *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _hostCtrl,
                    style: TextStyle(fontSize: 13.5, color: t.text),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Registrar / CEAFA Dean Office',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Purpose of Visit *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: t.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _purposeCtrl,
                    style: TextStyle(fontSize: 13.5, color: t.text),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Capstone Panel Evaluation',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Bringing a vehicle on campus?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: t.text,
                      ),
                    ),
                    value: _withVehicle,
                    onChanged: (v) => setState(() => _withVehicle = v),
                  ),
                  if (_withVehicle) ...[
                    if (savedVehicles.isNotEmpty) ...[
                      Text(
                        'Use Saved Vehicle (Optional)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: t.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String?>(
                        initialValue: _selectedSavedVehicleId,
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Enter vehicle manually below'),
                          ),
                          for (final v in savedVehicles)
                            DropdownMenuItem<String?>(
                              value: v.id,
                              child: Text('${v.plateNumber} · ${v.title}'),
                            ),
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedSavedVehicleId = val),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_selectedSavedVehicleId == null) ...[
                      SentrySegmentedControl<String>(
                        compact: true,
                        items: const {
                          'car': 'Car / SUV',
                          'motorcycle': 'Motorcycle',
                        },
                        selectedValue: _vehicleType,
                        onChanged: (val) => setState(() => _vehicleType = val),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _plateCtrl,
                        textCapitalization: TextCapitalization.characters,
                        style: TextStyle(fontSize: 13.5, color: t.text),
                        decoration: const InputDecoration(
                          labelText: 'Plate Number *',
                          hintText: 'e.g. NBC 4821',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _detailsCtrl,
                        style: TextStyle(fontSize: 13.5, color: t.text),
                        decoration: const InputDecoration(
                          labelText: 'Vehicle Details (Make / Color)',
                          hintText: 'e.g. White Honda City Sedan',
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 18),
                  SentryButton(
                    label: _submitting
                        ? 'Submitting...'
                        : (_editingVisit != null
                            ? 'Save Visit Changes'
                            : 'Submit Visit Request'),
                    onPressed: _submitting ? null : _submitVisit,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.onViewHistory,
    this.onEdit,
    this.onCancel,
    this.onOpenPass,
  });

  final GuestVisitModel visit;
  final VoidCallback onViewHistory;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;
  final VoidCallback? onOpenPass;

  SentryPillTone _tone(GuestVisitStatus s) {
    switch (s) {
      case GuestVisitStatus.approved:
        return SentryPillTone.ok;
      case GuestVisitStatus.pending:
        return SentryPillTone.warn;
      case GuestVisitStatus.rejected:
      case GuestVisitStatus.cancelled:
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.purpose,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${visit.visitDate} · ${visit.timeWindowFormatted} · ${visit.host}',
                      style: TextStyle(fontSize: 11.5, color: t.muted),
                    ),
                  ],
                ),
              ),
              SentryPillBadge(
                label: visit.status.label,
                tone: _tone(visit.status),
                showDot: true,
              ),
            ],
          ),
          if (visit.vehicle != null) ...[
            const SizedBox(height: 8),
            Text(
              'Vehicle: ${visit.vehicle!.plate} (${visit.vehicle!.vehicleType.toUpperCase()})',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: t.slate,
              ),
            ),
          ],
          if (visit.decisionReason != null &&
              visit.decisionReason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: visit.status == GuestVisitStatus.rejected
                    ? t.errTint
                    : t.subtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                visit.decisionReason!,
                style: TextStyle(
                  fontSize: 11.5,
                  color: visit.status == GuestVisitStatus.rejected
                      ? t.errText
                      : t.muted,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              TextButton.icon(
                onPressed: onViewHistory,
                icon: const Icon(Icons.timeline_rounded, size: 15),
                label: const Text('Timeline'),
              ),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Edit'),
                ),
              if (onCancel != null)
                TextButton.icon(
                  onPressed: onCancel,
                  icon: Icon(Icons.cancel_outlined, size: 15, color: t.errText),
                  label: Text(
                    'Cancel',
                    style: TextStyle(color: t.errText),
                  ),
                ),
              if (onOpenPass != null)
                ElevatedButton.icon(
                  onPressed: onOpenPass,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.crimson,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 15),
                  label: const Text('Open Pass'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
