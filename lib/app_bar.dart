import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_icon_button.dart';
import 'package:fin_ui/app_icons.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

/// Compact FinUI application bar with optional subtitle and page actions.
class FUIAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FUIAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.onBackPressed,
    this.backTooltip,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;
  final VoidCallback? onBackPressed;
  final String? backTooltip;

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final canPop = Navigator.of(context).canPop();
    final resolvedLeading =
        leading ??
        (automaticallyImplyLeading && canPop
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: FUIIconButton(
                  icon: FUIIcons.chevronLeft,
                  tooltip: backTooltip,
                  onPressed:
                      onBackPressed ?? () => Navigator.of(context).maybePop(),
                ),
              )
            : null);

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      leadingWidth: resolvedLeading == null ? 0 : 52,
      leading: resolvedLeading,
      titleSpacing: resolvedLeading == null ? FUITokens.pagePadding : 4,
      backgroundColor: colors.surface,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: colors.border)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
        ],
      ),
      actions: [
        for (final action in actions)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: FUITokens.gap8),
            child: Center(child: action),
          ),
      ],
    );
  }
}
