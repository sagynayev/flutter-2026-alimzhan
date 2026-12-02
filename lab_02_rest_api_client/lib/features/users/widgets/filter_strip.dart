import 'package:flutter/material.dart';

class FilterStrip extends StatelessWidget {
  const FilterStrip({super.key, required this.city});
  final String? city;

  @override
  Widget build(BuildContext context) {
    final value = city;
    if (value == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text('City: $value'),
    );
  }
}
