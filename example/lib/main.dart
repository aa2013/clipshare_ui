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
      home: _ComponentShowcasePage(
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

class _ComponentShowcasePage extends StatefulWidget {
  const _ComponentShowcasePage({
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
  State<_ComponentShowcasePage> createState() => _ComponentShowcasePageState();
}

class _ComponentShowcasePageState extends State<_ComponentShowcasePage> {
  final _scrollController = ScrollController();
  final _toastController = CToastController();

  bool _switchVal = true;
  List<String> _checkValues = ['auto'];
  String _radioValue = 'lan';
  int _segIndex = 0;
  int _bottomNavIndex = 0;
  double _sliderVal = 42;
  bool _foldOpen = true;
  String _selectVal = 'zh';
  DateTime? _dateVal = DateTime(2026, 11, 28);
  CMonthRange _monthRange = const CMonthRange(
    start: CMonthValue(2026, 9),
    end: CMonthValue(2026, 11),
  );
  bool _dialogOpen = false;
  bool _drawerOpen = false;
  bool _sheetOpen = false;
  bool _pickerOpen = false;
  List<String> _pickedTags = ['work'];

  @override
  void dispose() {
    _scrollController.dispose();
    _toastController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    final material = context.cMaterial;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ClipShare UI Showcase'),
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
        elevation: 0,
        actions: [
          CSyncChip(
            done: 12,
            total: 16,
            percent: 75,
            onTap: () => _toastController.show(
              'Syncing clipboard history...',
              type: CToastType.info,
            ),
          ),
          SizedBox(width: sp.sp2),
          const CDeviceTag(count: 3),
          SizedBox(width: sp.sp2),
          CIconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
          SizedBox(width: sp.sp2),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(sp.sp4, sp.sp4, sp.sp4, 96),
            children: [
              CCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Material & Theme Tuner',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: sp.sp2),
                    CThemeTuner(
                      config: widget.config,
                      onChanged: widget.onConfigChanged,
                      onReset: widget.onResetConfig,
                      onExportJson: (json) {
                        _toastController.show(
                          'Exported ${json.length} chars JSON',
                          type: CToastType.ok,
                        );
                      },
                    ),
                    SizedBox(height: sp.sp3),
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: colors.resolveBrandGradient(
                          useGradient: material.useGradient,
                        ),
                        borderRadius: context.cRadii.borderMd,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Brand Gradient / Fallback',
                        style: TextStyle(
                          color: colors.onBrand,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: sp.sp3),
              CCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buttons, Chips & Segmented',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: sp.sp2),
                    Wrap(
                      spacing: sp.sp2,
                      runSpacing: sp.sp2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CButton(
                          label: 'Primary',
                          onPressed: () => _toastController.show(
                            'Primary clicked',
                            type: CToastType.ok,
                          ),
                        ),
                        CButton(
                          label: 'Plain',
                          tone: CButtonTone.plain,
                          onPressed: () {},
                        ),
                        CButton(
                          label: 'Danger',
                          tone: CButtonTone.danger,
                          onPressed: () {},
                        ),
                        CIconButton(
                          icon: const Icon(Icons.content_copy),
                          selected: true,
                          onPressed: () {},
                        ),
                        CChip(label: 'Work', selected: true, onTap: () {}),
                        const CChip(label: 'Static'),
                      ],
                    ),
                    SizedBox(height: sp.sp3),
                    CSeg(
                      selectedIndex: _segIndex,
                      options: const ['All', 'Text', 'Image', 'File'],
                      onChanged: (i) => setState(() => _segIndex = i),
                    ),
                    SizedBox(height: sp.sp2),
                    CSeg(
                      selectedIndex: _segIndex,
                      tabs: true,
                      options: const ['All', 'Text', 'Image', 'File'],
                      onChanged: (i) => setState(() => _segIndex = i),
                    ),
                  ],
                ),
              ),
              SizedBox(height: sp.sp3),
              CCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selection & Progress',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: sp.sp2),
                    CListRow(
                      icon: const Icon(Icons.sync),
                      hoverable: true,
                      action: CSwitch(
                        value: _switchVal,
                        onChanged: (v) => setState(() => _switchVal = v),
                      ),
                      child: const Text('Auto Sync Clipboard'),
                    ),
                    SizedBox(height: sp.sp2),
                    CCheckboxGroup<String>(
                      values: _checkValues,
                      direction: Axis.horizontal,
                      onChanged: (v) => setState(() => _checkValues = v),
                      children: const [
                        CCheckbox<String>(value: 'auto', label: 'Auto'),
                        CCheckbox<String>(value: 'image', label: 'Images'),
                        CCheckbox<String>(
                          value: 'disabled',
                          label: 'Disabled',
                          disabled: true,
                        ),
                      ],
                    ),
                    SizedBox(height: sp.sp2),
                    CRadioGroup<String>(
                      value: _radioValue,
                      direction: Axis.horizontal,
                      onChanged: (v) => setState(() => _radioValue = v),
                      children: const [
                        CRadio<String>(value: 'lan', label: 'LAN'),
                        CRadio<String>(value: 'relay', label: 'Relay'),
                      ],
                    ),
                    CSlider(
                      value: _sliderVal,
                      onChanged: (v) => setState(() => _sliderVal = v),
                    ),
                    CXferBar(
                      value: _sliderVal,
                      left: '12.4 MB / 30 MB',
                      right: '4.2 MB/s',
                    ),
                    SizedBox(height: sp.sp2),
                    Row(
                      children: [
                        CProgressStatus(
                          percent: _sliderVal,
                          label: 'Syncing',
                          value: Text('${_sliderVal.round()}%'),
                        ),
                        SizedBox(width: sp.sp4),
                        const CSkeleton(width: 120, height: 14),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: sp.sp3),
              CFold(
                open: _foldOpen,
                onChanged: (v) => setState(() => _foldOpen = v),
                title: 'History Card & Pickers',
                icon: const Icon(Icons.history),
                child: Column(
                  children: [
                    SizedBox(height: sp.sp2),
                    CHistoryCard(
                      kind: CHistoryKind.text,
                      text: 'https://github.com/ClipShare/clipshare_ui — Zero-dependency Flutter UI package',
                      device: 'MacBook Pro',
                      time: '12:34',
                      size: '78 B',
                      tags: _pickedTags,
                      pinned: true,
                      unsynced: true,
                      onTap: () => _toastController.show('Card tapped'),
                      onCopy: () =>
                          _toastController.show('Copied', type: CToastType.ok),
                      onToggleRaw: () {},
                    ),
                    SizedBox(height: sp.sp3),
                    Wrap(
                      spacing: sp.sp2,
                      runSpacing: sp.sp2,
                      children: [
                        CSelect<String>(
                          value: _selectVal,
                          options: const [
                            CSelectOption(value: 'zh', label: '简体中文'),
                            CSelectOption(value: 'en', label: 'English'),
                          ],
                          onChanged: (v) => setState(() => _selectVal = v),
                        ),
                        CDatePicker(
                          value: _dateVal,
                          onChanged: (d) => setState(() => _dateVal = d),
                        ),
                        CMonthRangePicker(
                          value: _monthRange,
                          onChanged: (r) => setState(() => _monthRange = r),
                        ),
                        CSelectionMenu(
                          actions: [
                            CSelectionAction(
                              icon: Icons.copy,
                              label: 'Copy',
                              onPressed: () => _toastController.show(
                                'Selection copied',
                                type: CToastType.ok,
                              ),
                            ),
                          ],
                          child: const Text(
                            'Select this sample text to test menu',
                          ),
                        ),
                        CButton(
                          label: 'Dialog',
                          onPressed: () => setState(() => _dialogOpen = true),
                        ),
                        CButton(
                          label: 'Drawer',
                          onPressed: () => setState(() => _drawerOpen = true),
                        ),
                        CButton(
                          label: 'Sheet',
                          onPressed: () => setState(() => _sheetOpen = true),
                        ),
                        CButton(
                          label: 'Picker',
                          onPressed: () => setState(() => _pickerOpen = true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: sp.sp4,
            right: sp.sp4,
            bottom: sp.sp4,
            child: CBottomNav(
              selectedIndex: _bottomNavIndex,
              onChanged: (i) => setState(() => _bottomNavIndex = i),
              items: const [
                CBottomNavItem(icon: Icon(Icons.history), label: 'History'),
                CBottomNavItem(icon: Icon(Icons.devices), label: 'Devices'),
                CBottomNavItem(icon: Icon(Icons.swap_horiz), label: 'Transfer'),
                CBottomNavItem(icon: Icon(Icons.settings), label: 'Settings'),
              ],
            ),
          ),
          Positioned(
            right: sp.sp4,
            bottom: 84,
            child: CBackTop(controller: _scrollController),
          ),
          CToastHost(
            controller: _toastController,
            alignment: Alignment.topCenter,
          ),
          CDialog(
            open: _dialogOpen,
            title: 'Sample Dialog',
            message: 'Glass backdrop + semi-transparent panel.',
            onClose: () => setState(() => _dialogOpen = false),
            actions: [
              CButton(
                label: 'Close',
                tone: CButtonTone.plain,
                onPressed: () => setState(() => _dialogOpen = false),
              ),
            ],
          ),
          CDrawer(
            open: _drawerOpen,
            title: 'Sample Drawer',
            onClose: () => setState(() => _drawerOpen = false),
            child: const Text('Drawer body content.'),
          ),
          CSheet(
            open: _sheetOpen,
            onClose: () => setState(() => _sheetOpen = false),
            child: const Text('Bottom sheet body content.'),
          ),
          CPickerDialog(
            open: _pickerOpen,
            title: 'Select Tags',
            selected: _pickedTags,
            creatable: true,
            options: const [
              CPickerOption(key: 'work', label: 'Work'),
              CPickerOption(key: 'link', label: 'Link'),
              CPickerOption(key: 'code', label: 'Code'),
            ],
            onCommit: (keys) => setState(() => _pickedTags = keys),
            onClose: () => setState(() => _pickerOpen = false),
          ),
        ],
      ),
    );
  }
}
