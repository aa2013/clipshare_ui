# ClipShare UI

Pure Dart/Flutter UI design system and component package for ClipShare.

## Features

- `ThemeExtension` token layer (`AppColors`, `CRadii`, `CSpacings`, `CShadows`, `CMotion`, `CMaterialConfig`)
- Built-in light and dark theme presets aligned with `tokens.md`
- Unified material toggles (blur and gradient) with fallback degradation
- Runtime theme tuning config with versioned JSON import/export
- `BuildContext` theme helpers (`context.appColors`, `context.cRadii`, etc.)

## Getting Started

```dart
import 'package:clipshare_ui/clipshare_ui.dart';

MaterialApp(
  theme: CTheme.light(),
  darkTheme: CTheme.dark(),
);
```
