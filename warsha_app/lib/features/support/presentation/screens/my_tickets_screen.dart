import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  late final StreamSubscription<RefreshDomain> _refreshSubscription;

  @override
  void initState() {
    super.initState();
    context.read<SupportTicketCubit>().loadMyTickets();
    _refreshSubscription = sl<DomainRefreshNotifier>().changes
        .where((domain) => domain == RefreshDomain.support)
        .listen((_) {
          if (mounted) context.read<SupportTicketCubit>().loadMyTickets();
        });
  }

  @override
  void dispose() {
    _refreshSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: S.of(context)!.myTickets,
      body: BlocBuilder<SupportTicketCubit, SupportTicketState>(
        builder: (context, state) {
          final tickets = state is SupportTicketListLoaded
              ? state.tickets
              : <SupportTicketModel>[];

          if (state is SupportTicketLoading && tickets.isEmpty) {
            return LoadingIndicator();
          }

          if (tickets.isEmpty) {
            return EmptyState(
              icon: Icons.support_agent_rounded,
              message: S.of(context)!.noTicketsYet,
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
            itemCount: tickets.length,
            separatorBuilder: (_, _) => SizedBox(height: 10),
            itemBuilder: (context, index) => TicketTile(ticket: tickets[index]),
          );
        },
      ),
    );
  }
}

class TicketTile extends StatelessWidget {
  final SupportTicketModel ticket;

  TicketTile({super.key, required this.ticket});

  Color _statusColor(BuildContext context) {
    switch (ticket.status) {
      case 'RESOLVED':
        return context.appColors.success;
      case 'IN_PROGRESS':
        return context.appColors.glowBlue;
      case 'CLOSED':
        return context.appColors.textMuted;
      default:
        return context.appColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/support/tickets/${ticket.id}'),
      child: GlassCard(
        enableBlur: false,
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ticket.subject,
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    ticket.status.replaceAll('_', ' '),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            Text(
              ticket.message,
              style: TextStyle(
                color: context.appColors.textMuted,
                fontSize: 13,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (ticket.adminResponse != null) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.appColors.cardHighlight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border(
                    left: BorderSide(
                      color: context.appColors.glowBlue,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  ticket.adminResponse!,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            SizedBox(height: 6),
            Text(
              timeago.format(
                ticket.createdAt,
                locale: Localizations.localeOf(context).languageCode,
              ),
              style: TextStyle(
                color: context.appColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
