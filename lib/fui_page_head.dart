/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:flutter/material.dart';
import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_icon_button.dart';
import 'package:fin_ui/app_icons.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:fin_ui/fui_navigation.dart';

class FuiPageHead extends StatelessWidget {
  const FuiPageHead({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.actions = const [],
    this.showNavigation = true,
    this.onNavigationPressed,
  }) : assert(
         trailing == null || actions.length == 0,
         'Use either trailing or actions, not both.',
       );

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> actions;
  final bool showNavigation;
  final VoidCallback? onNavigationPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSecondaryPane = FuiNavigation.isSecondaryPane(context);
    final canPopSecondaryPane = FuiNavigation.canPopSecondaryPane(context);
    final navigationIcon = isSecondaryPane && !canPopSecondaryPane
        ? FUIIcons.close
        : FUIIcons.chevronLeft;
    final navigationTooltip = isSecondaryPane && !canPopSecondaryPane
        ? '关闭'
        : '返回';
    final trailingChild =
        trailing ??
        (actions.isEmpty
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: actions));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showNavigation) ...[
          FUIIconButton(
            icon: navigationIcon,
            tooltip: navigationTooltip,
            variant: FUIIconButtonVariant.outline,
            onPressed:
                onNavigationPressed ??
                () => FuiNavigation.closeCurrent(context),
          ),
          const SizedBox(width: FUITokens.gap8),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: FUITokens.gap4),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailingChild != null) ...[
          const SizedBox(width: FUITokens.gap12),
          trailingChild,
        ],
      ],
    );
  }
}
