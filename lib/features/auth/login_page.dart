import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../data/repositories/store_repositories.dart';
import '../../state/store_providers.dart';

/// Exact replica of `.customer-signin` + `.phone-field` + `.otp-field` + `.local-code`
/// from store.css and editorial.css.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  String? _verificationId;
  String? _demoOtp;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final clean = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (clean.length < 10) {
      setState(() => _error = 'Please enter a valid 10-digit mobile number.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(authProvider.notifier).sendOtp(clean);
      setState(() {
        _verificationId = result.verificationId;
        _demoOtp = result.demoOtp;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyOtp() async {
    final vid = _verificationId;
    if (vid == null) return;
    if (_otpCtrl.text.trim().length < 6) {
      setState(() => _error = 'Enter the 6-digit verification code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).verifyOtp(
            phone: _phoneCtrl.text.trim(),
            verificationId: vid,
            otp: _otpCtrl.text.trim(),
          );
      if (mounted) {
        context.go('/account');
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasSentCode = _verificationId != null;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 54),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'CUSTOMER ACCOUNT',
                textAlign: TextAlign.center,
                style: ByHanshiTypography.eyebrow(color: c.gold, size: 11),
              ),
              const SizedBox(height: 12),
              Text(
                hasSentCode ? 'Enter verification code' : 'Sign in / Register',
                textAlign: TextAlign.center,
                style: ByHanshiTypography.serif(size: 38, color: c.ink),
              ),
              const SizedBox(height: 16),
              Text(
                hasSentCode
                    ? 'We sent a 6-digit one-time code to\n+91 ${_phoneCtrl.text.trim()}'
                    : 'Sign in with your mobile number to track orders, manage saved addresses, and view your favourites.',
                textAlign: TextAlign.center,
                style: ByHanshiTypography.sans(
                  size: 16,
                  height: 1.6,
                  color: c.muted,
                ),
              ),
              const SizedBox(height: 28),

              if (!hasSentCode) ...[
                Text(
                  'Mobile number',
                  style: ByHanshiTypography.sans(size: 15, color: c.ink),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: c.line),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border(right: BorderSide(color: c.line)),
                        ),
                        child: Text(
                          '+91',
                          style: ByHanshiTypography.sans(
                            size: 16,
                            weight: FontWeight.w600,
                            color: c.ink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          onSubmitted: (_) => _sendOtp(),
                          decoration: const InputDecoration(
                            hintText: '9014551125',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppBackendConfig.isFirebaseActive
                      ? 'A live SMS verification code will be sent via Firebase Authentication.'
                      : 'Running in Local Mimic Mode — a test OTP will appear right after clicking Continue.',
                  style: ByHanshiTypography.sans(size: 13, color: c.muted),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _sendOtp,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(_busy ? 'Sending code…' : 'Continue'),
                  ),
                ),
              ] else ...[
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  onSubmitted: (_) => _verifyOtp(),
                  style: ByHanshiTypography.sans(
                    size: 28,
                    weight: FontWeight.w600,
                    letterSpacing: 8,
                    color: c.ink,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '••••••',
                    hintStyle: ByHanshiTypography.sans(
                      size: 28,
                      letterSpacing: 8,
                      color: c.muted.withValues(alpha: 0.35),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: c.line),
                    ),
                  ),
                ),
                if (_demoOtp != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(15),
                    color: c.cream,
                    child: Text(
                      'Local test OTP code: $_demoOtp',
                      textAlign: TextAlign.center,
                      style: ByHanshiTypography.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(_busy ? 'Verifying…' : 'Verify & sign in'),
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.only(top: 18),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.line)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      GestureDetector(
                        onTap: _busy ? null : _sendOtp,
                        child: Text(
                          'Resend code',
                          style: ByHanshiTypography.sans(
                            size: 14,
                            weight: FontWeight.w700,
                            color: c.olive,
                          ).copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() {
                          _verificationId = null;
                          _demoOtp = null;
                          _otpCtrl.clear();
                        }),
                        child: Text(
                          'Use another number',
                          style: ByHanshiTypography.sans(
                            size: 14,
                            weight: FontWeight.w700,
                            color: c.olive,
                          ).copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  color: c.statusCancelledBg,
                  child: Text(
                    _error!,
                    style: ByHanshiTypography.sans(
                      size: 14,
                      color: c.statusCancelledFg,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  Text(
                    'By continuing, you agree to our ',
                    style: ByHanshiTypography.sans(size: 13, color: c.muted),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/pages/terms'),
                    child: Text(
                      'Terms & Conditions',
                      style: ByHanshiTypography.sans(size: 13, color: c.ink)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                  Text(
                    ' and ',
                    style: ByHanshiTypography.sans(size: 13, color: c.muted),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/pages/privacy'),
                    child: Text(
                      'Privacy Policy',
                      style: ByHanshiTypography.sans(size: 13, color: c.ink)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                  Text(
                    '.',
                    style: ByHanshiTypography.sans(size: 13, color: c.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
