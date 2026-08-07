import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/location_capture.dart';
import 'package:warsha_app/core/utils/reverse_geocode.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/duotone_icon_badge.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_branch_model.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/injection_container.dart';

class ManageBranchesScreen extends StatefulWidget {
  const ManageBranchesScreen({super.key});

  @override
  State<ManageBranchesScreen> createState() => _ManageBranchesScreenState();
}

class _ManageBranchesScreenState extends State<ManageBranchesScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyWorkshopCubit>()..loadMyWorkshop(),
      child: BlocConsumer<MyWorkshopCubit, MyWorkshopState>(
        listener: (context, state) {
          if (state is MyWorkshopError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: context.appColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MyWorkshopLoading || state is MyWorkshopInitial) {
            return const DarkScaffold(
              title: 'Branches',
              body: LoadingIndicator(),
            );
          }

          final workshop = state is MyWorkshopLoaded ? state.workshop : null;
          // The workshop's own address (set at creation/edit time) isn't a
          // `WorkshopBranchModel` in the API — it lives directly on
          // `WorkshopModel`. Build a synthetic branch-shaped entry for it so
          // it shows up here as "the main branch" instead of looking like the
          // workshop has no location at all until an extra branch is added.
          final mainBranch = workshop == null
              ? null
              : WorkshopBranchModel(
                  id: workshop.id,
                  name: workshop.name,
                  city: workshop.city,
                  street: workshop.street,
                  postalCode: workshop.postalCode,
                  landmark: workshop.landmark,
                  mapsUrl: workshop.mapsUrl,
                  latitude: workshop.latitude,
                  longitude: workshop.longitude,
                  phoneNumber: workshop.phoneNumbers?.isNotEmpty ?? false
                      ? workshop.phoneNumbers!.first.number
                      : null,
                  isActive: workshop.isActive,
                );
          final extraBranches =
              workshop?.branches ?? const <WorkshopBranchModel>[];
          final branches = [
            if (mainBranch != null) mainBranch,
            ...extraBranches,
          ];

          return DarkScaffold(
            title: 'Branches',
            body: workshop == null
                ? const SizedBox.shrink()
                : Column(
                    children: [
                      Expanded(
                        child: TirePullToRefresh(
                          onRefresh: () =>
                              context.read<MyWorkshopCubit>().loadMyWorkshop(),
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                            itemCount: branches.length,
                            itemBuilder: (context, index) {
                              final isMain = index == 0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _BranchTile(
                                  branch: branches[index],
                                  isMain: isMain,
                                  onEdit: () => isMain
                                      ? context.push('/workshop/setup')
                                      : _openForm(
                                          context,
                                          workshopId: workshop.id,
                                          branch: branches[index],
                                        ),
                                  onDelete: isMain
                                      ? null
                                      : () => context
                                            .read<MyWorkshopCubit>()
                                            .deleteBranch(
                                              workshop.id,
                                              branches[index].id,
                                            ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: AppButton(
                          text: 'Add Branch',
                          onPressed: () =>
                              _openForm(context, workshopId: workshop.id),
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  void _openForm(
    BuildContext context, {
    required String workshopId,
    WorkshopBranchModel? branch,
  }) {
    final cubit = context.read<MyWorkshopCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => BlocProvider.value(
        value: cubit,
        child: _BranchFormSheet(workshopId: workshopId, branch: branch),
      ),
    );
  }
}

class _BranchTile extends StatelessWidget {
  final WorkshopBranchModel branch;
  final bool isMain;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  const _BranchTile({
    required this.branch,
    this.isMain = false,
    required this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DuotoneIconBadge(
            icon: isMain ? Icons.storefront_rounded : Icons.location_on_rounded,
            color: isMain
                ? context.appColors.secondary
                : context.appColors.glowBlue,
            size: 40,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        branch.name,
                        style: TextStyle(
                          color: context.appColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isMain)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        margin: EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: context.appColors.secondary.withValues(
                            alpha: 0.15,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 11,
                              color: context.appColors.secondary,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Primary',
                              style: TextStyle(
                                color: context.appColors.secondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (!branch.isActive)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.error.withValues(
                            alpha: 0.15,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Inactive',
                          style: TextStyle(
                            color: context.appColors.error,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  branch.displayAddress ?? 'No address set',
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 13,
                  ),
                ),
                if (branch.phoneNumber != null) ...[
                  SizedBox(height: 2),
                  Text(
                    branch.phoneNumber!,
                    style: TextStyle(
                      color: context.appColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              size: 18,
              color: context.appColors.glowBlue,
            ),
            onPressed: onEdit,
          ),
          if (onDelete != null)
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: context.appColors.error,
              ),
              onPressed: () => _confirmDelete(context),
            ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete branch',
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Remove "${branch.name}" from your workshop?',
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: context.appColors.textPrimary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete!();
            },
            child: Text(
              'Delete',
              style: TextStyle(
                color: context.appColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchFormSheet extends StatefulWidget {
  final String workshopId;
  final WorkshopBranchModel? branch;

  const _BranchFormSheet({required this.workshopId, this.branch});

  @override
  State<_BranchFormSheet> createState() => _BranchFormSheetState();
}

class _BranchFormSheetState extends State<_BranchFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.branch?.name ?? '',
  );
  late final _cityController = TextEditingController(
    text: widget.branch?.city ?? '',
  );
  late final _streetController = TextEditingController(
    text: widget.branch?.street ?? '',
  );
  late final _landmarkController = TextEditingController(
    text: widget.branch?.landmark ?? '',
  );
  late final _mapsUrlController = TextEditingController(
    text: widget.branch?.mapsUrl ?? '',
  );
  late final _phoneController = TextEditingController(
    text: widget.branch?.phoneNumber ?? '',
  );

  double? _latitude;
  double? _longitude;
  String? _resolvedAddress;
  bool _locating = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _latitude = widget.branch?.latitude;
    _longitude = widget.branch?.longitude;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _mapsUrlController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    final position = await captureCurrentPosition();
    if (!mounted) return;
    if (position == null) {
      setState(() {
        _locating = false;
        _locationError = 'Could not detect your location. Please try again.';
      });
      return;
    }
    final address = await reverseGeocode(position.latitude, position.longitude);
    if (!mounted) return;
    setState(() {
      _locating = false;
      _latitude = position.latitude;
      _longitude = position.longitude;
      _resolvedAddress = address;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<MyWorkshopCubit>();
    final name = _nameController.text.trim();
    final city = _cityController.text.trim().isEmpty
        ? null
        : _cityController.text.trim();
    final street = _streetController.text.trim().isEmpty
        ? null
        : _streetController.text.trim();
    final landmark = _landmarkController.text.trim().isEmpty
        ? null
        : _landmarkController.text.trim();
    final mapsUrl = _mapsUrlController.text.trim().isEmpty
        ? null
        : _mapsUrlController.text.trim();
    final phone = _phoneController.text.trim();

    if (widget.branch == null) {
      cubit.createBranch(
        widget.workshopId,
        CreateWorkshopBranchRequestModel(
          name: name,
          city: city,
          street: street,
          landmark: landmark,
          mapsUrl: mapsUrl,
          latitude: _latitude,
          longitude: _longitude,
          phoneNumber: phone,
        ),
      );
    } else {
      cubit.updateBranch(
        widget.workshopId,
        widget.branch!.id,
        UpdateWorkshopBranchRequestModel(
          name: name,
          city: city,
          street: street,
          landmark: landmark,
          mapsUrl: mapsUrl,
          latitude: _latitude,
          longitude: _longitude,
          phoneNumber: phone,
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.branch == null ? 'Add Branch' : 'Edit Branch',
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _nameController,
                label: 'Branch name',
                prefixIcon: const Icon(Icons.storefront_outlined),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _cityController,
                label: 'City',
                prefixIcon: const Icon(Icons.location_city_outlined),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _streetController,
                label: 'Street',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              SizedBox(height: 16),
              AppTextField(
                controller: _landmarkController,
                label: 'Near / Landmark (optional)',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              SizedBox(height: 16),
              AppTextField(
                controller: _mapsUrlController,
                label: 'Google Maps link (optional)',
                prefixIcon: Icon(Icons.map_outlined),
                keyboardType: TextInputType.url,
              ),
              SizedBox(height: 16),
              AppTextField(
                controller: _phoneController,
                label: 'Phone',
                prefixIcon: Icon(Icons.call_outlined),
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _locating ? null : _useCurrentLocation,
                  icon: _locating
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          Icons.my_location_rounded,
                          size: 18,
                          color: context.appColors.glowBlue,
                        ),
                  label: Text(
                    _latitude != null && _longitude != null
                        ? (_resolvedAddress ??
                              '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}')
                        : 'Use my current location',
                    style: TextStyle(
                      color: context.appColors.glowBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (_locationError != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    _locationError!,
                    style: TextStyle(
                      color: context.appColors.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              AppButton(text: 'Save Branch', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
