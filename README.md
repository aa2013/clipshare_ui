<p align="center">
  <span>简体中文</span> |
  <a href="./README_EN.md">English</a>
</p>

# ClipShare UI

ClipShare UI 是 ClipShare 使用的纯 Flutter 设计系统与无业务组件库。它以 `ThemeExtension` 承载设计 token，提供亮暗主题预设、统一的材质效果开关与运行时调色，并实现了一套与 `clipshare-design` 原型对齐的组件。

[Preview Pages](https://aa2013.github.io/clipshare_ui/)

## 特性

- **主题 token 层**：`AppColors`、`CRadii`、`CSpacings`、`CControlSizes`、`CShadows`、`CMotion`、`CMaterialConfig`、`CTextTheme` 均经由 `ThemeExtension` 注册，支持亮暗切换与插值。
- **亮暗主题预设**：`CTheme.light()` / `CTheme.dark()`，默认取值与 `clipshare-design` 的 `tokens.md` 对齐。
- **材质效果全局开关**：毛玻璃与渐变统一由 `CMaterialConfig.useBlur` / `useGradient` 控制，关闭时按降级定义回退实色，单个组件参数可覆盖。
- **菜单图标悬浮动画**：`CMaterialConfig.menuIconHoverAnimation` 控制 `CContextMenuPanel` 条目悬浮时图标的弹性缩放动画，默认关闭，由应用层按需开启。
- **运行时主题调色**：`CThemeTuner` + `CThemeConfig`，支持带版本号的 JSON 导入导出。
- **完整组件集**：50+ 组件，覆盖表面卡片、按钮、输入、选择、日期/月份/时间/取色器、弹窗、抽屉、底部面板、侧栏、底部导航、菜单、提示、toast、骨架、进度等。
- **平台自适应尺寸**：`CControlSizes` 按触控平台（移动端）与紧凑平台（桌面端）切换控件高度、图标与日历尺寸。
- **统一文本菜单**：`CTextField` / `CSelectableText` 在桌面端使用 `CContextMenuPanel`，移动端沿用系统选择工具栏。
- **预模糊背景采样**：`CMeshBackground` 烘焙底色、光晕与预模糊背景，`CGlassMeshBackdrop` 为子树开启直接采样，避免逐面 `BackdropFilter`；烘焙图按设备像素的 1/4 分辨率生成。
- **示例与测试**：`example/` 覆盖全部组件分区，`test/` 提供 30+ widget 测试。

## 环境要求

| 项 | 要求                                                        |
| --- |-----------------------------------------------------------|
| Dart SDK | `^3.13.0`                                                 |
| Flutter | `>= 3.50.3`                                               |
| material_ui | `^1.0.1`（库内统一从 `package:material_ui/material_ui.dart` 导入） |

## 安装

在应用工程的 `pubspec.yaml` 中以 path（或 git）依赖引入，并按需声明 `material_ui`：

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.0.1
  clipshare_ui:
    path: ../clipshare_ui
```

组件与主题均从单一桶文件导入：

```dart
import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
```

## 快速开始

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
                    CButton(label: '示例', onPressed: () {}),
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

使用 Toast：

```dart
final toast = CToastController();

// 挂在页面 Stack 中，alignment 控制顶部 / 底部落点
CToastHost(controller: toast, alignment: Alignment.bottomCenter);

// 触发通知
toast.show('已保存', type: CToastType.ok);

// 页面销毁时释放
toast.dispose();
```

## 主题系统

### 创建主题

```dart
// 默认亮暗主题
final lightTheme = CTheme.light();
final darkTheme = CTheme.dark();

// 带自定义配置
final config = CThemeConfig.standard.copyWith(
  name: 'custom',
  material: CMaterialConfig.standard.copyWith(useBlur: false),
);
final theme = CTheme.fromConfig(brightness: Brightness.light, config: config);
```

- `CTheme.light({config, material})` / `CTheme.dark({config, material})`：快捷构建。
- `CTheme.fromConfig({brightness, config, material, spacings, motion})`：完整构建入口，同时向 `ThemeData.extensions` 注册全部 token 扩展。
- `CThemeConfig`：`version`（当前 `1`）、`name`、`lightColors`、`darkColors`、`radii`、`material`、`lightShadows`、`darkShadows`、`fontFamily`。
- 序列化：`toJson()`、`toJsonString({pretty = true})`、`fromJson()`、`fromJsonString()`；非法 `version` 抛 `FormatException`，缺失字段回退默认值。

### BuildContext 快捷访问

| Getter | 类型 | 用途 |
| --- | --- | --- |
| `context.appColors` | `AppColors` | 语义色 token |
| `context.cRadii` | `CRadii` | 圆角 token |
| `context.cSpacings` | `CSpacings` | 间距、图标尺寸 |
| `context.cControls` | `CControlSizes` | 当前平台控件尺寸 |
| `context.cShadows` | `CShadows` | 阴影 token |
| `context.cMotion` | `CMotion` | 时长与曲线 token |
| `context.cMaterial` | `CMaterialConfig` | 材质开关与模糊 sigma |

主题扩展均带 fallback：缺少对应扩展时回退亮/暗默认 token，不会因未注册而崩溃。

### 主题扩展一览

| 扩展 | 默认预设 | 主要内容 |
| --- | --- | --- |
| `AppColors` | `AppColors.light` / `.dark` | 表面、文字、分隔线、品牌、状态、开关、遮罩、玻璃、舞台色 |
| `CMaterialConfig` | `.standard` / `.degraded` | `useBlur`、`useGradient`、`menuIconHoverAnimation`、各类 blur sigma、饱和度 |
| `CRadii` | `CRadii.standard` | `sm` `md` `lg` `overlay` `xl` `full` 及 `borderXx` 便捷值 |
| `CSpacings` | `CSpacings.standard` | `sp1`–`sp12`、`iconSm` `iconMd` `iconLg` |
| `CShadows` | `CShadows.light` / `.dark` | `pop`、`overlay`、`window` 三档阴影列表 |
| `CMotion` | `CMotion.standard` | `micro`、`microLg`、`trans`、`transLg`、`overlay`、`page`、`indicator`、`ripple` 与三条曲线 |

### 材质效果开关与降级

`CMaterialConfig` 提供统一阀门，优先通过 `resolveBlur(组件覆盖)` / `resolveGradient(组件覆盖)` 读取（组件参数 > 主题配置）：

```dart
final material = context.cMaterial;
final blur = material.resolveBlur(null);
final gradient = material.resolveGradient(null);
```

关闭时的回退约定：

- **关毛玻璃**：玻璃底回退为 `surface`（`AppColors.resolveGlassBg(false)`）；遮罩改用更深的 `scrimDegraded`；选择器弹层回退为实色 `surface`；`CMeshBackground` 不再烘焙预模糊背景。
- **关渐变**：品牌渐变回退为 `brandFill` 纯色（`resolveBrandGradient(false)`）；面板/弹窗/抽屉渐变回退为渐变起点纯色（`resolveOverlayGradient(false)` / `resolveDialogGradient(false)`）。
- `AppColors` 提供 `resolveGlassBg`、`resolveCardGlassBg`、`resolvePickerBg`、`resolveScrim`、`resolvePanelBg`、`resolveBrandGradient`、`resolveOverlayGradient`、`resolveDialogGradient`，组件统一通过它们取降级后的值，不自行拼条件。

默认 sigma：`glassSigma` 10、`glassSigmaSm` 5、`scrimSigma` 5、`glassSaturation` 1.5。

### 底材作用域与预模糊背景

- **`CSurfaceScope`**：向子树声明当前表面上的中性 hover 色（`neutralHoverColor`）。`CDialogPanel`、`CDrawerPanel`、`CSheet` 等蓝紫渐变面板会以 `colors.brandHoverBg` 包裹子树，内部 plain 按钮与图标按钮据此取色；不在作用域内时回退 `stateHover`。
- **`CMeshBackground` + `CGlassMeshBackdrop`**：`CMeshBackground` 把底色/光晕与预模糊结果烘焙成图并向下提供 `CGlassBackdropData`；仅当子树被 `CGlassMeshBackdrop` 包裹时，其内部 `CGlassSurface` 才会采样这两张预烘焙背景图（`CGlassBackdropScope`），无双层模糊开销。两张烘焙图按设备像素的 1/4 分辨率生成；舞台尺寸或 DPR 停止变化、且首屏加载等帧活动结束后自动排水。弹层、菜单挂在 `Overlay` 上位于该子树之外，继续使用实时 `BackdropFilter`。
- **`CGlassOpaqueBackdropScope`**：标记子树下方是不透明填充面。填充完全不透明的 `CGlassSurface`（纯色或渐变）会自动提供该作用域；范围内的玻璃面背后只有这块填充，实时模糊没有可见收益，因此仍按模糊态取色、只跳过实时 `BackdropFilter`。弹窗、抽屉等不透明渐变面板内的玻璃卡片因此不再额外抓取整窗离屏纹理。
- **`CBackdropSnapshotBoundary` + `CBackdropSnapshot`**：把窗口根内容包在边界内，浮层打开前用 `CBackdropSnapshotBoundary.captureBlurred(context, sigma:)` 冻结当前画面并把模糊一次性烘焙进 1/4 逻辑尺寸的小图（`capture` 只返回未模糊原图），返回 `CBackdropSnapshotData`（图像 + 捕获像素比）；遮罩改用 `CBackdropSnapshot(image:, pixelRatio:)` 按真实源区域直接绘制这张预烘焙图，不再用实时 `BackdropFilter` 读回整窗背景，也不把 `ceil` 取整的尾边一并拉满；`opacity` 通过绘制参数调制透明度，不产生整窗不透明度层。捕获失败时调用方应回退实时模糊；快照由调用方通过 `dispose()` 释放。
- **`CScrimBackdrop`**：浮层遮罩的共用背景层，按同一进度绘制背景模糊与遮罩色。传入 `CBackdropSnapshotData` 时直接绘制冻结快照，为空时回退实时 `BackdropFilter`，模糊强度随进度从 0 增长到 `sigma`；遮罩色透明度按进度调制，不用不透明度层包住模糊。只绘制不拦截指针，点击处理由调用方在外层叠加；须放在尺寸有界的宿主内。
- **`CTransientOverlay`**：登记菜单、弹层、下拉、提示等瞬态浮层；宿主在捕获背景快照前用 `needsCleanFrame(context)` 判断画面是否仍含浮层或刚移除尚未重绘，需要时调用 `dismissAndWait(context)` 立即收起浮层并等待下一帧绘制出干净背景，避免浮层残影被烘焙进快照。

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

### 默认 token 速查

#### 圆角 `CRadii.standard`

| Token | 值 | 用途 |
| --- | --- | --- |
| `sm` | 6 | 徽标、色样、输入内块 |
| `md` | 8 | 卡片、菜单、按钮 |
| `lg` | 12 | 窗口容器外框 |
| `overlay` | 12 | 浮层容器（弹窗/抽屉/底部面板） |
| `xl` | 16 | FAB |
| `full` | 999 | 胶囊、头像、圆点 |

#### 间距 `CSpacings.standard`

| Token | 值 |
| --- | --- |
| `sp1` / `sp2` / `sp3` / `sp4` | 4 / 8 / 12 / 16 |
| `sp5` / `sp6` / `sp8` | 20 / 24 / 32 |
| `sp10` / `sp12` | 40 / 48 |
| `iconSm` / `iconMd` / `iconLg` | 16 / 20 / 24 |

#### 字体 `CTextTheme`

字号阶：`fs100` 12、`fs200` 13、`fs300` 14、`fs400` 16、`fs500` 20、`fs600` 26、`fs700` 34。行高：`lhTight` 1.25、`lhSnug` 1.4、`lhNormal` 1.55。`CTextTheme.build(colors, fontFamily: ...)` 生成对应的 Material `TextTheme`。

#### 动效 `CMotion.standard`

| Token | 值 | 用途 |
| --- | --- | --- |
| `micro` | 150ms | hover、按下、复选 |
| `microLg` | 200ms | Toast、chip 选中 |
| `trans` | 250ms | 菜单/浮层浮现 |
| `transLg` | 300ms | 抽屉滑入 |
| `overlay` | 300ms | 遮罩淡入淡出 |
| `page` | 350ms | 页面切换 |
| `indicator` | 350ms | 分段/页签指示器 |
| `ripple` | 500ms | 水波纹 |
| `ease` | `cubic(0.2, 0.8, 0.2, 1)` | 标准缓动 |
| `easeInOut` | `cubic(0.4, 0, 0.2, 1)` | 进出场 |
| `easePop` | `cubic(0.34, 1.56, 0.64, 1)` | 回弹（仅选中/勾选） |

#### 控件尺寸 `CControlSizes`

| 属性 | 触控（Android/iOS） | 桌面 |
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

#### 语义色分组 `AppColors`

| 分组 | 字段 |
| --- | --- |
| 表面 | `bg` `surface` `surface2` `surface3` `panelBg` `overlayPanelTintFrom` `overlayPanelTintTo` `glassBg` `cardGlassBg` `panelFill` `selectionTint` |
| 文字 | `ink` `ink2` `muted` `faint` |
| 分隔线 | `line` `line2` |
| 品牌 | `brand` `brandFill` `brandFillStrong` `brandSoft` `brandSoftInk` `brandSoftNav` `brandSofter` `brandHoverBg` `onBrand` `brand2` `gradA` `gradB` |
| 状态 | `success` `successSoft` `warning` `warningSoft` `danger` `dangerSoft` `info` `infoSoft` `online` `onlineSoft` |
| 开关 | `switchTrackOff` `switchKnobOff` `switchTrackOn` `switchKnobOn` |
| 交互与遮罩 | `stateHover` `statePressed` `selectionTint` `stageHover` `sheen` `scrim` `scrimDegraded` |
| 舞台 | `stageBase` `stageCyan` `stageViolet` `stageBlue` |

完整亮暗色值可直接查 `AppColors.light` / `AppColors.dark`；设计语义与对比度约定以 `clipshare-design` 的 `tokens.md` 为准。

### 运行时调色与配置

```dart
CThemeTuner(
  config: config,
  onChanged: (next) => setState(() => config = next),
  onReset: () => setState(() => config = CThemeConfig.standard),
  onExportJson: (json) {
    // json 来自 config.toJsonString()
  },
);
```

`CThemeTuner` 为无状态面板，只负责把编辑结果通过 `onChanged` 回传；持久化与主题重建由调用方处理。`CThemeConfig` 的 JSON 带 `version`，导入时低于 `1` 或非 `int` 会拒绝。

## 组件目录

### 表面与背景

| 组件 | 说明 | 关键参数 |
| --- | --- | --- |
| `CCard` | 无边框表面卡片 | `padding`（`CCardPadding.none/sm/md`）、`customPadding`、`tone`（`CCardTone.plain/glass`）、`borderRadius`、`color`、`useBlur`、`ripple`、`onTap`、`onLongPress`、`onSecondaryTapDown` |
| `CGlassSurface` | 毛玻璃容器 | `borderRadius`、`sigma`、`small`、`color`、`gradient`、`boxShadow`、`padding`、`useBlur`、`clipBehavior` |
| `CMeshBackground` | 舞台背景：底色 + 径向品牌光晕，可伴随烘焙预模糊背景；烘焙图按 1/4 设备分辨率生成 | `glows`、`base`、`child` |
| `CMeshGlow` | 单团径向渐变光晕 | `center`、`color`、`radius`、`falloff` |
| `CGlassMeshBackdrop` | 为子树开启预模糊背景采样 | `child` |
| `CGlassBackdropScope` / `CGlassBackdropData` | 预模糊背景的提供/读取作用域与数据 | `image`、`dpr`、`sigma`、`saturation`、`originKey` |
| `CGlassOpaqueBackdropScope` | 声明子树下方为不透明填充面，范围内玻璃面跳过实时模糊 | `child` |
| `CBackdropSnapshotBoundary` / `CBackdropSnapshot` | 根背景快照边界与预烘焙模糊层；浮层遮罩用冻结画面替代实时 `BackdropFilter` | `child`；`image`、`pixelRatio`、`opacity`；`capture(context, scale:)`、`captureBlurred(context, sigma:)`（返回 `CBackdropSnapshotData`） |
| `CScrimBackdrop` | 浮层遮罩背景：按进度绘制背景模糊与遮罩色，传 `snapshot` 时画冻结快照、否则回退实时模糊；只绘制不拦截指针 | `progress`、`sigma`、`tint`、`snapshot` |
| `CTransientOverlay` | 瞬态浮层登记与干净帧协调，供背景快照宿主避免烘焙正在退场的浮层 | `register(overlay:, dismissNow:)`、`needsCleanFrame(context)`、`dismissAndWait(context)` |
| `drainFrames` / `removeOverlayEntry` | 调度空帧让整页离屏纹理到期；移除浮层条目并排水 | `frames`、`entry` |
| `CSurfaceScope` | 声明面板内中性交互 hover 色 | `neutralHoverColor`；静态读取 `CSurfaceScope.maybeOf(context)` |
| `CCenterSplash` | 居中扩散圈按压反馈（自定义可点区域用） | `child`、`onTap`、`splashColor`、`hoverColor`、`customBorder`、`borderRadius` |
| `CRangeBand` / `CRangeBandEdge` | 区间淡底带，端点沿圆弧收边 | `color`、`heightFactor`、`edge`（`none/start/end`）、`cutRadius` |

### 按钮、输入与选择

| 组件 | 说明 | 关键参数 |
| --- | --- | --- |
| `CButton` | 文本式按钮，带波纹 | `label` / `child`、`leading`、`trailing`、`onPressed`（null 为禁用）、`size`（`CButtonSize.sm/md/lg`）、`tone`（`CButtonTone.brand/plain/danger`）、`hoverColor`、`block` |
| `CIconButton` | 纯图标按钮 | `icon`、`onPressed`、`selected`、`size`（`CIconButtonSize.xs/sm/md`）、`tone`、`tooltip`、`iconSize`、`color`、`hoverColor`、`mouseCursor` |
| `CChip` | 可选/可删标签 chip | `label` / `child`、`leading`、`trailing`、`selected`、`onTap`、`backgroundColor`、`selectedBackgroundColor`、`borderRadius`、`padding`、`onDeleted`、`deleteIcon`、`deleteButtonTooltipMessage` |
| `CChipRow` / `CChipRowItem` | 横向滚动单选 chip 行 | `items`、`selectedKey`、`onChanged`、`padding`、`chipPadding`、`chipBackgroundColor`、`chipBorderRadius`、`fadeExtent`、`wholeItemViewport` |
| `CSeg` | 带滑动指示块的分段控件/页签栏，内容超出时横向滚动并自动把选中项滚入视野；`CSeg.fromStrings` 构造字符串项 | `selectedIndex`、`options`（任意 Widget）、`onChanged`、`tabs`、`disabled`、`stretch` |
| `CSwitch` | 异步状态开关，支持拖拽预览与失败回弹；`onChanged` 返回 `FutureOr<bool>` | `value`、`onChanged`、`disabled`（类型 `CSwitchChanged`） |
| `CInput` | 无边框填充输入框，支持前后缀与清除钮 | `controller`、`focusNode`、`initialValue`、`placeholder`、`label`、`prefixIcon`、`trailing`、`clearable`、`clearTooltip`、`onClear`、`mono`、`multiline`、`enabled`、`readOnly`、`errorText`、`minLines`、`maxLines`、`autofocus`、`keyboardType`、`inputFormatters`、`fillColor`、`onTap`、`onChanged`、`onSubmitted` |
| `CTextField` | `TextField` 子类，桌面端右键菜单改为 `CContextMenuPanel` | 沿用 `TextField` 全部参数 |
| `CSelectableText` | `SelectableText` 子类，桌面端选择菜单改为统一风格 | 沿用 `SelectableText` 全部构造（含 `.rich`） |
| `CSelect<T>` / `CSelectOption<T>` | 文本触发下拉选择，带毛玻璃菜单与左侧选中指示；键盘可导航，选当前项不回调 | `value`、`options`、`onChanged`、`placeholder`、`disabled`、`emptyText` |
| `CCheckboxGroup<T>` / `CCheckbox<T>` | 无边框复选钮（可独立使用或成组）；组内状态由 `CCheckboxGroupScope<T>` 提供 | 组：`values`、`onChanged`、`children`、`disabled`、`direction`；项：`checked` / `value`、`onChanged`、`indeterminate`、`disabled`、`label` / `child`、`useGradient`、`shrinkWrap` |
| `CRadioGroup<T>` / `CRadio<T>` | 无边框单选钮（成组管理）；配套 `CRadioGroupScope<T>` 与 `CRadioGroupEntry<T>` 负责组内注册与键盘导航 | 组：`value`、`onChanged`、`children`、`disabled`、`direction`；项：`value`、`groupValue`、`onChanged`、`disabled`、`label` / `child`、`useGradient`、`shrinkWrap` |
| `CSlider` | 单值滑杆，渐变填充、起止刻度、数值气泡（按下/拖拽/悬停圆点显示） | `value`、`onChanged`、`onChangeEnd`、`min`、`max`、`step`、`disabled`、`showStartTick`、`showEndTick`、`formatValue`、`useGradient` |
| `CSwatchRow` | 色板行：色点 + 单行标签 + 可选右侧动作 | `color`、`label`、`active`、`onTap`、`actionBuilder`、`ripple` |

### 日期、月份、时间与取色

| 组件 | 说明 | 关键参数 |
| --- | --- | --- |
| `CDatePicker` | 单日期输入字段 + 日历 popover | `value`、`onChanged`、`placeholder`、`weekdayLabels`、`cancelLabel`、`confirmLabel` |
| `CDateRangePicker` / `CDateRange` | 日期区间输入字段，起止共用一个日历面板 | `value`、`onChanged`、`startPlaceholder`、`endPlaceholder`、`weekdayLabels`、`cancelLabel`、`confirmLabel`、`stretch` |
| `CTimePicker` / `CTime` | 24 小时制时间字段，点开时/分两列滚选；总是有值无清除钮 | `value`、`onChanged`、`cancelLabel`、`confirmLabel`；`CTime(hour, minute)` |
| `CMonthRangePicker` / `CMonthRange` | 月份区间选择字段 | `value`、`onChanged`、`startPlaceholder`、`endPlaceholder`、`cancelLabel`、`confirmLabel`、`firstMonth`、`lastMonth`、`clearable`、`monthLabels` |
| `CMonthPanel` / `CMonthValue` | 单年月份网格面板，可切年；`CMonthValue` 实现 `Comparable` | `year`、`onYearChanged`、`onSelectMonth`、`start`、`end`、`firstMonth`、`lastMonth`、`minYear`、`maxYear`、`monthLabels` |
| `CYearGrid` | 可滚动年份网格 | `year`、`onPickYear`、`minYear`、`maxYear`、`currentYear` |
| `CColorPicker` / `CColorOption` | 色块触发 + 预置色弹层 + 「自定义」入口（展开补充色板，末尾取色键打开取色面板） | `value`、`options`、`onChanged`、`customColor`、`onCustomChanged`、`customLabel`、`customFallback`、`customDialogTitle`、`alignEnd` |
| `CColorPickerPanel` | 嵌入式取色面板：S/V 方块 + 竖向色相条 + 数值输入（HEX、RGB/A、HSL） | `color`、`onChanged`、`showInputs`、`showAlpha` |
| `CColorPickerGeometry` / `CColorPickerRegion` | 取色器几何换算与拖拽命中区域（供面板与测试使用） | `square`、`hueBar` |

日期选择器约定：

- 星期表头默认取 `MaterialLocalizations.narrowWeekdays`；传 `weekdayLabels`（周日开头）可自定义文案。
- 一周起始日跟随 `MaterialLocalizations.firstDayOfWeekIndex`；点选只进草稿，`取消`/`确定`后才应用或丢弃。
- 默认文案均为英文，本地化文案由调用方传入（`weekdayLabels`、`cancelLabel`、`confirmLabel` 等）。
- 取色面板开启 `showAlpha` 时额外展示透明度色带，HEX 按 `#AARRGGBB` 处理；关闭时回传颜色恒为不透明。

### 导航与布局

| 组件 | 说明 | 关键参数 |
| --- | --- | --- |
| `CAppBar` | 紧凑顶栏，实现 `PreferredSizeWidget`，可直接作 `Scaffold.appBar` | `title`、`icon`、`leading`、`showBrandLogo`、`trailing`、`primary` |
| `CSidebar` / `CSidebarItem` | 可折叠侧栏外壳与侧栏项；展开按目标宽度布局、收起跟随动画宽度，折叠时项自动切到收起槽位并挂 `CTooltip` | `collapsed`、`body`、`brand`、`footer`、`expandedWidth`（240）、`collapsedWidth`（64）、`padding`、`backgroundColor`、`bodyScrollable`；项：`collapsed`、`label`、`expanded`、`collapsedChild` |
| `CBottomNav` / `CBottomNavItem` | 移动端悬浮毛玻璃底部导航 | `items`、`selectedIndex`、`onChanged` |
| `CToc` / `CTocItem` | 带两位编号的文本目录导航列表 | `items`、`activeIndex`、`onSelect` |
| `CFold` | 可折叠区块：标题组件/图标 + 可选尾部动作，内容展开/收起；`title` 为 Widget，默认继承折叠头文字样式 | `open`、`onChanged`、`title`、`child`、`icon`、`action`、`caretIcon`、`fill` |

### 浮层、菜单与面板

| 组件 | 说明 | 关键参数 |
| --- | --- | --- |
| `COverlay` | 浮层遮罩与面板宿主：遮罩由 `CScrimBackdrop` 绘制，模糊强度取 `scrimSigma`；未传 `progress` 时按 `motion.overlay` / `motion.ease` 自播进出场，遮罩模糊与面板透明度共用同一插值，传入 `progress` 则由外部进度驱动；`scrim` 关闭后不绘制遮罩，仅保留空白处点击 | `open`、`child`、`onClose`、`useBlur`、`progress`、`scrim` |
| `CDialogPanel` | 弹窗面板本身（不透明渐变底 + 标题/正文/按钮排版），不含遮罩与进出场；高度受限时正文可滚动，按钮行自动换行右对齐 | `title`、`icon`、`message`、`body`、`actions`、`maxWidth`（480）、`minWidth`、`shrinkWrap`、`maxHeight`、`insetPadding`、`padding`、`titleGap`、`bodyGap`、`actionsGap` |
| `CDialog` | 居中弹窗 = `COverlay(dialog)` + `CDialogPanel` 的快捷组合 | `open`、`title`、`message`、`body`、`actions`、`onClose`、`scrim`、`width`（400）、`maxHeight` |
| `CConfirmDialog` | 确认对话框 | `open`、`title`、`message`、`cancelText`、`confirmText`、`danger`、`onCancel`、`onConfirm` |
| `CDrawerPanel` | 抽屉面板本身（不透明渐变底 + 标题/正文/底栏），不含遮罩与进出场 | `title`、`child`、`footer`、`onClose`、`closeTooltip` |
| `CSheet` | 移动端底部面板，顶部握把可拖动关闭；传 `onClose` 才启用手势，松手进度 < 0.5 或向下速度 > 700 px/s 回调 `onClose`，否则回弹 | `open`、`child`、`onClose`、`maxHeightRatio`（0.76）、`maxWidth`、`scrollable`、`useBlur`、`useGradient` |
| `CPopover` / `CPopoverTrigger` | 锚定触发件的毛玻璃弹层；下方空间不足时翻上，外部点击/滚动/Esc 关闭；`hover` 模式移出延时收起 | `triggerBuilder`、`contentBuilder`、`gap`、`minWidth`、`maxWidth`、`maxHeight`、`alignEnd`、`trigger`、`padding`、`color`、`sigma`、`borderRadius` |
| `CTooltip` / `CTooltipPlacement` | 轻量毛玻璃气泡提示；hover/聚焦显示，四方位自动翻转；`overlayResolver` 供不在 `Navigator` `Overlay` 子树内的调用方（如窗口标题栏）指定浮层宿主 | `message` / `rich`、`child`、`placement`、`waitDuration`、`showDuration`（1500ms）、`exitDuration`（100ms）、`disabled`、`overlayResolver` |
| `CContextMenuPanel` / `CMenuEntry` | 毛玻璃上下文菜单；静态 `show(context, ...)` 定位并挂载，`dismissActiveIn(context)` 用于窗口隐藏等场景立即关闭；支持指针角锚定与控件贴靠两种定位、禁用条目与悬浮/点击展开的多级子菜单 | `entries`、`onDismiss`、`minWidth`（150）、`globalPosition` / `anchorRect`、`anchorGap`、`barrierHitTestBehavior`、`onSecondaryTapDown`；条目悬浮图标弹性缩放由 `CMaterialConfig.menuIconHoverAnimation` 控制（默认关闭）；条目：`CMenuEntry.item(label, icon, danger, enabled, onTap, children)` / `CMenuEntry.separator()` |
| `CSelectionMenu` / `CSelectionAction` | 包裹可选文本，选区松手后在其上方浮出毛玻璃操作菜单；空白点击/Esc/选区消失关闭 | `actions`（`label`、`onPressed`、`icon`、`danger`、`selectAll`）、`child` |
| `CPickerDialog` / `CPickerOption` / `CPickerGroup` | 可搜索单选/多选选择弹窗；支持扁平选项与分组折叠、可创建新项、确认异步失败保持打开 | `open`、`title`、`options` / `groups`、`selected`、`multiple`、`searchable`、`creatable`、`onCommit`（`FutureOr<bool>` = 成功） 、`onClose`、`scrim` 及多组文案参数 |
| `CPickerFooter` / `CPickerField` / `CPickerFieldContent` / `CPickerFieldValue` | 选择器的碎件：底部取消/确认行、整体触发壳（底色/波纹/深一档 hover）、字段内容与带图标/空态的值 | 按下方示例组合 |
| `CToastHost` / `CToastController` | 毛玻璃通知堆叠宿主与控制器；默认 2.6s 自动消失（`duration: Duration.zero` 常驻）；同 `key` 新条顶替旧条不叠条；带动作时头部倒计时环、悬停暂停，动作最多 2 个 | 宿主：`controller`、`alignment`、`padding`；控制器：`show(message, type, duration, key, actions)`、`dismiss(id)`、`setPaused(id, paused)`、`finalizeDismiss(id)`、`bindTicker(ticker)`、`unbindTicker(ticker)` |

`CToastController` 支持的语义类型：`CToastType.info` / `ok` / `warn` / `err`。队列中的通知项由 `CToastItem` 描述（`id`、`message`、`type`、`key`、`actions`、`remain`、`seconds`）；尾部动作通过 `CToastAction(label, icon, onTap: (ctx) => ctx.dismiss())` 声明，`ctx` 为 `CToastActionContext`，其 `dismiss()` 用于关闭当前通知。

### 反馈与数据展示

| 组件 | 说明 | 关键参数 |
| --- | --- | --- |
| `CRingProgress` | 紧凑确定型环形进度 | `value`、`size`、`strokeWidth`、`trackColor`、`color`、`animate` |
| `CProgressStatus` | 进度圈状态行，完成后切对勾 | `percent`、`complete`、`size`、`label`、`value`、`doneLabel`、`doneIcon` |
| `CSyncChip` | 同步进度圈 + 计数胶囊按钮 | `done`、`total`、`percent`、`onTap` |
| `CXferBar` | 双层传输进度条，填充区内反色文本 | `value`、`left`、`right`、`error` |
| `CStatusTag` | 图标 + 数量状态徽标 | `count`、`icon` |
| `CSkeleton` | 微光扫过的骨架占位块 | `width`、`height`、`borderRadius`、`circle`、`animated` |
| `CEmpty` | 纯文本空态占位，文字居中 | `text`、`padding`、`textStyle` |
| `CListRow` | 三槽列表行：图标 + 内容 + 动作，可点/可 hover | `child`、`icon`、`action`、`onTap`、`onTapDown`、`hoverable`、`ripple`、`padding` |
| `CRowTile` | 可按压行瓦片，带 hover 与选中底色 | `child`、`onTap`、`onTapDown`、`radius`、`height`、`minHeight`、`padding`、`hoverTint`、`selected`、`selectedTint`、`splashColor`、`animated`、`onHoverChanged` |

## 交互约定

- **点击与波纹**：可点击内容传入 `onTap`/`onPressed` 即启用波纹；未传则禁用。hover 遵循平台默认（桌面端有 hover，移动端无）。
- **异步开关**：`CSwitch.onChanged` 返回 `true` 表示已生效；同步返回 `false`、异步失败或抛异常时开关回退原值并短暂闪错误色。异步期间圆钮内播不确定进度弧；圆钮可拖拽预览，过中点松手等同一次点击取反。
- **滑杆提交**：`CSlider` 的 `onChanged` 为拖动每步回调，`onChangeEnd` 在指针交互结束且值有变化时回调最终值，适合在此落库。
- **文本菜单**：`CTextField` / `CSelectableText` 在桌面端自动把系统菜单换成 `CContextMenuPanel`；`CSelectionMenu` 自行接管包裹内容的选择交互。
- **菜单定位**：`CContextMenuPanel.show` 把全局坐标换算为 `Overlay` 局部坐标；指针锚定时把菜单某个角对齐指针，正向放不下反向、两端都不够选空间更大侧；控件贴靠时对齐右缘、下方不够翻上方。默认 `translucent` 遮罩允许下层继续响应右键直切菜单，传 `opaque` 完全拦截。
- **子菜单与禁用项**：`CMenuEntry.item` 传 `children` 即成为子菜单入口，带右侧箭头，桌面端悬浮展开、点击或触屏轻点展开，子菜单优先开在父面板右侧，空间不足翻到左侧并在视口内限高滚动；子菜单支持多级嵌套。`enabled: false` 的条目置灰且不响应点击/悬浮。
- **底部面板拖拽关闭**：`CSheet` 只有传了 `onClose` 才启用握把拖拽；正文含自滚动区域（列表/编辑器）时传 `scrollable: false` 由正文自行滚动。
- **日期本地化**：选择器本身不内置多语言文案；周表头跟 `MaterialLocalizations`，周起始日跟 `firstDayOfWeekIndex`。
- **toast 生命周期**：同一 `CToastController` 只应由一个 `CToastHost` 挂载；宿主提供 ticker 驱动倒计时，离开 `TickerMode` 会静音。`CToastHost` 默认 `Alignment.bottomCenter`，顶部落点传 `Alignment.topCenter`。
- **离屏纹理排水**：带模糊或透明度动画的界面会留下整页离屏纹理，引擎只在出帧时让其到期。`drainFrames()` 连续调度 8 个空帧促其释放。库内浮层（提示、popover、菜单、底部面板、toast、`COverlay`）在退场后及开合动画结束后自行排水，`CMeshBackground` 在舞台尺寸稳定且帧活动停下后排水；宿主自建的路由弹窗、抽屉在进出场过渡结束后调用 `drainFrames()`，自管的 `OverlayEntry` 用 `removeOverlayEntry(entry)` 移除。
- **不透明面板的阴影不开离屏图层**：`CGlassSurface` 的填充色或渐变完全不透明时，`boxShadow` 直接画在面板下方；半透明面板的阴影仍画在面板之上并抠掉面板范围，只有这种情况会用到面板大小的离屏图层。
- **主题生效**：`CTheme` 的 `ThemeData` 已包含全部扩展；如果调用方自行改写主题，需同时保留 `extensions`（或直接使用 `CTheme.fromConfig`），否则组件会回退默认 token。

## 示例与测试

示例工程位于 `example/`，包含与组件目录对应的独立分区文件：

```bash
cd example
flutter pub get
flutter run -d windows
```

运行组件测试：

```bash
flutter test
```

测试覆盖了上下文菜单定位/关闭、日期与月份/时间选择器、滑块、提示、toast、抽屉、弹窗、侧栏、玻璃预模糊采样、排水调度等关键交互。组件尺寸按 `defaultTargetPlatform` 分触控/桌面两套，写尺寸断言时请按需设定 `debugDefaultTargetPlatformOverride`。

## 项目结构

```text
lib/
  clipshare_ui.dart        # 桶导出全部公开 API
  src/theme/               # 主题 token、ThemeData 构建、配置、作用域与上下文扩展
  src/widgets/             # 组件实现（相关派生类与碎件同文件）
example/                   # 全组件示例应用
test/                      # widget 测试
```

## 许可

详见 [LICENSE](./LICENSE)。
