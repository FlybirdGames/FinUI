/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:flutter/material.dart';
import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_icons.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:fin_ui/fui_navigation.dart';

class FuiSplitItem<T> {
  const FuiSplitItem({
    required this.value,
    required this.title,
    this.subtitle,
    this.icon,
    this.selectedIcon,
    this.trailing,
    this.enabled = true,
  });

  final T value;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final IconData? selectedIcon;
  final Widget? trailing;
  final bool enabled;
}

class FuiAdaptiveSplitScaffold<T> extends StatelessWidget {
  const FuiAdaptiveSplitScaffold({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    required this.detailBuilder,
    this.supplementaryBuilder,
    this.masterHeader,
    this.masterFooter,
    this.emptyDetail,
    this.emptySupplementary,
    this.compactPresentation = FuiCompactDetailPresentation.auto,
    this.breakpoints = const FuiNavigationBreakpoints(),
    this.plan = const FuiSplitNavigationPlan(),
    this.masterTitle,
  });

  final List<FuiSplitItem<T>> items;
  final T? selectedValue;
  final ValueChanged<T> onSelected;
  final Widget Function(BuildContext context, T value) detailBuilder;
  final Widget Function(BuildContext context, T value)? supplementaryBuilder;
  final Widget? masterHeader;
  final Widget? masterFooter;
  final Widget? emptyDetail;
  final Widget? emptySupplementary;
  final FuiCompactDetailPresentation compactPresentation;
  final FuiNavigationBreakpoints breakpoints;
  final FuiSplitNavigationPlan plan;
  final String? masterTitle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSplit =
            breakpoints.resolveForSize(
              Size(constraints.maxWidth, constraints.maxHeight),
              enableSplit: true,
            ) ==
            FuiNavigationLayout.split;
        if (!isSplit) {
          return _FuiSplitMasterList<T>(
            items: items,
            selectedValue: selectedValue,
            header: masterHeader,
            footer: masterFooter,
            title: masterTitle,
            onSelected: (item) => _openCompactDetail(context, item),
          );
        }

        final selectedItem = _selectedItem;
        return FuiSplitNavigationScaffold(
          plan: plan,
          master: _FuiSplitMasterList<T>(
            items: items,
            selectedValue: selectedValue,
            header: masterHeader,
            footer: masterFooter,
            title: masterTitle,
            onSelected: (item) => onSelected(item.value),
          ),
          detail: selectedItem == null
              ? emptyDetail ??
                    _FuiEmptySplitDetail(
                      placeholder: plan.placeholder,
                      placeholderData: plan.placeholderData,
                    )
              : detailBuilder(context, selectedItem.value),
          supplementary: _buildSupplementary(context, selectedItem),
        );
      },
    );
  }

  FuiSplitItem<T>? get _selectedItem {
    for (final item in items) {
      if (item.value == selectedValue) {
        return item;
      }
    }
    return null;
  }

  Widget? _buildSupplementary(
    BuildContext context,
    FuiSplitItem<T>? selectedItem,
  ) {
    if (selectedItem == null) {
      return emptySupplementary;
    }
    return supplementaryBuilder?.call(context, selectedItem.value) ??
        emptySupplementary;
  }

  Future<void> _openCompactDetail(
    BuildContext context,
    FuiSplitItem<T> item,
  ) async {
    if (!item.enabled) {
      return;
    }
    onSelected(item.value);
    await FuiNavigation.openDetail(
      context,
      title: item.title,
      compactPresentation: compactPresentation,
      builder: (context) => detailBuilder(context, item.value),
    );
  }
}

class _FuiSplitMasterList<T> extends StatelessWidget {
  const _FuiSplitMasterList({
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.header,
    this.footer,
    this.title,
  });

  final List<FuiSplitItem<T>> items;
  final T? selectedValue;
  final ValueChanged<FuiSplitItem<T>> onSelected;
  final Widget? header;
  final Widget? footer;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            if (header != null)
              header!
            else if (title != null)
              _FuiSplitMasterTitle(title: title!),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(FUITokens.gap12),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _FuiSplitMasterTile<T>(
                    item: item,
                    selected: item.value == selectedValue,
                    onTap: () => onSelected(item),
                  );
                },
                separatorBuilder: (_, _) =>
                    const SizedBox(height: FUITokens.gap8),
                itemCount: items.length,
              ),
            ),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}

class _FuiSplitMasterTitle extends StatelessWidget {
  const _FuiSplitMasterTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _FuiSplitMasterTile<T> extends StatelessWidget {
  const _FuiSplitMasterTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FuiSplitItem<T> item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = selected ? colors.primary : colors.textPrimary;
    final subColor = selected ? colors.primaryHover : colors.textSecondary;
    final icon = selected ? item.selectedIcon ?? item.icon : item.icon;

    return Material(
      color: selected ? colors.primarySoft : colors.surface,
      borderRadius: BorderRadius.circular(FUITokens.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.enabled ? onTap : null,
        hoverColor: selected ? colors.primarySubtle : colors.surfaceAlt,
        splashColor: colors.primarySubtle,
        highlightColor: colors.surfacePressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 22,
                  color: item.enabled ? fg : colors.textDisabled,
                ),
                const SizedBox(width: FUITokens.gap10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: item.enabled ? fg : colors.textDisabled,
                        fontSize: 14,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: FUITokens.gap2),
                      Text(
                        item.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: item.enabled ? subColor : colors.textDisabled,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.trailing != null) ...[
                const SizedBox(width: FUITokens.gap8),
                item.trailing!,
              ] else
                Icon(
                  FUIIcons.chevronRight,
                  size: 18,
                  color: selected ? colors.primary : colors.textTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuiEmptySplitDetail extends StatelessWidget {
  const _FuiEmptySplitDetail({this.placeholder, required this.placeholderData});

  final Widget? placeholder;
  final FuiSecondaryPlaceholderData placeholderData;

  @override
  Widget build(BuildContext context) {
    if (placeholder != null) {
      return placeholder!;
    }
    return FuiSecondaryPlaceholder(data: placeholderData);
  }
}
