<p align="center">
  <a href="./README.md">简体中文</a> |
  <span>English</span>
</p>

# ClipShare UI

ClipShare UI is the pure Flutter design system and business-agnostic component package used by ClipShare. Design tokens live in `ThemeExtension`s; the package ships light/dark theme presets, unified material-effect toggles with runtime tuning, and a component set aligned with the `clipshare-design` prototype.

[Preview Pages](https://aa2013.github.io/clipshare_ui/)

## Features

- **Token layer**: `AppColors`, `CRadii`, `CSpacings`, `CControlSizes`, `CShadows`, `CMotion`, `CMaterialConfig`, and `CTextTheme` are registered through `ThemeExtension`s with light/dark switching and interpolation.
- **Light/dark presets**: `CTheme.light()` / `CTheme.dark()`, with default values aligned with `tokens.md` in `clipshare-design`.
- **Global material toggles**: Frosted glass and gradients are controlled by `CMaterialConfig.useBlur` / `useGradient`; when disabled they degrade to solid fills, and individual component arguments can override.
- **Menu icon hover animation**: `CMaterialConfig.menuIconHoverAnimation` controls the bounce-scale animation of `CContextMenuPanel` entry icons on hover; disabled by default and enabled by the host app.
- **Runtime tuning**: `CThemeTuner` + `CThemeConfig` with versioned JSON import/export.
- **Complete component set**: 50+ components covering surfaces/cards, buttons, inputs, selection, date/month/time/color pickers, dialogs, drawers, bottom sheets, sidebars, bottom navigation, menus, tooltips, toasts, skeletons, progress, etc.
- **Platform-aware sizing**: `CControlSizes` switches control heights, icons, and calendar sizes between touch (mobile) and compact (desktop) platforms.
- **Unified text menus**: `CTextField` / `CSelectableText` use `CContextMenuPanel` on desktop and keep the system selection toolbar on mobile.
- **Pre-blurred backdrop sampling**: `CMeshBackground` bakes the base/glows and a pre-blurred backdrop; `CGlassMeshBackdrop` enables direct sampling for a subtree instead of per-surface `BackdropFilter`s; baked images are generated at 1/4 of the device resolution.
- **Example & tests**: `example/` covers every component section; `test/` provides 30+ widget tests.

## Requirements

| Item | Requirement                                                                          |
| --- |--------------------------------------------------------------------------------------|
| Dart SDK | `^3.13.0`                                                                            |
| Flutter | `>= 3.50.3`                                                                          |
| material_ui | `^1.0.1` (imported as `package:material_ui/material_ui.dart` throughout the package) |

## Installation

Add the package as a path (or git) dependency in your app's `pubspec.yaml`, and declare `material_ui` as needed:

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.0.1
  clipshare_ui:
    path: ../clipshare_ui
```

Import both the component barrel and the material package:

```dart
import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
```

## Quick Start

```dart
import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: CTheme.light(),
      darkTheme: CTheme.dark(),
      home: const HomePage(),
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: CMeshBackground()),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(sp.sp4),
              child: CCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'ClipShare UI',
                        style: TextStyle(color: colors.ink, fontSize: 16),
                      ),
                    ),
                    CButton(label: 'Demo', onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

Using Toast:

```dart
final toast = CToastController();

// Place in the page Stack; alignment chooses top or bottom placement
CToastHost(controller: toast, alignment: Alignment.bottomCenter);

// Show a notification
toast.show('Saved', type: CToastType.ok);

// Dispose when the page is destroyed
toast.dispose();
```

## Theme System

### Creating a Theme

```dart
// Default light/dark themes
final lightTheme = CTheme.light();
final darkTheme = CTheme.dark();

// With a custom config
final config = CThemeConfig.standard.copyWith(
  name: 'custom',
  material: CMaterialConfig.standard.copyWith(useBlur: false),
);
final theme = CTheme.fromConfig(brightness: Brightness.light, config: config);
```

- `CTheme.light({config, material})` / `CTheme.dark({config, material})`: convenience builders.
- `CTheme.fromConfig({brightness, config, material, spacings, motion})`: full builder; registers every token extension on `ThemeData.extensions`.
- `CThemeConfig`: `version` (currently `1`), `name`, `lightColors`, `darkColors`, `radii`, `material`, `lightShadows`, `darkShadows`, `fontFamily`.
- Serialization: `toJson()`, `toJsonString({pretty = true})`, `fromJson()`, `fromJsonString()`. An invalid `version` throws `FormatException`; missing fields fall back to defaults.

### BuildContext Accessors

| Getter | Type | Purpose |
| --- | --- | --- |
| `context.appColors` | `AppColors` | Semantic color tokens |
| `context.cRadii` | `CRadii` | Corner-radius tokens |
| `context.cSpacings` | `CSpacings` | Spacing and icon sizes |
| `context.cControls` | `CControlSizes` | Current-platform control sizes |
| `context.cShadows` | `CShadows` | Shadow tokens |
| `context.cMotion` | `CMotion` | Duration and curve tokens |
| `context.cMaterial` | `CMaterialConfig` | Material toggles and blur sigmas |

Every extension has a fallback: absent extensions fall back to the default light/dark tokens instead of throwing.

### Theme Extensions

| Extension | Presets | Main contents |
| --- | --- | --- |
| `AppColors` | `AppColors.light` / `.dark` | Surfaces, text, lines, brand, status, switch, scrim, glass, stage colors |
| `CMaterialConfig` | `.standard` / `.degraded` | `useBlur`, `useGradient`, `menuIconHoverAnimation`, blur sigmas, saturation |
| `CRadii` | `CRadii.standard` | `sm` `md` `lg` `overlay` `xl` `full` plus `borderXx` helpers |
| `CSpacings` | `CSpacings.standard` | `sp1`–`sp12`, `iconSm` `iconMd` `iconLg` |
| `CShadows` | `CShadows.light` / `.dark` | `pop`, `overlay`, `window` shadow lists |
| `CMotion` | `CMotion.standard` | `micro`, `microLg`, `trans`, `transLg`, `overlay`, `page`, `indicator`, `ripple`, and three curves |

### Material Toggles and Degradation

`CMaterialConfig` is the single switch; read it through `resolveBlur(componentOverride)` / `resolveGradient(componentOverride)` (component argument > theme config):

```dart
final material = context.cMaterial;
final blur = material.resolveBlur(null);
final gradient = material.resolveGradient(null);
```

Fallbacks when off:

- **Blur off**: glass backgrounds fall back to `surface` (`AppColors.resolveGlassBg(false)`); scrims use the darker `scrimDegraded`; picker popovers fall back to solid `surface`; `CMeshBackground` stops baking the pre-blurred backdrop.
- **Gradient off**: brand gradients fall back to solid `brandFill` (`resolveBrandGradient(false)`); panel/dialog/drawer gradients fall back to the first gradient stop as a solid color (`resolveOverlayGradient(false)` / `resolveDialogGradient(false)`).
- `AppColors` exposes `resolveGlassBg`, `resolveCardGlassBg`, `resolvePickerBg`, `resolveScrim`, `resolvePanelBg`, `resolveBrandGradient`, `resolveOverlayGradient`, and `resolveDialogGradient`; components read degraded values through them instead of duplicating conditions.

Default sigmas: `glassSigma` 10, `glassSigmaSm` 5, `scrimSigma` 5, `glassSaturation` 1.5.

### Surface Scope and Pre-blurred Backdrop

- **`CSurfaceScope`**: declares the neutral hover color (`neutralHoverColor`) on the current surface for a subtree. `CDialogPanel`, `CDrawerPanel`, `CSheet`, and other blue-violet gradient panels wrap their subtree with `colors.brandHoverBg`; plain buttons and icon buttons inside read from it, falling back to `stateHover` outside a scope.
- **`CMeshBackground` + `CGlassMeshBackdrop`**: `CMeshBackground` bakes the base/glows and pre-blurred result into images and provides `CGlassBackdropData` downward. Only a subtree wrapped by `CGlassMeshBackdrop` lets its `CGlassSurface`s sample those two pre-baked images (`CGlassBackdropScope`) without double-blur overhead. Both baked images are generated at 1/4 of the device resolution; the stage drains frames once its size or DPR stops changing and frame activity such as startup loading has ended. Overlays and menus are mounted on the `Overlay` outside that subtree and keep using live `BackdropFilter`.
- **`CGlassOpaqueBackdropScope`**: marks a subtree whose backdrop is a fully opaque fill. A `CGlassSurface` with an opaque solid or gradient fill provides this scope automatically; glass surfaces inside still take their tint from the blur-enabled tokens but skip the live `BackdropFilter`, since blurring that fill changes nothing visible. Glass cards nested inside opaque dialog or drawer panels therefore no longer capture extra window-sized offscreen textures.
- **`CBackdropSnapshotBoundary` + `CBackdropSnapshot`**: wraps the window content root so overlays can freeze the current frame with `CBackdropSnapshotBoundary.captureBlurred(context, sigma:)` and bake the blur into a 1/4 logical-size image once (`capture` returns the unblurred frame), returning `CBackdropSnapshotData` (image + capture pixel ratio). Scrims draw that pre-blurred image with `CBackdropSnapshot(image:, pixelRatio:)`, mapping only the real content area so the `ceil` padding is never stretched, instead of reading the live backdrop through a `BackdropFilter`. `opacity` modulates the draw alpha through the paint without an opacity layer over the whole window. Callers fall back to the live blur when capture fails, and dispose the returned snapshot through `dispose()`.
- **`CScrimBackdrop`**: the shared backdrop layer for overlay scrims, drawing the backdrop blur and tint from one progress. With a `CBackdropSnapshotData` it draws the frozen frame; without one it falls back to a live `BackdropFilter` whose blur grows from 0 to `sigma` with the progress. The tint alpha follows the progress directly instead of an opacity layer around the blur. Draw-only: callers layer pointer handling on top, and the host must be size-bounded.
- **`CTransientOverlay`**: registers transient overlays such as menus, popovers, dropdowns, and tooltips. Before capturing a backdrop snapshot, hosts check `needsCleanFrame(context)` to see whether an overlay is still painted or was just removed without a clean repaint yet, then call `dismissAndWait(context)` to dismiss overlays immediately and wait for the next frame to paint a clean backdrop, keeping overlay ghosts out of the snapshot.

```dart
Stack(
  children: [
    const Positioned.fill(child: CMeshBackground()),
    Positioned.fill(
      child: CGlassMeshBackdrop(
        child: CGlassSurface(
          borderRadius: context.cRadii.borderLg,
          child: const SizedBox.expand(),
        ),
      ),
    ),
  ],
)
```

### Default Token Quick Reference

#### Radii `CRadii.standard`

| Token | Value | Usage |
| --- | --- | --- |
| `sm` | 6 | Badges, swatches, inline input blocks |
| `md` | 8 | Cards, menus, buttons |
| `lg` | 12 | Window container frame |
| `overlay` | 12 | Overlay containers (dialogs/drawers/sheets) |
| `xl` | 16 | FAB |
| `full` | 999 | Pills, avatars, dots |

#### Spacing `CSpacings.standard`

| Token | Value |
| --- | --- |
| `sp1` / `sp2` / `sp3` / `sp4` | 4 / 8 / 12 / 16 |
| `sp5` / `sp6` / `sp8` | 20 / 24 / 32 |
| `sp10` / `sp12` | 40 / 48 |
| `iconSm` / `iconMd` / `iconLg` | 16 / 20 / 24 |

#### Typography `CTextTheme`

Size scale: `fs100` 12, `fs200` 13, `fs300` 14, `fs400` 16, `fs500` 20, `fs600` 26, `fs700` 34. Line heights: `lhTight` 1.25, `lhSnug` 1.4, `lhNormal` 1.55. `CTextTheme.build(colors, fontFamily: ...)` produces the Material `TextTheme`.

#### Motion `CMotion.standard`

| Token | Value | Usage |
| --- | --- | --- |
| `micro` | 150ms | Hover, press, checkboxes |
| `microLg` | 200ms | Toast, chip selection |
| `trans` | 250ms | Menu/popover appear |
| `transLg` | 300ms | Drawer slide-in |
| `overlay` | 300ms | Scrim fade |
| `page` | 350ms | Page transitions |
| `indicator` | 350ms | Segment/tab indicator |
| `ripple` | 500ms | Ink ripple |
| `ease` | `cubic(0.2, 0.8, 0.2, 1)` | Standard easing |
| `easeInOut` | `cubic(0.4, 0, 0.2, 1)` | Enter/exit |
| `easePop` | `cubic(0.34, 1.56, 0.64, 1)` | Spring (selection only) |

#### Control Sizes `CControlSizes`

| Property | Touch (Android/iOS) | Desktop |
| --- | --- | --- |
| `iconButtonXs` / `iconButtonSm` / `iconButtonMd` | 32 / 44 / 48 | 24 / 28 / 32 |
| `iconXs` / `iconSm` / `iconMd` | 16 / 22 / 24 | 14 / 16 / 20 |
| `appBarHeight` / `appBarTitle` | 52 / 16 | 44 / 14 |
| `pickerHeight` / `pickerFont` | 44 / 14 | 32 / 13 |
| `calendarWidth` / `calendarMaxHeight` | 340 / 440 | 296 / 372 |
| `calendarRow` / `calendarDay` | 44 / 44 | 37 / 36 |
| `calendarFont` / `calendarWeekdayFont` / `calendarHeaderFont` | 14 / 12 / 15 | 12 / 11 / 13 |
| `calendarBandHeight` | 42 | 35 |
| `timeRow` / `timePickerWidth` | 44 / 280 | 32 / 220 |
| `actionMinHeight` | 44 | 0 |

#### Semantic Color Groups `AppColors`

| Group | Fields |
| --- | --- |
| Surface | `bg` `surface` `surface2` `surface3` `panelBg` `overlayPanelTintFrom` `overlayPanelTintTo` `glassBg` `cardGlassBg` `panelFill` `selectionTint` |
| Text | `ink` `ink2` `muted` `faint` |
| Lines | `line` `line2` |
| Brand | `brand` `brandFill` `brandFillStrong` `brandSoft` `brandSoftInk` `brandSoftNav` `brandSofter` `brandHoverBg` `onBrand` `brand2` `gradA` `gradB` |
| Status | `success` `successSoft` `warning` `warningSoft` `danger` `dangerSoft` `info` `infoSoft` `online` `onlineSoft` |
| Switch | `switchTrackOff` `switchKnobOff` `switchTrackOn` `switchKnobOn` |
| State & scrim | `stateHover` `statePressed` `selectionTint` `stageHover` `sheen` `scrim` `scrimDegraded` |
| Stage | `stageBase` `stageCyan` `stageViolet` `stageBlue` |

See `AppColors.light` / `AppColors.dark` for all color values; the design semantics and contrast contract live in `tokens.md` in `clipshare-design`.

### Runtime Tuning and Config

```dart
CThemeTuner(
  config: config,
  onChanged: (next) => setState(() => config = next),
  onReset: () => setState(() => config = CThemeConfig.standard),
  onExportJson: (json) {
    // json comes from config.toJsonString()
  },
);
```

`CThemeTuner` is a stateless panel that only reports edits via `onChanged`; persistence and theme rebuilding belong to the caller. `CThemeConfig` JSON carries `version`; import rejects versions below `1` or non-`int` values.

## Component Catalog

### Surfaces and Backgrounds

| Component | Description | Key parameters |
| --- | --- | --- |
| `CCard` | Borderless surface card | `padding` (`CCardPadding.none/sm/md`), `customPadding`, `tone` (`CCardTone.plain/glass`), `borderRadius`, `color`, `useBlur`, `ripple`, `onTap`, `onLongPress`, `onSecondaryTapDown` |
| `CGlassSurface` | Frosted glass container | `borderRadius`, `sigma`, `small`, `color`, `gradient`, `boxShadow`, `padding`, `useBlur`, `clipBehavior` |
| `CMeshBackground` | Stage background: base color + radial brand glows; bakes the pre-blurred backdrop at 1/4 device resolution | `glows`, `base`, `child` |
| `CMeshGlow` | Single radial gradient glow | `center`, `color`, `radius`, `falloff` |
| `CGlassMeshBackdrop` | Enables pre-blurred backdrop sampling for a subtree | `child` |
| `CGlassBackdropScope` / `CGlassBackdropData` | Inherited scope/data that exposes the pre-blurred backdrop | `image`, `dpr`, `sigma`, `saturation`, `originKey` |
| `CGlassOpaqueBackdropScope` | Marks a subtree whose backdrop is an opaque fill; glass surfaces inside skip the live blur | `child` |
| `CBackdropSnapshotBoundary` / `CBackdropSnapshot` | Root snapshot boundary and pre-blurred snapshot layer; overlay scrims use a frozen frame instead of a live `BackdropFilter` | `child`; `image`, `pixelRatio`, `opacity`; `capture(context, scale:)`, `captureBlurred(context, sigma:)` (returns `CBackdropSnapshotData`) |
| `CScrimBackdrop` | Overlay scrim backdrop: draws the backdrop blur and tint from one progress, using the frozen `snapshot` when given and a live blur otherwise; draw-only | `progress`, `sigma`, `tint`, `snapshot` |
| `CTransientOverlay` | Registry and clean-frame coordination for transient overlays so snapshot hosts avoid baking exiting overlays into the backdrop | `register(overlay:, dismissNow:)`, `needsCleanFrame(context)`, `dismissAndWait(context)` |
| `drainFrames` / `removeOverlayEntry` | Schedules empty frames so window-sized offscreen textures expire; removes an overlay entry and drains | `frames`, `entry` |
| `CSurfaceScope` | Declares the neutral hover color for a panel surface | `neutralHoverColor`; read via `CSurfaceScope.maybeOf(context)` |
| `CCenterSplash` | Center-expanding press feedback for custom clickable regions | `child`, `onTap`, `splashColor`, `hoverColor`, `customBorder`, `borderRadius` |
| `CRangeBand` / `CRangeBandEdge` | Range band with arc-cut ends | `color`, `heightFactor`, `edge` (`none/start/end`), `cutRadius` |

### Buttons, Inputs, and Selection

| Component | Description | Key parameters |
| --- | --- | --- |
| `CButton` | Text-style button with ripple | `label` / `child`, `leading`, `trailing`, `onPressed` (null disables), `size` (`CButtonSize.sm/md/lg`), `tone` (`CButtonTone.brand/plain/danger`), `hoverColor`, `block` |
| `CIconButton` | Icon-only button | `icon`, `onPressed`, `selected`, `size` (`CIconButtonSize.xs/sm/md`), `tone`, `tooltip`, `iconSize`, `color`, `hoverColor`, `mouseCursor` |
| `CChip` | Selectable/deletable tag chip | `label` / `child`, `leading`, `trailing`, `selected`, `onTap`, `backgroundColor`, `selectedBackgroundColor`, `borderRadius`, `padding`, `onDeleted`, `deleteIcon`, `deleteButtonTooltipMessage` |
| `CChipRow` / `CChipRowItem` | Horizontally scrolling single-select chip row | `items`, `selectedKey`, `onChanged`, `padding`, `chipPadding`, `chipBackgroundColor`, `chipBorderRadius`, `fadeExtent`, `wholeItemViewport` |
| `CSeg` | Segmented control/tab bar with sliding indicator; scrolls horizontally when content overflows and reveals the selected item; `CSeg.fromStrings` builds string options | `selectedIndex`, `options` (any widget), `onChanged`, `tabs`, `disabled`, `stretch` |
| `CSwitch` | Async-aware switch with drag preview and failure rollback; `onChanged` returns `FutureOr<bool>` | `value`, `onChanged`, `disabled` (type `CSwitchChanged`) |
| `CInput` | Borderless filled text field with prefix/suffix and clear button | `controller`, `focusNode`, `initialValue`, `placeholder`, `label`, `prefixIcon`, `trailing`, `clearable`, `clearTooltip`, `onClear`, `mono`, `multiline`, `enabled`, `readOnly`, `errorText`, `minLines`, `maxLines`, `autofocus`, `keyboardType`, `inputFormatters`, `fillColor`, `onTap`, `onChanged`, `onSubmitted` |
| `CTextField` | `TextField` subclass; desktop context menu uses `CContextMenuPanel` | Accepts all `TextField` parameters |
| `CSelectableText` | `SelectableText` subclass; desktop selection menu uses the unified style | Accepts all `SelectableText` constructors (including `.rich`) |
| `CSelect<T>` / `CSelectOption<T>` | Text-trigger dropdown with glass menu and left selection indicator; keyboard navigable; selecting the current item does not fire | `value`, `options`, `onChanged`, `placeholder`, `disabled`, `emptyText` |
| `CCheckboxGroup<T>` / `CCheckbox<T>` | Borderless checkbox (standalone or grouped); `CCheckboxGroupScope<T>` carries group state | Group: `values`, `onChanged`, `children`, `disabled`, `direction`; item: `checked` / `value`, `onChanged`, `indeterminate`, `disabled`, `label` / `child`, `useGradient`, `shrinkWrap` |
| `CRadioGroup<T>` / `CRadio<T>` | Borderless radio options managed as a group; `CRadioGroupScope<T>` / `CRadioGroupEntry<T>` handle registration and keyboard navigation | Group: `value`, `onChanged`, `children`, `disabled`, `direction`; item: `value`, `groupValue`, `onChanged`, `disabled`, `label` / `child`, `useGradient`, `shrinkWrap` |
| `CSlider` | Single-value slider with gradient fill, start/end ticks, and value bubble (shown on press/drag/thumb hover) | `value`, `onChanged`, `onChangeEnd`, `min`, `max`, `step`, `disabled`, `showStartTick`, `showEndTick`, `formatValue`, `useGradient` |
| `CSwatchRow` | Swatch row: color dot + single-line label + optional trailing action | `color`, `label`, `active`, `onTap`, `actionBuilder`, `ripple` |

### Date, Month, Time, and Color Pickers

| Component | Description | Key parameters |
| --- | --- | --- |
| `CDatePicker` | Single date field with calendar popover | `value`, `onChanged`, `placeholder`, `weekdayLabels`, `cancelLabel`, `confirmLabel` |
| `CDateRangePicker` / `CDateRange` | Date range field; start and end share one calendar panel | `value`, `onChanged`, `startPlaceholder`, `endPlaceholder`, `weekdayLabels`, `cancelLabel`, `confirmLabel`, `stretch` |
| `CTimePicker` / `CTime` | 24-hour time field with hour/minute wheel columns; always has a value, no clear button | `value`, `onChanged`, `cancelLabel`, `confirmLabel`; `CTime(hour, minute)` |
| `CMonthRangePicker` / `CMonthRange` | Month range picker field | `value`, `onChanged`, `startPlaceholder`, `endPlaceholder`, `cancelLabel`, `confirmLabel`, `firstMonth`, `lastMonth`, `clearable`, `monthLabels` |
| `CMonthPanel` / `CMonthValue` | Single-year month grid with year switching; `CMonthValue` implements `Comparable` | `year`, `onYearChanged`, `onSelectMonth`, `start`, `end`, `firstMonth`, `lastMonth`, `minYear`, `maxYear`, `monthLabels` |
| `CYearGrid` | Scrollable year grid | `year`, `onPickYear`, `minYear`, `maxYear`, `currentYear` |
| `CColorPicker` / `CColorOption` | Swatch trigger + preset color popover + "Custom" entry (expands to extra swatches; wheel entry opens the picker panel) | `value`, `options`, `onChanged`, `customColor`, `onCustomChanged`, `customLabel`, `customFallback`, `customDialogTitle`, `alignEnd` |
| `CColorPickerPanel` | Embeddable color panel: S/V square + vertical hue bar + numeric inputs (HEX, RGB/A, HSL) | `color`, `onChanged`, `showInputs`, `showAlpha` |
| `CColorPickerGeometry` / `CColorPickerRegion` | Color picker geometry conversions and drag hit regions (used by the panel and tests) | `square`, `hueBar` |

Date picker conventions:

- Weekday headers default to `MaterialLocalizations.narrowWeekdays`; pass `weekdayLabels` (Sunday first) to customize.
- The first day of the week follows `MaterialLocalizations.firstDayOfWeekIndex`; selection only edits a draft and is applied or discarded on Cancel/Confirm.
- Default labels are English; localized labels are passed by the caller (`weekdayLabels`, `cancelLabel`, `confirmLabel`, etc.).
- With `showAlpha` enabled the picker panel also shows the alpha track and hex uses `#AARRGGBB`; without it, emitted colors are always opaque.

### Navigation and Layout

| Component | Description | Key parameters |
| --- | --- | --- |
| `CAppBar` | Compact app bar implementing `PreferredSizeWidget`, usable directly as `Scaffold.appBar` | `title`, `icon`, `leading`, `showBrandLogo`, `trailing`, `primary` |
| `CSidebar` / `CSidebarItem` | Collapsible sidebar shell and item; expands at target width and follows the animation width while collapsing; collapsed items switch to the compact slot with a `CTooltip` | `collapsed`, `body`, `brand`, `footer`, `expandedWidth` (240), `collapsedWidth` (64), `padding`, `backgroundColor`, `bodyScrollable`; item: `collapsed`, `label`, `expanded`, `collapsedChild` |
| `CBottomNav` / `CBottomNavItem` | Floating glass bottom navigation for mobile | `items`, `selectedIndex`, `onChanged` |
| `CToc` / `CTocItem` | Numbered text table-of-contents navigation list | `items`, `activeIndex`, `onSelect` |
| `CFold` | Collapsible section: title widget/icon + optional trailing action, expandable content; `title` is a Widget inheriting the fold header text style | `open`, `onChanged`, `title`, `child`, `icon`, `action`, `caretIcon`, `fill` |

### Overlays, Menus, and Panels

| Component | Description | Key parameters |
| --- | --- | --- |
| `COverlay` | Overlay scrim and panel host: the scrim is drawn by `CScrimBackdrop` with `scrimSigma`; without `progress` it animates itself over `motion.overlay` / `motion.ease` with scrim blur and panel opacity sharing one value, and an external `progress` drives it instead; turning `scrim` off draws no scrim and keeps only blank-area taps | `open`, `child`, `onClose`, `useBlur`, `progress`, `scrim` |
| `CDialogPanel` | Dialog panel itself (opaque gradient surface + title/body/actions layout) without scrim or transitions; body scrolls under height constraints and actions wrap right-aligned | `title`, `icon`, `message`, `body`, `actions`, `maxWidth` (480), `minWidth`, `shrinkWrap`, `maxHeight`, `insetPadding`, `padding`, `titleGap`, `bodyGap`, `actionsGap` |
| `CDialog` | Convenience composition: `COverlay(dialog)` + `CDialogPanel` | `open`, `title`, `message`, `body`, `actions`, `onClose`, `scrim`, `width` (400), `maxHeight` |
| `CConfirmDialog` | Confirmation dialog | `open`, `title`, `message`, `cancelText`, `confirmText`, `danger`, `onCancel`, `onConfirm` |
| `CDrawerPanel` | Drawer panel itself (opaque gradient surface + title/body/footer) without scrim or transitions | `title`, `child`, `footer`, `onClose`, `closeTooltip` |
| `CSheet` | Mobile bottom sheet with a drag-to-dismiss top grip; gesture only enabled when `onClose` is set; release below progress 0.5 or downward velocity > 700 px/s calls `onClose`, otherwise springs back | `open`, `child`, `onClose`, `maxHeightRatio` (0.76), `maxWidth`, `scrollable`, `useBlur`, `useGradient` |
| `CPopover` / `CPopoverTrigger` | Glass popover anchored to a trigger; flips up when space below is tight; closes on outside tap/scroll/Esc; `hover` mode closes after a delay on leave | `triggerBuilder`, `contentBuilder`, `gap`, `minWidth`, `maxWidth`, `maxHeight`, `alignEnd`, `trigger`, `padding`, `color`, `sigma`, `borderRadius` |
| `CTooltip` / `CTooltipPlacement` | Lightweight glass tooltip; hover/focus shows it and all four placements flip automatically; `overlayResolver` lets callers outside the `Navigator` `Overlay` subtree (e.g. a window title bar) supply an overlay host | `message` / `rich`, `child`, `placement`, `waitDuration`, `showDuration` (1500ms), `exitDuration` (100ms), `disabled`, `overlayResolver` |
| `CContextMenuPanel` / `CMenuEntry` | Glass context menu; static `show(context, ...)` positions and mounts it, `dismissActiveIn(context)` closes immediately for scenarios such as window hiding; supports pointer corner anchoring, widget anchoring, disabled entries, and multi-level hover/tap submenus | `entries`, `onDismiss`, `minWidth` (150), `globalPosition` / `anchorRect`, `anchorGap`, `barrierHitTestBehavior`, `onSecondaryTapDown`; entry-icon bounce on hover is controlled by `CMaterialConfig.menuIconHoverAnimation` (disabled by default); entries: `CMenuEntry.item(label, icon, danger, enabled, onTap, children)` / `CMenuEntry.separator()` |
| `CSelectionMenu` / `CSelectionAction` | Wraps selectable text and floats a glass action menu over the selection on release; closes on blank tap/Esc/collapsed selection | `actions` (`label`, `onPressed`, `icon`, `danger`, `selectAll`), `child` |
| `CPickerDialog` / `CPickerOption` / `CPickerGroup` | Searchable single/multi-select dialog; flat options and collapsible groups, creatable entries, async confirm failure keeps it open | `open`, `title`, `options` / `groups`, `selected`, `multiple`, `searchable`, `creatable`, `onCommit` (`FutureOr<bool>` = success), `onClose`, `scrim`, plus label parameters |
| `CPickerFooter` / `CPickerField` / `CPickerFieldContent` / `CPickerFieldValue` | Picker building blocks: footer cancel/confirm row, filled trigger shell (fill/ripple/deeper hover), field content, and value with icon/empty state | Compose as shown in examples |
| `CToastHost` / `CToastController` | Glass toast stack host and controller; auto-dismisses after 2.6s (`duration: Duration.zero` is sticky); a new `key` supersedes the old item; action toasts show a countdown ring, pause on hover, and accept up to 2 actions | Host: `controller`, `alignment`, `padding`; controller: `show(message, type, duration, key, actions)`, `dismiss(id)`, `setPaused(id, paused)`, `finalizeDismiss(id)`, `bindTicker(ticker)`, `unbindTicker(ticker)` |

Supported `CToastController` severities: `CToastType.info` / `ok` / `warn` / `err`. Queue items are described by `CToastItem` (`id`, `message`, `type`, `key`, `actions`, `remain`, `seconds`). Trailing actions are declared as `CToastAction(label, icon, onTap: (ctx) => ctx.dismiss())`; `ctx` is `CToastActionContext` whose `dismiss()` closes the current toast.

### Feedback and Data Display

| Component | Description | Key parameters |
| --- | --- | --- |
| `CRingProgress` | Compact determinate ring progress | `value`, `size`, `strokeWidth`, `trackColor`, `color`, `animate` |
| `CProgressStatus` | Ring-progress status row that switches to a check mark when done | `percent`, `complete`, `size`, `label`, `value`, `doneLabel`, `doneIcon` |
| `CSyncChip` | Sync progress ring + count pill button | `done`, `total`, `percent`, `onTap` |
| `CXferBar` | Two-layer transfer bar with inverted text inside the fill | `value`, `left`, `right`, `error` |
| `CStatusTag` | Icon + count status badge | `count`, `icon` |
| `CSkeleton` | Shimmering skeleton placeholder block | `width`, `height`, `borderRadius`, `circle`, `animated` |
| `CEmpty` | Text-only centered empty state | `text`, `padding`, `textStyle` |
| `CListRow` | Three-slot list row: icon + content + action; clickable/hoverable | `child`, `icon`, `action`, `onTap`, `onTapDown`, `hoverable`, `ripple`, `padding` |
| `CRowTile` | Pressable row tile with hover and selected tints | `child`, `onTap`, `onTapDown`, `radius`, `height`, `minHeight`, `padding`, `hoverTint`, `selected`, `selectedTint`, `splashColor`, `animated`, `onHoverChanged` |

## Interaction Conventions

- **Taps and ripples**: clickable content enables ripples when `onTap`/`onPressed` is provided and disables them otherwise. Hover follows the platform default (desktop has hover, mobile does not).
- **Async switch**: `CSwitch.onChanged` returns `true` when the change took effect; returning `false` synchronously, async failure, or a thrown exception reverts the switch to its old value with a brief error flash. While async work runs, an indeterminate ring plays inside the knob; the knob can be dragged to preview, and releasing past the midpoint acts like a tap toggling it.
- **Slider commit**: `CSlider.onChanged` fires on every drag step; `onChangeEnd` fires once with the final value when a pointer interaction ends and the value changed, suited for persistence.
- **Text menus**: `CTextField` / `CSelectableText` replace the system menu on desktop with `CContextMenuPanel`; `CSelectionMenu` takes over selection interaction for its wrapped content.
- **Menu positioning**: `CContextMenuPanel.show` converts global coordinates into `Overlay`-local coordinates; pointer anchoring aligns a corner of the menu to the pointer, expanding in reverse when it does not fit forward and choosing the larger side when neither fits; widget anchoring aligns the right edges and flips above when space below is tight. The default `translucent` barrier lets layers below keep receiving right-clicks to open another menu; `opaque` blocks them completely.
- **Submenus and disabled entries**: passing `children` to `CMenuEntry.item` renders a submenu trigger with a trailing chevron; it opens on hover, click, or touch tap, prefers the right side of the parent panel, flips left when tight, caps height with scrolling inside the viewport, and supports multiple nested levels. `enabled: false` entries are dimmed and ignore taps and hover.
- **Bottom sheet drag dismiss**: `CSheet` enables grip dragging only when `onClose` is provided; pass `scrollable: false` when the body contains its own scrollables (lists/editors) so it scrolls in the remaining height.
- **Date localization**: pickers do not embed multi-language copy; week headers follow `MaterialLocalizations` and week start follows `firstDayOfWeekIndex`.
- **Toast lifecycle**: a single `CToastController` should be mounted by only one `CToastHost`; the host supplies the ticker driving countdowns, which mute when leaving `TickerMode`. `CToastHost` defaults to `Alignment.bottomCenter`; pass `Alignment.topCenter` for top placement.
- **Offscreen texture draining**: blur and opacity animations leave window-sized offscreen textures, and the engine only expires them while frames are rendered. `drainFrames()` schedules 8 empty frames to release them. Library overlays (tooltips, popovers, menus, sheets, toasts, `COverlay`) drain themselves after exit and after their open/close animation, and `CMeshBackground` drains once the stage size settles and frame activity stops; hosts call `drainFrames()` after their own route or drawer transitions and remove self-managed entries with `removeOverlayEntry(entry)`.
- **Opaque panels cast shadows without an offscreen layer**: when the `CGlassSurface` fill color or gradient is fully opaque, its `boxShadow` is painted directly beneath the panel; a translucent panel keeps its shadows above the panel with the panel area knocked out, which is the only case that uses a panel-sized offscreen layer.
- **Theme application**: `CTheme`'s `ThemeData` already contains all extensions; if the caller rewrites the theme, keep `extensions` intact (or use `CTheme.fromConfig`), otherwise components fall back to default tokens.

## Example & Tests

The example app lives in `example/`, with one section file per component group:

```bash
cd example
flutter pub get
flutter run -d windows
```

Run component tests:

```bash
flutter test
```

Tests cover context-menu positioning/dismissal, date/month/time pickers, slider, tooltip, toast, sheet, dialog, sidebar, glass pre-blurred sampling, and other key interactions. Component sizes have touch and desktop sets selected by `defaultTargetPlatform`; set `debugDefaultTargetPlatformOverride` when asserting sizes.

## Project Structure

```text
lib/
  clipshare_ui.dart        # Barrel exporting the public API
  src/theme/               # Theme tokens, ThemeData builder, config, scopes, context extension
  src/widgets/             # Component implementations (related/derived classes in one file)
example/                   # Full component example app
test/                      # Widget tests
```

## License

See [LICENSE](./LICENSE).
