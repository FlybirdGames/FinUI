/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:flutter/material.dart';
import 'package:fin_ui/app_bottom_tab_bar.dart';
import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_icons.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:fin_ui/fui_theme.dart';

enum FuiNavigationLayout { bottomBar, rail, split }

enum FuiCompactDetailPresentation { auto, push, bottomSheet, dialog }

abstract final class FuiNavigation {
  const FuiNavigation._();

  static FuiNavigationLayout resolve(
    BuildContext context, {
    FuiNavigationBreakpoints breakpoints = const FuiNavigationBreakpoints(),
    bool enableSplit = false,
  }) {
    return breakpoints.resolveForSize(
      MediaQuery.sizeOf(context),
      enableSplit: enableSplit,
    );
  }

  static bool isSplit(
    BuildContext context, {
    FuiNavigationBreakpoints breakpoints = const FuiNavigationBreakpoints(),
  }) {
    return resolve(context, breakpoints: breakpoints, enableSplit: true) ==
        FuiNavigationLayout.split;
  }

  static bool isSecondaryPane(BuildContext context) {
    return _FuiSecondaryPaneScope.maybeOf(context)?.isSecondaryPane ?? false;
  }

  static bool canPopSecondaryPane(BuildContext context) {
    return _FuiSecondaryPaneScope.maybeOf(context)?.canPop ?? false;
  }

  static void closeCurrent(BuildContext context, {bool force = false}) {
    final secondaryScope = _FuiSecondaryPaneScope.maybeOf(context);
    if (secondaryScope?.isSecondaryPane ?? false) {
      secondaryScope!.close();
      return;
    }
    final navigator = Navigator.of(context);
    if (force) {
      if (navigator.canPop()) navigator.pop();
      return;
    }
    navigator.maybePop();
  }

  static Future<void> openDetail(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    FuiCompactDetailPresentation compactPresentation =
        FuiCompactDetailPresentation.auto,
    FuiNavigationBreakpoints breakpoints = const FuiNavigationBreakpoints(),
    bool fullscreenDialog = false,
    bool barrierDismissible = true,
    bool preferSecondaryPane = true,
    bool useSafeArea = true,
  }) async {
    final detailBuilder = useSafeArea
        ? (BuildContext context) =>
              FuiNavigationContent(child: Builder(builder: builder))
        : builder;
    final scope = _FuiNavigationScope.maybeOf(context);
    if (preferSecondaryPane && scope?.layout == FuiNavigationLayout.split) {
      await scope!.showSecondary(
        detailBuilder,
        replace: !FuiNavigation.isSecondaryPane(context),
      );
      return;
    }
    final resolvedPresentation = _resolveDetailPresentation(
      compactPresentation,
    );
    switch (resolvedPresentation) {
      case FuiCompactDetailPresentation.auto:
        throw StateError('FuiCompactDetailPresentation.auto was not resolved.');
      case FuiCompactDetailPresentation.push:
        await Navigator.of(context).push<void>(
          FuiPageRoute<void>(
            fullscreenDialog: fullscreenDialog,
            builder: detailBuilder,
          ),
        );
      case FuiCompactDetailPresentation.bottomSheet:
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: useSafeArea,
          builder: (context) => FractionallySizedBox(
            heightFactor: 0.88,
            child: Builder(builder: builder),
          ),
        );
      case FuiCompactDetailPresentation.dialog:
        await showDialog<void>(
          context: context,
          barrierDismissible: barrierDismissible,
          builder: (context) => Dialog(
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720, maxHeight: 720),
              child: Builder(builder: builder),
            ),
          ),
        );
    }
  }

  static FuiCompactDetailPresentation _resolveDetailPresentation(
    FuiCompactDetailPresentation presentation,
  ) {
    if (presentation != FuiCompactDetailPresentation.auto) {
      return presentation;
    }
    return FuiCompactDetailPresentation.push;
  }
}

/// Applies the system insets expected by content hosted in FinUI navigation.
///
/// [FuiNavigationShell] and [FuiNavigation.openDetail] apply this widget by
/// default. It remains public for custom navigation hosts that need the same
/// layout contract.
class FuiNavigationContent extends StatelessWidget {
  const FuiNavigationContent({
    super.key,
    required this.child,
    this.left = true,
    this.top = true,
    this.right = true,
    this.bottom = true,
    this.minimum = EdgeInsets.zero,
    this.maintainBottomViewPadding = false,
  });

  final Widget child;
  final bool left;
  final bool top;
  final bool right;
  final bool bottom;
  final EdgeInsets minimum;
  final bool maintainBottomViewPadding;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: SafeArea(
        left: left,
        top: top,
        right: right,
        bottom: bottom,
        minimum: minimum,
        maintainBottomViewPadding: maintainBottomViewPadding,
        child: child,
      ),
    );
  }
}

@immutable
class FuiNavigationDestination {
  const FuiNavigationDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.tooltip,
    this.showBadge = false,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? tooltip;
  final bool showBadge;

  FUIBottomTabItem toBottomTabItem() {
    return FUIBottomTabItem(
      icon: icon,
      selectedIcon: selectedIcon,
      label: label,
    );
  }
}

@immutable
class FuiNavigationItem {
  const FuiNavigationItem({
    required this.destination,
    required this.page,
    this.secondaryPage,
  });

  final FuiNavigationDestination destination;
  final Widget page;
  final Widget? secondaryPage;
}

@immutable
class FuiNavigationBreakpoints {
  const FuiNavigationBreakpoints({
    this.railWidth = 720,
    this.extendedRailWidth = 1100,
    this.splitWidth = 900,
    this.splitMinHeight = 600,
    this.splitMinAspectRatio = 1.2,
  });

  final double railWidth;
  final double extendedRailWidth;
  final double splitWidth;
  final double splitMinHeight;
  final double splitMinAspectRatio;

  FuiNavigationLayout resolve(double width, {bool enableSplit = false}) {
    if (enableSplit && width >= splitWidth) {
      return FuiNavigationLayout.split;
    }
    if (width >= railWidth) {
      return FuiNavigationLayout.rail;
    }
    return FuiNavigationLayout.bottomBar;
  }

  FuiNavigationLayout resolveForSize(Size size, {bool enableSplit = false}) {
    final isLargeLandscape =
        size.width >= splitWidth &&
        size.height >= splitMinHeight &&
        size.width / size.height >= splitMinAspectRatio;
    if (enableSplit && isLargeLandscape) {
      return FuiNavigationLayout.split;
    }
    return resolve(size.width);
  }

  bool shouldExtendRail(Size size) {
    return size.width >= extendedRailWidth;
  }
}

@immutable
class FuiSplitNavigationPlan {
  const FuiSplitNavigationPlan({
    this.masterWidth = 420,
    this.minDetailWidth = 560,
    this.supplementaryWidth = 420,
    this.minSupplementaryWidth = 420,
    this.placeholder,
    this.placeholderData = const FuiSecondaryPlaceholderData(),
  });

  final double masterWidth;
  final double minDetailWidth;
  final double supplementaryWidth;
  final double minSupplementaryWidth;
  final Widget? placeholder;
  final FuiSecondaryPlaceholderData placeholderData;

  double get minThreePaneWidth {
    return masterWidth + minDetailWidth + minSupplementaryWidth;
  }
}

@immutable
class FuiSecondaryPlaceholderData {
  const FuiSecondaryPlaceholderData({
    this.icon = FUIIcons.open,
    this.title = '选择内容',
    this.subtitle = '打开内容后在这里显示详情',
  });

  final IconData icon;
  final String title;
  final String subtitle;
}

class FuiNavigationShell extends StatefulWidget {
  const FuiNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
    this.breakpoints = const FuiNavigationBreakpoints(),
    this.enableRail = true,
    this.extendedRail = false,
    this.autoExtendRail = false,
    this.railHeader,
    this.railFooter,
    this.defaultSecondaryPage,
    this.splitPlan = const FuiSplitNavigationPlan(),
    this.useSafeArea = true,
  });

  FuiNavigationShell.legacy({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required List<FuiNavigationDestination> destinations,
    required List<Widget> pages,
    this.breakpoints = const FuiNavigationBreakpoints(),
    this.enableRail = true,
    this.extendedRail = false,
    this.autoExtendRail = false,
    this.railHeader,
    this.railFooter,
    this.defaultSecondaryPage,
    this.splitPlan = const FuiSplitNavigationPlan(),
    this.useSafeArea = true,
  }) : assert(destinations.length == pages.length),
       items = [
         for (var i = 0; i < destinations.length; i++)
           FuiNavigationItem(destination: destinations[i], page: pages[i]),
       ];

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<FuiNavigationItem> items;
  final FuiNavigationBreakpoints breakpoints;
  final bool enableRail;
  final bool extendedRail;
  final bool autoExtendRail;
  final Widget? railHeader;
  final Widget? railFooter;
  final Widget? defaultSecondaryPage;
  final FuiSplitNavigationPlan splitPlan;
  final bool useSafeArea;

  @override
  State<FuiNavigationShell> createState() => _FuiNavigationShellState();
}

class _FuiNavigationShellState extends State<FuiNavigationShell> {
  final GlobalKey<_FuiSecondaryNavigatorState> _secondaryNavigatorKey =
      GlobalKey<_FuiSecondaryNavigatorState>();
  int _secondaryResetVersion = 0;

  Future<void> _showSecondary(WidgetBuilder builder, {bool replace = false}) {
    return _secondaryNavigatorKey.currentState?.showDetail(
          builder,
          replace: replace,
        ) ??
        Future<void>.value();
  }

  void _handleSelected(int index) {
    if (index != widget.selectedIndex) {
      setState(() {
        _secondaryResetVersion++;
      });
    }
    widget.onSelected(index);
  }

  Size _resolveSize(BoxConstraints constraints, Size mediaSize) {
    return Size(
      constraints.maxWidth.isFinite ? constraints.maxWidth : mediaSize.width,
      constraints.maxHeight.isFinite ? constraints.maxHeight : mediaSize.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = _resolveSize(constraints, MediaQuery.sizeOf(context));
        final layout = widget.breakpoints.resolveForSize(
          size,
          enableSplit: true,
        );
        final extendedRail =
            widget.extendedRail ||
            (widget.autoExtendRail &&
                widget.breakpoints.shouldExtendRail(size));
        final child =
            widget.enableRail && layout != FuiNavigationLayout.bottomBar
            ? _FuiRailScaffold(
                selectedIndex: widget.selectedIndex,
                onSelected: _handleSelected,
                items: widget.items,
                layout: layout,
                splitPlan: widget.splitPlan,
                extended: extendedRail,
                header: widget.railHeader,
                footer: widget.railFooter,
                defaultSecondaryPage: widget.defaultSecondaryPage,
                secondaryNavigatorKey: _secondaryNavigatorKey,
                secondaryResetVersion: _secondaryResetVersion,
                useSafeArea: widget.useSafeArea,
              )
            : _FuiBottomBarScaffold(
                selectedIndex: widget.selectedIndex,
                onSelected: _handleSelected,
                items: widget.items,
                useSafeArea: widget.useSafeArea,
              );
        return _FuiNavigationScope(
          layout: layout,
          showSecondary: _showSecondary,
          child: child,
        );
      },
    );
  }
}

class _FuiNavigationScope extends InheritedWidget {
  const _FuiNavigationScope({
    required this.layout,
    required this.showSecondary,
    required super.child,
  });

  final FuiNavigationLayout layout;
  final Future<void> Function(WidgetBuilder builder, {bool replace})
  showSecondary;

  static _FuiNavigationScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_FuiNavigationScope>();
  }

  @override
  bool updateShouldNotify(_FuiNavigationScope oldWidget) {
    return layout != oldWidget.layout ||
        showSecondary != oldWidget.showSecondary;
  }
}

class _FuiBottomBarScaffold extends StatelessWidget {
  const _FuiBottomBarScaffold({
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
    required this.useSafeArea,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<FuiNavigationItem> items;
  final bool useSafeArea;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FuiNavigationContent(
        top: useSafeArea,
        left: useSafeArea,
        right: useSafeArea,
        bottom: false,
        child: RepaintBoundary(
          child: IndexedStack(
            index: selectedIndex,
            children: items.map((item) => item.page).toList(growable: false),
          ),
        ),
      ),
      bottomNavigationBar: FUIBottomTabBar(
        selectedIndex: selectedIndex,
        onSelected: onSelected,
        items: items
            .map((item) => item.destination.toBottomTabItem())
            .toList(growable: false),
      ),
    );
  }
}

class _FuiRailScaffold extends StatelessWidget {
  const _FuiRailScaffold({
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
    required this.layout,
    required this.splitPlan,
    required this.extended,
    this.header,
    this.footer,
    this.defaultSecondaryPage,
    this.secondaryNavigatorKey,
    this.secondaryResetVersion = 0,
    required this.useSafeArea,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<FuiNavigationItem> items;
  final FuiNavigationLayout layout;
  final FuiSplitNavigationPlan splitPlan;
  final bool extended;
  final Widget? header;
  final Widget? footer;
  final Widget? defaultSecondaryPage;
  final GlobalKey<_FuiSecondaryNavigatorState>? secondaryNavigatorKey;
  final int secondaryResetVersion;
  final bool useSafeArea;

  @override
  Widget build(BuildContext context) {
    final selectedItem = items[selectedIndex];
    final primary = FuiNavigationContent(
      left: false,
      top: useSafeArea,
      right: useSafeArea && layout != FuiNavigationLayout.split,
      bottom: useSafeArea,
      child: RepaintBoundary(
        child: IndexedStack(
          index: selectedIndex,
          children: items.map((item) => item.page).toList(growable: false),
        ),
      ),
    );
    final secondary =
        selectedItem.secondaryPage ??
        defaultSecondaryPage ??
        FuiSecondaryPlaceholder(data: splitPlan.placeholderData);

    return Scaffold(
      body: Row(
        children: [
          FUINavRail(
            selectedIndex: selectedIndex,
            onSelected: onSelected,
            items: items
                .map(
                  (item) => FUINavRailItem(
                    icon: item.destination.icon,
                    selectedIcon: item.destination.selectedIcon,
                    label: item.destination.label,
                    tooltip: item.destination.tooltip,
                    showBadge: item.destination.showBadge,
                  ),
                )
                .toList(growable: false),
            header: header,
            footer: footer,
            extended: extended,
          ),
          if (layout == FuiNavigationLayout.split) ...[
            SizedBox(width: splitPlan.masterWidth, child: primary),
            _FuiPaneDivider(),
            Expanded(
              child: FuiNavigationContent(
                left: false,
                top: useSafeArea,
                right: useSafeArea,
                bottom: useSafeArea,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: splitPlan.minSupplementaryWidth,
                  ),
                  child: _FuiSecondaryNavigator(
                    key: secondaryNavigatorKey,
                    base: secondary,
                    resetVersion: secondaryResetVersion,
                    onClose: () {},
                  ),
                ),
              ),
            ),
          ] else
            Expanded(child: primary),
        ],
      ),
    );
  }
}

class _FuiSecondaryPaneScope extends InheritedWidget {
  const _FuiSecondaryPaneScope({
    required this.isSecondaryPane,
    required this.depth,
    required this.close,
    required super.child,
  });

  final bool isSecondaryPane;
  final int depth;
  final VoidCallback close;

  bool get canPop => depth > 1;

  static _FuiSecondaryPaneScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_FuiSecondaryPaneScope>();
  }

  @override
  bool updateShouldNotify(_FuiSecondaryPaneScope oldWidget) {
    return isSecondaryPane != oldWidget.isSecondaryPane ||
        depth != oldWidget.depth ||
        close != oldWidget.close;
  }
}

class _FuiSecondaryNavigator extends StatefulWidget {
  const _FuiSecondaryNavigator({
    super.key,
    required this.base,
    required this.resetVersion,
    required this.onClose,
  });

  final Widget base;
  final int resetVersion;
  final VoidCallback onClose;

  @override
  State<_FuiSecondaryNavigator> createState() => _FuiSecondaryNavigatorState();
}

class _FuiSecondaryNavigatorState extends State<_FuiSecondaryNavigator> {
  final List<_FuiSecondaryRouteEntry> _details = <_FuiSecondaryRouteEntry>[];

  Future<void> showDetail(WidgetBuilder builder, {bool replace = false}) {
    setState(() {
      final entry = _FuiSecondaryRouteEntry(builder);
      if (replace) {
        _details
          ..clear()
          ..add(entry);
      } else {
        _details.add(entry);
      }
    });
    return Future<void>.value();
  }

  @override
  void didUpdateWidget(_FuiSecondaryNavigator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetVersion != widget.resetVersion) {
      _details.clear();
    }
  }

  void _closeCurrent() {
    if (_details.length > 1) {
      setState(() => _details.removeLast());
      return;
    }
    if (_details.length == 1) {
      setState(_details.clear);
      return;
    }
    widget.onClose();
  }

  void _handleDidRemovePage(Page<Object?> page) {
    if (page is! _FuiSecondaryDetailPage<void>) {
      return;
    }
    final index = _details.indexWhere((entry) => entry.key == page.key);
    if (index < 0) {
      return;
    }
    setState(() => _details.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return _FuiSecondaryPaneScope(
      isSecondaryPane: true,
      depth: _details.length,
      close: _closeCurrent,
      child: Navigator(
        pages: <Page<void>>[
          _FuiSecondaryBasePage<void>(
            key: ValueKey<int>(widget.resetVersion),
            child: widget.base,
          ),
          for (final entry in _details)
            _FuiSecondaryDetailPage<void>(
              key: entry.key,
              builder: entry.builder,
            ),
        ],
        onDidRemovePage: _handleDidRemovePage,
      ),
    );
  }
}

class _FuiSecondaryRouteEntry {
  _FuiSecondaryRouteEntry(this.builder);

  final LocalKey key = UniqueKey();
  final WidgetBuilder builder;
}

class _FuiSecondaryBasePage<T> extends Page<T> {
  const _FuiSecondaryBasePage({required super.key, required this.child});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) {
    return PageRouteBuilder<T>(
      settings: this,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }
}

class _FuiSecondaryDetailPage<T> extends Page<T> {
  const _FuiSecondaryDetailPage({required super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Route<T> createRoute(BuildContext context) {
    return FuiPageRoute<T>(settings: this, builder: builder);
  }
}

/// Route used by [FuiNavigation.openDetail].
///
/// This is intentionally still a [MaterialPageRoute], because the old
/// GXNU Class Tool used:
///
/// ```dart
/// Navigator.of(context).push(MaterialPageRoute(builder: ...));
/// ```
///
/// The only extra behavior is that FUI forces [FuiTheme.pageTransitionsTheme]
/// while building the transition. It still delegates to
/// [MaterialPageRoute.buildTransitions] through `super`, so Material route
/// internals such as secondary animation, snapshotting and predictive-back
/// hooks stay intact. Do not replace this with PageRouteBuilder.
class FuiPageRoute<T> extends MaterialPageRoute<T> {
  FuiPageRoute({
    required super.builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
  });

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final theme = Theme.of(context);
    final forcedTheme = theme.copyWith(
      pageTransitionsTheme: FuiTheme.pageTransitionsTheme,
    );

    return Theme(
      data: forcedTheme,
      child: Builder(
        builder: (forcedContext) {
          return super.buildTransitions(
            forcedContext,
            animation,
            secondaryAnimation,
            child,
          );
        },
      ),
    );
  }
}

class _FuiPaneDivider extends StatelessWidget {
  const _FuiPaneDivider();

  @override
  Widget build(BuildContext context) {
    return VerticalDivider(
      width: FUITokens.borderWidth,
      color: context.colors.border,
    );
  }
}

class FuiSecondaryPlaceholder extends StatelessWidget {
  const FuiSecondaryPlaceholder({
    super.key,
    this.data,
    this.icon,
    this.title,
    this.subtitle,
    this.message,
  });

  final FuiSecondaryPlaceholderData? data;
  final IconData? icon;
  final String? title;
  final String? subtitle;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedData = data ?? const FuiSecondaryPlaceholderData();
    final resolvedTitle = title ?? message ?? resolvedData.title;
    final resolvedSubtitle = subtitle ?? resolvedData.subtitle;
    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        left: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(FUITokens.gap24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon ?? resolvedData.icon,
                  size: 32,
                  color: colors.textTertiary,
                ),
                const SizedBox(height: FUITokens.gap12),
                Text(
                  resolvedTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (resolvedSubtitle.isNotEmpty) ...[
                  const SizedBox(height: FUITokens.gap4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      resolvedSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FUINavRailItem {
  const FUINavRailItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.tooltip,
    this.showBadge = false,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? tooltip;
  final bool showBadge;
}

class FUINavRail extends StatelessWidget {
  const FUINavRail({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
    this.header,
    this.footer,
    this.extended = false,
    this.width,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<FUINavRailItem> items;
  final Widget? header;
  final Widget? footer;
  final bool extended;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedWidth =
        width ??
        (extended
            ? FUITokens.desktopNavRailExtendedWidth
            : FUITokens.desktopNavRailWidth);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: resolvedWidth,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final hasBoundedHeight = constraints.hasBoundedHeight;
              final list = ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                shrinkWrap: !hasBoundedHeight,
                physics: hasBoundedHeight
                    ? null
                    : const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return _FUINavRailButton(
                    item: items[index],
                    selected: index == selectedIndex,
                    extended: extended,
                    onTap: () => onSelected(index),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemCount: items.length,
              );

              return Column(
                mainAxisSize: hasBoundedHeight
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  if (header != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
                      child: header!,
                    )
                  else
                    const SizedBox(height: 12),
                  if (hasBoundedHeight) Expanded(child: list) else list,
                  if (footer != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
                      child: footer!,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FUINavRailButton extends StatelessWidget {
  const _FUINavRailButton({
    required this.item,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final FUINavRailItem item;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = selected ? colors.primary : colors.textTertiary;

    return Tooltip(
      message: extended ? '' : item.tooltip ?? item.label,
      child: Material(
        color: selected ? colors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(FUITokens.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: selected ? colors.primarySubtle : colors.surfaceAlt,
          splashColor: colors.primarySubtle,
          highlightColor: colors.surfacePressed,
          child: SizedBox(
            height: extended ? 46 : 62,
            child: Row(
              children: [
                SizedBox(
                  width: 6,
                  child: Center(
                    child: AnimatedContainer(
                      duration: FUITokens.durationFast,
                      curve: Curves.easeOut,
                      width: 3,
                      height: selected ? 28 : 0,
                      decoration: BoxDecoration(
                        color: selected ? colors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          FUITokens.radiusFull,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: extended ? 6 : 0,
                      right: extended ? 12 : 6,
                    ),
                    child: extended
                        ? _FUINavRailExtendedContent(
                            item: item,
                            selected: selected,
                            color: fg,
                          )
                        : _FUINavRailCompactContent(
                            item: item,
                            selected: selected,
                            color: fg,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FUINavRailIconPill extends StatelessWidget {
  const _FUINavRailIconPill({
    required this.item,
    required this.selected,
    required this.color,
  });

  final FUINavRailItem item;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 30,
      child: Center(
        child: _FUINavRailIcon(
          icon: selected ? item.selectedIcon : item.icon,
          color: color,
          showBadge: item.showBadge,
        ),
      ),
    );
  }
}

class _FUINavRailExtendedContent extends StatelessWidget {
  const _FUINavRailExtendedContent({
    required this.item,
    required this.selected,
    required this.color,
  });

  final FUINavRailItem item;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _FUINavRailIconPill(item: item, selected: selected, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _FUINavRailCompactContent extends StatelessWidget {
  const _FUINavRailCompactContent({
    required this.item,
    required this.selected,
    required this.color,
  });

  final FUINavRailItem item;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _FUINavRailIconPill(item: item, selected: selected, color: color),
        const SizedBox(height: FUITokens.gap2),
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _FUINavRailIcon extends StatelessWidget {
  const _FUINavRailIcon({
    required this.icon,
    required this.color,
    required this.showBadge,
  });

  final IconData icon;
  final Color color;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 22, color: color);
    if (!showBadge) {
      return iconWidget;
    }
    return Badge(child: iconWidget);
  }
}

class FuiSplitNavigationScaffold extends StatelessWidget {
  const FuiSplitNavigationScaffold({
    super.key,
    required this.master,
    required this.detail,
    this.supplementary,
    this.plan = const FuiSplitNavigationPlan(),
  });

  final Widget master;
  final Widget detail;
  final Widget? supplementary;
  final FuiSplitNavigationPlan plan;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final showSupplementary =
            supplementary != null &&
            constraints.maxWidth >= plan.minThreePaneWidth;
        final detailPane = ConstrainedBox(
          constraints: BoxConstraints(minWidth: plan.minDetailWidth),
          child: detail,
        );
        return Row(
          children: [
            SizedBox(width: plan.masterWidth, child: master),
            VerticalDivider(width: FUITokens.borderWidth, color: colors.border),
            if (showSupplementary) ...[
              SizedBox(width: plan.supplementaryWidth, child: detailPane),
              VerticalDivider(
                width: FUITokens.borderWidth,
                color: colors.border,
              ),
              Expanded(child: supplementary!),
            ] else
              Expanded(child: detailPane),
          ],
        );
      },
    );
  }
}
