/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

enum FUIButtonVariant { primary, secondary, ghost, danger }

class FUIButton extends StatelessWidget {
  const FUIButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = FUIButtonVariant.primary,
    this.fullWidth = false,
    this.small = false,
    this.loading = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final FUIButtonVariant variant;
  final bool fullWidth;
  final bool small;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = small ? FUITokens.smallButtonHeight : FUITokens.buttonHeight;
    final iconSize = small ? FUITokens.iconSm : FUITokens.iconMd;

    Color bg;
    Color fg;
    Color? borderCol;

    switch (variant) {
      case FUIButtonVariant.primary:
        bg = colors.primary;
        fg = colors.textInverse;
        borderCol = null;
        break;
      case FUIButtonVariant.secondary:
        bg = colors.primarySoft;
        fg = colors.primary;
        borderCol = colors.primary.withValues(alpha: 0.25);
        break;
      case FUIButtonVariant.ghost:
        bg = Colors.transparent;
        fg = colors.primary;
        borderCol = null;
        break;
      case FUIButtonVariant.danger:
        bg = colors.dangerSoft;
        fg = colors.danger;
        borderCol = colors.danger.withValues(alpha: 0.35);
        break;
    }

    final style = TextButton.styleFrom(
      minimumSize: Size(fullWidth ? double.infinity : 0, height),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: loading
          ? bg
          : variant == FUIButtonVariant.ghost
          ? Colors.transparent
          : colors.border,
      disabledForegroundColor: loading ? fg : colors.textDisabled,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FUITokens.radiusMd),
        side: borderCol != null
            ? BorderSide(color: borderCol, width: 1)
            : BorderSide.none,
      ),
      textStyle: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: small ? 13 : 15,
      ),
    );

    final leading = loading
        ? SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : icon == null
        ? null
        : Icon(icon, size: iconSize);

    final child = leading != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [leading, const SizedBox(width: 6), Text(label)],
          )
        : Text(label);

    return TextButton(
      onPressed: loading ? null : onPressed,
      style: style,
      child: child,
    );
  }
}
