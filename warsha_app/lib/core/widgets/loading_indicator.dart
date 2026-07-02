import 'package:flutter/material.dart';
import 'package:warsha_app/core/widgets/loaders/tire_loading_indicator.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: TireLoadingIndicator());
  }
}
