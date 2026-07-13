import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_icons.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

/// The interaction and semantics used by an [FUISelectionTile].
enum FUISelectionType { checkbox, radio }

/// A FinUI-styled checkbox or radio row with optional supporting text.
class FUISelectionTile extends StatelessWidget {
  const FUISelectionTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onChanged,
    this.subtitle,
    this.type = FUISelectionType.checkbox,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final FUISelectionType type;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = enabled ? colors.textPrimary : colors.textDisabled;
    return Semantics(
      checked: type == FUISelectionType.checkbox ? selected : null,
      selected: type == FUISelectionType.radio ? selected : null,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? () => onChanged(!selected) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: FUITokens.tileMinHeight,
            ),
            child: Padding(
              padding: FUIInsets.tile,
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: FUITokens.durationFast,
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: selected ? colors.primary : colors.surface,
                      border: Border.all(
                        color: selected ? colors.primary : colors.borderStrong,
                        width: FUITokens.borderWidth,
                      ),
                      shape: type == FUISelectionType.radio
                          ? BoxShape.circle
                          : BoxShape.rectangle,
                      borderRadius: type == FUISelectionType.checkbox
                          ? BorderRadius.circular(FUITokens.radiusXs)
                          : null,
                    ),
                    child: selected
                        ? Icon(
                            type == FUISelectionType.radio
                                ? FUIIcons.circleFilled
                                : FUIIcons.checkmarkSmall,
                            size: type == FUISelectionType.radio ? 8 : 15,
                            color: colors.textInverse,
                          )
                        : null,
                  ),
                  const SizedBox(width: FUITokens.gap10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: FUITokens.gap2),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: enabled
                                  ? colors.textTertiary
                                  : colors.textDisabled,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
