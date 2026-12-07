import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_envelope.dart';
import '../../core/theme/sentry_tokens.dart';
import '../../core/widgets/sentry_button.dart';
import '../../core/widgets/sentry_card.dart';
import '../../data/mock/app_providers.dart';

class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key});

  @override
  ConsumerState<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends ConsumerState<SetPasswordScreen> {
  int _step = 1;
  String? _setupTicket;
  int _expiresInSec = 600;
  bool _loading = false;
  String? _errorMsg;

  late final TextEditingController _idCtrl;
  late final TextEditingController _tempPassCtrl;
  late final TextEditingController _newPassCtrl;
  late final TextEditingController _repeatPassCtrl;
  bool _obscureTemp = true;
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void initState() {
    super.initState();
    _idCtrl = TextEditingController();
    _tempPassCtrl = TextEditingController();
    _newPassCtrl = TextEditingController();
    _repeatPassCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _tempPassCtrl.dispose();
    _newPassCtrl.dispose();
    _repeatPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitStep1() async {
    if (_loading) return;
    final id = _idCtrl.text.trim();
    final temp = _tempPassCtrl.text;
    if (id.isEmpty || temp.isEmpty) {
      setState(() => _errorMsg = 'Enter your University ID / Guest email and temporary password.');
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      final ticket = await ref.read(authRepositoryProvider).firstLogin(
            universityId: id,
            password: temp,
          );
      if (!mounted) return;
      setState(() {
        _setupTicket = ticket.setupTicket;
        _expiresInSec = ticket.expiresInSeconds;
        _step = 2;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      String msg = e.message;
      if (e.detailCode == 'FIRST_LOGIN_EXPIRED') {
        msg = 'Temporary password expired. Request a new reset from an Administrator.';
      } else if (e.detailCode == 'FIRST_LOGIN_LOCKED') {
        msg = 'Too many failed attempts. Try again later or contact an Administrator.';
      }
      setState(() => _errorMsg = msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitStep2() async {
    if (_loading) return;
    final ticket = _setupTicket;
    final newPass = _newPassCtrl.text;
    final repeat = _repeatPassCtrl.text;

    if (ticket == null || ticket.isEmpty) {
      setState(() {
        _step = 1;
        _errorMsg = 'Setup session expired. Please verify your temporary password again.';
      });
      return;
    }
    if (newPass.runes.length < 12) {
      setState(() => _errorMsg = 'Password must be at least 12 characters.');
      return;
    }
    if (newPass != repeat) {
      setState(() => _errorMsg = 'Passwords do not match.');
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      await ref.read(authRepositoryProvider).completeFirstLogin(
            setupTicket: ticket,
            newPassword: newPass,
            repeatPassword: repeat,
          );
      // Clear setup ticket from memory immediately after completion
      _setupTicket = null;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password set! Sign in with your new credentials.'),
        ),
      );
      context.go('/login');
    } on ApiException catch (e) {
      if (!mounted) return;
      String msg = e.message;
      if (e.code == 'FIRST_LOGIN_TICKET_INVALID') {
        msg = 'Setup ticket expired or invalid. Restart first-login verification.';
        _step = 1;
        _setupTicket = null;
      } else if (e.detailCode == 'PASSWORD_SAME_AS_GENERAL') {
        msg = 'New password cannot match the temporary password.';
      } else if (e.detailCode == 'PASSWORDS_DIFFER') {
        msg = 'Passwords do not match.';
      }
      setState(() => _errorMsg = msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    final passLen = _newPassCtrl.text.runes.length;
    final matchesRepeat =
        _newPassCtrl.text.isNotEmpty && _newPassCtrl.text == _repeatPassCtrl.text;
    final meetsMinLen = passLen >= 12 && passLen <= 1024;
    final differsFromTemp =
        _newPassCtrl.text.isNotEmpty && _newPassCtrl.text != _tempPassCtrl.text;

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      InkWell(
                        onTap: () {
                          ref.read(themeModeProvider.notifier).state =
                              isDark ? ThemeMode.light : ThemeMode.dark;
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDark
                                ? Icons.dark_mode_outlined
                                : Icons.wb_sunny_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'FIRST LOGIN · STEP $_step OF 2',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: Color(0xFFFECDD3),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _step == 1
                        ? 'Verify Temporary Password'
                        : 'Choose Your New Password',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _step == 1
                        ? 'Enter your University ID (or Guest email after admin reset) and administrator-issued temporary password.'
                        : 'Setup ticket active (${(_expiresInSec / 60).round()} min validity). Set a password of 12+ characters.',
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
                      child: Row(
                        children: [
                          Icon(Icons.error_outline_rounded, size: 18, color: t.errText),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMsg!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: t.errText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SentryCard(
                    padding: const EdgeInsets.all(18),
                    child: _step == 1
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'University ID or Guest Email',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _idCtrl,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: t.text,
                                ),
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.badge_outlined,
                                    size: 19,
                                    color: t.muted,
                                  ),
                                  hintText: 'e.g. 26-04321 or guest@email.com',
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Temporary General Password',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _tempPassCtrl,
                                obscureText: _obscureTemp,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: t.text,
                                ),
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.vpn_key_outlined,
                                    size: 19,
                                    color: t.muted,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                        () => _obscureTemp = !_obscureTemp),
                                    icon: Icon(
                                      _obscureTemp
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
                                    ? 'Verifying...'
                                    : 'Continue to New Password',
                                icon: Icons.arrow_forward_rounded,
                                iconRight: true,
                                onPressed: _loading ? null : _submitStep1,
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'New Password',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _newPassCtrl,
                                obscureText: _obscure1,
                                onChanged: (_) => setState(() {}),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: t.text,
                                ),
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 19,
                                    color: t.muted,
                                  ),
                                  hintText: 'Minimum 12 characters',
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure1 = !_obscure1),
                                    icon: Icon(
                                      _obscure1
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 19,
                                      color: t.muted,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Confirm New Password',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: t.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _repeatPassCtrl,
                                obscureText: _obscure2,
                                onChanged: (_) => setState(() {}),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: t.text,
                                ),
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.verified_outlined,
                                    size: 19,
                                    color: t.muted,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure2 = !_obscure2),
                                    icon: Icon(
                                      _obscure2
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 19,
                                      color: t.muted,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: t.subtle,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: t.line),
                                ),
                                child: Column(
                                  children: [
                                    _ReqRow(
                                      text: '12 to 1024 characters (no symbol/case rules required)',
                                      met: meetsMinLen,
                                    ),
                                    const SizedBox(height: 6),
                                    _ReqRow(
                                      text: 'Differs from temporary password',
                                      met: differsFromTemp,
                                    ),
                                    const SizedBox(height: 6),
                                    _ReqRow(
                                      text: 'Confirmation password matches',
                                      met: matchesRepeat,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              SentryButton(
                                label: _loading
                                    ? 'Saving Password...'
                                    : 'Set Password & Sign In',
                                icon: Icons.check_circle_outline_rounded,
                                onPressed: _loading ? null : _submitStep2,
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

class _ReqRow extends StatelessWidget {
  const _ReqRow({required this.text, required this.met});

  final String text;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: met ? t.okTint : t.card,
            shape: BoxShape.circle,
            border: met ? null : Border.all(color: t.line),
          ),
          alignment: Alignment.center,
          child: Icon(
            met ? Icons.check_rounded : Icons.circle,
            size: met ? 11 : 6,
            color: met ? t.okText : t.muted,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: t.text,
            ),
          ),
        ),
      ],
    );
  }
}
