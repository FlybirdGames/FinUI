/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:fin_ui/app_colors.dart';
import 'package:flutter/material.dart';

extension FUIContextX on BuildContext {
  FUIPalette get colors => FUIPalette.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
}
