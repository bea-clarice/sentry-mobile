import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_envelope.dart';
import '../../core/theme/sentry_tokens.dart';
import '../../core/widgets/sentry_button.dart';
import '../../core/widgets/sentry_card.dart';
import '../../data/mock/app_providers.dart';
import '../../data/models/user_model.dart';

class GuestRegisterScreen extends ConsumerStatefulWidget {
  const GuestRegisterScreen({super.key});

  @override
  ConsumerState<GuestRegisterScreen> createState() =>
      _GuestRegisterScreenState();
}

class _GuestRegisterScreenState extends ConsumerState<GuestRegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _orgCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      setState(() => _errorMsg = 'Full name, email, and password are required.');
      return;
    }
    if (pass.runes.length < 12) {
      setState(() => _errorMsg = 'Password must be at least 12 characters.');
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      final visitorRepo = ref.read(visitorRepositoryProvider);
      await visitorRepo.registerGuest(
        fullName: name,
        email: email,
        password: pass,
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        organization:
            _orgCtrl.text.trim().isEmpty ? null : _orgCtrl.text.trim(),
      );

      // Contract rule: /api/v1/guest/register returns no tokens; sign in right after
      await ref.read(authRepositoryProvider).login(
            identifier: email,
            password: pass,
          );
      ref.read(appRoleProvider.notifier).state = AppRole.guest;
      await ref.read(tokenStorageProvider).writeRole(AppRole.guest.name);
      ref.read(isOfflineProvider.notifier).state = false;
      ref.invalidate(guestProfileProvider);
      ref.invalidate(guestVisitsProvider);
      ref.invalidate(guestParkingAccessProvider);
      ref.read(liveUpdatesClientProvider).connect();

      if (!mounted) return;
      context.go('/visitor-pass');
    } on ApiException catch (e) {
      if (!mounted) return;
      String msg = e.message;
      switch (e.detailCode) {
        case 'EMAIL_IN_USE':
          msg = 'This email address is already registered. Sign in instead.';
        case 'EMAIL_INVALID':
          msg = 'Please enter a valid email address.';
        case 'PASSWORD_REJECTED':
          msg = 'Password does not meet the 12-character minimum requirement.';
        case 'PHONE_INVALID':
          msg = 'Please enter a valid contact phone number.';
        case 'FULL_NAME_INVALID':
          msg = 'Please enter your valid full name.';
      }
      setState(() => _errorMsg = msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Scaffold(
      backgroundColor: t.bg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 12,
                20,
                26,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [t.crimson, t.maroon],
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => context.go('/login'),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Back to Sign In',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'GUEST ACCESS REGISTRATION',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: Color(0xFFFECDD3),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Create Guest Account',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Register once to request campus visits, manage vehicles, and receive entry passes.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMsg != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: t.errTint,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.err.withValues(alpha: 0.4)),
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
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _LabelText('Full Name *', t),
                        TextField(
                          controller: _nameCtrl,
                          style: TextStyle(fontSize: 14, color: t.text),
                          decoration: const InputDecoration(
                            hintText: 'e.g. Marco Dimaculangan',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _LabelText('Email Address *', t),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: TextStyle(fontSize: 14, color: t.text),
                          decoration: const InputDecoration(
                            hintText: 'e.g. marco@organization.com',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _LabelText('Mobile Number (Optional)', t),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(fontSize: 14, color: t.text),
                          decoration: const InputDecoration(
                            hintText: 'e.g. +63 917 555 0142',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _LabelText('Organization / Company (Optional)', t),
                        TextField(
                          controller: _orgCtrl,
                          style: TextStyle(fontSize: 14, color: t.text),
                          decoration: const InputDecoration(
                            hintText: 'e.g. Industry Capstone Panel',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _LabelText('Password (12+ characters) *', t),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          style: TextStyle(fontSize: 14, color: t.text),
                          decoration: InputDecoration(
                            hintText: 'Minimum 12 characters',
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 19,
                                color: t.muted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SentryButton(
                          label: _loading
                              ? 'Creating Account...'
                              : 'Register & Continue',
                          icon: Icons.arrow_forward_rounded,
                          iconRight: true,
                          onPressed: _loading ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelText extends StatelessWidget {
  const _LabelText(this.text, this.t);

  final String text;
  final SentryTokens t;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: t.text,
        ),
      ),
    );
  }
}
