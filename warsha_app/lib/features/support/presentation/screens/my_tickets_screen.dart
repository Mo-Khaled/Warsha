import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';
import 'package:warsha_app/features/support/presentation/bloc/support_ticket_cubit.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SupportTicketCubit>().loadMyTickets();
  }

  @override
  Widget build(BuildContext context) {
    return DarkScaffold(
      title: 'My Tickets',
      body: BlocBuilder<SupportTicketCubit, SupportTicketState>(
        builder: (context, state) {
          final tickets =
              state is SupportTicketListLoaded ? state.tickets : <SupportTicketModel>[];

          if (state is SupportTicketLoading && tickets.isEmpty) {
            return const LoadingIndicator();
          }

          if (tickets.isEmpty) {
            return const EmptyState(
              icon: Icons.support_agent_rounded,
              message: 'You haven\'t submitted any tickets yet.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            itemCount: tickets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => TicketTile(ticket: tickets[index]),
          );
        },
      ),
    );
  }
}

class TicketTile extends StatelessWidget {
  final SupportTicketModel ticket;

  const TicketTile({super.key, required this.ticket});

  Color get _statusColor {
    switch (ticket.status) {
      case 'RESOLVED':
        return AppColors.success;
      case 'IN_PROGRESS':
        return AppColors.glowBlue;
      case 'CLOSED':
        return AppColors.textMuted;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  ticket.status.replaceAll('_', ' '),
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            ticket.message,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 13,
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (ticket.adminResponse != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.darkCardHighlight,
                borderRadius: BorderRadius.circular(8),
                border: const Border(
                  left: BorderSide(color: AppColors.glowBlue, width: 3),
                ),
              ),
              child: Text(
                ticket.adminResponse!,
                style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            timeago.format(ticket.createdAt),
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
