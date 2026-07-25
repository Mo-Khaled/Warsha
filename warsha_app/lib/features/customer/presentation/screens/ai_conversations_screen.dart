import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/localization/arabic_digits.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';
import 'package:warsha_app/features/ai/presentation/bloc/ai_conversations_cubit.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:warsha_app/generated/app_localizations.dart';

class AiConversationsScreen extends StatelessWidget {
  const AiConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return DarkScaffold(
      showBack: false,
      title: l10n.aiAssistant,
      actions: [
        IconButton(
          icon: Icon(
            Icons.add_rounded,
            color: context.appColors.glowBlue,
            size: 24,
          ),
          tooltip: l10n.startFirstChat,
          onPressed: () => context.go('/customer/ai/new'),
        ),
      ],
      body: BlocBuilder<AiConversationsCubit, AiConversationsState>(
        builder: (context, state) {
          if (state is AiConversationsLoading) {
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, _) => const SkeletonListItem(),
            );
          }
          if (state is AiConversationsError) {
            return Center(
              child: Text(
                state.message,
                style: TextStyle(color: context.appColors.error),
              ),
            );
          }
          if (state is AiConversationsLoaded) {
            if (state.conversations.isEmpty) {
              return EmptyState(
                icon: Icons.smart_toy_outlined,
                message: l10n.noConversationsYet,
                actionLabel: l10n.startFirstChat,
                onAction: () => context.go('/customer/ai/new'),
              );
            }
            return TirePullToRefresh(
              onRefresh: () =>
                  context.read<AiConversationsCubit>().loadConversations(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: state.conversations.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final conv = state.conversations[index];
                  return EntranceFadeSlide(
                    delay: Duration(milliseconds: 40 * index.clamp(0, 8)),
                    child: _ConversationCard(
                      conversation: conv,
                      onTap: () => context.go('/customer/ai/${conv.id}'),
                      onDelete: () => context
                          .read<AiConversationsCubit>()
                          .deleteConversation(conv.id),
                    ),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  final AiConversationSummaryModel conversation;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ConversationCard({
    required this.conversation,
    required this.onTap,
    required this.onDelete,
  });

  bool get _isVehicleScoped =>
      conversation.vehicleInfo != null || conversation.vehicleInfoAr != null;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(conversation.id),
      direction: DismissDirection.endToStart,
      background: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: context.appColors.error,
          child: Icon(
            Icons.delete_rounded,
            color: context.appColors.textPrimary,
          ),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: GlassCard(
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
                _isVehicleScoped
                    ? Icons.directions_car_filled_rounded
                    : Icons.smart_toy_rounded,
                size: 22,
                color: context.appColors.glowBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _localizedVehicleInfo(context),
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conversation.lastMessage ?? '',
                    style: TextStyle(
                      color: context.appColors.textMuted,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeago.format(
                    conversation.createdAt,
                    locale: Localizations.localeOf(context).languageCode,
                  ),
                  style: TextStyle(
                    color: context.appColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: context.appColors.textDisabled,
                  size: 18,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _localizedVehicleInfo(BuildContext context) {
    if (!_isVehicleScoped) return S.of(context)!.generalQuestion;
    return localizeDigits(
      context,
      displayName(
        context,
        conversation.vehicleInfo ?? '',
        conversation.vehicleInfoAr,
      ),
    );
  }
}
