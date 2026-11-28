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

/// Section card mirroring the web DemoSection wrapper (CCard md: 12px pad,
/// 8px radius; head title 14/600 + desc 13 muted).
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
      width: double.infinity,
      padding: EdgeInsets.all(sp.sp3),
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
            Text(desc!, style: TextStyle(fontSize: 13, color: colors.muted)),
          ],
          if (title != null) SizedBox(height: sp.sp4),
          child,
        ],
      ),
    );
  }
}

/// Small muted caption above demo groups (web .size-label / .demo-label).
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

/// Column wrapper used by multi-column sections (web .cols / .col).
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

/// Label + control field pair (web .field).
class _Field extends StatelessWidget {
  const _Field(this.label, this.child);

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.appColors.muted),
        ),
        SizedBox(height: sp.sp1),
        child,
      ],
    );
  }
}

/// Two-column demo layout (web .cols: wrap with sp-6 gap).
class _Cols extends StatelessWidget {
  const _Cols({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Wrap(spacing: sp.sp6, runSpacing: sp.sp4, children: children);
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
          label: '打开',
          icon: const Icon(Icons.open_in_new),
          onTap: () => _toastBottom.show('已打开', type: CToastType.ok),
        ),
        CMenuEntry.item(
          label: '复制',
          icon: const Icon(Icons.content_copy),
          onTap: () => _toastBottom.show('已复制到剪贴板', type: CToastType.ok),
        ),
        CMenuEntry.item(
          label: '置顶',
          icon: const Icon(Icons.push_pin),
          onTap: () => _toastBottom.show('已置顶', type: CToastType.ok),
        ),
        CMenuEntry.separator(),
        CMenuEntry.item(
          label: '删除',
          icon: const Icon(Icons.delete_outline),
          danger: true,
          onTap: () => _toastBottom.show('已删除', type: CToastType.err),
        ),
      ],
    );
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
          '统一 8px 圆角与 12px 内容内边距；同一组件提供实色与毛玻璃两种材质，'
          '内建水波纹与单击 / 长按 / 右键事件',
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
                          colors: [colors.stageCyan, Colors.transparent],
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
                          colors: [colors.stageViolet, Colors.transparent],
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
                              '实色',
                              '卡片负责表面、圆角、内边距与水波纹；'
                                  'hover / 选中仍由页面按需组合。',
                            ),
                            SizedBox(width: sp.sp3),
                            sampleCard(
                              '毛玻璃',
                              '卡片负责表面、圆角、内边距与水波纹；'
                                  'hover / 选中仍由页面按需组合。',
                              tone: CCardTone.glass,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: sp.sp3),
                      CCard(
                        ripple: true,
                        onTap: () =>
                            _toastBottom.show('单击', type: CToastType.ok),
                        onLongPress: () =>
                            _toastBottom.show('长按', type: CToastType.warn),
                        onSecondaryTapDown: (details) =>
                            _showPageMenu(context, details.globalPosition),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '交互卡',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.ink,
                              ),
                            ),
                            SizedBox(height: sp.sp1),
                            Text(
                              '单击、长按 0.5s、右键分别触发事件；'
                              '水波纹随 pointerdown 扩散',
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
              CChip(label: '--r · 8px 圆角'),
              CChip(label: '内容卡 12px'),
              CChip(label: '紧凑卡 8px'),
              CChip(label: '分组列表卡 0'),
              CChip(label: '卡间距 12px'),
            ],
          ),
        ],
      ),
    );
  }

  // 02 Buttons --------------------------------------------------------------
  Widget _buttonsSection() {
    final sp = context.cSpacings;

    Widget row(CButtonSize size, IconData trailingIcon, String trailingLabel) {
      return Wrap(
        spacing: sp.sp2,
        runSpacing: sp.sp2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CButton(label: '主操作', size: size, onPressed: () {}),
          CButton(
            label: '常规',
            size: size,
            tone: CButtonTone.plain,
            onPressed: () {},
          ),
          CButton(
            label: '删除',
            size: size,
            tone: CButtonTone.danger,
            onPressed: () {},
          ),
          CButton(label: '禁用', size: size, onPressed: null),
          CButton(
            label: trailingLabel,
            size: size,
            leading: Icon(trailingIcon),
            onPressed: () {},
          ),
        ],
      );
    }

    return _Section(
      title: '按钮',
      desc:
          '三档尺寸（L36 / M32 默认 / S28）· 语义色 tone：brand / plain / '
          'danger · 全员文本式圆角，按下有水波纹',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Caption('Large · 36'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.lg, Icons.add, '新建规则'),
          SizedBox(height: sp.sp3),
          const _Caption('Medium · 32（默认）'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.md, Icons.sync, '重新同步'),
          SizedBox(height: sp.sp3),
          const _Caption('Small · 28'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.sm, Icons.content_copy, '复制'),
          SizedBox(height: sp.sp3),
          const _Caption('图标按钮 · 32 / 28'),
          SizedBox(height: sp.sp1),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CIconButton(
                icon: const Icon(Icons.more_vert),
                tooltip: '更多',
                onPressed: () {},
              ),
              CIconButton(
                icon: const Icon(Icons.content_copy),
                tooltip: '复制',
                onPressed: () {},
              ),
              CIconButton(
                icon: const Icon(Icons.push_pin),
                selected: true,
                tooltip: '已置顶',
                onPressed: () {},
              ),
              CIconButton(
                size: CIconButtonSize.sm,
                icon: const Icon(Icons.more_horiz),
                tooltip: '更多',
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
    const chipLabels = ['全部 128', '文本 86', '图片 24', '文件 12', '短信 6'];

    return _Section(
      title: '胶囊与分段',
      desc: 'chip 可单选可静态；下方分段控件与页签共用 350ms 滑动指示器',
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
              const CChip(label: '#链接'),
              const CChip(label: '#工作'),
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
                options: const ['全部', '在线', '离线'],
                onChanged: (i) => setState(() => _seg = i),
              ),
              CSeg(
                selectedIndex: _tab,
                tabs: true,
                options: const ['历史', '接收', '发送'],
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

    Widget asyncSwitchLine(
      String label,
      bool value,
      ValueChanged<bool> set,
      Duration delay,
      bool succeed,
    ) {
      return Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
          ),
          SizedBox(width: sp.sp3),
          CSwitch(
            value: value,
            onChanged: set,
            onAsyncChanged: (v) async {
              await Future<void>.delayed(delay);
              return succeed;
            },
          ),
        ],
      );
    }

    return _Section(
      title: '输入与开关',
      desc: '输入聚焦环 0→1.5px @250ms；开关为 M3 大圆钮，异步时圆钮内播不确定进度弧',
      child: _Cols(
        children: [
          _Col(
            maxWidth: 280,
            gap: sp.sp3,
            children: [
              CInput(
                placeholder: '搜索剪贴板内容…',
                prefixIcon: const Icon(Icons.search),
              ),
              CInput(label: '规则名称', initialValue: '提取链接并打标签'),
              switchLine(
                '自动同步',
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
                label: '识别规则（正则）',
                initialValue: r'(https?://[^\s]+)',
                mono: true,
              ),
              asyncSwitchLine(
                '云端备份（5s 异步）',
                _cloudBackup,
                (v) => setState(() => _cloudBackup = v),
                const Duration(milliseconds: 5000),
                true,
              ),
              asyncSwitchLine(
                '实验通道（失败演示）',
                _expChannel,
                (v) => setState(() => _expChannel = v),
                const Duration(milliseconds: 1200),
                false,
              ),
              Text(
                '圆钮可拖拽换边：拖动时轨道越过中点即预览目标色，过中点松手才取反'
                '（等同一次点击），拖回原侧松手不提交；异步档点击先滑动落位并起进度弧，'
                '失败才回弹原位。',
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
      title: '单选与复选',
      desc:
          '选择控件：未选中为浅灰实色底，选中为 135° 品牌微渐变（浅蓝→浅紫，'
          '与 Logo/滑块同源）配白色图形，全程无边框；勾选与圆点进入带回弹动效，'
          '复选框另有半选态可用于全选联动',
      child: _Cols(
        children: [
          _Col(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const _Caption('触发时机（单选组）'),
              SizedBox(height: sp.sp1),
              CRadioGroup<String>(
                value: _radioTrigger,
                onChanged: (v) => setState(() => _radioTrigger = v),
                children: const [
                  CRadio<String>(value: 'after_copy', label: '复制后'),
                  CRadio<String>(value: 'notify', label: '新通知时'),
                  CRadio<String>(value: 'manual', label: '手动触发'),
                  CRadio<String>(
                    value: 'off',
                    label: '已停用（选项禁用）',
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
              const _Caption('同步内容类型（复选组）'),
              SizedBox(height: sp.sp1),
              CCheckbox(
                checked: allChecked,
                indeterminate: indeterminate,
                label: '全选',
                onChanged: (v) => setState(() {
                  _content = v ? ['text', 'image', 'file'] : [];
                }),
              ),
              CCheckboxGroup<String>(
                values: _content,
                onChanged: (v) => setState(() => _content = v),
                children: const [
                  CCheckbox<String>(value: 'text', label: '文本'),
                  CCheckbox<String>(value: 'image', label: '图片'),
                  CCheckbox<String>(value: 'file', label: '文件'),
                ],
              ),
            ],
          ),
          _Col(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const _Caption('独立复选框状态'),
              SizedBox(height: sp.sp1),
              const CCheckbox(checked: true, label: '默认选中'),
              const CCheckbox(
                checked: false,
                label: '禁用 · 未选中',
                disabled: true,
              ),
              const CCheckbox(checked: true, label: '禁用 · 选中', disabled: true),
              const CCheckbox(
                checked: false,
                indeterminate: true,
                label: '半选状态',
              ),
              SizedBox(height: sp.sp2),
              Text(
                '方向键可在单选组内切换；取消只做反向过渡，回弹仅属于选中。',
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

    return _Section(
      title: '滑块',
      desc:
          '单值滑动选择：起止刻度贴轨两侧，进度与圆点实时同步；'
          '悬停圆点或拖动时，数值气泡在圆点上方淡入跟随',
      child: _Cols(
        children: [
          _Col(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              _Field(
                '音量',
                CSlider(
                  value: _volume,
                  min: 0,
                  max: 100,
                  onChanged: (v) => setState(() => _volume = v),
                ),
              ),
              _Field(
                '温度',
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
              _Field('禁用', const CSlider(value: 64, disabled: true)),
              _Field(
                '无刻度',
                CSlider(
                  value: _bare,
                  showStartTick: false,
                  showEndTick: false,
                  onChanged: (v) => setState(() => _bare = v),
                ),
              ),
              Text(
                '悬停圆点或按下拖动时显示数值气泡；支持方向键步进、Home/End 跳到端点；'
                '起止刻度可分别独立隐藏。',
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

    void announce(String label) =>
        _toastBottom.show('当前选择：$label', type: CToastType.ok);

    return _Section(
      title: '下拉选择',
      desc:
          '单选下拉：轻量文本式触发器 + 毛玻璃面板，250ms 淡入并按窗口边缘翻转避让；'
          '支持键盘、禁用项与空态，大屏小屏同一形态',
      child: _Cols(
        children: [
          _Col(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              _Field(
                '下拉选择',
                CSelect<String>(
                  value: _category,
                  placeholder: '选择类别',
                  options: const [
                    CSelectOption(
                      value: 'all',
                      label: '全部内容',
                      icon: Icon(Icons.sort),
                    ),
                    CSelectOption(
                      value: 'text',
                      label: '文本',
                      icon: Icon(Icons.text_snippet),
                    ),
                    CSelectOption(
                      value: 'image',
                      label: '图片',
                      icon: Icon(Icons.image_outlined),
                    ),
                    CSelectOption(
                      value: 'file',
                      label: '文件',
                      icon: Icon(Icons.folder_outlined),
                    ),
                    CSelectOption(
                      value: 'sms',
                      label: '短信',
                      icon: Icon(Icons.sms_outlined),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() => _category = v);
                    final label = switch (v) {
                      'all' => '全部内容',
                      'text' => '文本',
                      'image' => '图片',
                      'file' => '文件',
                      _ => '短信',
                    };
                    announce(label);
                  },
                ),
              ),
              _Field(
                '来源设备（禁用）',
                CSelect<String>(
                  value: null,
                  placeholder: '全部设备',
                  disabled: true,
                  options: const [
                    CSelectOption(value: 'd1', label: 'Pixel 9'),
                    CSelectOption(value: 'd2', label: 'Kite 的 MacBook'),
                    CSelectOption(value: 'd3', label: '工作台主机'),
                    CSelectOption(value: 'd4', label: 'iPad Air'),
                    CSelectOption(
                      value: 'd5',
                      label: '旧平板（已解绑）',
                      disabled: true,
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ),
              _Field(
                '没有可选项',
                CSelect<String>(
                  value: null,
                  placeholder: '选择类别',
                  emptyText: '没有可选项',
                  options: const [],
                  onChanged: (_) {},
                ),
              ),
              _Field(
                '长列表',
                CSelect<String>(
                  value: _longSelect,
                  placeholder: '选择类别',
                  options: [
                    for (var i = 0; i < 24; i++)
                      CSelectOption(value: 'l$i', label: '选项 ${two(i + 1)}'),
                  ],
                  onChanged: (v) {
                    setState(() => _longSelect = v);
                    announce('选项 ${two(int.parse(v.substring(1)))}');
                  },
                ),
              ),
            ],
          ),
          _Col(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              _Field(
                '选择设备',
                CSelect<String>(
                  value: 'd1',
                  placeholder: '全部设备',
                  options: const [
                    CSelectOption(value: 'd1', label: 'Pixel 9'),
                    CSelectOption(value: 'd2', label: 'Kite 的 MacBook'),
                    CSelectOption(value: 'd3', label: '工作台主机'),
                    CSelectOption(value: 'd4', label: 'iPad Air'),
                    CSelectOption(
                      value: 'd5',
                      label: '旧平板（已解绑）',
                      disabled: true,
                    ),
                  ],
                  onChanged: (v) {
                    final label = switch (v) {
                      'd1' => 'Pixel 9',
                      'd2' => 'Kite 的 MacBook',
                      'd3' => '工作台主机',
                      'd4' => 'iPad Air',
                      _ => '旧平板（已解绑）',
                    };
                    announce(label);
                  },
                ),
              ),
              _Field(
                '同步状态',
                CSelect<String>(
                  value: _status,
                  placeholder: '选择类别',
                  options: const [
                    CSelectOption(value: 'all', label: '全部状态'),
                    CSelectOption(value: 'synced', label: '已同步'),
                    CSelectOption(value: 'pending', label: '未同步'),
                    CSelectOption(value: 'failed', label: '失败'),
                  ],
                  onChanged: (v) {
                    setState(() => _status = v);
                    final label = switch (v) {
                      'all' => '全部状态',
                      'synced' => '已同步',
                      'pending' => '未同步',
                      _ => '失败',
                    };
                    announce(label);
                  },
                ),
              ),
              Text(
                '面板打开时按方向键移动高亮，回车提交、Esc 收起；页面滚动或点击空白处'
                '自动关闭，选项过多时面板内部滚动。',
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
      title: '日期范围',
      desc:
          '两个触发框共用一个单月 popover：起止在同一面板点选，跨月用翻月完成；'
          '点选进草稿，底部「确定」才写回，「取消」/Esc/外部点击丢弃草稿',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Cols(
            children: [
              _Col(
                maxWidth: 380,
                gap: sp.sp2,
                children: [
                  const _Caption('范围选择'),
                  CDateRangePicker(
                    value: _dateRange,
                    onChanged: (r) => setState(() => _dateRange = r),
                    weekdayLabels: const ['一', '二', '三', '四', '五', '六', '日'],
                    cancelLabel: '取消',
                    confirmLabel: '确定',
                  ),
                  readout(
                    '当前：${fmt(_dateRange.start)} → ${fmt(_dateRange.end)}',
                  ),
                ],
              ),
              _Col(
                maxWidth: 380,
                gap: sp.sp2,
                children: [
                  const _Caption('单日期'),
                  CDatePicker(
                    value: _singleDate,
                    onChanged: (d) => setState(() => _singleDate = d),
                    weekdayLabels: const ['一', '二', '三', '四', '五', '六', '日'],
                    cancelLabel: '取消',
                    confirmLabel: '确定',
                  ),
                  readout('当前：${fmt(_singleDate)}'),
                ],
              ),
            ],
          ),
          SizedBox(height: sp.sp2),
          Text(
            '今天用品牌淡底圆标记；区间内连续淡底、端点实色圆；年视图仅 1970–2100；'
            '点选只进草稿，「确定」才应用。',
            style: TextStyle(fontSize: 12, color: colors.muted),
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
      title: '月份范围',
      desc:
          '两个触发框共用一个单年 popover：起止在同一面板点选，跨年用翻年完成；'
          '点选进草稿，底部「确定」才写回，「取消」/Esc/外部点击丢弃草稿',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Col(
            maxWidth: 380,
            gap: sp.sp2,
            children: [
              const _Caption('范围选择'),
              CMonthRangePicker(
                value: _monthRange,
                onChanged: (r) => setState(() => _monthRange = r),
                cancelLabel: '取消',
                confirmLabel: '确定',
                monthLabels: const [
                  '1月',
                  '2月',
                  '3月',
                  '4月',
                  '5月',
                  '6月',
                  '7月',
                  '8月',
                  '9月',
                  '10月',
                  '11月',
                  '12月',
                ],
              ),
              Text(
                '当前：${_monthRange.start?.format() ?? '—'} → '
                '${_monthRange.end?.format() ?? '—'}',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(height: sp.sp2),
          Text(
            '当前月用品牌淡底药丸标记；区间内连续淡底、端点实色药丸；年视图仅 1970–2100；'
            '点选只进草稿，「确定」才应用。',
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

    Widget demo(String label, Widget trigger) => SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Caption(label),
          SizedBox(height: sp.sp2),
          trigger,
        ],
      ),
    );

    return _Section(
      title: '浮层 Popover',
      desc:
          '轻量浮层：点击触发器展开毛玻璃面板，支持起点 / 终点对齐与空间不足自动翻转；'
          '外部点击、Esc 或滚动时关闭',
      child: Wrap(
        spacing: sp.sp8,
        runSpacing: sp.sp4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          demo(
            '起点对齐',
            CPopover(
              minWidth: 180,
              maxWidth: 220,
              triggerBuilder: (context, open, toggle) => CIconButton(
                size: CIconButtonSize.sm,
                icon: const Icon(Icons.more_horiz),
                tooltip: '更多',
                onPressed: toggle,
              ),
              contentBuilder: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  menuRow(
                    icon: Icons.open_in_new,
                    label: '打开',
                    onTap: () {
                      close();
                      _toastBottom.show('已打开', type: CToastType.ok);
                    },
                  ),
                  menuRow(
                    icon: Icons.content_copy,
                    label: '复制',
                    onTap: () {
                      close();
                      _toastBottom.show('已复制到剪贴板', type: CToastType.ok);
                    },
                  ),
                  menuRow(
                    icon: Icons.push_pin,
                    label: '置顶',
                    onTap: () {
                      close();
                      _toastBottom.show('已置顶', type: CToastType.ok);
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
                    label: '删除',
                    danger: true,
                    onTap: () {
                      close();
                      _toastBottom.show('已删除', type: CToastType.err);
                    },
                  ),
                ],
              ),
            ),
          ),
          demo(
            '终点对齐',
            CPopover(
              minWidth: 180,
              alignEnd: true,
              triggerBuilder: (context, open, toggle) {
                final kindLabel = switch (_kind) {
                  'all' => '全部',
                  'text' => '文本',
                  'image' => '图片',
                  _ => '文件',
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
                    ('all', '全部', Icons.sort),
                    ('text', '文本', Icons.text_snippet),
                    ('image', '图片', Icons.image_outlined),
                    ('file', '文件', Icons.folder_outlined),
                  ])
                    _selectableMenuRow(
                      icon: option.$3,
                      label: option.$2,
                      selected: _kind == option.$1,
                      onTap: () {
                        setState(() => _kind = option.$1);
                        close();
                        _toastBottom.show(
                          '当前类别：${option.$2}',
                          type: CToastType.ok,
                        );
                      },
                    ),
                ],
              ),
            ),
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
        'info' => '蓝色',
        'success' => '绿色',
        'warning' => '黄色',
        'danger' => '红色',
        _ => '品牌色',
      };
      final current = _customColor != null ? '自定义' : toneLabel;

      final picker = CColorPicker(
        value: _colorTone,
        customColor: _customColor,
        customLabel: '自定义',
        customFallback: colors.brandFill,
        alignEnd: alignEnd,
        options: [
          CColorOption(value: 'info', color: colors.info, label: '蓝色'),
          CColorOption(value: 'success', color: colors.success, label: '绿色'),
          CColorOption(value: 'warning', color: colors.warning, label: '黄色'),
          CColorOption(value: 'danger', color: colors.danger, label: '红色'),
          CColorOption(value: 'brand', color: colors.brandFill, label: '品牌色'),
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
                      '工作',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                  ),
                  SizedBox(width: sp.sp2),
                  picker,
                ],
              )
            : Row(
                children: [
                  picker,
                  SizedBox(width: sp.sp2),
                  Text('工作', style: TextStyle(fontSize: 13, color: colors.ink)),
                  const Spacer(),
                  Text(
                    '当前：$current',
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
              ),
      );
    }

    return _Section(
      title: '色块选择',
      desc:
          '色块触发，点开为预置色 + 自定义取色；选色即时回传，'
          '点击外部、Esc 或滚动收起，面板可对齐触发器起点或终点',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: sp.sp6,
            runSpacing: sp.sp4,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Caption('行内触发'),
                  SizedBox(height: sp.sp2),
                  SizedBox(width: 300, child: pickRow()),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Caption('贴右边界'),
                  SizedBox(height: sp.sp2),
                  pickRow(alignEnd: true),
                ],
              ),
            ],
          ),
          SizedBox(height: sp.sp3),
          Text(
            '两个触发器共享同一选中值：任一处改色另一处立即同步；'
            '自定义色非空时优先于预置色。',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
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
          '浮于内容之上的毛玻璃胶囊，2.6s 自动消失；成功 / 失败 / 警告 / 信息'
          '四种语义同构，落点由宿主 position 决定（底部默认 / 顶部）',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Caption('落点'),
              SizedBox(width: sp.sp3),
              CSeg(
                selectedIndex: _toastPosition,
                options: const ['底部', '顶部'],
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
                label: '成功',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.ok, '已同步到 3 台设备'),
              ),
              CButton(
                label: '失败',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.err, '同步失败，请检查网络'),
              ),
              CButton(
                label: '警告',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.warn, '存储空间仅剩 8%'),
              ),
              CButton(
                label: '信息',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.info, '已复制到剪贴板'),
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
      title: '右键菜单',
      desc: '在列表行上右键打开菜单：图标项、分隔线与危险操作；点击空白处或 Esc 关闭',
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
                      '在此区域右键试试',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                    Text(
                      '菜单会出现在鼠标位置',
                      style: TextStyle(fontSize: 12, color: colors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            '菜单包含图标、分隔线与危险项；点击菜单项后会以 toast 反馈操作结果。',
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
      title: '文本选择菜单',
      desc:
          '选中文字松开鼠标后在选区上方浮出菜单：毛玻璃菜单档、图标+文字横排；'
          '点空白处、Esc 或选区塌陷关闭',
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
                  label: '复制',
                  onPressed: () =>
                      _toastBottom.show('已复制到剪贴板', type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.select_all,
                  label: '全选',
                  selectAll: true,
                  onPressed: () {},
                ),
                CSelectionAction(
                  icon: Icons.spellcheck,
                  label: '分词',
                  onPressed: () =>
                      _toastBottom.show('已触发分词（演示）', type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.share,
                  label: '分享',
                  onPressed: () =>
                      _toastBottom.show('已触发分享（演示）', type: CToastType.ok),
                ),
              ],
              child: Text(
                '选中这段文字的任意部分试试：ClipShare 监听每一次复制，把文本、图片'
                '与文件同步到同一账号下的所有设备；传输经 Diffie–Hellman 密钥交换与 '
                'AES 加密，中转服务器也只见到密文。',
                style: TextStyle(fontSize: 13, height: 1.55, color: colors.ink),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            '选区高亮走全局 ::selection（brand-soft）；选择手柄与放大镜是原生选区 UI，'
            '网页无法自绘，Flutter 侧用 TextSelectionControls 实现。',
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
      title: '折叠面板',
      desc:
          '标题行整行可点，尾部可放附加动作；内容区用 grid 0fr ↔ 1fr 过渡高度，'
          '箭头 90° 旋转表示展开态，水波纹与全站一致',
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
                title: '快捷栏',
                icon: const Icon(Icons.bolt),
                action: CIconButton(
                  size: CIconButtonSize.sm,
                  icon: const Icon(Icons.tune),
                  tooltip: '管理快捷栏',
                  onPressed: () =>
                      _toastBottom.show('管理快捷栏', type: CToastType.ok),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Column(
                    children: [
                      // Web demo 不接 active，选中态仅在 Rows 节演示
                      CSwatchRow(
                        label: '全部',
                        color: colors.brandFill,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: '工作',
                        color: colors.info,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: '链接',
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
                title: '筛选条件',
                icon: const Icon(Icons.filter_alt),
                child: Column(
                  children: [
                    for (final pair in const [
                      ('时间范围', '近 7 天'),
                      ('来源设备', '3 台在线'),
                      ('标签', '工作 · 链接'),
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
      title: '侧栏',
      desc:
          '可折叠侧栏壳：只负责 240 ↔ 64 的宽度过渡与状态下发，'
          '每个条目用 collapsed / expanded 两套插槽自定义 UI；折叠态 hover 在右侧浮出毛玻璃标签',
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
      title: '移动端导航',
      desc:
          '小屏底部的毛玻璃悬浮导航：滑动选中胶囊 350ms，图标 + 文字；'
          '小屏壳内的完整用法见布局页',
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
                  CBottomNavItem(icon: Icon(Icons.history), label: '历史'),
                  CBottomNavItem(icon: Icon(Icons.devices), label: '设备'),
                  CBottomNavItem(icon: Icon(Icons.swap_vert), label: '传输'),
                  CBottomNavItem(icon: Icon(Icons.settings), label: '设置'),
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

    Widget group(String caption, List<Widget> rows) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 220),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Caption(caption),
          SizedBox(height: sp.sp2),
          Row(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) SizedBox(width: sp.sp4),
                rows[i],
              ],
            ],
          ),
        ],
      ),
    );

    return _Section(
      title: '进度状态',
      desc:
          '环形进度读数：运行中显示环 + 文案 + 读数，完成后换对勾 + 完成文案；'
          '小屏顶栏的同步 pill 是它的胶囊壳，侧栏同步与文件传输共用同一内容件',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          group('同步 pill（小屏顶栏）', [
            CSyncChip(
              done: 52,
              total: 140,
              percent: 37,
              onTap: () =>
                  _toastBottom.show('演示：小屏壳顶栏点击会打开同步进度面板', type: CToastType.ok),
            ),
            CSyncChip(
              done: 140,
              total: 140,
              percent: 100,
              onTap: () =>
                  _toastBottom.show('演示：小屏壳顶栏点击会打开同步进度面板', type: CToastType.ok),
            ),
          ]),
          group('行内状态 14px', [
            CProgressStatus(
              percent: 37,
              label: '同步中',
              value: const Text('52/140'),
            ),
            const CProgressStatus(percent: 100, doneLabel: '同步完成'),
          ]),
          group('设备行 16px', [
            const CProgressStatus(percent: 37, size: 16, value: Text('52/140')),
            const CProgressStatus(percent: 100, size: 16, doneLabel: '同步完成'),
          ]),
          group('文件传输读数', [
            CProgressStatus(
              percent: 62,
              label: '文件传输中',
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
              doneLabel: '传输完成',
            ),
          ]),
        ],
      ),
    );
  }

  // 19 Tooltip --------------------------------------------------------------
  Widget _tooltipSection() {
    final sp = context.cSpacings;

    Widget cell(String label, CTooltipPlacement placement) => Center(
      child: CTooltip(
        message: label,
        placement: placement,
        child: CButton(label: label, tone: CButtonTone.plain, onPressed: () {}),
      ),
    );

    return _Section(
      title: '文字提示',
      desc:
          'hover / 聚焦显示，内容只读（pointer-events: none）；'
          '支持上下左右四个方向，空间不足自动翻转，背景为毛玻璃',
      child: Column(
        children: [
          // 2x2 centered grid like the web .tip-grid, with headroom for the
          // upward tooltips so they don't cover the description.
          Padding(
            padding: EdgeInsets.only(top: sp.sp10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    cell('上方提示', CTooltipPlacement.above),
                    cell('右侧提示', CTooltipPlacement.right),
                  ],
                ),
                SizedBox(height: sp.sp8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    cell('下方提示', CTooltipPlacement.below),
                    cell('左侧提示', CTooltipPlacement.left),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: sp.sp12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CTooltip(
                rich: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: context.appColors.ink2,
                    ),
                    SizedBox(width: context.cSpacings.sp1),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '毛玻璃提示',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.appColors.ink,
                          ),
                        ),
                        Text(
                          '支持插槽自定义内容，但不接收交互',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.appColors.ink2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                message: '毛玻璃提示',
                child: CButton(
                  label: '富内容',
                  tone: CButtonTone.plain,
                  onPressed: () {},
                ),
              ),
            ],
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
      title: '设备状态与浮层',
      desc:
          '在线数标签（8px 圆角外框）+ 点击展开的设备清单浮层；'
          '无设备时数字与留白一并收起',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          item(
            '在线',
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
                    '在线设备',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  SizedBox(height: sp.sp2),
                  for (final device in const [
                    ('工作台主机', '中转同步', Icons.desktop_windows_outlined),
                    ('Kite 的 MacBook', '中转同步', Icons.laptop_mac),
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
                    label: '管理设备',
                    size: CButtonSize.sm,
                    trailing: const Icon(Icons.chevron_right),
                    onPressed: () {
                      close();
                      _toastBottom.show('已打开对应页面', type: CToastType.ok);
                    },
                  ),
                ],
              ),
            ),
          ),
          item('无设备', const CDeviceTag(count: 0)),
          item('多位数字', const CDeviceTag(count: 12)),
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
      title: '传输进度',
      desc: '双层进度条自动演示：品牌色填充层以 clip-path 反色文本，两层文本位置一致',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(
              name: '季度汇报.pptx',
              from: '来自 Kite 的 MacBook',
              value: _xferA,
              left: '18.4 MB',
              right: '剩余 9s',
            ),
            SizedBox(height: sp.sp3),
            bar(
              name: '素材包-图标.zip',
              from: '来自 工作台主机',
              value: _xferB,
              left: '64.1 MB',
              right: '剩余 48s',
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
              color: colors.muted,
            ),
          ),
          SizedBox(height: sp.sp4),
          child,
        ],
      ),
    );

    Widget shape(String label, Widget block) => Column(
      children: [
        block,
        SizedBox(height: sp.sp2),
        Text(label, style: TextStyle(fontSize: 12, color: colors.muted)),
      ],
    );

    return _Section(
      title: '骨架屏',
      desc: '加载占位块：宽高、圆角、圆形由 props 控制；任意轮廓可用 class / style 覆盖',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          demo(
            '基础形状',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CSkeleton(height: 12),
                SizedBox(height: sp.sp2),
                FractionallySizedBox(
                  widthFactor: 0.72,
                  child: const CSkeleton(height: 12),
                ),
                SizedBox(height: sp.sp2),
                FractionallySizedBox(
                  widthFactor: 0.45,
                  child: const CSkeleton(height: 12),
                ),
                SizedBox(height: sp.sp3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    shape(
                      '圆形',
                      const CSkeleton(width: 40, height: 40, circle: true),
                    ),
                    SizedBox(width: sp.sp5),
                    shape(
                      '圆角方块',
                      const CSkeleton(
                        width: 40,
                        height: 40,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    SizedBox(width: sp.sp5),
                    shape(
                      '胶囊',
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
            '自定义轮廓',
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
                          FractionallySizedBox(
                            widthFactor: 0.82,
                            child: const CSkeleton(height: 11),
                          ),
                          SizedBox(height: sp.sp2),
                          FractionallySizedBox(
                            widthFactor: 0.56,
                            child: const CSkeleton(height: 11),
                          ),
                          SizedBox(height: sp.sp2),
                          FractionallySizedBox(
                            widthFactor: 0.68,
                            child: const CSkeleton(height: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sp.sp2),
                Text(
                  '宽高、非对称圆角与 clip-path 全部由 class 定义，扫光自动跟随轮廓裁切',
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ],
            ),
          ),
          demo(
            '组合骨架',
            wide: true,
            Row(
              children: [
                const CSkeleton(width: 36, height: 36),
                SizedBox(width: sp.sp3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FractionallySizedBox(
                        widthFactor: 0.62,
                        child: const CSkeleton(height: 11),
                      ),
                      SizedBox(height: sp.sp2),
                      FractionallySizedBox(
                        widthFactor: 0.38,
                        child: const CSkeleton(height: 9),
                      ),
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
      title: '列表行与状态',
      desc: '行可右键（菜单见页面级）、行内复制、骨架行、色块行、品牌图标与头像、空态',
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
                    tooltip: '复制',
                    onPressed: () =>
                        _toastBottom.show('已复制到剪贴板', type: CToastType.ok),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '会议纪要：下周三评审…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.ink),
                      ),
                      Text(
                        '微信 · Pixel 9 · 3 分钟前',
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
                        'Chrome · MacBook · 12 分钟前',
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
                  ('全部', colors.brandFill),
                  ('工作', colors.info),
                  ('链接', colors.success),
                  ('收藏', colors.warning),
                ].indexed)
                  CSwatchRow(
                    label: spec.$1,
                    color: spec.$2,
                    active: index == _swatchSel,
                    ripple: true,
                    actionBuilder: (context, active) => Icon(
                      Icons.lock,
                      size: 14,
                      color: active ? colors.brand : colors.faint,
                    ),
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
                        '备',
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
                        '没有匹配的结果',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.ink2,
                        ),
                      ),
                      SizedBox(height: sp.sp1),
                      Text(
                        '试试更换关键字或清除筛选条件',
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

    Widget railButton(IconData icon, String key, String tip) => Material(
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
              tooltip: '折叠侧栏',
              onPressed: () => setState(() => _collapsed = true),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Caption(_collapsed ? '折叠态' : '展开态'),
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
                    ? railButton(Icons.history, 'history', '历史')
                    : navButton(Icons.history, '历史', 'history'),
                const SizedBox(height: 2),
                _collapsed
                    ? railButton(Icons.devices, 'devices', '设备')
                    : navButton(Icons.devices, '设备', 'devices'),
                const SizedBox(height: 2),
                _collapsed
                    ? railButton(Icons.rule, 'rules', '规则')
                    : navButton(Icons.rule, '规则', 'rules'),
              ],
            ),
            footer: Padding(
              padding: EdgeInsets.only(bottom: sp.sp2),
              child: _collapsed
                  ? railButton(Icons.settings, 'settings', '设置')
                  : navButton(Icons.settings, '设置', 'settings'),
            ),
          ),
        ),
      ],
    );
  }
}
