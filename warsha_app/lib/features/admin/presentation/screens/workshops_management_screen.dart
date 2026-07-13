import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/status_badge.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_workshops_cubit.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class WorkshopsManagementScreen extends StatelessWidget {
  const WorkshopsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.background,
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
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 20, bottom: 8),
                    child: Text(
                      l10n.workshops,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child:
                        BlocBuilder<AdminWorkshopsCubit, AdminWorkshopsState>(
                          builder: (context, state) {
                            if (state is AdminWorkshopsLoading) {
                              return LoadingIndicator();
                            }
                            if (state is AdminWorkshopsError) {
                              return Center(
                                child: Text(
                                  state.message,
                                  style: TextStyle(
                                    color: context.appColors.error,
                                  ),
                                ),
                              );
                            }
                            if (state is AdminWorkshopsLoaded) {
                              if (state.workshops.isEmpty) {
                                return const EmptyState(
                                  icon: Icons.store_outlined,
                                  message: 'No workshops',
                                );
                              }
                              return ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  8,
                                  20,
                                  100,
                                ),
                                itemCount: state.workshops.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final w = state.workshops[index];
                                  return _WorkshopTile(
                                    workshop: w,
                                    onSuspend: () => context
                                        .read<AdminWorkshopsCubit>()
                                        .suspendWorkshop(w.id),
                                    onRestore: () => context
                                        .read<AdminWorkshopsCubit>()
                                        .restoreWorkshop(w.id),
                                  );
                                },
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkshopTile extends StatelessWidget {
  final WorkshopModel workshop;
  final VoidCallback onSuspend;
  final VoidCallback onRestore;

  const _WorkshopTile({
    required this.workshop,
    required this.onSuspend,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.appColors.glowBlue.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.store_rounded,
                  size: 18,
                  color: context.appColors.glowBlue,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  workshop.name,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusBadge(status: workshop.approvalStatus),
            ],
          ),
          if (workshop.displayAddress != null) ...[
            SizedBox(height: 6),
            Text(
              workshop.displayAddress!,
              style: TextStyle(
                fontSize: 13,
                color: context.appColors.textTertiary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.star_rounded,
                size: 12,
                color: context.appColors.amber,
              ),
              SizedBox(width: 4),
              Text(
                '${workshop.ratingAverage.toStringAsFixed(1)} (${workshop.reviewCount})',
                style: TextStyle(
                  fontSize: 12,
                  color: context.appColors.textTertiary,
                ),
              ),
              Spacer(),
              if (workshop.approvalStatus == 'APPROVED' && workshop.isActive)
                GestureDetector(
                  onTap: onSuspend,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: context.appColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.appColors.error.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      l10n.suspend,
                      style: TextStyle(
                        color: context.appColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (workshop.approvalStatus == 'SUSPENDED')
                GestureDetector(
                  onTap: onRestore,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: context.appColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.appColors.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      l10n.restore,
                      style: TextStyle(
                        color: context.appColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
