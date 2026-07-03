/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

enum FUITagVariant { neutral, primary, success, warning, danger }

class FUITag extends StatelessWidget {
  const FUITag({
    super.key,
    required this.label,
    this.icon,
    this.variant = FUITagVariant.neutral,
  });

  final String label;
  final IconData? icon;
  final FUITagVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (bg, fg) = switch (variant) {
      FUITagVariant.primary => (colors.primarySoft, colors.primary),
      FUITagVariant.success => (colors.successSoft, colors.success),
      FUITagVariant.warning => (colors.warningSoft, colors.warning),
      FUITagVariant.danger => (colors.dangerSoft, colors.danger),
      FUITagVariant.neutral => (colors.surfaceAlt, colors.textSecondary),
    };

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(FUITokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
