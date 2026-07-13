/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

enum FUIIconButtonVariant { ghost, soft, outline, danger }

class FUIIconButton extends StatelessWidget {
  const FUIIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.variant = FUIIconButtonVariant.ghost,
    this.selected = false,
    this.loading = false,
    this.size = 36,
    this.iconSize = FUITokens.iconMd,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final FUIIconButtonVariant variant;
  final bool selected;
  final bool loading;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    Color? bg;
    Color fg;
    Color? borderCol;

    switch (variant) {
      case FUIIconButtonVariant.ghost:
        bg = null;
        fg = selected ? colors.primary : colors.textSecondary;
        borderCol = null;
        break;
      case FUIIconButtonVariant.soft:
        bg = colors.primarySoft;
        fg = colors.primary;
        borderCol = null;
        break;
      case FUIIconButtonVariant.outline:
        bg = colors.surface;
        fg = colors.textPrimary;
        borderCol = colors.border;
        break;
      case FUIIconButtonVariant.danger:
        bg = colors.dangerSoft;
        fg = colors.danger;
        borderCol = colors.danger.withValues(alpha: 0.28);
        break;
    }

    final button = SizedBox.square(
      dimension: size,
      child: IconButton(
        onPressed: loading ? null : onPressed,
        icon: loading
            ? SizedBox.square(
                dimension: iconSize,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            : Icon(icon, size: iconSize),
        color: fg,
        style: IconButton.styleFrom(
          backgroundColor: bg,
          disabledBackgroundColor: bg,
          disabledForegroundColor: loading ? fg : colors.textDisabled,
          minimumSize: Size.square(size),
          maximumSize: Size.square(size),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FUITokens.radiusSm),
            side: borderCol != null
                ? BorderSide(color: borderCol)
                : BorderSide.none,
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
