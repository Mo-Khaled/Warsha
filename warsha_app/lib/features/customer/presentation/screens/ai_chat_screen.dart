import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:warsha_app/core/error/auth_error_codes.dart';
import 'package:warsha_app/core/localization/arabic_digits.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';
import 'package:warsha_app/features/ai/presentation/bloc/ai_chat_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

/// Sentinel the backend uses for an unlimited daily quota (see
/// `SubscriptionPlan.MaxAiMessagesPerDay` / `int.MaxValue` in the API).
const kUnlimitedAiMessageQuota = 2147483647;

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _refreshQuotaAfterResponse = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _onSend([String? text]) {
    final question = (text ?? _controller.text).trim();
    if (question.isEmpty) return;
    _controller.clear();
    _refreshQuotaAfterResponse = true;
    context.read<AiChatCubit>().sendMessage(
      question,
      uiLanguage: Localizations.localeOf(context).languageCode,
    );
  }

  void _onVehiclePicked(VehicleModel? vehicle) {
    context.read<AiChatCubit>().startDraft(
      vehicleId: vehicle?.id,
      vehicleLabel: vehicle == null ? null : _vehicleLabel(context, vehicle),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = S.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.deleteConversationTitle,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.deleteConversationWarning,
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              l10n.keepLabel,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l10n.delete,
              style: TextStyle(
                color: context.appColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final deleted = await context.read<AiChatCubit>().deleteConversation();
    if (!context.mounted) return;
    if (deleted) {
      context.pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.deleteConversationFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final canDelete = context.watch<AiChatCubit>().state is AiChatLoaded;
    return DarkScaffold(
      title: l10n.aiChat,
      actions: canDelete
          ? [
              IconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: context.appColors.error,
                  size: 22,
                ),
                onPressed: () => _confirmDelete(context),
              ),
            ]
          : null,
      body: BlocConsumer<AiChatCubit, AiChatState>(
        listener: (context, state) {
          if (state is AiChatLoaded) _scrollToBottom();
          if (state is AiChatLoaded &&
              !state.isSending &&
              _refreshQuotaAfterResponse) {
            _refreshQuotaAfterResponse = false;
            context.read<SubscriptionCubit>().refresh();
          }
        },
        builder: (context, state) {
          if (state is AiChatInitial) {
            return _VehicleResolver(onPicked: _onVehiclePicked);
          }
          if (state is AiChatLoading) return const LoadingIndicator();
          if (state is AiChatError) {
            final displayMessage = state.code == AiErrorCodes.dailyLimitReached
                ? l10n.aiDailyLimitReached(int.parse(state.message))
                : state.message;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  displayMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.appColors.error),
                ),
              ),
            );
          }
          if (state is AiChatDraft) {
            return _ChatBody(
              vehicleLabel: state.vehicleLabel,
              messages: const [],
              isSending: state.isSending,
              pendingQuestion: state.pendingQuestion,
              controller: _controller,
              scrollController: _scrollController,
              onSend: _onSend,
            );
          }
          if (state is AiChatLoaded) {
            final conversationId = state.conversation.id;
            return _ChatBody(
              vehicleLabel: _localizedConversationVehicleInfo(
                context,
                state.conversation.vehicleInfo,
                state.conversation.vehicleInfoAr,
              ),
              messages: state.conversation.messages,
              isSending: state.isSending,
              pendingQuestion: state.pendingQuestion,
              controller: _controller,
              scrollController: _scrollController,
              onSend: _onSend,
              onRefresh: () =>
                  context.read<AiChatCubit>().loadConversation(conversationId),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

String _vehicleLabel(BuildContext context, VehicleModel vehicle) {
  final name = vehicleDisplayName(context, vehicle);
  final label = name.isEmpty ? S.of(context)!.vehicle : name;
  return '$label ${localizeYear(context, vehicle.year)}';
}

String? _localizedConversationVehicleInfo(
  BuildContext context,
  String? name,
  String? nameAr,
) {
  if (name == null && nameAr == null) return null;
  return localizeDigits(context, displayName(context, name ?? '', nameAr));
}

// ── Vehicle resolution (shown while state is AiChatInitial) ─────────────────

class _VehicleResolver extends StatefulWidget {
  final ValueChanged<VehicleModel?> onPicked;
  const _VehicleResolver({required this.onPicked});

  @override
  State<_VehicleResolver> createState() => _VehicleResolverState();
}

class _VehicleResolverState extends State<_VehicleResolver> {
  bool _autoSelectScheduled = false;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final vehicleState = context.watch<VehicleListCubit>().state;

    if (vehicleState is VehicleListLoading ||
        vehicleState is VehicleListInitial) {
      return const LoadingIndicator();
    }
    if (vehicleState is VehicleListError) {
      return Center(
        child: Text(
          vehicleState.message,
          style: TextStyle(color: context.appColors.error),
        ),
      );
    }
    if (vehicleState is VehicleListLoaded) {
      final vehicles = vehicleState.vehicles;
      if (vehicles.isEmpty) {
        return EmptyState(
          icon: Icons.directions_car_outlined,
          message: l10n.addVehicleFirstForAi,
          actionLabel: l10n.addVehicle,
          onAction: () => context.push('/customer/vehicles/add'),
        );
      }
      if (vehicles.length == 1) {
        if (!_autoSelectScheduled) {
          _autoSelectScheduled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) widget.onPicked(vehicles.first);
          });
        }
        return const LoadingIndicator();
      }
      return _VehiclePickerList(vehicles: vehicles, onPicked: widget.onPicked);
    }
    return const SizedBox.shrink();
  }
}

class _VehiclePickerList extends StatelessWidget {
  final List<VehicleModel> vehicles;
  final ValueChanged<VehicleModel?> onPicked;

  const _VehiclePickerList({required this.vehicles, required this.onPicked});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      children: [
        Text(
          l10n.whichCarToAskAbout,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        ...vehicles.map(
          (v) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _VehiclePickerRow(vehicle: v, onTap: () => onPicked(v)),
          ),
        ),
        const SizedBox(height: 4),
        PressScale(
          onTap: () => onPicked(null),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Text(
                l10n.askGeneralQuestion,
                style: TextStyle(
                  color: context.appColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VehiclePickerRow extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onTap;

  const _VehiclePickerRow({required this.vehicle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.appColors.glowBlue.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.directions_car_rounded,
              color: context.appColors.glowBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _vehicleLabel(context, vehicle),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${localizeYear(context, vehicle.year)} • ${vehicle.mileage} ${S.of(context)!.km}',
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.appColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

// ── Chat body (shared by draft + loaded states) ──────────────────────────────

class _ChatBody extends StatelessWidget {
  final String? vehicleLabel;
  final List<AiMessageModel> messages;
  final bool isSending;
  final String? pendingQuestion;
  final TextEditingController controller;
  final ScrollController scrollController;
  final void Function([String? text]) onSend;

  /// Reloads the current conversation from the server. Null for a draft
  /// that hasn't been created server-side yet — nothing to refresh.
  final Future<void> Function()? onRefresh;

  const _ChatBody({
    required this.vehicleLabel,
    required this.messages,
    required this.isSending,
    required this.pendingQuestion,
    required this.controller,
    required this.scrollController,
    required this.onSend,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Column(
      children: [
        _VehicleContextBar(vehicleLabel: vehicleLabel),
        _AiQuotaLabel(),
        Expanded(
          child: messages.isEmpty && pendingQuestion == null
              ? _EmptyTranscript(
                  vehicleLabel: vehicleLabel,
                  onSuggestionTap: (text) => onSend(text),
                )
              : _buildMessageList(),
        ),
        if (isSending)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: context.appColors.glowBlue.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.smart_toy_rounded,
                    size: 16,
                    color: context.appColors.glowBlue,
                  ),
                ),
                const SizedBox(width: 10),
                const AiThinkingStatusText(),
              ],
            ),
          ),
        _ChatInput(
          controller: controller,
          enabled: !isSending,
          onSend: onSend,
          l10n: l10n,
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    final list = ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      itemCount: messages.length + (pendingQuestion == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return AiChatMessageBubble(
            message: AiMessageModel(
              id: 'pending',
              role: 'USER',
              message: pendingQuestion!,
              createdAt: DateTime.now(),
            ),
            showTimestamp: true,
          );
        }
        final message = messages[index];
        final isLastOfRun =
            index == messages.length - 1 ||
            messages[index + 1].role != message.role;
        final bubble = AiChatMessageBubble(
          message: message,
          showTimestamp: isLastOfRun,
        );
        return bubble;
      },
    );
    if (onRefresh == null) return list;
    return TirePullToRefresh(onRefresh: onRefresh!, child: list);
  }
}

class _VehicleContextBar extends StatelessWidget {
  final String? vehicleLabel;
  const _VehicleContextBar({required this.vehicleLabel});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: context.appColors.card.withValues(alpha: 0.5),
        border: Border(
          bottom: BorderSide(
            color: context.appColors.border.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            vehicleLabel == null
                ? Icons.chat_bubble_outline_rounded
                : Icons.directions_car_rounded,
            size: 15,
            color: context.appColors.glowBlue,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              vehicleLabel ?? l10n.generalQuestion,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.appColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTranscript extends StatelessWidget {
  final String? vehicleLabel;
  final ValueChanged<String> onSuggestionTap;

  const _EmptyTranscript({
    required this.vehicleLabel,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: context.appColors.glowBlue.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.build_rounded,
                color: context.appColors.glowBlue,
                size: 26,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              vehicleLabel == null
                  ? l10n.askFirstQuestionGeneral
                  : l10n.askFirstQuestionAbout(vehicleLabel!),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _SuggestionChip(
                  label: l10n.suggestedQuestionNextService,
                  onTap: onSuggestionTap,
                ),
                _SuggestionChip(
                  label: l10n.suggestedQuestionCheckEngine,
                  onTap: onSuggestionTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final ValueChanged<String> onTap;

  const _SuggestionChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () => onTap(label),
      scaleTo: 0.95,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: context.appColors.card.withValues(alpha: 0.66),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: context.appColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class AiChatMessageBubble extends StatelessWidget {
  final AiMessageModel message;
  final bool showTimestamp;
  const AiChatMessageBubble({
    super.key,
    required this.message,
    required this.showTimestamp,
  });

  bool get _isUser => message.role == 'USER';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: _isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: _isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!_isUser) ...[
                Container(
                  width: 28,
                  height: 28,
                  margin: const EdgeInsets.only(right: 6, bottom: 4),
                  decoration: BoxDecoration(
                    color: context.appColors.glowBlue.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.smart_toy_rounded,
                    size: 14,
                    color: context.appColors.glowBlue,
                  ),
                ),
              ],
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72,
                ),
                decoration: BoxDecoration(
                  color: _isUser
                      ? context.appColors.glowBlue
                      : context.appColors.card,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(_isUser ? 18 : 4),
                    bottomRight: Radius.circular(_isUser ? 4 : 18),
                  ),
                  border: _isUser
                      ? null
                      : Border.all(color: context.appColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.message,
                      style: TextStyle(
                        fontSize: 14,
                        color: context.appColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                    if (!_isUser && message.sources.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Divider(height: 1, color: context.appColors.border),
                      const SizedBox(height: 8),
                      Text(
                        S.of(context)!.sources,
                        style: TextStyle(
                          color: context.appColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final source in message.sources)
                            _SourceChip(source: source),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showTimestamp)
          Align(
            alignment: _isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                top: 2,
                bottom: 6,
                left: _isUser ? 0 : 34,
                right: _isUser ? 4 : 0,
              ),
              child: Text(
                timeago.format(
                  message.createdAt,
                  locale: Localizations.localeOf(context).languageCode,
                ),
                style: TextStyle(
                  color: context.appColors.textTertiary,
                  fontSize: 10,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.source});

  final AiSourceModel source;

  Future<void> _open() async {
    final uri = Uri.tryParse(source.url);
    if (uri == null || uri.scheme != 'https') return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Semantics(
      button: true,
      link: true,
      label: l10n.openSource(source.title),
      child: PressScale(
        onTap: _open,
        haptic: false,
        scaleTo: 0.97,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 190),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: context.appColors.glowBlue.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: context.appColors.glowBlue.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.open_in_new_rounded,
                size: 12,
                color: context.appColors.glowBlue,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  source.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AiThinkingStatusText extends StatefulWidget {
  const AiThinkingStatusText({super.key});

  @override
  State<AiThinkingStatusText> createState() => _AiThinkingStatusTextState();
}

class _AiThinkingStatusTextState extends State<AiThinkingStatusText> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) setState(() => _index = (_index + 1) % 3);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final messages = [
      l10n.thinkingCheckingBasics,
      l10n.thinkingSimpleSteps,
      l10n.thinkingSafestCheck,
    ];
    return Text(
      messages[_index],
      style: TextStyle(color: context.appColors.textMuted, fontSize: 13),
    );
  }
}

class _AiQuotaLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<SubscriptionCubit>().state;
    if (state is! SubscriptionLoaded) return const SizedBox.shrink();
    final remaining = state.features.remainingAiMessages;
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: AiQuotaText(remaining: remaining),
      ),
    );
  }
}

class AiQuotaText extends StatelessWidget {
  const AiQuotaText({super.key, required this.remaining});

  final int remaining;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final value = remaining == kUnlimitedAiMessageQuota
        ? l10n.unlimited
        : localizeDigits(context, l10n.aiMessagesLeft(remaining));
    return Text(
      value,
      style: TextStyle(color: context.appColors.textTertiary, fontSize: 11),
    );
  }
}

class _ChatInput extends StatefulWidget {
  final TextEditingController controller;
  final bool enabled;
  final void Function([String? text]) onSend;
  final S l10n;

  const _ChatInput({
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.l10n,
  });

  @override
  State<_ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<_ChatInput> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final canSend = widget.enabled && widget.controller.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.appColors.card,
        border: Border(
          top: BorderSide(
            color: context.appColors.border.withValues(alpha: 0.7),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                enabled: widget.enabled,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: widget.l10n.askAboutYourVehicle,
                  hintStyle: TextStyle(color: context.appColors.textDisabled),
                  filled: true,
                  fillColor: context.appColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: canSend ? () => widget.onSend() : null,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: canSend
                      ? context.appColors.glowBlue
                      : context.appColors.border,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.send_rounded,
                  size: 20,
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
