# Changelog

All notable changes to this package are documented here.

The format follows the common Keep a Changelog style, and this package uses semantic versioning while the public API stabilizes.

## 0.1.0

### Added

- Initial open-source release of FinUI.
- Added `FuiTheme`, `FuiAccent`, `FuiDynamicThemeBuilder`, `FUIPalette`, and shared design tokens.
- Added app controls: buttons, icon buttons, text fields, combo boxes, segmented controls, tags, tiles, sections, surfaces, progress bars, empty states, and toast.
- Added custom bottom tab bar and navigation rail.
- Added `FuiNavigationShell` for adaptive bottom-bar, rail, and split navigation.
- Added `FuiNavigation.openDetail()` and `FuiPageRoute` for consistent detail-page presentation.
- Added `FuiAdaptiveSplitScaffold` and split-pane support.
- Added repository infrastructure: GitHub Actions, issue templates, PR template, contribution guide, security policy, publishing checklist, and package ignore rules.

### Fixed

- Removed generated build artifacts and IDE files from the repository package.
- Fixed the `fui_adaptive_split.dart` footer insertion typo.
