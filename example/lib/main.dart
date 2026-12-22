import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'sections/buttons_section.dart';
import 'sections/card_section.dart';
import 'sections/chips_section.dart';
import 'sections/choice_section.dart';
import 'sections/color_picker_section.dart';
import 'sections/context_menu_section.dart';
import 'sections/date_section.dart';
import 'sections/device_section.dart';
import 'sections/fold_section.dart';
import 'sections/inputs_section.dart';
import 'sections/mobile_nav_section.dart';
import 'sections/month_section.dart';
import 'sections/popover_section.dart';
import 'sections/progress_section.dart';
import 'sections/rows_section.dart';
import 'sections/select_section.dart';
import 'sections/selection_menu_section.dart';
import 'sections/sidebar_section.dart';
import 'sections/skeleton_section.dart';
import 'sections/slider_section.dart';
import 'sections/toast_section.dart';
import 'sections/tooltip_section.dart';
import 'sections/xfer_section.dart';

void main() {
  runApp(const ClipShareUiExampleApp());
}

class ClipShareUiExampleApp extends StatefulWidget {
  const ClipShareUiExampleApp({super.key});

  @override
  State<ClipShareUiExampleApp> createState() => _ClipShareUiExampleAppState();
}

class _ClipShareUiExampleAppState extends State<ClipShareUiExampleApp> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _glass = true;
  bool _gradient = true;
  final CThemeConfig _config = CThemeConfig.standard;
  Locale _locale = const Locale('zh');

  @override
  Widget build(BuildContext context) {
    l10n = lookupAppLocalizations(_locale);
    final config = _config.copyWith(
      material: _config.material.copyWith(
        useBlur: _glass,
        useGradient: _gradient,
        menuIconHoverAnimation: true,
      ),
    );
    return MaterialApp(
      title: 'ClipShare UI Example',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      themeMode: _themeMode,
      theme: CTheme.fromConfig(brightness: Brightness.light, config: config),
      darkTheme: CTheme.fromConfig(brightness: Brightness.dark, config: config),
      home: _ComponentsPage(
        themeMode: _themeMode,
        locale: _locale,
        onLanguageChanged: (locale) {
          setState(() => _locale = locale);
        },
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.light
                ? ThemeMode.dark
                : ThemeMode.light;
          });
        },
        onToggleGlass: () {
          setState(() => _glass = !_glass);
        },
        onToggleGradient: () {
          setState(() => _gradient = !_gradient);
        },
      ),
    );
  }
}

class _ComponentsPage extends StatefulWidget {
  const _ComponentsPage({
    required this.themeMode,
    required this.locale,
    required this.onLanguageChanged,
    required this.onToggleTheme,
    required this.onToggleGlass,
    required this.onToggleGradient,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final ValueChanged<Locale> onLanguageChanged;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleGlass;
  final VoidCallback onToggleGradient;

  @override
  State<_ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<_ComponentsPage> {
  final _toastBottom = CToastController();
  final _toastTop = CToastController();
  final _scrollController = ScrollController();
  final _headerFloat = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateHeaderFloat);
  }

  void _updateHeaderFloat() {
    final t = (_scrollController.offset / 150).clamp(0.0, 1.0);
    _headerFloat.value = t.toDouble();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateHeaderFloat);
    _scrollController.dispose();
    _toastBottom.dispose();
    _toastTop.dispose();
    _headerFloat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: const CMeshBackground()),
          SafeArea(
            child: Stack(
              children: [
                SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.only(top: 60),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: sp.sp6,
                          vertical: sp.sp8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: l10n.libraryTitle,
                                    style: TextStyle(color: colors.ink),
                                  ),
                                ],
                              ),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: sp.sp2),
                            Text(
                              l10n.libraryDesc,
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.muted,
                              ),
                            ),
                            SizedBox(height: sp.sp6),
                            CardSection(toast: _toastBottom),
                            _gap(),
                            ButtonsSection(),
                            _gap(),
                            ChipsSection(),
                            _gap(),
                            InputsSection(),
                            _gap(),
                            ChoiceSection(),
                            _gap(),
                            SliderSection(),
                            _gap(),
                            SelectSection(toast: _toastBottom),
                            _gap(),
                            DateSection(),
                            _gap(),
                            MonthSection(),
                            _gap(),
                            PopoverSection(toast: _toastBottom),
                            _gap(),
                            ColorPickerSection(),
                            _gap(),
                            ToastSection(bottom: _toastBottom, top: _toastTop),
                            _gap(),
                            ContextMenuSection(toast: _toastBottom),
                            _gap(),
                            SelectionMenuSection(toast: _toastBottom),
                            _gap(),
                            FoldSection(toast: _toastBottom),
                            _gap(),
                            SidebarSection(),
                            _gap(),
                            MobileNavSection(),
                            _gap(),
                            ProgressSection(toast: _toastBottom),
                            _gap(),
                            TooltipSection(),
                            _gap(),
                            DeviceSection(toast: _toastBottom),
                            _gap(),
                            XferSection(),
                            _gap(),
                            SkeletonSection(),
                            _gap(),
                            RowsSection(toast: _toastBottom),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _ExampleHeader(
                    float: _headerFloat,
                    themeMode: widget.themeMode,
                    locale: widget.locale,
                    onLanguageChanged: widget.onLanguageChanged,
                    onToggleTheme: widget.onToggleTheme,
                    onToggleGlass: widget.onToggleGlass,
                    onToggleGradient: widget.onToggleGradient,
                  ),
                ),
              ],
            ),
          ),
          CToastHost(
            controller: _toastBottom,
            alignment: Alignment.bottomCenter,
          ),
          CToastHost(controller: _toastTop, alignment: Alignment.topCenter),
        ],
      ),
    );
  }

  Widget _gap() => SizedBox(height: context.cSpacings.sp3);
}

/// 示例页顶栏，滚动进度驱动玻璃底与阴影渐显。
/// Example header; scroll progress fades in glass tint and shadow.
class _ExampleHeader extends StatelessWidget {
  const _ExampleHeader({
    required this.float,
    required this.themeMode,
    required this.locale,
    required this.onLanguageChanged,
    required this.onToggleTheme,
    required this.onToggleGlass,
    required this.onToggleGradient,
  });

  final ValueListenable<double> float;
  final ThemeMode themeMode;
  final Locale locale;
  final ValueChanged<Locale> onLanguageChanged;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleGlass;
  final VoidCallback onToggleGradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final material = context.cMaterial;
    final shadows = context.cShadows;

    return ValueListenableBuilder<double>(
      valueListenable: float,
      builder: (context, t, _) {
        final blur = material.resolveBlur(null);
        final glassBg = colors.resolveGlassBg(blur);
        final bg = blur
            ? glassBg.withValues(alpha: glassBg.a * t)
            : glassBg.withValues(alpha: 0.96 * t);
        final boxShadow = shadows.pop
            .map(
              (shadow) => shadow.copyWith(
                color: shadow.color.withValues(alpha: shadow.color.a * t),
              ),
            )
            .toList();

        return CGlassSurface(
          borderRadius: BorderRadius.zero,
          color: bg,
          sigma: material.glassSigma,
          useBlur: blur,
          boxShadow: t > 0 ? boxShadow : null,
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: sp.sp6),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: colors.resolveBrandGradient(
                        useGradient: material.resolveGradient(null),
                      ),
                      borderRadius: radii.borderSm,
                    ),
                  ),
                  SizedBox(width: sp.sp2),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ClipShare UI',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: colors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.libraryTitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  CButton(
                    size: CButtonSize.md,
                    tone: CButtonTone.plain,
                    leading: const Icon(Icons.gradient),
                    label: l10n.toggleGradient,
                    onPressed: onToggleGradient,
                  ),
                  SizedBox(width: sp.sp2),
                  CButton(
                    size: CButtonSize.md,
                    tone: CButtonTone.plain,
                    leading: Icon(
                      material.useBlur
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    label: l10n.toggleGlass,
                    onPressed: onToggleGlass,
                  ),
                  SizedBox(width: sp.sp2),
                  CButton(
                    size: CButtonSize.md,
                    tone: CButtonTone.plain,
                    leading: Icon(
                      themeMode == ThemeMode.dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                    label: themeMode == ThemeMode.dark
                        ? l10n.toggleLight
                        : l10n.toggleDark,
                    onPressed: onToggleTheme,
                  ),
                  SizedBox(width: sp.sp2),
                  CSelect<String>(
                    value: locale.languageCode,
                    options: const [
                      CSelectOption(value: 'zh', label: '中文'),
                      CSelectOption(value: 'en', label: 'English'),
                    ],
                    onChanged: (code) {
                      onLanguageChanged(Locale(code));
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
