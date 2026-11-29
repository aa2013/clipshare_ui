import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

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
import 'sections/skeleton_section.dart';
import 'sections/slider_section.dart';
import 'sections/sidebar_section.dart';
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
  // Kept non-trivial so the example exercises CTheme.fromConfig; the ColorTuner
  // itself is a design-system-page tool on the web, not a components section.
  final CThemeConfig _config = CThemeConfig.standard;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClipShare UI Example',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: CTheme.fromConfig(brightness: Brightness.light, config: _config),
      darkTheme: CTheme.fromConfig(
        brightness: Brightness.dark,
        config: _config,
      ),
      home: _ComponentsPage(
        themeMode: _themeMode,
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.light
                ? ThemeMode.dark
                : ThemeMode.light;
          });
        },
      ),
    );
  }
}

class _ComponentsPage extends StatefulWidget {
  const _ComponentsPage({required this.themeMode, required this.onToggleTheme});

  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  @override
  State<_ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<_ComponentsPage> {
  final _toastBottom = CToastController();
  final _toastTop = CToastController();

  @override
  void dispose() {
    _toastBottom.dispose();
    _toastTop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Material(
          color: colors.surface,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  SizedBox(width: sp.sp4),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      gradient: colors.resolveBrandGradient(useGradient: true),
                      borderRadius: context.cRadii.borderSm,
                    ),
                  ),
                  SizedBox(width: sp.sp2),
                  Text(
                    'ClipShare UI',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  const Spacer(),
                  CIconButton(
                    icon: Icon(
                      widget.themeMode == ThemeMode.dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                    tooltip: '切换主题',
                    onPressed: widget.onToggleTheme,
                  ),
                  SizedBox(width: sp.sp2),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Mesh stage backdrop (web body::before: stage base + 3 glows).
          Positioned.fill(child: ColoredBox(color: colors.stageBase)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.84, -0.92),
                  radius: 0.9,
                  colors: [colors.stageCyan, Colors.transparent],
                  stops: const [0, 0.72],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.28, -0.52),
                  radius: 0.85,
                  colors: [colors.stageViolet, Colors.transparent],
                  stops: const [0, 0.74],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.92, 0.92),
                  radius: 0.85,
                  colors: [colors.stageBlue, Colors.transparent],
                  stops: const [0, 0.72],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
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
                              text: '08 ',
                              style: TextStyle(color: colors.brand),
                            ),
                            TextSpan(
                              text: '组件库',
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
                        '全部组件均为真实交互（水波纹 / 滑动指示器 / 300ms 浮层 / '
                        '异步进度为实装行为，非截图）。',
                        style: TextStyle(fontSize: 13, color: colors.muted),
                      ),
                      SizedBox(height: sp.sp6),
                      CardSection(toast: _toastBottom),
                      _gap(),
                      const ButtonsSection(),
                      _gap(),
                      const ChipsSection(),
                      _gap(),
                      const InputsSection(),
                      _gap(),
                      const ChoiceSection(),
                      _gap(),
                      const SliderSection(),
                      _gap(),
                      SelectSection(toast: _toastBottom),
                      _gap(),
                      const DateSection(),
                      _gap(),
                      const MonthSection(),
                      _gap(),
                      PopoverSection(toast: _toastBottom),
                      _gap(),
                      const ColorPickerSection(),
                      _gap(),
                      ToastSection(bottom: _toastBottom, top: _toastTop),
                      _gap(),
                      ContextMenuSection(toast: _toastBottom),
                      _gap(),
                      SelectionMenuSection(toast: _toastBottom),
                      _gap(),
                      FoldSection(toast: _toastBottom),
                      _gap(),
                      const SidebarSection(),
                      _gap(),
                      const MobileNavSection(),
                      _gap(),
                      ProgressSection(toast: _toastBottom),
                      _gap(),
                      const TooltipSection(),
                      _gap(),
                      DeviceSection(toast: _toastBottom),
                      _gap(),
                      const XferSection(),
                      _gap(),
                      const SkeletonSection(),
                      _gap(),
                      RowsSection(toast: _toastBottom),
                    ],
                  ),
                ),
              ),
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
