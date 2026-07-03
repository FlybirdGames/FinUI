/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:fin_ui/app_context.dart';
import 'package:fin_ui/app_tokens.dart';
import 'package:flutter/material.dart';

class FUIPage extends StatelessWidget {
  const FUIPage({
    super.key,
    required this.children,
    this.padding,
    this.physics,
    this.bottomPadding = FUITokens.gap24,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        child: ListView(
          physics: physics,
          padding:
              padding ??
              const EdgeInsets.fromLTRB(
                FUITokens.pagePadding,
                FUITokens.gap12,
                FUITokens.pagePadding,
                FUITokens.gap24,
              ),
          children: [
            ...children,
            SizedBox(height: bottomPadding),
          ],
        ),
      ),
    );
  }
}
