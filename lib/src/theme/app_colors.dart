import 'package:material_ui/material_ui.dart';

/// 语义色 token。
/// Semantic color tokens.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.panelBg,
    required this.overlayPanelTintFrom,
    required this.overlayPanelTintTo,
    required this.ink,
    required this.ink2,
    required this.muted,
    required this.faint,
    required this.line,
    required this.line2,
    required this.brand,
    required this.brandFill,
    required this.brandFillStrong,
    required this.brandSoft,
    required this.brandSoftInk,
    required this.brandSoftNav,
    required this.brandSofter,
    required this.brandHoverBg,
    required this.onBrand,
    required this.brand2,
    required this.gradA,
    required this.gradB,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.online,
    required this.onlineSoft,
    required this.switchTrackOff,
    required this.switchKnobOff,
    required this.switchTrackOn,
    required this.switchKnobOn,
    required this.scrim,
    required this.scrimDegraded,
    required this.glassBg,
    required this.cardGlassBg,
    required this.panelFill,
    required this.stateHover,
    required this.statePressed,
    required this.selectionTint,
    required this.stageHover,
    required this.sheen,
    required this.stageBase,
    required this.stageCyan,
    required this.stageViolet,
    required this.stageBlue,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color panelBg;
  final Color overlayPanelTintFrom;
  final Color overlayPanelTintTo;

  final Color ink;
  final Color ink2;
  final Color muted;
  final Color faint;

  final Color line;
  final Color line2;

  final Color brand;
  final Color brandFill;
  final Color brandFillStrong;
  final Color brandSoft;
  final Color brandSoftInk;
  final Color brandSoftNav;
  final Color brandSofter;
  final Color brandHoverBg;
  final Color onBrand;
  final Color brand2;
  final Color gradA;
  final Color gradB;

  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color infoSoft;
  final Color online;
  final Color onlineSoft;

  final Color switchTrackOff;
  final Color switchKnobOff;
  final Color switchTrackOn;
  final Color switchKnobOn;

  final Color scrim;
  final Color scrimDegraded;
  final Color glassBg;
  final Color cardGlassBg;

  /// 浮层/面板上的浅色填充底（chip、输入框）：比 [surface2] 亮一档、
  /// 比 [surface] 柔和，压在淡色面板上既有层次又不刺眼。
  /// Light fill on overlays and panels (chips, inputs): brighter than
  /// [surface2] but softer than [surface], separating from tinted panels
  /// without glaring.
  final Color panelFill;

  final Color stateHover;
  final Color statePressed;

  /// 面板内的选中填充：比 [brandSoft] 深一档，压在同族淡蓝面板上仍可分辨。
  /// Selection fill inside tinted panels: one step deeper than [brandSoft] so it
  /// stays legible on brand-tinted panel gradients.
  final Color selectionTint;

  /// 舞台（mesh）背景上的中性悬浮遮罩：浅色主题压暗、深色主题提亮。
  /// 舞台是带光晕的渐变，透明度需高于 [stateHover] 才能在任意位置可辨。
  /// Neutral hover overlay for the stage (mesh) backdrop: darkens in light
  /// themes and lightens in dark themes. The stage is a glowing gradient, so
  /// this needs a higher alpha than [stateHover] to stay legible anywhere.
  final Color stageHover;

  final Color sheen;

  final Color stageBase;
  final Color stageCyan;
  final Color stageViolet;
  final Color stageBlue;

  static const AppColors light = AppColors(
    bg: Color(0xFFF0F2F5),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEBEEF2),
    surface3: Color(0xFFE3E7ED),
    panelBg: Color(0xFFDDE1E3),
    overlayPanelTintFrom: Color(0xFFE7EDF9),
    overlayPanelTintTo: Color(0xFFD6E1F4),
    ink: Color(0xFF1F2329),
    ink2: Color(0xFF4E5969),
    muted: Color(0xFF616D7B),
    faint: Color(0xFF8A95A1),
    line: Color(0xFFE2E6EC),
    line2: Color(0xFFD4DAE2),
    brand: Color(0xFF4262B8),
    brandFill: Color(0xFF4E71C6),
    brandFillStrong: Color(0xFF3D549E),
    brandSoft: Color(0xFFCFDAF6),
    brandSoftInk: Color(0xFF3955A0),
    brandSoftNav: Color(0xB3CFDAF6),
    brandSofter: Color(0xFFEDF1FC),
    brandHoverBg: Color(0x1A4262B8),
    onBrand: Color(0xFFFFFFFF),
    brand2: Color(0xFF35A3E5),
    gradA: Color(0xFF4FA8E8),
    gradB: Color(0xFF8B7FF0),
    success: Color(0xFF4CAF50),
    successSoft: Color(0xFFE6F3E6),
    warning: Color(0xFF8F5B08),
    warningSoft: Color(0xFFFBF1DE),
    danger: Color(0xFFB1423F),
    dangerSoft: Color(0xFFFBE9E7),
    info: Color(0xFF175E9E),
    infoSoft: Color(0xFFE3F0FA),
    online: Color(0xFF4CAF50),
    onlineSoft: Color(0xFFE6F3E6),
    switchTrackOff: Color(0xFFE3E7ED),
    switchKnobOff: Color(0xFF616D7B),
    switchTrackOn: Color(0xFF4E71C6),
    switchKnobOn: Color(0xFFFFFFFF),
    scrim: Color(0x1A000000),
    scrimDegraded: Color(0x59000000),
    glassBg: Color(0x38F7FAFD),
    cardGlassBg: Color(0x66FFFFFF),
    panelFill: Color(0xFFF3F5FA),
    stateHover: Color(0x0F1F2329),
    statePressed: Color(0x1A1F2329),
    selectionTint: Color(0xFFC3D1F2),
    stageHover: Color(0x1F1F2329),
    sheen: Color(0x73FFFFFF),
    stageBase: Color(0xFFF0F5FB),
    stageCyan: Color(0x574FA8E8),
    stageViolet: Color(0x478B7FF0),
    stageBlue: Color(0x332563EB),
  );

  static const AppColors dark = AppColors(
    bg: Color(0xFF0C0E11),
    surface: Color(0xFF24292F),
    surface2: Color(0xFF15181C),
    surface3: Color(0xFF2E343B),
    panelBg: Color(0xFF24292F),
    overlayPanelTintFrom: Color(0xFF2E343E),
    overlayPanelTintTo: Color(0xFF262A35),
    ink: Color(0xFFECEFF3),
    ink2: Color(0xFFB4BCC6),
    muted: Color(0xFF99A3AF),
    faint: Color(0xFF5F6B77),
    line: Color(0xFF333940),
    line2: Color(0xFF424A54),
    brand: Color(0xFFA9BCDF),
    brandFill: Color(0xFF4E71C6),
    brandFillStrong: Color(0xFF3D549E),
    brandSoft: Color(0xFF243046),
    brandSoftInk: Color(0xFFA9BCDF),
    brandSoftNav: Color(0xB3243046),
    brandSofter: Color(0xFF1B2536),
    brandHoverBg: Color(0x1AA9BCDF),
    onBrand: Color(0xFFFFFFFF),
    brand2: Color(0xFF4FA8E8),
    gradA: Color(0xFF5CB2F0),
    gradB: Color(0xFF9D8CF5),
    success: Color(0xFF82C785),
    successSoft: Color(0xFF16301E),
    warning: Color(0xFFE2A84F),
    warningSoft: Color(0xFF33270F),
    danger: Color(0xFFF0918A),
    dangerSoft: Color(0xFF3A1F1D),
    info: Color(0xFF7FB8E8),
    infoSoft: Color(0xFF16293A),
    online: Color(0xFF82C785),
    onlineSoft: Color(0xFF16301E),
    switchTrackOff: Color(0xFF2E343B),
    switchKnobOff: Color(0xFF99A3AF),
    switchTrackOn: Color(0xFF4E71C6),
    switchKnobOn: Color(0xFFFFFFFF),
    scrim: Color(0x1A000000),
    scrimDegraded: Color(0x59000000),
    glassBg: Color(0x38161E26),
    cardGlassBg: Color(0x6624292F),
    panelFill: Color(0xFF15181C),
    stateHover: Color(0x14FFFFFF),
    statePressed: Color(0x1FFFFFFF),
    selectionTint: Color(0xFF33415C),
    stageHover: Color(0x26FFFFFF),
    sheen: Color(0x12FFFFFF),
    stageBase: Color(0xFF0B0F16),
    stageCyan: Color(0x294FA8E8),
    stageViolet: Color(0x248B7FF0),
    stageBlue: Color(0x242563EB),
  );

  Color resolveGlassBg(bool useBlur) => useBlur ? glassBg : surface;

  Color resolveCardGlassBg(bool useBlur) => useBlur ? cardGlassBg : surface;

  /// 选择器弹层底色：模糊开启时保持半透明玻璃，关闭时退回实色。
  /// Picker popover fill: translucent glass with blur on, solid once it is off.
  Color resolvePickerBg(bool useBlur) => useBlur ? surface.withValues(alpha: 0.52) : surface;

  Color resolveScrim(bool useBlur) => useBlur ? scrim : scrimDegraded;

  Color resolvePanelBg(bool useBlur) => useBlur ? panelBg : surface2;

  Gradient resolveBrandGradient({
    bool useGradient = true,
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
  }) {
    final colors = useGradient ? [gradA, gradB] : [brandFill, brandFill];
    return LinearGradient(begin: begin, end: end, colors: colors);
  }

  Gradient resolveOverlayGradient({
    bool useGradient = true,
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
  }) {
    final colors = useGradient
        ? [overlayPanelTintFrom, overlayPanelTintTo]
        : [overlayPanelTintFrom, overlayPanelTintFrom];
    return LinearGradient(begin: begin, end: end, colors: colors);
  }

  Gradient resolveDialogGradient({
    bool useGradient = true,
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
  }) {
    return resolveOverlayGradient(
      useGradient: useGradient,
      begin: begin,
      end: end,
    );
  }

  @override
  AppColors copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? surface3,
    Color? panelBg,
    Color? overlayPanelTintFrom,
    Color? overlayPanelTintTo,
    Color? ink,
    Color? ink2,
    Color? muted,
    Color? faint,
    Color? line,
    Color? line2,
    Color? brand,
    Color? brandFill,
    Color? brandFillStrong,
    Color? brandSoft,
    Color? brandSoftInk,
    Color? brandSoftNav,
    Color? brandSofter,
    Color? brandHoverBg,
    Color? onBrand,
    Color? brand2,
    Color? gradA,
    Color? gradB,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? info,
    Color? infoSoft,
    Color? online,
    Color? onlineSoft,
    Color? switchTrackOff,
    Color? switchKnobOff,
    Color? switchTrackOn,
    Color? switchKnobOn,
    Color? scrim,
    Color? scrimDegraded,
    Color? glassBg,
    Color? cardGlassBg,
    Color? panelFill,
    Color? stateHover,
    Color? statePressed,
    Color? selectionTint,
    Color? stageHover,
    Color? sheen,
    Color? stageBase,
    Color? stageCyan,
    Color? stageViolet,
    Color? stageBlue,
  }) {
    return AppColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      surface3: surface3 ?? this.surface3,
      panelBg: panelBg ?? this.panelBg,
      overlayPanelTintFrom: overlayPanelTintFrom ?? this.overlayPanelTintFrom,
      overlayPanelTintTo: overlayPanelTintTo ?? this.overlayPanelTintTo,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      line: line ?? this.line,
      line2: line2 ?? this.line2,
      brand: brand ?? this.brand,
      brandFill: brandFill ?? this.brandFill,
      brandFillStrong: brandFillStrong ?? this.brandFillStrong,
      brandSoft: brandSoft ?? this.brandSoft,
      brandSoftInk: brandSoftInk ?? this.brandSoftInk,
      brandSoftNav: brandSoftNav ?? this.brandSoftNav,
      brandSofter: brandSofter ?? this.brandSofter,
      brandHoverBg: brandHoverBg ?? this.brandHoverBg,
      onBrand: onBrand ?? this.onBrand,
      brand2: brand2 ?? this.brand2,
      gradA: gradA ?? this.gradA,
      gradB: gradB ?? this.gradB,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      online: online ?? this.online,
      onlineSoft: onlineSoft ?? this.onlineSoft,
      switchTrackOff: switchTrackOff ?? this.switchTrackOff,
      switchKnobOff: switchKnobOff ?? this.switchKnobOff,
      switchTrackOn: switchTrackOn ?? this.switchTrackOn,
      switchKnobOn: switchKnobOn ?? this.switchKnobOn,
      scrim: scrim ?? this.scrim,
      scrimDegraded: scrimDegraded ?? this.scrimDegraded,
      glassBg: glassBg ?? this.glassBg,
      cardGlassBg: cardGlassBg ?? this.cardGlassBg,
      panelFill: panelFill ?? this.panelFill,
      stateHover: stateHover ?? this.stateHover,
      statePressed: statePressed ?? this.statePressed,
      selectionTint: selectionTint ?? this.selectionTint,
      stageHover: stageHover ?? this.stageHover,
      sheen: sheen ?? this.sheen,
      stageBase: stageBase ?? this.stageBase,
      stageCyan: stageCyan ?? this.stageCyan,
      stageViolet: stageViolet ?? this.stageViolet,
      stageBlue: stageBlue ?? this.stageBlue,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      surface3: Color.lerp(surface3, other.surface3, t)!,
      panelBg: Color.lerp(panelBg, other.panelBg, t)!,
      overlayPanelTintFrom: Color.lerp(
        overlayPanelTintFrom,
        other.overlayPanelTintFrom,
        t,
      )!,
      overlayPanelTintTo: Color.lerp(
        overlayPanelTintTo,
        other.overlayPanelTintTo,
        t,
      )!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      line: Color.lerp(line, other.line, t)!,
      line2: Color.lerp(line2, other.line2, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandFill: Color.lerp(brandFill, other.brandFill, t)!,
      brandFillStrong: Color.lerp(brandFillStrong, other.brandFillStrong, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      brandSoftInk: Color.lerp(brandSoftInk, other.brandSoftInk, t)!,
      brandSoftNav: Color.lerp(brandSoftNav, other.brandSoftNav, t)!,
      brandSofter: Color.lerp(brandSofter, other.brandSofter, t)!,
      brandHoverBg: Color.lerp(brandHoverBg, other.brandHoverBg, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brand2: Color.lerp(brand2, other.brand2, t)!,
      gradA: Color.lerp(gradA, other.gradA, t)!,
      gradB: Color.lerp(gradB, other.gradB, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      online: Color.lerp(online, other.online, t)!,
      onlineSoft: Color.lerp(onlineSoft, other.onlineSoft, t)!,
      switchTrackOff: Color.lerp(switchTrackOff, other.switchTrackOff, t)!,
      switchKnobOff: Color.lerp(switchKnobOff, other.switchKnobOff, t)!,
      switchTrackOn: Color.lerp(switchTrackOn, other.switchTrackOn, t)!,
      switchKnobOn: Color.lerp(switchKnobOn, other.switchKnobOn, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      scrimDegraded: Color.lerp(scrimDegraded, other.scrimDegraded, t)!,
      glassBg: Color.lerp(glassBg, other.glassBg, t)!,
      cardGlassBg: Color.lerp(cardGlassBg, other.cardGlassBg, t)!,
      panelFill: Color.lerp(panelFill, other.panelFill, t)!,
      stateHover: Color.lerp(stateHover, other.stateHover, t)!,
      statePressed: Color.lerp(statePressed, other.statePressed, t)!,
      selectionTint: Color.lerp(selectionTint, other.selectionTint, t)!,
      stageHover: Color.lerp(stageHover, other.stageHover, t)!,
      sheen: Color.lerp(sheen, other.sheen, t)!,
      stageBase: Color.lerp(stageBase, other.stageBase, t)!,
      stageCyan: Color.lerp(stageCyan, other.stageCyan, t)!,
      stageViolet: Color.lerp(stageViolet, other.stageViolet, t)!,
      stageBlue: Color.lerp(stageBlue, other.stageBlue, t)!,
    );
  }

  Map<String, dynamic> toJson() => {
    'bg': bg.toARGB32(),
    'surface': surface.toARGB32(),
    'surface2': surface2.toARGB32(),
    'surface3': surface3.toARGB32(),
    'panelBg': panelBg.toARGB32(),
    'overlayPanelTintFrom': overlayPanelTintFrom.toARGB32(),
    'overlayPanelTintTo': overlayPanelTintTo.toARGB32(),
    'ink': ink.toARGB32(),
    'ink2': ink2.toARGB32(),
    'muted': muted.toARGB32(),
    'faint': faint.toARGB32(),
    'line': line.toARGB32(),
    'line2': line2.toARGB32(),
    'brand': brand.toARGB32(),
    'brandFill': brandFill.toARGB32(),
    'brandFillStrong': brandFillStrong.toARGB32(),
    'brandSoft': brandSoft.toARGB32(),
    'brandSoftInk': brandSoftInk.toARGB32(),
    'brandSoftNav': brandSoftNav.toARGB32(),
    'brandSofter': brandSofter.toARGB32(),
    'brandHoverBg': brandHoverBg.toARGB32(),
    'onBrand': onBrand.toARGB32(),
    'brand2': brand2.toARGB32(),
    'gradA': gradA.toARGB32(),
    'gradB': gradB.toARGB32(),
    'success': success.toARGB32(),
    'successSoft': successSoft.toARGB32(),
    'warning': warning.toARGB32(),
    'warningSoft': warningSoft.toARGB32(),
    'danger': danger.toARGB32(),
    'dangerSoft': dangerSoft.toARGB32(),
    'info': info.toARGB32(),
    'infoSoft': infoSoft.toARGB32(),
    'online': online.toARGB32(),
    'onlineSoft': onlineSoft.toARGB32(),
    'switchTrackOff': switchTrackOff.toARGB32(),
    'switchKnobOff': switchKnobOff.toARGB32(),
    'switchTrackOn': switchTrackOn.toARGB32(),
    'switchKnobOn': switchKnobOn.toARGB32(),
    'scrim': scrim.toARGB32(),
    'scrimDegraded': scrimDegraded.toARGB32(),
    'glassBg': glassBg.toARGB32(),
    'cardGlassBg': cardGlassBg.toARGB32(),
    'panelFill': panelFill.toARGB32(),
    'stateHover': stateHover.toARGB32(),
    'statePressed': statePressed.toARGB32(),
    'selectionTint': selectionTint.toARGB32(),
    'stageHover': stageHover.toARGB32(),
    'sheen': sheen.toARGB32(),
    'stageBase': stageBase.toARGB32(),
    'stageCyan': stageCyan.toARGB32(),
    'stageViolet': stageViolet.toARGB32(),
    'stageBlue': stageBlue.toARGB32(),
  };

  factory AppColors.fromJson(
    Map<String, dynamic> json, {
    AppColors fallback = AppColors.light,
  }) {
    Color read(String key, Color def) {
      final raw = json[key];
      if (raw is int) return Color(raw);
      return def;
    }

    return AppColors(
      bg: read('bg', fallback.bg),
      surface: read('surface', fallback.surface),
      surface2: read('surface2', fallback.surface2),
      surface3: read('surface3', fallback.surface3),
      panelBg: read('panelBg', fallback.panelBg),
      overlayPanelTintFrom: read(
        'overlayPanelTintFrom',
        fallback.overlayPanelTintFrom,
      ),
      overlayPanelTintTo: read(
        'overlayPanelTintTo',
        fallback.overlayPanelTintTo,
      ),
      ink: read('ink', fallback.ink),
      ink2: read('ink2', fallback.ink2),
      muted: read('muted', fallback.muted),
      faint: read('faint', fallback.faint),
      line: read('line', fallback.line),
      line2: read('line2', fallback.line2),
      brand: read('brand', fallback.brand),
      brandFill: read('brandFill', fallback.brandFill),
      brandFillStrong: read('brandFillStrong', fallback.brandFillStrong),
      brandSoft: read('brandSoft', fallback.brandSoft),
      brandSoftInk: read('brandSoftInk', fallback.brandSoftInk),
      brandSoftNav: read('brandSoftNav', fallback.brandSoftNav),
      brandSofter: read('brandSofter', fallback.brandSofter),
      brandHoverBg: read('brandHoverBg', fallback.brandHoverBg),
      onBrand: read('onBrand', fallback.onBrand),
      brand2: read('brand2', fallback.brand2),
      gradA: read('gradA', fallback.gradA),
      gradB: read('gradB', fallback.gradB),
      success: read('success', fallback.success),
      successSoft: read('successSoft', fallback.successSoft),
      warning: read('warning', fallback.warning),
      warningSoft: read('warningSoft', fallback.warningSoft),
      danger: read('danger', fallback.danger),
      dangerSoft: read('dangerSoft', fallback.dangerSoft),
      info: read('info', fallback.info),
      infoSoft: read('infoSoft', fallback.infoSoft),
      online: read('online', fallback.online),
      onlineSoft: read('onlineSoft', fallback.onlineSoft),
      switchTrackOff: read('switchTrackOff', fallback.switchTrackOff),
      switchKnobOff: read('switchKnobOff', fallback.switchKnobOff),
      switchTrackOn: read('switchTrackOn', fallback.switchTrackOn),
      switchKnobOn: read('switchKnobOn', fallback.switchKnobOn),
      scrim: read('scrim', fallback.scrim),
      scrimDegraded: read('scrimDegraded', fallback.scrimDegraded),
      glassBg: read('glassBg', fallback.glassBg),
      cardGlassBg: read('cardGlassBg', fallback.cardGlassBg),
      panelFill: read('panelFill', fallback.panelFill),
      stateHover: read('stateHover', fallback.stateHover),
      statePressed: read('statePressed', fallback.statePressed),
      selectionTint: read('selectionTint', fallback.selectionTint),
      stageHover: read('stageHover', fallback.stageHover),
      sheen: read('sheen', fallback.sheen),
      stageBase: read('stageBase', fallback.stageBase),
      stageCyan: read('stageCyan', fallback.stageCyan),
      stageViolet: read('stageViolet', fallback.stageViolet),
      stageBlue: read('stageBlue', fallback.stageBlue),
    );
  }
}
