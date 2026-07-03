/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

enum FUIIconButtonVariant { ghost, soft, outline }

class FUIIconButton extends StatelessWidget {
  const FUIIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.variant = FUIIconButtonVariant.ghost,
    this.selected = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final FUIIconButtonVariant variant;
  final bool selected;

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
    }

    final button = IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: FUITokens.iconMd),
      color: fg,
      tooltip: tooltip ?? '',
      style: IconButton.styleFrom(
        backgroundColor: bg,
        minimumSize: const Size(36, 36),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FUITokens.radiusSm),
          side: borderCol != null
              ? BorderSide(color: borderCol)
              : BorderSide.none,
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
