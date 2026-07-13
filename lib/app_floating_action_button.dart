import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

/// Compact FinUI floating action button backed by the package color tokens.
class FUIFloatingActionButton extends StatelessWidget {
  const FUIFloatingActionButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.heroTag,
    this.small = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Object? heroTag;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: onPressed,
      tooltip: tooltip,
      mini: small,
      backgroundColor: colors.primary,
      foregroundColor: colors.textInverse,
      focusColor: colors.primaryHover,
      hoverColor: colors.primaryHover,
      splashColor: colors.primaryPressed,
      elevation: 2,
      hoverElevation: 3,
      highlightElevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FUITokens.radiusMd),
      ),
      child: Icon(icon, size: small ? FUITokens.iconMd : FUITokens.iconLg),
    );
  }
}
