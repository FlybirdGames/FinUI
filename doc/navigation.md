# Navigation and transitions

FinUI intentionally keeps navigation boring at the route level and polished at the component level.

The original GXNU Class Tool used ordinary `MaterialPageRoute` pushes and configured animation through `ThemeData.pageTransitionsTheme`. FinUI preserves that route model because it keeps Flutter's built-in route behavior intact: secondary animations, snapshotting, platform transition builders, and predictive-back integration.

## Required compact detail path

Compact detail pages should be opened through:

```dart
FuiNavigation.openDetail(
  context,
  builder: (context) => const DetailPage(),
);
```

For compact full-page presentation this creates a `FuiPageRoute`.

`FuiPageRoute` extends `MaterialPageRoute` and overrides `buildTransitions()` only to force `FuiTheme.pageTransitionsTheme` before delegating to `super.buildTransitions()`.

Do not replace it with `PageRouteBuilder`.

## Why not PageRouteBuilder

A short custom transition such as this is not equivalent:

```dart
PageRouteBuilder(
  transitionDuration: const Duration(milliseconds: 110),
  pageBuilder: ...,
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    return SlideTransition(position: ..., child: child);
  },
);
```

It guesses duration and curve values, bypasses Flutter's platform transition builders, and usually ignores route secondary animation behavior. The result can look close in one case and still feel wrong in push, pop, predictive back, or nested navigator paths.

## Current platform policy

`FuiTheme.pageTransitionsTheme` uses:

- `PredictiveBackPageTransitionsBuilder` on Android, Windows, Linux, and Fuchsia.
- `CupertinoPageTransitionsBuilder` on iOS and macOS.

Windows/Linux/Fuchsia are mapped to predictive-back style so desktop development does not fall back to Flutter's default zoom Material transition.

## Shell navigation

`FuiNavigationShell` uses `IndexedStack` for tab and rail page bodies. This preserves page state and avoids rebuild flicker.

Do not replace this with `items[selectedIndex].page` unless the caller explicitly wants page state to reset on tab changes.
