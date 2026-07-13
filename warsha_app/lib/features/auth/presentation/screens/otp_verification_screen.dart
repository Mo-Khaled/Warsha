import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/injection_container.dart';

// Converts Eastern Arabic–Indic numerals (٠–٩) to ASCII digits (0–9).
class _NormalizeDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = newValue.text.replaceAllMapped(
      RegExp(r'[٠١٢٣٤٥٦٧٨٩]'),
      (m) => (m[0]!.codeUnitAt(0) - 0x0660).toString(),
    );
    return normalized == newValue.text
        ? newValue
        : newValue.copyWith(text: normalized);
  }
}

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes = List.generate(6, (_) => FocusNode());
  late final List<AnimationController> _fieldControllers;
  late final List<Animation<double>> _fieldScales;
  Timer? _resendTimer;
  int _resendCountdown = 60;
  bool _canResend = false;
  String _email = '';

  @override
  void initState() {
    super.initState();
    final state = context.read<AuthBloc>().state;
    _email = state is OtpRequired ? state.email : '';
    _fieldControllers = List.generate(
      6,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 110),
      ),
    );
    _fieldScales = _fieldControllers
        .map(
          (c) => TweenSequence<double>([
            TweenSequenceItem(
              tween: Tween(
                begin: 1.0,
                end: 1.1,
              ).chain(CurveTween(curve: Curves.easeOut)),
              weight: 50,
            ),
            TweenSequenceItem(
              tween: Tween(
                begin: 1.1,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeIn)),
              weight: 50,
            ),
          ]).animate(c),
        )
        .toList();
    _loadPendingEmail();
    _startResendTimer();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusNodes[0].requestFocus(),
    );
  }

  Future<void> _loadPendingEmail() async {
    if (_email.isNotEmpty) return;
    final pending = await sl<SecureStorage>().getPendingVerificationEmail();
    if (!mounted || pending == null) return;
    setState(() => _email = pending);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    for (final c in _fieldControllers) {
      c.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendCountdown = 60;
    _canResend = false;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  void _clearFields() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes[0].requestFocus();
    setState(() {});
  }

  void _cancel() => context.read<AuthBloc>().add(CancelVerificationRequested());

  String get _otp => _controllers.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated) {
            context.go('/login');
            return;
          }
          if (state is AuthError) {
            _clearFields();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: context.appColors.error,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: context.appColors.background,
          appBar: AppBar(
            backgroundColor: context.appColors.background,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: context.appColors.textPrimary,
              ),
              onPressed: _cancel,
              tooltip: 'Back',
            ),
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        context.appColors.gradientTop,
                        context.appColors.gradientMid,
                        context.appColors.gradientBottom,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 32),

                        // ── Icon ──────────────────────────────────────────
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: context.appColors.glowBlue.withValues(
                              alpha: 0.13,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: context.appColors.glowBlue.withValues(
                                alpha: 0.35,
                              ),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: context.appColors.glowBlue.withValues(
                                  alpha: 0.18,
                                ),
                                blurRadius: 28,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.mark_email_read_outlined,
                            size: 32,
                            color: context.appColors.glowBlue,
                          ),
                        ),

                        SizedBox(height: 28),

                        // ── Title ─────────────────────────────────────────
                        Text(
                          l10n.verifyYourEmail,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ── Email subtitle ────────────────────────────────
                        _EmailSubtitle(email: _email),

                        const SizedBox(height: 40),

                        // ── OTP fields ────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(11, (i) {
                            if (i.isOdd) return const SizedBox(width: 10);
                            return _buildOtpField(i ~/ 2);
                          }),
                        ),

                        SizedBox(height: 40),

                        // ── Verify button ─────────────────────────────────
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            return AppButton(
                              text: l10n.verify,
                              onPressed: state is AuthLoading || _otp.length < 6
                                  ? null
                                  : _onVerify,
                            );
                          },
                        ),

                        SizedBox(height: 28),

                        // ── Resend row ────────────────────────────────────
                        _ResendRow(
                          canResend: _canResend,
                          countdown: _resendCountdown,
                          onResend: _email.isNotEmpty
                              ? () {
                                  context.read<AuthBloc>().add(
                                    ResendOtpRequested(email: _email),
                                  );
                                  _startResendTimer();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.otpResentSuccess),
                                      backgroundColor:
                                          context.appColors.success,
                                    ),
                                  );
                                }
                              : null,
                          l10n: l10n,
                        ),

                        SizedBox(height: 24),

                        // ── Spam hint ─────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: context.appColors.textTertiary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Can't find it? Check your spam folder.",
                              style: TextStyle(
                                color: context.appColors.textTertiary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOtpField(int index) {
    final isFilled = _controllers[index].text.isNotEmpty;
    final isComplete = _otp.length == 6;

    return ScaleTransition(
      scale: _fieldScales[index],
      child: AnimatedContainer(
        duration: Duration(milliseconds: 180),
        width: 48,
        height: 58,
        decoration: BoxDecoration(
          color: isFilled
              ? context.appColors.glowBlue.withValues(alpha: 0.08)
              : context.appColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isComplete
                ? context.appColors.success
                : isFilled
                ? context.appColors.glowBlue.withValues(alpha: 0.7)
                : context.appColors.border,
            width: isComplete || isFilled ? 2 : 1.5,
          ),
        ),
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: context.appColors.textPrimary,
          ),
          inputFormatters: [
            _NormalizeDigitsFormatter(),
            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
          ],
          decoration: const InputDecoration(
            counterText: '',
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          onChanged: (value) {
            if (value.isNotEmpty) {
              _fieldControllers[index].forward(from: 0);
              if (index < 5) _focusNodes[index + 1].requestFocus();
            } else if (index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
            setState(() {});
          },
        ),
      ),
    );
  }

  void _onVerify() {
    context.read<AuthBloc>().add(VerifyOtpRequested(email: _email, otp: _otp));
  }
}

// ── Sub-widgets ─────────────────────────────────────────────────────────────

class _EmailSubtitle extends StatelessWidget {
  final String email;
  const _EmailSubtitle({required this.email});

  @override
  Widget build(BuildContext context) {
    if (email.isEmpty) {
      return Text(
        'If this email address is associated with an account,\n'
        'a 6-digit verification code has been sent to it.\n'
        'The code expires in 5 minutes.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: context.appColors.textMuted,
          fontSize: 14,
          height: 1.6,
        ),
      );
    }

    return Column(
      children: [
        Text(
          'If this email address is associated with an account, a 6-digit verification code has been sent to',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.appColors.textMuted, fontSize: 14),
        ),
        SizedBox(height: 6),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: context.appColors.card,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: context.appColors.border),
          ),
          child: Text(
            email,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: 0.2,
            ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          'enter it below. The code expires in 5 minutes.',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.appColors.textTertiary, fontSize: 12),
        ),
      ],
    );
  }
}

class _ResendRow extends StatelessWidget {
  final bool canResend;
  final int countdown;
  final VoidCallback? onResend;
  final S l10n;

  const _ResendRow({
    required this.canResend,
    required this.countdown,
    required this.onResend,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${l10n.didntGetCode} ',
          style: TextStyle(color: context.appColors.textTertiary, fontSize: 14),
        ),
        if (canResend && onResend != null)
          GestureDetector(
            onTap: onResend,
            child: Text(
              l10n.resend,
              style: TextStyle(
                color: context.appColors.glowBlue,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          )
        else if (canResend && onResend == null)
          Text(
            l10n.resend,
            style: TextStyle(
              color: context.appColors.textDisabled,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          )
        else
          Text(
            l10n.resendIn(countdown),
            style: TextStyle(
              color: context.appColors.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
      ],
    );
  }
}
