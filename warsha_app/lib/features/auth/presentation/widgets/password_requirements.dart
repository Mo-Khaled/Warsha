import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/generated/app_localizations.dart';

// ── Password rule helpers ────────────────────────────────────────────────────

class PasswordRules {
  static final specialCharacter = RegExp(r'[@$!%*?&#]');

  static bool hasMinLength(String value) => value.length >= 8;
  static bool hasUppercase(String value) => value.contains(RegExp(r'[A-Z]'));
  static bool hasLowercase(String value) => value.contains(RegExp(r'[a-z]'));
  static bool hasDigit(String value) => value.contains(RegExp(r'\d'));
  static bool hasSpecial(String value) => value.contains(specialCharacter);

  static bool isValid(String value) =>
      hasMinLength(value.trim()) &&
      hasUppercase(value.trim()) &&
      hasLowercase(value.trim()) &&
      hasDigit(value.trim()) &&
      hasSpecial(value.trim()) &&
      value.trim().isNotEmpty;

  static String? validate(String? value, S l10n) {
    final password = value ?? '';
    final trimmed = password.trim();
    if (password.isEmpty) return l10n.required;
    if (trimmed.isEmpty) return l10n.passwordCannotBeSpaces;
    if (!hasMinLength(trimmed)) return l10n.passwordRequirementLength;
    if (!hasUppercase(trimmed)) return l10n.passwordRequirementUppercase;
    if (!hasLowercase(trimmed)) return l10n.passwordRequirementLowercase;
    if (!hasDigit(trimmed)) return l10n.passwordRequirementNumber;
    if (!hasSpecial(trimmed)) return l10n.passwordRequirementSpecial;
    return null;
  }

  static int score(String value) {
    return [
      hasMinLength(value),
      hasUppercase(value),
      hasLowercase(value),
      hasDigit(value),
      hasSpecial(value),
    ].where((met) => met).length;
  }
}

// ── Focus-triggered popover ──────────────────────────────────────────────────

class PasswordStrengthPopover extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  const PasswordStrengthPopover({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  @override
  State<PasswordStrengthPopover> createState() =>
      _PasswordStrengthPopoverState();
}

class _PasswordStrengthPopoverState extends State<PasswordStrengthPopover> {
  bool _hasFocus = false;
  String _password = '';

  @override
  void initState() {
    super.initState();
    _hasFocus = widget.focusNode.hasFocus;
    _password = widget.controller.text;
    widget.focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onTextChange);
    super.dispose();
  }

  void _onFocusChange() => setState(() => _hasFocus = widget.focusNode.hasFocus);

  void _onTextChange() {
    if (_password != widget.controller.text) {
      setState(() => _password = widget.controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: _hasFocus
          ? _PopoverCard(password: _password)
          : SizedBox.shrink(),
    );
  }
}

// ── Popover card content ─────────────────────────────────────────────────────

class _PopoverCard extends StatelessWidget {
  final String password;

  const _PopoverCard({required this.password});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final score = PasswordRules.score(password);
    return Container(
      margin: EdgeInsets.only(top: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StrengthBar(score: score, l10n: l10n),
          SizedBox(height: 12),
          Text(
            'Your password must contain:',
            style: TextStyle(
              color: context.appColors.textPrimary.withValues(alpha: 0.6),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          _RequirementRow(
            met: PasswordRules.hasMinLength(password),
            label: l10n.passwordRequirementLength,
          ),
          _RequirementRow(
            met: PasswordRules.hasUppercase(password),
            label: l10n.passwordRequirementUppercase,
          ),
          _RequirementRow(
            met: PasswordRules.hasLowercase(password),
            label: l10n.passwordRequirementLowercase,
          ),
          _RequirementRow(
            met: PasswordRules.hasDigit(password),
            label: l10n.passwordRequirementNumber,
          ),
          _RequirementRow(
            met: PasswordRules.hasSpecial(password),
            label: l10n.passwordRequirementSpecial,
          ),
        ],
      ),
    );
  }
}

// ── 5-segment strength bar ───────────────────────────────────────────────────

class _StrengthBar extends StatelessWidget {
  final int score;
  final S l10n;

  const _StrengthBar({required this.score, required this.l10n});

  Color _segmentColor(BuildContext context, int index) {
    if (index >= score) return context.appColors.border;
    if (score <= 1) return context.appColors.error;
    if (score == 2) return Colors.orange;
    if (score == 3) return context.appColors.warning;
    if (score == 4) return context.appColors.primaryLight;
    return context.appColors.success;
  }

  String get _label {
    if (score <= 1) return l10n.passwordStrengthVeryWeak;
    if (score == 2) return l10n.passwordStrengthWeak;
    if (score == 3) return l10n.passwordStrengthFair;
    if (score == 4) return l10n.passwordStrengthGood;
    return l10n.passwordStrengthStrong;
  }

  Color _labelColor(BuildContext context) {
    if (score <= 1) return context.appColors.error;
    if (score == 2) return Colors.orange;
    if (score == 3) return context.appColors.warning;
    if (score == 4) return context.appColors.primaryLight;
    return context.appColors.success;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (i) {
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 5,
                margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
                decoration: BoxDecoration(
                  color: _segmentColor(context, i),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _label,
            key: ValueKey(score),
            style: TextStyle(
              color: _labelColor(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Single requirement row ───────────────────────────────────────────────────

class _RequirementRow extends StatelessWidget {
  final bool met;
  final String label;

  const _RequirementRow({required this.met, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: Duration(milliseconds: 200),
            child: Icon(
              met ? Icons.check_rounded : Icons.close_rounded,
              key: ValueKey(met),
              size: 16,
              color: met ? context.appColors.success : context.appColors.textSecondary,
            ),
          ),
          SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: met
                  ? context.appColors.textPrimary.withValues(alpha: 0.9)
                  : context.appColors.textPrimary.withValues(alpha: 0.4),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
