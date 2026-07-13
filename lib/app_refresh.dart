import 'dart:async';
import 'dart:math' as math;

import 'package:easy_refresh/easy_refresh.dart';
import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_icons.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

/// Controller used to programmatically finish or reset FinUI refresh states.
typedef FUIRefreshController = EasyRefreshController;

/// Result reported after a FinUI refresh or load-more operation.
typedef FUIRefreshResult = IndicatorResult;

/// Localized labels displayed by [FUIRefresh] indicators.
class FUIRefreshText {
  const FUIRefreshText({
    required this.pullToRefresh,
    required this.releaseToRefresh,
    required this.refreshing,
    required this.refreshSuccess,
    required this.refreshFailed,
    required this.pullToLoad,
    required this.releaseToLoad,
    required this.loading,
    required this.loadSuccess,
    required this.loadFailed,
    required this.noMore,
  });

  final String pullToRefresh;
  final String releaseToRefresh;
  final String refreshing;
  final String refreshSuccess;
  final String refreshFailed;
  final String pullToLoad;
  final String releaseToLoad;
  final String loading;
  final String loadSuccess;
  final String loadFailed;
  final String noMore;

  static FUIRefreshText resolve(BuildContext context) {
    return switch (Localizations.localeOf(context).languageCode) {
      'zh' => const FUIRefreshText(
        pullToRefresh: '下拉刷新',
        releaseToRefresh: '松开刷新',
        refreshing: '正在刷新',
        refreshSuccess: '刷新成功',
        refreshFailed: '刷新失败',
        pullToLoad: '上拉加载',
        releaseToLoad: '松开加载',
        loading: '正在加载',
        loadSuccess: '加载成功',
        loadFailed: '加载失败',
        noMore: '没有更多内容',
      ),
      'ja' => const FUIRefreshText(
        pullToRefresh: '下に引いて更新',
        releaseToRefresh: '離して更新',
        refreshing: '更新中',
        refreshSuccess: '更新しました',
        refreshFailed: '更新に失敗しました',
        pullToLoad: '上に引いて読み込む',
        releaseToLoad: '離して読み込む',
        loading: '読み込み中',
        loadSuccess: '読み込みました',
        loadFailed: '読み込みに失敗しました',
        noMore: 'これ以上ありません',
      ),
      'ko' => const FUIRefreshText(
        pullToRefresh: '아래로 당겨 새로고침',
        releaseToRefresh: '놓아서 새로고침',
        refreshing: '새로고침 중',
        refreshSuccess: '새로고침 완료',
        refreshFailed: '새로고침 실패',
        pullToLoad: '위로 당겨 불러오기',
        releaseToLoad: '놓아서 불러오기',
        loading: '불러오는 중',
        loadSuccess: '불러오기 완료',
        loadFailed: '불러오기 실패',
        noMore: '더 이상 항목이 없습니다',
      ),
      'vi' => const FUIRefreshText(
        pullToRefresh: 'Kéo xuống để làm mới',
        releaseToRefresh: 'Thả để làm mới',
        refreshing: 'Đang làm mới',
        refreshSuccess: 'Đã làm mới',
        refreshFailed: 'Làm mới thất bại',
        pullToLoad: 'Kéo lên để tải thêm',
        releaseToLoad: 'Thả để tải thêm',
        loading: 'Đang tải',
        loadSuccess: 'Đã tải',
        loadFailed: 'Tải thất bại',
        noMore: 'Không còn nội dung',
      ),
      _ => const FUIRefreshText(
        pullToRefresh: 'Pull to refresh',
        releaseToRefresh: 'Release to refresh',
        refreshing: 'Refreshing',
        refreshSuccess: 'Refresh complete',
        refreshFailed: 'Refresh failed',
        pullToLoad: 'Pull to load more',
        releaseToLoad: 'Release to load more',
        loading: 'Loading',
        loadSuccess: 'Load complete',
        loadFailed: 'Load failed',
        noMore: 'No more content',
      ),
    };
  }
}

/// Pull-to-refresh and load-more container with FinUI Fluent indicators.
class FUIRefresh extends StatelessWidget {
  const FUIRefresh({
    super.key,
    required this.childBuilder,
    this.controller,
    this.onRefresh,
    this.onLoad,
    this.refreshOnStart = true,
    this.refreshEnabled = true,
    this.loadEnabled = true,
    this.loadTriggerOffset = FUITokens.gap24,
    this.text,
    this.showHeaderText = true,
    this.showFooterText = false,
  });

  final FUIRefreshController? controller;
  final FutureOr<Object?> Function()? onRefresh;
  final FutureOr<Object?> Function()? onLoad;
  final Widget Function(BuildContext context, ScrollPhysics physics)
  childBuilder;
  final bool refreshOnStart;
  final bool refreshEnabled;
  final bool loadEnabled;
  final double loadTriggerOffset;
  final FUIRefreshText? text;
  final bool showHeaderText;
  final bool showFooterText;

  @override
  Widget build(BuildContext context) {
    final labels = text ?? FUIRefreshText.resolve(context);
    return EasyRefresh.builder(
      controller: controller,
      refreshOnStart: refreshOnStart,
      resetAfterRefresh: true,
      onRefresh: refreshEnabled
          ? () async {
              await onRefresh?.call();
            }
          : null,
      onLoad: loadEnabled
          ? () async {
              await onLoad?.call();
            }
          : null,
      header: BuilderHeader(
        triggerOffset: 64,
        clamping: false,
        position: IndicatorPosition.above,
        processedDuration: Duration.zero,
        safeArea: true,
        hitOver: true,
        builder: (context, state) => _FUIRefreshIndicator(
          state: state,
          text: labels,
          header: true,
          showText: showHeaderText,
        ),
      ),
      footer: BuilderFooter(
        triggerOffset: loadTriggerOffset,
        clamping: false,
        position: IndicatorPosition.above,
        processedDuration: Duration.zero,
        safeArea: false,
        triggerWhenReach: true,
        builder: (context, state) => _FUIRefreshIndicator(
          state: state,
          text: labels,
          header: false,
          showText: showFooterText,
        ),
      ),
      childBuilder: childBuilder,
    );
  }
}

class _FUIRefreshIndicator extends StatelessWidget {
  const _FUIRefreshIndicator({
    required this.state,
    required this.text,
    required this.header,
    required this.showText,
  });

  final IndicatorState state;
  final FUIRefreshText text;
  final bool header;
  final bool showText;

  static const double _revealOffset = 8;

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final colors = context.colors;
    final failed = state.result == IndicatorResult.fail;
    final succeeded = state.mode == IndicatorMode.processed && !failed;
    final noMore = state.result == IndicatorResult.noMore;
    final color = failed
        ? colors.danger
        : succeeded || noMore
        ? colors.success
        : state.mode == IndicatorMode.processing ||
              state.mode == IndicatorMode.ready
        ? colors.primary
        : colors.textSecondary;

    final extent = state.offset.clamp(
      0.0,
      header ? state.actualTriggerOffset : state.triggerOffset,
    );
    final isProcessing =
        state.mode == IndicatorMode.ready ||
        state.mode == IndicatorMode.processing ||
        state.mode == IndicatorMode.processed;
    final opacity = isProcessing
        ? 1.0
        : ((extent - _revealOffset) / 16).clamp(0.0, 1.0);
    final indicator = Opacity(
      opacity: opacity,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _IndicatorIcon(state: state, header: header, color: color),
            if (showText) ...[
              const SizedBox(width: FUITokens.gap8),
              Text(
                _label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return state.axis == Axis.vertical
        ? SizedBox(height: extent, child: indicator)
        : SizedBox(width: extent, child: indicator);
  }

  bool get _isVisible {
    if (state.offset <= _revealOffset) return false;
    return state.mode != IndicatorMode.inactive &&
        state.mode != IndicatorMode.done;
  }

  String get _label {
    if (state.result == IndicatorResult.fail) {
      return header ? text.refreshFailed : text.loadFailed;
    }
    if (state.result == IndicatorResult.noMore) return text.noMore;
    if (state.mode == IndicatorMode.processed) {
      return header ? text.refreshSuccess : text.loadSuccess;
    }
    return switch (state.mode) {
      IndicatorMode.armed =>
        header ? text.releaseToRefresh : text.releaseToLoad,
      IndicatorMode.ready ||
      IndicatorMode.processing => header ? text.refreshing : text.loading,
      _ => header ? text.pullToRefresh : text.pullToLoad,
    };
  }
}

class _IndicatorIcon extends StatelessWidget {
  const _IndicatorIcon({
    required this.state,
    required this.header,
    required this.color,
  });

  final IndicatorState state;
  final bool header;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (state.result == IndicatorResult.fail) {
      return Icon(FUIIcons.error, color: color, size: FUITokens.iconLg);
    }
    if (state.result == IndicatorResult.noMore ||
        state.mode == IndicatorMode.processed) {
      return Icon(FUIIcons.check, color: color, size: FUITokens.iconLg);
    }
    if (state.mode == IndicatorMode.ready ||
        state.mode == IndicatorMode.processing) {
      return _SpinningRefreshIcon(color: color);
    }
    if (state.mode == IndicatorMode.armed) {
      return Transform.rotate(
        angle: header ? math.pi : 0,
        child: Icon(FUIIcons.chevronDown, color: color, size: FUITokens.iconLg),
      );
    }

    final trigger = state.actualTriggerOffset <= 0
        ? 1.0
        : state.actualTriggerOffset;
    final progress = (state.offset / trigger).clamp(0.0, 1.0);
    return Transform.rotate(
      angle: progress * math.pi,
      child: Icon(FUIIcons.refresh, color: color, size: FUITokens.iconLg),
    );
  }
}

class _SpinningRefreshIcon extends StatefulWidget {
  const _SpinningRefreshIcon({required this.color});

  final Color color;

  @override
  State<_SpinningRefreshIcon> createState() => _SpinningRefreshIconState();
}

class _SpinningRefreshIconState extends State<_SpinningRefreshIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: FUITokens.iconLg,
      child: OverflowBox(
        minWidth: FUITokens.iconLg,
        maxWidth: FUITokens.iconLg,
        minHeight: FUITokens.iconLg,
        maxHeight: FUITokens.iconLg,
        child: SizedBox.square(
          dimension: FUITokens.iconLg,
          child: RotationTransition(
            turns: _controller,
            alignment: Alignment.center,
            child: Icon(
              FUIIcons.refresh,
              color: widget.color,
              size: FUITokens.iconLg,
            ),
          ),
        ),
      ),
    );
  }
}
