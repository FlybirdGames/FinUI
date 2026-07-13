# Agent rules

These rules are for AI/code agents modifying this repository.

## Do not remove the designed navigation feel

- Do not replace `FUIBottomTabBar` with Flutter `NavigationBar` or `BottomNavigationBar`.
- Do not replace `FUINavRail` with Flutter `NavigationRail` unless a maintainer explicitly asks for a breaking redesign.
- Do not replace shell `IndexedStack` bodies with direct `items[selectedIndex].page` access.
- Do not hand-write detail page transitions using `PageRouteBuilder`.
- Keep `FuiPageRoute` as a `MaterialPageRoute` subclass.
- Keep `FuiPageRoute.buildTransitions()` delegating to `super.buildTransitions()`.

## Repository hygiene

- Do not commit `build/`, `.dart_tool/`, IDE files, generated package archives, or root `pubspec.lock`.
- Do not add local path dependencies to the root package.
- Keep README and CHANGELOG updated when public APIs change.
- Run format, analyze, tests, and publish dry-run before release changes.
