import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

/// An item rendered by [FUIButtonGroupTabBar].
@immutable
class FUIButtonGroupTabItem {
  const FUIButtonGroupTabItem({
    required this.icon,
    required this.label,
    this.tooltip,
  });

  final IconData icon;
  final String label;
  final String? tooltip;
}

/// A compact, horizontally scrollable tab bar with a button-group treatment.
class FUIButtonGroupTabBar extends StatelessWidget {
  const FUIButtonGroupTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.showLabels = true,
    this.alignment = AlignmentDirectional.centerStart,
    this.padding = EdgeInsets.zero,
  }) : assert(items.length > 0),
       assert(selectedIndex >= 0 && selectedIndex < items.length);

  final List<FUIButtonGroupTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool showLabels;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceAlt,
            borderRadius: BorderRadius.circular(FUITokens.radiusSm),
            border: Border.all(color: colors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(FUITokens.gap4),
            child: Align(
              alignment: alignment,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _FUIButtonGroupTabTrack(
                  items: items,
                  selectedIndex: selectedIndex,
                  showLabels: showLabels,
                  onSelected: onSelected,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FUIButtonGroupTabTrack extends StatefulWidget {
  const _FUIButtonGroupTabTrack({
    required this.items,
    required this.selectedIndex,
    required this.showLabels,
    required this.onSelected,
  });

  final List<FUIButtonGroupTabItem> items;
  final int selectedIndex;
  final bool showLabels;
  final ValueChanged<int> onSelected;

  @override
  State<_FUIButtonGroupTabTrack> createState() =>
      _FUIButtonGroupTabTrackState();
}

class _FUIButtonGroupTabTrackState extends State<_FUIButtonGroupTabTrack> {
  final GlobalKey _trackKey = GlobalKey();
  late List<GlobalKey> _buttonKeys;
  double _indicatorLeft = 0;
  double _indicatorWidth = 0;

  @override
  void initState() {
    super.initState();
    _buttonKeys = _createButtonKeys();
    _scheduleIndicatorMeasure();
  }

  @override
  void didUpdateWidget(covariant _FUIButtonGroupTabTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _buttonKeys = _createButtonKeys();
    }
    _scheduleIndicatorMeasure();
  }

  List<GlobalKey> _createButtonKeys() {
    return List<GlobalKey>.generate(widget.items.length, (_) => GlobalKey());
  }

  void _scheduleIndicatorMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final trackBox = _trackKey.currentContext?.findRenderObject();
      final buttonBox = _buttonKeys[widget.selectedIndex].currentContext
          ?.findRenderObject();
      if (trackBox is! RenderBox || buttonBox is! RenderBox) return;
      if (!trackBox.hasSize || !buttonBox.hasSize) return;

      final buttonOrigin = buttonBox.localToGlobal(Offset.zero);
      final nextLeft = trackBox.globalToLocal(buttonOrigin).dx;
      final nextWidth = buttonBox.size.width;
      if ((nextLeft - _indicatorLeft).abs() < 0.5 &&
          (nextWidth - _indicatorWidth).abs() < 0.5) {
        return;
      }
      setState(() {
        _indicatorLeft = nextLeft;
        _indicatorWidth = nextWidth;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      key: _trackKey,
      children: [
        if (_indicatorWidth > 0)
          AnimatedPositioned(
            duration: FUITokens.durationNormal,
            curve: Curves.easeOutCubic,
            left: _indicatorLeft,
            top: 0,
            bottom: 0,
            width: _indicatorWidth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(FUITokens.radiusSm),
              ),
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < widget.items.length; index++) ...[
              _FUIButtonGroupTabButton(
                key: _buttonKeys[index],
                item: widget.items[index],
                selected: widget.selectedIndex == index,
                showLabel: widget.showLabels,
                onTap: () => widget.onSelected(index),
              ),
              if (index != widget.items.length - 1)
                const SizedBox(width: FUITokens.gap4),
            ],
          ],
        ),
      ],
    );
  }
}

class _FUIButtonGroupTabButton extends StatelessWidget {
  const _FUIButtonGroupTabButton({
    super.key,
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final FUIButtonGroupTabItem item;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.textInverse : colors.textSecondary;
    return Tooltip(
      message: item.tooltip ?? item.label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(FUITokens.radiusSm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(FUITokens.radiusSm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 42, minHeight: 36),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: showLabel ? FUITokens.gap12 : 0,
              ),
              child: AnimatedDefaultTextStyle(
                duration: FUITokens.durationFast,
                curve: Curves.easeOutCubic,
                style:
                    Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                      height: 1,
                    ) ??
                    TextStyle(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                      height: 1,
                    ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, size: 18, color: foreground),
                    if (showLabel) ...[
                      const SizedBox(width: FUITokens.gap6),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
