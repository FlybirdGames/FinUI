import 'package:fin_ui/app_context.dart';
import 'package:flutter/material.dart';

/// FinUI-styled numeric slider.
class FUISlider extends StatelessWidget {
  const FUISlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: colors.primary,
        inactiveTrackColor: colors.primarySoft,
        disabledActiveTrackColor: colors.textDisabled,
        disabledInactiveTrackColor: colors.border,
        thumbColor: colors.primary,
        overlayColor: colors.primarySoft,
        valueIndicatorColor: colors.surfaceAlt,
        valueIndicatorTextStyle: TextStyle(color: colors.textPrimary),
        trackHeight: 4,
      ),
      child: Slider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        label: label,
      ),
    );
  }
}
