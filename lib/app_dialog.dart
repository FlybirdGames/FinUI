import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

/// FinUI dialog surface with consistent title, content, and action spacing.
class FUIDialog extends StatelessWidget {
  const FUIDialog({
    super.key,
    required this.title,
    required this.content,
    this.subtitle,
    this.icon,
    this.actions = const [],
    this.scrollable = false,
    this.maxWidth = 520,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget content;
  final List<Widget> actions;
  final bool scrollable;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mediaQuery = MediaQuery.of(context);
    final availableHeight =
        mediaQuery.size.height - mediaQuery.padding.vertical - FUITokens.gap32;

    Widget resolvedContent = Padding(
      padding: const EdgeInsets.all(FUITokens.gap16),
      child: content,
    );
    if (scrollable) {
      resolvedContent = SingleChildScrollView(child: resolvedContent);
    }

    return Dialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(FUITokens.gap16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FUITokens.radiusLg),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: availableHeight.clamp(240, double.infinity),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                FUITokens.gap16,
                FUITokens.gap16,
                FUITokens.gap16,
                FUITokens.gap14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.primarySoft,
                        borderRadius: BorderRadius.circular(FUITokens.radiusSm),
                      ),
                      child: Icon(
                        icon,
                        size: FUITokens.iconMd,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: FUITokens.gap10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: FUITokens.gap4),
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.border),
            Flexible(child: resolvedContent),
            if (actions.isNotEmpty) ...[
              Divider(height: 1, color: colors.border),
              Padding(
                padding: const EdgeInsets.all(FUITokens.gap12),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: FUITokens.gap8,
                  runSpacing: FUITokens.gap8,
                  children: actions,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
