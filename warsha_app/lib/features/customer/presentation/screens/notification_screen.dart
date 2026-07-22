import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/notification/data/models/notification_model.dart';
import 'package:warsha_app/features/notification/presentation/bloc/notification_cubit.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:warsha_app/generated/app_localizations.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return DarkScaffold(
      title: l10n.notifications,
      actions: [
        TextButton(
          onPressed: () => context.read<NotificationCubit>().markAllRead(),
          child: Text(
            l10n.readAll,
            style: TextStyle(
              color: context.appColors.glowBlue,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) return LoadingIndicator();
          if (state is NotificationError) {
            return Center(
              child: Text(
                state.message,
                style: TextStyle(color: context.appColors.error),
              ),
            );
          }
          if (state is NotificationLoaded) {
            if (state.notifications.isEmpty) {
              return EmptyState(
                icon: Icons.notifications_none_rounded,
                message: l10n.noNotifications,
              );
            }
            return TirePullToRefresh(
              onRefresh: () =>
                  context.read<NotificationCubit>().loadNotifications(),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: state.notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final notif = state.notifications[index];
                  return _NotificationTile(
                    notification: notif,
                    onTap: () =>
                        context.read<NotificationCubit>().markRead(notif.id),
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

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  IconData get _icon {
    switch (notification.type) {
      case 'BOOKING':
        return Icons.calendar_today_rounded;
      case 'REVIEW':
        return Icons.star_rounded;
      case 'REMINDER':
        return Icons.alarm_rounded;
      case 'PAYMENT':
        return Icons.payment_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _iconColor(BuildContext context) {
    switch (notification.type) {
      case 'BOOKING':
        return context.appColors.glowBlue;
      case 'REVIEW':
        return context.appColors.warning;
      case 'REMINDER':
        return context.appColors.secondary;
      case 'PAYMENT':
        return context.appColors.success;
      default:
        return context.appColors.glowBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;
    final iconColor = _iconColor(context);

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 18, color: iconColor),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 14,
                      fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: TextStyle(
                      color: context.appColors.textMuted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6),
                  Text(
                    timeago.format(notification.createdAt, locale: Localizations.localeOf(context).languageCode),
                    style: TextStyle(
                      color: context.appColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (unread)
              Container(
                width: 8,
                height: 8,
                margin: EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: context.appColors.glowBlue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
