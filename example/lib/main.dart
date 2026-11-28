import 'dart:async';

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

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
  CThemeConfig _config = CThemeConfig.standard;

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
        config: _config,
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.light
                ? ThemeMode.dark
                : ThemeMode.light;
          });
        },
        onConfigChanged: (next) => setState(() => _config = next),
        onResetConfig: () => setState(() => _config = CThemeConfig.standard),
      ),
    );
  }
}

/// Section card mirroring the web DemoSection wrapper.
class _Section extends StatelessWidget {
  const _Section({this.title, this.desc, required this.child});

  final String? title;
  final String? desc;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    return Container(
      padding: EdgeInsets.all(sp.sp4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: context.cRadii.borderMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
          if (desc != null) ...[
            SizedBox(height: sp.sp1),
            Text(desc!, style: TextStyle(fontSize: 12, color: colors.muted)),
          ],
          if (title != null) SizedBox(height: sp.sp4),
          child,
        ],
      ),
    );
  }
}

/// Small muted caption above demo groups.
class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 12, color: context.appColors.muted),
    );
  }
}

/// Column wrapper used by multi-column sections.
class _Col extends StatelessWidget {
  const _Col({required this.children, this.maxWidth = 300, this.gap = 8});

  final List<Widget> children;
  final double maxWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ComponentsPage extends StatefulWidget {
  const _ComponentsPage({
    required this.themeMode,
    required this.config,
    required this.onToggleTheme,
    required this.onConfigChanged,
    required this.onResetConfig,
  });

  final ThemeMode themeMode;
  final CThemeConfig config;
  final VoidCallback onToggleTheme;
  final ValueChanged<CThemeConfig> onConfigChanged;
  final VoidCallback onResetConfig;

  @override
  State<_ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<_ComponentsPage> {
  final _toastBottom = CToastController();
  final _toastTop = CToastController();

  int _chip = 0;
  int _seg = 0;
  int _tab = 0;
  bool _autoSync = true;
  bool _cloudBackup = false;
  bool _expChannel = false;
  String _radioTrigger = 'after_copy';
  List<String> _content = ['text', 'image'];
  double _volume = 32;
  double _temp = 22;
  double _bare = 56;
  String? _category = 'all';
  String? _status = 'synced';
  String? _longSelect = 'l0';
  CDateRange _dateRange = CDateRange(
    start: DateTime(2026, 11, 3),
    end: DateTime(2026, 11, 18),
  );
  DateTime? _singleDate = DateTime(2026, 11, 28);
  CMonthRange _monthRange = const CMonthRange(
    start: CMonthValue(2026, 9),
    end: CMonthValue(2026, 11),
  );
  String _kind = 'all';
  int _toastPosition = 0;
  bool _quickOpen = true;
  bool _filterOpen = false;
  int _swatchSel = 0;
  int _navIndex = 0;
  double _xferA = 62;
  double _xferB = 14;
  Timer? _xferTimer;
  int _xferDirA = -1;
  int _xferDirB = 1;
  String _colorTone = 'success';
  Color? _customColor;

  @override
  void initState() {
    super.initState();
    _xferTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (!mounted) return;
      setState(() {
        _xferA += _xferDirA * 2;
        if (_xferA >= 100) _xferDirA = -1;
        if (_xferA <= 12) _xferDirA = 1;
        _xferB += _xferDirB * 1;
        if (_xferB >= 86) _xferDirB = -1;
        if (_xferB <= 8) _xferDirB = 1;
      });
    });
  }

  @override
  void dispose() {
    _xferTimer?.cancel();
    _toastBottom.dispose();
    _toastTop.dispose();
    super.dispose();
  }

  void _showPageMenu(BuildContext context, Offset position) {
    CContextMenuPanel.show(
      context,
      globalPosition: position,
      entries: [
        CMenuEntry.item(
          label: 'Open',
          icon: const Icon(Icons.open_in_new),
          onTap: () => _toastBottom.show('Opened', type: CToastType.ok),
        ),
        CMenuEntry.item(
          label: 'Copy',
          icon: const Icon(Icons.content_copy),
          onTap: () => _toastBottom.show('Copied', type: CToastType.ok),
        ),
        CMenuEntry.item(
          label: 'Pin',
          icon: const Icon(Icons.push_pin),
          onTap: () => _toastBottom.show('Pinned', type: CToastType.ok),
        ),
        CMenuEntry.separator(),
        CMenuEntry.item(
          label: 'Delete',
          icon: const Icon(Icons.delete_outline),
          danger: true,
          onTap: () => _toastBottom.show('Deleted', type: CToastType.err),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;

    return Scaffold(
      backgroundColor: colors.bg,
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
                    'ClipShare UI Showcase',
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
                    tooltip: 'Toggle theme',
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
          SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: sp.sp6,
                    vertical: sp.sp6,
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
                              text: 'Components',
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
                        'All widgets are live implementations (ripple, sliding '
                        'indicators, 300ms overlays, async switch states) — '
                        'no screenshots.',
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                      SizedBox(height: sp.sp6),
                      _cardSection(),
                      _gap(),
                      _buttonsSection(),
                      _gap(),
                      _chipsSection(),
                      _gap(),
                      _inputsSection(),
                      _gap(),
                      _choiceSection(),
                      _gap(),
                      _sliderSection(),
                      _gap(),
                      _selectSection(),
                      _gap(),
                      _dateSection(),
                      _gap(),
                      _monthSection(),
                      _gap(),
                      _popoverSection(),
                      _gap(),
                      _colorPickerSection(),
                      _gap(),
                      _toastSection(),
                      _gap(),
                      _contextMenuSection(),
                      _gap(),
                      _selectionMenuSection(),
                      _gap(),
                      _foldSection(),
                      _gap(),
                      _sidebarSection(),
                      _gap(),
                      _mobileNavSection(),
                      _gap(),
                      _progressSection(),
                      _gap(),
                      _tooltipSection(),
                      _gap(),
                      _deviceSection(),
                      _gap(),
                      _xferSection(),
                      _gap(),
                      _skeletonSection(),
                      _gap(),
                      _rowsSection(),
                      _gap(),
                      _tunerSection(),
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

  // 01 Card -----------------------------------------------------------------
  Widget _cardSection() {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    Widget sampleCard(
      String title,
      String body, {
      CCardTone tone = CCardTone.plain,
    }) {
      return Expanded(
        child: CCard(
          tone: tone,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.ink,
                ),
              ),
              SizedBox(height: sp.sp1),
              Text(body, style: TextStyle(fontSize: 13, color: colors.ink2)),
            ],
          ),
        ),
      );
    }

    return _Section(
      title: 'Card',
      desc:
          '8px radius + 12px padding. Plain and glass materials, '
          'ripple / tap / long-press / right-click on the interactive card.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: radii.borderMd,
            child: Container(
              color: colors.surface2,
              padding: EdgeInsets.all(sp.sp6),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-0.7, -0.6),
                          radius: 0.8,
                          colors: [
                            colors.brand2.withValues(alpha: 0.35),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0.7, 0.7),
                          radius: 0.8,
                          colors: [
                            const Color(0xFF8B7FF0).withValues(alpha: 0.30),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            sampleCard(
                              'Plain',
                              'Surface, radius, padding and ripple; hover and '
                                  'selection use page-level tints.',
                            ),
                            SizedBox(width: sp.sp3),
                            sampleCard(
                              'Glass',
                              'Frosted glass card; the mesh stage behind shows '
                                  'through the blur.',
                              tone: CCardTone.glass,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: sp.sp3),
                      CCard(
                        ripple: true,
                        onTap: () => _toastBottom.show(
                          'Card clicked',
                          type: CToastType.ok,
                        ),
                        onLongPress: () => _toastBottom.show(
                          'Card long-pressed',
                          type: CToastType.warn,
                        ),
                        onSecondaryTapDown: (details) =>
                            _showPageMenu(context, details.globalPosition),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Interactive',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.ink,
                              ),
                            ),
                            SizedBox(height: sp.sp1),
                            Text(
                              'Tap, long-press 0.5s, right-click for menu; '
                              'ripple expands from pointer position.',
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            children: const [
              CChip(label: '--r · 8px radius'),
              CChip(label: 'card pad · 12px'),
              CChip(label: 'compact · 8px'),
              CChip(label: 'group list · 0'),
              CChip(label: 'row gap · 12px'),
            ],
          ),
        ],
      ),
    );
  }

  // 02 Buttons --------------------------------------------------------------
  Widget _buttonsSection() {
    final sp = context.cSpacings;

    Widget row(CButtonSize size) {
      return Wrap(
        spacing: sp.sp2,
        runSpacing: sp.sp2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CButton(label: 'Primary', size: size, onPressed: () {}),
          CButton(
            label: 'Plain',
            size: size,
            tone: CButtonTone.plain,
            onPressed: () {},
          ),
          CButton(
            label: 'Danger',
            size: size,
            tone: CButtonTone.danger,
            onPressed: () {},
          ),
          CButton(label: 'Disabled', size: size, onPressed: null),
          CButton(
            label: 'New rule',
            size: size,
            leading: const Icon(Icons.add),
            onPressed: () {},
          ),
        ],
      );
    }

    return _Section(
      title: 'Buttons',
      desc:
          'Three sizes (L36 / M32 default / S28) · tones: brand / plain / '
          'danger · text-style buttons with press ripple.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Caption('Large · 36'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.lg),
          SizedBox(height: sp.sp3),
          const _Caption('Medium · 32 (default)'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.md),
          SizedBox(height: sp.sp3),
          const _Caption('Small · 28'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.sm),
          SizedBox(height: sp.sp3),
          const _Caption('Icon buttons · 32 / 28'),
          SizedBox(height: sp.sp1),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CIconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
              CIconButton(
                icon: const Icon(Icons.content_copy),
                onPressed: () {},
              ),
              CIconButton(
                icon: const Icon(Icons.push_pin),
                selected: true,
                onPressed: () {},
              ),
              CIconButton(
                size: CIconButtonSize.sm,
                icon: const Icon(Icons.more_horiz),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 03 Chips & Seg ----------------------------------------------------------
  Widget _chipsSection() {
    final sp = context.cSpacings;
    const chipIcons = [
      null,
      null,
      Icons.image_outlined,
      Icons.folder_outlined,
      Icons.sms_outlined,
    ];
    const chipLabels = ['All 128', 'Text 86', 'Image 24', 'File 12', 'SMS 6'];

    return _Section(
      title: 'Chips & Segmented',
      desc:
          'Chips toggle single selection; segmented control and tabs share '
          'the 350ms sliding indicator.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < chipLabels.length; i++)
                CChip(
                  label: chipLabels[i],
                  leading: chipIcons[i] != null
                      ? Icon(chipIcons[i]!, size: 16)
                      : null,
                  selected: _chip == i,
                  onTap: () => setState(() => _chip = i),
                ),
              const CChip(label: '#link'),
              const CChip(label: '#work'),
            ],
          ),
          SizedBox(height: sp.sp3),
          Wrap(
            spacing: sp.sp4,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CSeg(
                selectedIndex: _seg,
                options: const ['All', 'Online', 'Offline'],
                onChanged: (i) => setState(() => _seg = i),
              ),
              CSeg(
                selectedIndex: _tab,
                tabs: true,
                options: const ['History', 'Receive', 'Send'],
                onChanged: (i) => setState(() => _tab = i),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 04 Inputs & Switches ----------------------------------------------------
  Widget _inputsSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget switchLine(String label, bool value, VoidCallback toggle) {
      return Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
          ),
          SizedBox(width: sp.sp3),
          CSwitch(value: value, onChanged: (_) => toggle()),
        ],
      );
    }

    return _Section(
      title: 'Inputs & Switches',
      desc:
          'Focus ring grows 0→1.5px @250ms; switches are M3 style with '
          'async loading and failure fallback.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          _Col(
            maxWidth: 280,
            gap: sp.sp3,
            children: [
              CInput(
                placeholder: 'Search clipboard content...',
                prefixIcon: const Icon(Icons.search),
              ),
              CInput(label: 'Rule name', initialValue: 'Extract links and tag'),
              switchLine(
                'Auto sync',
                _autoSync,
                () => setState(() => _autoSync = !_autoSync),
              ),
            ],
          ),
          _Col(
            maxWidth: 280,
            gap: sp.sp3,
            children: [
              CInput(
                label: 'Pattern (regex)',
                initialValue: r'(https?://[^\s]+)',
                mono: true,
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Cloud backup (async ok)',
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                  ),
                  SizedBox(width: sp.sp3),
                  CSwitch(
                    value: _cloudBackup,
                    onChanged: (v) => setState(() => _cloudBackup = v),
                    onAsyncChanged: (v) async {
                      await Future<void>.delayed(
                        const Duration(milliseconds: 900),
                      );
                      return true;
                    },
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Experimental (async fail)',
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                  ),
                  SizedBox(width: sp.sp3),
                  CSwitch(
                    value: _expChannel,
                    onChanged: (v) => setState(() => _expChannel = v),
                    onAsyncChanged: (v) async {
                      await Future<void>.delayed(
                        const Duration(milliseconds: 900),
                      );
                      return false;
                    },
                  ),
                ],
              ),
              Text(
                'Async switches land on the target state immediately, show a '
                'progress arc inside the knob, and bounce back with a red '
                'flash on failure.',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 05 Choice ---------------------------------------------------------------
  Widget _choiceSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final allChecked = _content.length == 3;
    final indeterminate = _content.isNotEmpty && !allChecked;

    return _Section(
      title: 'Radio & Checkbox',
      desc:
          'Unselected gray fill, selected 135° brand gradient with pop '
          'entrance; borderless throughout.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          _Col(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const _Caption('Trigger timing (radio)'),
              SizedBox(height: sp.sp1),
              CRadioGroup<String>(
                value: _radioTrigger,
                onChanged: (v) => setState(() => _radioTrigger = v),
                children: const [
                  CRadio<String>(value: 'after_copy', label: 'After copy'),
                  CRadio<String>(value: 'notify', label: 'Notify only'),
                  CRadio<String>(value: 'manual', label: 'Manual'),
                  CRadio<String>(
                    value: 'off',
                    label: 'Disabled option',
                    disabled: true,
                  ),
                ],
              ),
            ],
          ),
          _Col(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const _Caption('Sync content (checkbox)'),
              SizedBox(height: sp.sp1),
              CCheckbox(
                checked: allChecked,
                indeterminate: indeterminate,
                label: 'Select all',
                onChanged: (v) => setState(() {
                  _content = v ? ['text', 'image', 'file'] : [];
                }),
              ),
              CCheckboxGroup<String>(
                values: _content,
                onChanged: (v) => setState(() => _content = v),
                children: const [
                  CCheckbox<String>(value: 'text', label: 'Text'),
                  CCheckbox<String>(value: 'image', label: 'Image'),
                  CCheckbox<String>(value: 'file', label: 'File'),
                ],
              ),
            ],
          ),
          _Col(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const _Caption('Standalone states'),
              SizedBox(height: sp.sp1),
              const CCheckbox(checked: true, label: 'Default checked'),
              const CCheckbox(
                checked: false,
                label: 'Disabled unchecked',
                disabled: true,
              ),
              const CCheckbox(
                checked: true,
                label: 'Disabled checked',
                disabled: true,
              ),
              const CCheckbox(
                checked: false,
                indeterminate: true,
                label: 'Indeterminate',
              ),
              SizedBox(height: sp.sp2),
              Text(
                'Arrow keys switch within one group; cancel only plays the '
                'reverse transition.',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 06 Slider ---------------------------------------------------------------
  Widget _sliderSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget field(String label, Widget slider) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: colors.muted)),
          slider,
        ],
      );
    }

    return _Section(
      title: 'Slider',
      desc:
          'Gradient dot fills from the left; value bubble fades in above '
          'the dot on hover or drag.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          _Col(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              field(
                'Volume',
                CSlider(
                  value: _volume,
                  min: 0,
                  max: 100,
                  onChanged: (v) => setState(() => _volume = v),
                ),
              ),
              field(
                'Temperature',
                CSlider(
                  value: _temp,
                  min: -10,
                  max: 40,
                  formatValue: (v) => '${v.round()}°C',
                  onChanged: (v) => setState(() => _temp = v),
                ),
              ),
            ],
          ),
          _Col(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              field('Disabled', const CSlider(value: 64, disabled: true)),
              field(
                'Without end ticks',
                CSlider(
                  value: _bare,
                  showStartTick: false,
                  showEndTick: false,
                  onChanged: (v) => setState(() => _bare = v),
                ),
              ),
              Text(
                'Bubble shows on hover/drag; arrow keys step, Home/End jump '
                'to ends; start/end ticks hide independently.',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 07 Select ---------------------------------------------------------------
  Widget _selectSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget field(String label, Widget control) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: colors.muted)),
          SizedBox(height: sp.sp1),
          control,
        ],
      );
    }

    return _Section(
      title: 'Select',
      desc:
          'Lightweight text trigger + frosted panel with 250ms fade; '
          'flips at window edges, supports keyboard and long lists.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          _Col(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              field(
                'Category',
                CSelect<String>(
                  value: _category,
                  placeholder: 'Select category',
                  options: const [
                    CSelectOption(
                      value: 'all',
                      label: 'All content',
                      icon: Icon(Icons.sort),
                    ),
                    CSelectOption(
                      value: 'text',
                      label: 'Text',
                      icon: Icon(Icons.text_snippet),
                    ),
                    CSelectOption(
                      value: 'image',
                      label: 'Image',
                      icon: Icon(Icons.image_outlined),
                    ),
                    CSelectOption(
                      value: 'file',
                      label: 'File',
                      icon: Icon(Icons.folder_outlined),
                    ),
                    CSelectOption(
                      value: 'sms',
                      label: 'SMS',
                      icon: Icon(Icons.sms_outlined),
                    ),
                  ],
                  onChanged: (v) => setState(() => _category = v),
                ),
              ),
              field(
                'No options',
                CSelect<String>(
                  value: null,
                  placeholder: 'Select category',
                  options: const [],
                  onChanged: (_) {},
                ),
              ),
              field(
                'Long list',
                CSelect<String>(
                  value: _longSelect,
                  placeholder: 'Select option',
                  options: [
                    for (var i = 0; i < 24; i++)
                      CSelectOption(
                        value: 'l$i',
                        label: 'Option ${two(i + 1)}',
                      ),
                  ],
                  onChanged: (v) => setState(() => _longSelect = v),
                ),
              ),
            ],
          ),
          _Col(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              field(
                'Devices (disabled)',
                CSelect<String>(
                  value: 'all',
                  disabled: true,
                  placeholder: 'All devices',
                  options: const [
                    CSelectOption(value: 'd1', label: 'MacBook Pro'),
                    CSelectOption(value: 'd2', label: 'Pixel 9'),
                    CSelectOption(value: 'd3', label: 'Windows PC'),
                    CSelectOption(value: 'd4', label: 'iPad Pro'),
                    CSelectOption(
                      value: 'd5',
                      label: 'Linux box',
                      disabled: true,
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ),
              field(
                'Sync status',
                CSelect<String>(
                  value: _status,
                  placeholder: 'Select status',
                  options: const [
                    CSelectOption(value: 'all', label: 'All'),
                    CSelectOption(value: 'synced', label: 'Synced'),
                    CSelectOption(value: 'pending', label: 'Pending'),
                    CSelectOption(value: 'failed', label: 'Failed'),
                  ],
                  onChanged: (v) => setState(() => _status = v),
                ),
              ),
              Text(
                'Panel height clamps at 280px; disabled rows stop hover and '
                'selection; empty panels follow the hint width.',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 08 Date range -----------------------------------------------------------
  Widget _dateSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;

    String fmt(DateTime? d) =>
        d == null ? '—' : '${d.year}-${two(d.month)}-${two(d.day)}';

    Widget readout(String text) => Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: colors.muted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    return _Section(
      title: 'Date range',
      desc:
          'Two trigger fields share one month popover; confirm writes '
          'back, cancel / Esc / outside click discards the draft.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          _Col(
            maxWidth: 380,
            gap: sp.sp2,
            children: [
              const _Caption('Range'),
              CDateRangePicker(
                value: _dateRange,
                onChanged: (r) => setState(() => _dateRange = r),
              ),
              readout(
                'Selected: ${fmt(_dateRange.start)} → ${fmt(_dateRange.end)}',
              ),
            ],
          ),
          _Col(
            maxWidth: 380,
            gap: sp.sp2,
            children: [
              const _Caption('Single date'),
              CDatePicker(
                value: _singleDate,
                onChanged: (d) => setState(() => _singleDate = d),
              ),
              readout('Selected: ${fmt(_singleDate)}'),
              Text(
                'Click the title to jump years in the scrollable year grid; '
                'range bands only draw with both ends picked.',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 09 Month range ----------------------------------------------------------
  Widget _monthSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;

    return _Section(
      title: 'Month range',
      desc: 'Single-year panel; cross-year ranges finish by paging years.',
      child: _Col(
        maxWidth: 380,
        gap: sp.sp2,
        children: [
          const _Caption('Range'),
          CMonthRangePicker(
            value: _monthRange,
            onChanged: (r) => setState(() => _monthRange = r),
          ),
          Text(
            'Selected: ${_monthRange.start?.format() ?? '—'} → '
            '${_monthRange.end?.format() ?? '—'}',
            style: TextStyle(
              fontSize: 12,
              color: colors.muted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            'Months pick start then end; incomplete drafts are discarded on '
            'cancel.',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }

  // 10 Popover --------------------------------------------------------------
  Widget _popoverSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget menuRow({
      IconData? icon,
      required String label,
      bool danger = false,
      VoidCallback? onTap,
    }) {
      final fg = danger ? colors.danger : colors.ink;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radii.borderSm,
          onTap: onTap,
          child: Container(
            height: 32,
            padding: EdgeInsets.symmetric(horizontal: sp.sp2),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: sp.iconSm,
                    color: danger ? colors.danger : colors.ink2,
                  ),
                  SizedBox(width: sp.sp3),
                ],
                Text(label, style: TextStyle(fontSize: 13, color: fg)),
              ],
            ),
          ),
        ),
      );
    }

    return _Section(
      title: 'Popover',
      desc:
          'Start- and end-aligned panels: an action menu and a selectable '
          'radio list.',
      child: Wrap(
        spacing: sp.sp8,
        runSpacing: sp.sp4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 56, child: _Caption('Start')),
              SizedBox(width: sp.sp3),
              CPopover(
                minWidth: 180,
                maxWidth: 220,
                triggerBuilder: (context, open, toggle) => CIconButton(
                  size: CIconButtonSize.sm,
                  icon: const Icon(Icons.more_horiz),
                  onPressed: toggle,
                ),
                contentBuilder: (context, close) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    menuRow(
                      icon: Icons.open_in_new,
                      label: 'Open',
                      onTap: () {
                        close();
                        _toastBottom.show('Opened', type: CToastType.ok);
                      },
                    ),
                    menuRow(
                      icon: Icons.content_copy,
                      label: 'Copy',
                      onTap: () {
                        close();
                        _toastBottom.show('Copied', type: CToastType.ok);
                      },
                    ),
                    menuRow(
                      icon: Icons.push_pin,
                      label: 'Pin',
                      onTap: () {
                        close();
                        _toastBottom.show('Pinned', type: CToastType.ok);
                      },
                    ),
                    Container(
                      height: 1,
                      margin: EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: sp.sp2,
                      ),
                      color: colors.line,
                    ),
                    menuRow(
                      icon: Icons.delete_outline,
                      label: 'Delete',
                      danger: true,
                      onTap: () {
                        close();
                        _toastBottom.show('Deleted', type: CToastType.err);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 56, child: _Caption('End')),
              SizedBox(width: sp.sp3),
              CPopover(
                minWidth: 180,
                alignEnd: true,
                triggerBuilder: (context, open, toggle) {
                  final kindLabel = switch (_kind) {
                    'all' => 'All',
                    'text' => 'Text',
                    'image' => 'Image',
                    _ => 'File',
                  };
                  return CChip(
                    leading: const Icon(Icons.filter_alt, size: 16),
                    label: kindLabel,
                    onTap: toggle,
                  );
                },
                contentBuilder: (context, close) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final option in const [
                      ('all', 'All', Icons.sort),
                      ('text', 'Text', Icons.text_snippet),
                      ('image', 'Image', Icons.image_outlined),
                      ('file', 'File', Icons.folder_outlined),
                    ])
                      _selectableMenuRow(
                        icon: option.$3,
                        label: option.$2,
                        selected: _kind == option.$1,
                        onTap: () {
                          setState(() => _kind = option.$1);
                          close();
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _selectableMenuRow({
    IconData? icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final fg = selected ? colors.brand : colors.ink;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radii.borderSm,
        onTap: onTap,
        child: Container(
          height: 32,
          padding: EdgeInsets.only(left: sp.sp4, right: sp.sp2),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (selected)
                Positioned(
                  left: sp.sp1,
                  child: Container(
                    width: 3,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.brandFill,
                      borderRadius: radii.borderFull,
                    ),
                  ),
                ),
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: sp.iconSm, color: fg),
                    SizedBox(width: sp.sp3),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 11 Color picker ---------------------------------------------------------
  Widget _colorPickerSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget pickRow({bool alignEnd = false}) {
      final toneLabel = switch (_colorTone) {
        'info' => 'Info',
        'success' => 'Success',
        'warning' => 'Warning',
        'danger' => 'Danger',
        _ => 'Brand',
      };
      final current = _customColor != null ? 'Custom' : toneLabel;

      final picker = CColorPicker(
        value: _colorTone,
        customColor: _customColor,
        alignEnd: alignEnd,
        options: [
          CColorOption(value: 'info', color: colors.info, label: 'Info'),
          CColorOption(
            value: 'success',
            color: colors.success,
            label: 'Success',
          ),
          CColorOption(
            value: 'warning',
            color: colors.warning,
            label: 'Warning',
          ),
          CColorOption(value: 'danger', color: colors.danger, label: 'Danger'),
          CColorOption(value: 'brand', color: colors.brandFill, label: 'Brand'),
        ],
        onChanged: (v) => setState(() {
          _colorTone = v;
          _customColor = null;
        }),
        onCustomChanged: (c) => setState(() => _customColor = c),
      );

      return Container(
        width: alignEnd ? 236 : null,
        padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp2),
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: radii.borderSm,
        ),
        // End-aligned row mirrors the web demo: the name takes the row and
        // right-aligns so the swatch trigger sits at the far end — the
        // end-anchored popover then opens inside the card, not off its edge.
        child: alignEnd
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tag',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                  ),
                  SizedBox(width: sp.sp2),
                  picker,
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  picker,
                  SizedBox(width: sp.sp2),
                  Text(
                    'Tag',
                    style: TextStyle(fontSize: 13, color: colors.ink),
                  ),
                  SizedBox(width: sp.sp4),
                  Text(
                    'Current: $current',
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
              ),
      );
    }

    return _Section(
      title: 'Color picker',
      desc: 'Swatch trigger with preset tones and a custom color row.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Caption('Inline'),
          SizedBox(height: sp.sp2),
          pickRow(),
          SizedBox(height: sp.sp3),
          const _Caption('End-aligned'),
          SizedBox(height: sp.sp2),
          pickRow(alignEnd: true),
        ],
      ),
    );
  }

  // 12 Toast ----------------------------------------------------------------
  Widget _toastSection() {
    final sp = context.cSpacings;

    void fire(CToastType type, String message) {
      final host = _toastPosition == 1 ? _toastTop : _toastBottom;
      host.show(message, type: type);
    }

    return _Section(
      title: 'Toast',
      desc:
          'One message style, four tones; the host position decides the '
          'drop point.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 56, child: _Caption('Position')),
              SizedBox(width: sp.sp3),
              CSeg(
                selectedIndex: _toastPosition,
                options: const ['Bottom', 'Top'],
                onChanged: (i) => setState(() => _toastPosition = i),
              ),
            ],
          ),
          SizedBox(height: sp.sp3),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            children: [
              CButton(
                label: 'Success',
                tone: CButtonTone.plain,
                onPressed: () =>
                    fire(CToastType.ok, 'History synced to 3 devices'),
              ),
              CButton(
                label: 'Error',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.err, 'Device unreachable'),
              ),
              CButton(
                label: 'Warning',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.warn, 'Storage almost full'),
              ),
              CButton(
                label: 'Info',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.info, 'Copied to clipboard'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 13 Context menu ---------------------------------------------------------
  Widget _contextMenuSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    return _Section(
      title: 'Context menu',
      desc:
          'Right-click the row to open the frosted menu; entries with '
          'danger tone use the soft danger hover.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: EdgeInsets.all(sp.sp2),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: radii.borderMd,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onSecondaryTapDown: (details) =>
                  _showPageMenu(context, details.globalPosition),
              child: CListRow(
                ripple: true,
                onTap: () {},
                icon: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.14),
                    borderRadius: radii.borderSm,
                  ),
                  child: Icon(
                    Icons.chat_bubble,
                    size: 18,
                    color: colors.success,
                  ),
                ),
                action: Icon(
                  Icons.more_horiz,
                  size: sp.iconSm,
                  color: colors.muted,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WeChat · Copied code 482913',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                    Text(
                      'Just now · 12 B',
                      style: TextStyle(fontSize: 12, color: colors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            'The menu registers at page level; feedback toasts belong to the '
            'triggering row, not the menu DOM.',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }

  // 14 Selection menu -------------------------------------------------------
  Widget _selectionMenuSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    return _Section(
      title: 'Selection menu',
      desc:
          'Select text inside the panel and release; the frosted menu '
          'floats above the selection.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: EdgeInsets.all(sp.sp4),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: radii.borderMd,
            ),
            child: CSelectionMenu(
              actions: [
                CSelectionAction(
                  icon: Icons.content_copy,
                  label: 'Copy',
                  onPressed: () =>
                      _toastBottom.show('Copied', type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.select_all,
                  label: 'Select all',
                  selectAll: true,
                  onPressed: () {},
                ),
                CSelectionAction(
                  icon: Icons.spellcheck,
                  label: 'Tokenize',
                  onPressed: () =>
                      _toastBottom.show('Tokenized', type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.share,
                  label: 'Share',
                  onPressed: () =>
                      _toastBottom.show('Shared', type: CToastType.ok),
                ),
              ],
              child: Text(
                'ClipShare keeps one clipboard across devices. Select this '
                'sentence to try the floating menu; the highlight uses the '
                'brand soft tint.',
                style: TextStyle(fontSize: 13, height: 1.55, color: colors.ink),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            'Selection handles and the magnifier stay native; the web menu '
            'mirrors the mobile selection UI.',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }

  // 15 Fold -----------------------------------------------------------------
  Widget _foldSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget shell(Widget child) => Container(
      padding: EdgeInsets.all(sp.sp2),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: radii.borderMd,
      ),
      child: child,
    );

    return _Section(
      title: 'Fold panel',
      desc:
          'Left: expanded quick bar with swatch rows; right: collapsed '
          'filter summary. Both toggle independently.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          SizedBox(
            width: 260,
            child: shell(
              CFold(
                open: _quickOpen,
                onChanged: (v) => setState(() => _quickOpen = v),
                title: 'Quick bar',
                icon: const Icon(Icons.bolt),
                action: CIconButton(
                  size: CIconButtonSize.sm,
                  icon: const Icon(Icons.tune),
                  tooltip: 'Manage',
                  onPressed: () => _toastBottom.show(
                    'Manage quick bar',
                    type: CToastType.ok,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Column(
                    children: [
                      CSwatchRow(
                        label: 'All',
                        color: colors.brandFill,
                        active: true,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: 'Work',
                        color: colors.info,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: 'Link',
                        color: colors.success,
                        ripple: true,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 260,
            child: shell(
              CFold(
                open: _filterOpen,
                onChanged: (v) => setState(() => _filterOpen = v),
                title: 'Filters',
                icon: const Icon(Icons.filter_alt),
                child: Column(
                  children: [
                    for (final pair in const [
                      ('Date', 'Last 7 days'),
                      ('Device', 'All devices'),
                      ('Tag', 'Any'),
                    ])
                      Container(
                        height: 32,
                        padding: EdgeInsets.symmetric(horizontal: sp.sp2),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                pair.$1,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.muted,
                                ),
                              ),
                            ),
                            Text(
                              pair.$2,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 16 Sidebar --------------------------------------------------------------
  Widget _sidebarSection() {
    final sp = context.cSpacings;
    return _Section(
      title: 'Sidebar',
      desc:
          'Same data rendered twice — expanded 240px and collapsed rail '
          '64px, each toggles independently.',
      child: Wrap(
        spacing: sp.sp8,
        runSpacing: sp.sp4,
        children: const [
          _SidebarDemo(initiallyCollapsed: false),
          _SidebarDemo(initiallyCollapsed: true),
        ],
      ),
    );
  }

  // 17 Mobile nav -----------------------------------------------------------
  Widget _mobileNavSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    return _Section(
      title: 'Mobile bottom nav',
      desc:
          'Floating frosted dock with the tinted sliding pill, shown on a '
          '384px stage.',
      child: Container(
        constraints: const BoxConstraints(maxWidth: 384),
        height: 160,
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: radii.borderLg,
        ),
        child: Stack(
          children: [
            Positioned(
              left: sp.sp4,
              right: sp.sp4,
              bottom: sp.sp4,
              child: CBottomNav(
                selectedIndex: _navIndex,
                onChanged: (i) => setState(() => _navIndex = i),
                items: const [
                  CBottomNavItem(icon: Icon(Icons.history), label: 'History'),
                  CBottomNavItem(icon: Icon(Icons.devices), label: 'Devices'),
                  CBottomNavItem(
                    icon: Icon(Icons.swap_vert),
                    label: 'Transfer',
                  ),
                  CBottomNavItem(icon: Icon(Icons.settings), label: 'Settings'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 18 Progress status ------------------------------------------------------
  Widget _progressSection() {
    final sp = context.cSpacings;

    Widget group(String caption, List<Widget> rows) => SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Caption(caption),
          SizedBox(height: sp.sp2),
          for (final row in rows) ...[
            SizedBox(height: 24, child: Center(child: row)),
            SizedBox(height: sp.sp2),
          ],
        ],
      ),
    );

    return _Section(
      title: 'Progress status',
      desc:
          'Top-bar sync pill and inline readouts share the same ring '
          'progress content.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          group('Sync chip', [
            CSyncChip(
              done: 52,
              total: 140,
              percent: 37,
              onTap: () =>
                  _toastBottom.show('Opened sync queue', type: CToastType.ok),
            ),
            CSyncChip(
              done: 140,
              total: 140,
              percent: 100,
              onTap: () =>
                  _toastBottom.show('Sync complete', type: CToastType.ok),
            ),
          ]),
          group('Inline 14px', [
            CProgressStatus(
              percent: 37,
              label: 'Syncing',
              value: const Text('52/140'),
            ),
            const CProgressStatus(percent: 100, doneLabel: 'Synced'),
          ]),
          group('Row 16px', [
            const CProgressStatus(percent: 37, size: 16, value: Text('52/140')),
            const CProgressStatus(percent: 100, size: 16, doneLabel: 'Synced'),
          ]),
          group('Transfer', [
            CProgressStatus(
              percent: 62,
              label: 'Transfer',
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('·', style: TextStyle(color: context.appColors.faint)),
                  const SizedBox(width: 4),
                  const Text('3.2 MB/s'),
                ],
              ),
            ),
            const CProgressStatus(
              percent: 100,
              complete: true,
              doneLabel: 'Done',
            ),
          ]),
        ],
      ),
    );
  }

  // 19 Tooltip --------------------------------------------------------------
  Widget _tooltipSection() {
    final sp = context.cSpacings;

    Widget cell(String label, CTooltipPlacement placement) => SizedBox(
      width: 140,
      child: Center(
        child: CTooltip(
          message: label,
          placement: placement,
          child: CButton(
            label: label,
            tone: CButtonTone.plain,
            onPressed: () {},
          ),
        ),
      ),
    );

    return _Section(
      title: 'Tooltip',
      desc:
          'Hover or focus to show; content is read-only. Rich content '
          'belongs in a popover.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: sp.sp8,
            runSpacing: sp.sp4,
            children: [
              cell('Top', CTooltipPlacement.above),
              cell('Bottom', CTooltipPlacement.below),
              cell('Left', CTooltipPlacement.left),
              cell('Right', CTooltipPlacement.right),
            ],
          ),
          SizedBox(height: sp.sp6),
          Center(
            child: CTooltip(
              message: 'Icon + two-line rich tooltip content',
              child: CButton(
                label: 'Rich',
                tone: CButtonTone.plain,
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 20 Device ---------------------------------------------------------------
  Widget _deviceSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget item(String caption, Widget tag) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 56, child: _Caption(caption)),
        SizedBox(width: sp.sp3),
        tag,
      ],
    );

    return _Section(
      title: 'Device tag',
      desc:
          'Online count pill; zero collapses the number and fades the '
          'frame. Click the online tag for the device popover.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          item(
            'Online',
            CPopover(
              minWidth: 220,
              triggerBuilder: (context, open, toggle) => InkWell(
                borderRadius: radii.borderMd,
                onTap: toggle,
                child: const CDeviceTag(count: 3),
              ),
              contentBuilder: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Devices',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  SizedBox(height: sp.sp2),
                  for (final device in const [
                    ('Windows PC', 'Relay', Icons.desktop_windows_outlined),
                    ('MacBook Pro', 'Relay', Icons.laptop_mac),
                    ('Pixel 9', 'WebDAV', Icons.phone_android),
                  ])
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: sp.sp1),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colors.surface3,
                              borderRadius: radii.borderSm,
                            ),
                            child: Icon(
                              device.$3,
                              size: 18,
                              color: colors.ink2,
                            ),
                          ),
                          SizedBox(width: sp.sp3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  device.$1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colors.ink,
                                  ),
                                ),
                                Text(
                                  device.$2,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: sp.sp2),
                  CButton(
                    label: 'Manage devices',
                    size: CButtonSize.sm,
                    trailing: const Icon(Icons.chevron_right),
                    onPressed: close,
                  ),
                ],
              ),
            ),
          ),
          item('Offline', const CDeviceTag(count: 0)),
          item('Many', const CDeviceTag(count: 12)),
        ],
      ),
    );
  }

  // 21 Xfer -----------------------------------------------------------------
  Widget _xferSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget bar({
      required String name,
      required String from,
      required double value,
      required String left,
      required String right,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: TextStyle(fontSize: 13, color: colors.ink)),
              Text(from, style: TextStyle(fontSize: 13, color: colors.muted)),
            ],
          ),
          SizedBox(height: sp.sp1),
          CXferBar(value: value, left: left, right: right),
        ],
      );
    }

    return _Section(
      title: 'Transfer bar',
      desc:
          'Dual-layer progress; the filled layer clips inverted on-brand '
          'text, percent stays centered.',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(
              name: 'Report.pdf',
              from: 'From MacBook Pro',
              value: _xferA,
              left: '12.4 MB / 30 MB',
              right: '4.2 MB/s',
            ),
            SizedBox(height: sp.sp3),
            bar(
              name: 'Photos.zip',
              from: 'From Pixel 9',
              value: _xferB,
              left: '86.1 MB / 120 MB',
              right: '2.8 MB/s',
            ),
          ],
        ),
      ),
    );
  }

  // 22 Skeleton -------------------------------------------------------------
  Widget _skeletonSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget demo(String title, Widget child, {bool wide = false}) => SizedBox(
      width: wide ? 480 : 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.ink2,
            ),
          ),
          SizedBox(height: sp.sp2),
          child,
        ],
      ),
    );

    Widget shape(String label, Widget block) => Column(
      children: [
        block,
        SizedBox(height: sp.sp1),
        Text(label, style: TextStyle(fontSize: 12, color: colors.muted)),
      ],
    );

    return _Section(
      title: 'Skeleton',
      desc: 'Basic shapes, arbitrary outlines, and a composite card.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          demo(
            'Basic',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CSkeleton(height: 12),
                SizedBox(height: sp.sp2),
                const CSkeleton(width: 216, height: 12),
                SizedBox(height: sp.sp2),
                const CSkeleton(width: 135, height: 12),
                SizedBox(height: sp.sp3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    shape(
                      'Circle',
                      const CSkeleton(width: 40, height: 40, circle: true),
                    ),
                    SizedBox(width: sp.sp5),
                    shape(
                      'Square',
                      const CSkeleton(
                        width: 40,
                        height: 40,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    SizedBox(width: sp.sp5),
                    shape(
                      'Pill',
                      const CSkeleton(
                        width: 72,
                        height: 24,
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          demo(
            'Custom outline',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(4),
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(12),
                      ),
                      child: const CSkeleton(width: 96, height: 64),
                    ),
                    SizedBox(width: sp.sp5),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CSkeleton(width: 160, height: 11),
                          SizedBox(height: sp.sp2),
                          const CSkeleton(width: 110, height: 11),
                          SizedBox(height: sp.sp2),
                          const CSkeleton(width: 130, height: 11),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sp.sp2),
                Text(
                  'Width/height/radius all come from the caller.',
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ],
            ),
          ),
          demo(
            'Composite',
            wide: true,
            Row(
              children: [
                const CSkeleton(width: 36, height: 36),
                SizedBox(width: sp.sp3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CSkeleton(width: 200, height: 11),
                      SizedBox(height: sp.sp2),
                      const CSkeleton(width: 120, height: 9),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                    bottomLeft: Radius.circular(6),
                    bottomRight: Radius.circular(2),
                  ),
                  child: const CSkeleton(width: 64, height: 40),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 23 Rows -----------------------------------------------------------------
  Widget _rowsSection() {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget panel(Widget child, {double maxWidth = 300}) => Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: EdgeInsets.all(sp.sp2),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: radii.borderMd,
      ),
      child: child,
    );

    Widget tile(Widget child) => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: colors.surface3,
        borderRadius: radii.borderSm,
      ),
      alignment: Alignment.center,
      child: child,
    );

    return _Section(
      title: 'Rows & tiles',
      desc:
          'Three-slot list rows, swatch rows, app tiles, avatar, and the '
          'empty state.',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          panel(
            Column(
              children: [
                CListRow(
                  ripple: true,
                  onTap: () {},
                  icon: tile(
                    Icon(Icons.chat_bubble, size: 18, color: colors.success),
                  ),
                  action: CIconButton(
                    size: CIconButtonSize.sm,
                    icon: const Icon(Icons.content_copy),
                    tooltip: 'Copy',
                    onPressed: () =>
                        _toastBottom.show('Copied', type: CToastType.ok),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Code 482913',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.ink),
                      ),
                      Text(
                        'WeChat · Just now',
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                    ],
                  ),
                ),
                CListRow(
                  ripple: true,
                  onTap: () {},
                  icon: tile(
                    Icon(Icons.language, size: 18, color: colors.info),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'clipshare.coclyun.top/zh-CN…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.ink),
                      ),
                      Text(
                        'Chrome · 2 min ago',
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                    ],
                  ),
                ),
                const CListRow(
                  icon: CSkeleton(width: 32, height: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CSkeleton(width: 200, height: 12),
                      SizedBox(height: 4),
                      CSkeleton(width: 140, height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
          panel(
            Column(
              children: [
                for (final (index, spec) in [
                  ('All', colors.brandFill),
                  ('Work', colors.info),
                  ('Link', colors.success),
                  ('Favorite', colors.warning),
                ].indexed)
                  CSwatchRow(
                    label: spec.$1,
                    color: spec.$2,
                    active: index == _swatchSel,
                    ripple: true,
                    onTap: () => setState(() => _swatchSel = index),
                  ),
              ],
            ),
            maxWidth: 260,
          ),
          SizedBox(
            width: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: sp.sp3,
                  runSpacing: sp.sp3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    tile(Icon(Icons.send, size: 18, color: colors.info)),
                    tile(Icon(Icons.code, size: 18, color: colors.brand)),
                    tile(
                      Icon(
                        Icons.smart_display_outlined,
                        size: 18,
                        color: colors.danger,
                      ),
                    ),
                    tile(Icon(Icons.code, size: 18, color: colors.ink2)),
                    tile(
                      Text(
                        'A',
                        style: TextStyle(fontSize: 13, color: colors.ink2),
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.brandSoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'K',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.brandSoftInk,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sp.sp4),
                Container(
                  width: 280,
                  padding: EdgeInsets.symmetric(
                    vertical: sp.sp10,
                    horizontal: sp.sp6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: radii.borderMd,
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 48, color: colors.faint),
                      SizedBox(height: sp.sp2),
                      Text(
                        'No results',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.ink2,
                        ),
                      ),
                      SizedBox(height: sp.sp1),
                      Text(
                        'Try a different keyword or clear filters.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: colors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tuner (extra, mirrors the floating ColorTuner review tool) --------------
  Widget _tunerSection() {
    return _Section(
      title: 'Material & Theme Tuner',
      desc:
          'Runtime blur/gradient switches and brand accent; exports the '
          'versioned theme JSON.',
      child: CThemeTuner(
        config: widget.config,
        onChanged: widget.onConfigChanged,
        onReset: widget.onResetConfig,
        onExportJson: (json) => _toastBottom.show(
          'Exported ${json.length} chars JSON',
          type: CToastType.ok,
        ),
      ),
    );
  }
}

String two(int v) => v.toString().padLeft(2, '0');

// Sidebar demo ----------------------------------------------------------------
class _SidebarDemo extends StatefulWidget {
  const _SidebarDemo({required this.initiallyCollapsed});

  final bool initiallyCollapsed;

  @override
  State<_SidebarDemo> createState() => _SidebarDemoState();
}

class _SidebarDemoState extends State<_SidebarDemo> {
  late bool _collapsed = widget.initiallyCollapsed;
  late String _active = widget.initiallyCollapsed ? 'devices' : 'history';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    Widget railButton(IconData icon, String key) => Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radii.borderMd,
        hoverColor: colors.stateHover,
        onTap: () => setState(() => _active = key),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _active == key ? colors.brandSoft : Colors.transparent,
            borderRadius: radii.borderMd,
          ),
          child: Icon(
            icon,
            size: sp.iconMd,
            color: _active == key ? colors.brandSoftInk : colors.ink2,
          ),
        ),
      ),
    );

    Widget navButton(IconData icon, String label, String key) => Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radii.borderMd,
        hoverColor: colors.stateHover,
        onTap: () => setState(() => _active = key),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: EdgeInsets.symmetric(horizontal: sp.sp2),
          decoration: BoxDecoration(
            color: _active == key ? colors.brandSoft : Colors.transparent,
            borderRadius: radii.borderMd,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: sp.iconMd,
                color: _active == key ? colors.brandSoftInk : colors.ink2,
              ),
              SizedBox(width: sp.sp2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: _active == key
                      ? FontWeight.w500
                      : FontWeight.w400,
                  color: _active == key ? colors.brandSoftInk : colors.ink2,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Widget brandHeader(bool collapsed) {
      if (collapsed) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radii.borderMd,
              onTap: () => setState(() => _collapsed = false),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.menu, size: sp.iconMd, color: colors.ink2),
              ),
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                gradient: colors.resolveBrandGradient(useGradient: true),
                borderRadius: radii.borderSm,
              ),
            ),
            SizedBox(width: sp.sp2),
            Text(
              'ClipShare',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
            const Spacer(),
            CIconButton(
              size: CIconButtonSize.sm,
              icon: const Icon(Icons.chevron_left),
              tooltip: 'Collapse',
              onPressed: () => setState(() => _collapsed = true),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Caption(_collapsed ? 'Collapsed rail' : 'Expanded'),
        SizedBox(height: sp.sp2),
        SizedBox(
          height: 340,
          child: CSidebar(
            collapsed: _collapsed,
            brand: Padding(
              padding: EdgeInsets.symmetric(vertical: sp.sp1),
              child: brandHeader(_collapsed),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _collapsed
                    ? railButton(Icons.history, 'history')
                    : navButton(Icons.history, 'History', 'history'),
                const SizedBox(height: 2),
                _collapsed
                    ? railButton(Icons.devices, 'devices')
                    : navButton(Icons.devices, 'Devices', 'devices'),
                const SizedBox(height: 2),
                _collapsed
                    ? railButton(Icons.rule, 'rules')
                    : navButton(Icons.rule, 'Rules', 'rules'),
              ],
            ),
            footer: Padding(
              padding: EdgeInsets.only(bottom: sp.sp2),
              child: _collapsed
                  ? railButton(Icons.settings, 'settings')
                  : navButton(Icons.settings, 'Settings', 'settings'),
            ),
          ),
        ),
      ],
    );
  }
}
