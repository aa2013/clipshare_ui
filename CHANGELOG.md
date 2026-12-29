## 1.5.0

* 调整 `CFold.title` 由 `String` 改为 `Widget`：标题默认继承折叠头文字样式，可传入多行或带状态标签的组合内容；单行标题请自行传入带 `maxLines`/`ellipsis` 的 `Text`。

---

* Changed `CFold.title` from `String` to `Widget`: the title inherits the fold header text style by default, so multi-line or status-bearing composite content can be passed in; pass a `Text` with `maxLines`/`ellipsis` for single-line titles.

## 1.4.0

* 新增 `CScrimBackdrop`：按同一进度绘制浮层遮罩的背景模糊与遮罩色；传入已烘焙模糊的 `CBackdropSnapshotData` 时绘制冻结快照，否则回退实时模糊，强度随进度从 0 增长到 `sigma`。
* 调整 `COverlay` 的遮罩改由 `CScrimBackdrop` 绘制：自播进出场时模糊强度与面板透明度共用同一插值，不再用不透明度层包住 `BackdropFilter`；新增 `scrim` 参数，关闭后遮罩交给外层绘制、仅保留空白处点击，`CDialog` 与 `CPickerDialog` 同步提供该参数。
* 移除 `CMaterialConfig.dialogSigma`、`COverlayVariant` 与 `COverlay.variant`：浮层遮罩统一使用 `scrimSigma`，不再按档位取模糊强度。

---

* Added `CScrimBackdrop`: draws an overlay scrim's backdrop blur and tint from one progress. With a blur-baked `CBackdropSnapshotData` it draws the frozen frame; otherwise it falls back to a live blur that grows from 0 to `sigma` with the progress.
* Changed the `COverlay` scrim to be drawn by `CScrimBackdrop`: during its own enter and exit, blur strength and panel opacity share one value instead of wrapping the `BackdropFilter` in an opacity layer. Added a `scrim` parameter that hands the scrim to the host and keeps only blank-area taps; `CDialog` and `CPickerDialog` expose it as well.
* Removed `CMaterialConfig.dialogSigma`, `COverlayVariant`, and `COverlay.variant`: overlay scrims use `scrimSigma` and no longer pick the blur strength per variant.

## 1.3.2

* 新增 `CSeg` 横向滚动：选项超出可用宽度时按自然宽度排布并可横向滚动，初始选中、选中变化与点击条目时自动把条目滚入完整视野；拉伸模式按内容自然宽度分配剩余空间，带内嵌图标的页签不再溢出。
* 新增 `CMaterialConfig.menuIconHoverAnimation`：控制上下文菜单条目悬浮时图标的弹性缩放动画，默认关闭，由应用层按需开启。
* 修复 `CPopover` 打开后父级重建时浮层内容不刷新、沿用旧 `contentBuilder` 数据的问题。
* 修复 `CBackdropSnapshot` 会拦截指针事件、导致下层遮罩无法点击关闭的问题。
* 修复 `CBackdropSnapshot` 未按捕获像素比映射源区域、取整尾边被拉满的问题：`captureBlurred` 返回带捕获像素比的 `CBackdropSnapshotData`，`CBackdropSnapshot` 新增 `pixelRatio` 参数。
* 调整 `CMotion.page` 默认时长由 350ms 缩短为 200ms。

---
* Added horizontal scrolling to `CSeg`: overflowing options keep natural widths and scroll horizontally, and the selected item is revealed on initial layout, selection change, and tap; stretched mode shares leftover space by natural content width so tabs with inline icons no longer overflow.
* Added `CMaterialConfig.menuIconHoverAnimation` to control the opt-in bounce-scale animation of context menu entry icons on hover; disabled by default.
* Fixed open `CPopover` content not refreshing when the parent rebuilds, which kept rendering stale `contentBuilder` data.
* Fixed `CBackdropSnapshot` swallowing pointer events and blocking taps on the barrier beneath it.
* Fixed `CBackdropSnapshot` not mapping the source area by capture pixel ratio, which stretched the rounded trailing edge: `captureBlurred` now returns `CBackdropSnapshotData` with capture pixel ratio and `CBackdropSnapshot` takes a `pixelRatio` parameter.
* Changed the default `CMotion.page` duration from 350ms to 200ms.

## 1.3.1

* 新增 `CTransientOverlay`：登记菜单、弹层、下拉、划词菜单与提示等瞬态浮层，并提供 `needsCleanFrame(context)` / `dismissAndWait(context)`，在捕获背景快照前可立即收起浮层并等待下一帧绘制出干净背景，避免浮层残影被烘焙进快照。
* 优化上下文菜单、`CPopover`、`CSelect`、`CSelectionMenu`、`CTooltip` 的浮层移除流程：接入瞬态浮层登记，支持跳过退场动画立即收起并同步清理登记。

---
* Added `CTransientOverlay`: registers transient overlays such as context menus, popovers, dropdowns, selection menus, and tooltips, and exposes `needsCleanFrame(context)` / `dismissAndWait(context)` so snapshot hosts can dismiss overlays immediately and wait for the next frame to paint a clean backdrop without overlay ghosts.
* Improved overlay removal for the context menu, `CPopover`, `CSelect`, `CSelectionMenu`, and `CTooltip`: they now register as transient overlays and support immediate dismissal without the exit animation while cleaning up their registration.

## 1.3.0

* 新增右键菜单禁用项与多级子菜单：`CMenuEntry.item` 支持 `enabled: false` 置灰且不响应点击与悬浮，或传 `children` 展开子菜单；子菜单支持多级嵌套，桌面端悬浮展开、触屏轻点展开，空间不足时自动换边并限高滚动。
* 新增弹出层关闭后的内存释放：新增 `drainFrames()` / `removeOverlayEntry()`，弹层关闭后补跑几帧，促使引擎释放模糊、透明动画用过的整窗大小临时缓存；提示、菜单、popover、底部面板、toast 等库内弹层已自动处理。
* 新增 `CGlassOpaqueBackdropScope`：用于声明下方是不透明背景，范围内的玻璃卡片跳过实时模糊但保留毛玻璃配色。
* 新增 `CBackdropSnapshotBoundary` / `CBackdropSnapshot`：弹窗打开前可调用 `captureBlurred` 把当前画面截成一张小尺寸模糊图，遮罩直接显示这张图，不再实时模糊整个窗口。
* 优化 `CMeshBackground`：背景预生成图的分辨率改为设备像素的 1/4，整张图的显存占用约降到原来的 1/16。
* 优化不透明面板内的玻璃卡片：背后是不透明底色时实时模糊没有可见效果，现在跳过模糊直接按毛玻璃配色显示，省掉一次整窗大小的临时渲染。
* 优化 `CGlassSurface` 阴影：面板底色完全不透明时阴影直接绘制在面板下方，不再为阴影生成一块面板大小的临时图层。

---
* Added disabled entries and multi-level submenus to the context menu: `CMenuEntry.item` accepts `enabled: false` to gray out an item and ignore clicks and hover, or `children` to open a submenu; submenus support multiple levels, open on hover on desktop or tap on touch devices, and flip sides and scroll when space runs out.
* Added memory release after overlays close: new `drainFrames()` and `removeOverlayEntry()` run a few extra frames after an overlay disappears so the engine frees the full-window temporary caches left by blur and opacity animations; built-in tooltips, menus, popovers, sheets, toasts, and other overlays handle this automatically.
* Added `CGlassOpaqueBackdropScope`: declares that the background below is opaque, so glass cards inside skip live blur while keeping the frosted tint.
* Added `CBackdropSnapshotBoundary` / `CBackdropSnapshot`: before opening an overlay, `captureBlurred` captures the current screen into a small blurred image, and the scrim shows that image directly instead of blurring the whole window live.
* Optimized `CMeshBackground`: background images are now generated at 1/4 of the device resolution, cutting their GPU memory to about 1/16.
* Optimized glass cards inside opaque panels: when the background behind them is opaque, live blur has no visible effect, so they skip blur and keep the frosted tint, saving a full-window temporary render.
* Optimized `CGlassSurface` shadows: for a fully opaque fill, shadows are painted directly beneath the panel without creating a panel-sized temporary layer.

## 1.2.0

* 新增 `CChipRow.wholeItemViewport`：条目溢出时将视口宽度收缩到完整 chip 边界（向下取整），被裁切部分不超过 `fadeExtent` 时保持原宽度。

---
* Added `CChipRow.wholeItemViewport`: shrinks the viewport to a whole-chip boundary when items overflow, rounding down to whole chips; clipping no wider than `fadeExtent` keeps the full width.

## 1.1.1

* 新增 `CIconButtonSize.xs` 紧凑尺寸，`CControlSizes` 增加 `iconButtonXs` / `iconXs`。
* 新增 `CTooltip` 的 `showDuration` / `exitDuration` 参数：触摸长按松手后保留显示，鼠标移出后延迟收起；长按触发仅限触摸类设备。
* 修复 `CTooltip` 长按被取消或浮层未构建时无法收起的问题，并阻止旧浮层的测量重试。
* 修复 `CToastHost` 重建或切换 `CToastController` 后倒计时失效的问题；`CToastController.bindTicker` 改为接收非空 ticker，并新增 `unbindTicker`。
* 修复 `CSeg` 选项高度不一致时指示块与条目错位的问题，拉伸模式统一选项高度。
* 修复 `CDateRangePicker` 在 `stretch` 模式下起止日期未各占一半、分隔符未居中的问题。
---
* Added `CIconButtonSize.xs` compact size and `CControlSizes.iconButtonXs` / `iconXs`.
* Added `CTooltip.showDuration` and `exitDuration`: tooltips linger after touch release and delay dismissal after mouse exit; long-press triggering is limited to touch-like devices.
* Fixed `CTooltip` not hiding when a long press is cancelled or when its overlay entry is unbuilt, and stopped stale measuring retries from an old entry.
* Fixed toast countdown breaking after `CToastHost` remounts or swaps controllers; `CToastController.bindTicker` now takes a non-null ticker and `unbindTicker` was added.
* Fixed `CSeg` indicator misalignment with mixed-height options; stretched mode now equalizes option heights.
* Fixed `CDateRangePicker` stretched mode so endpoints split the width evenly and the separator is centered.

## 1.1.0

* 首个正式发布版本：ClipShare 全套 UI 组件与主题系统。
* 基础控件：按钮、图标按钮、输入框、下拉选择、复选/单选、开关、分段控件、滑块。
* 信息展示：卡片、骨架屏、空状态、徽标/状态标签、进度条与进度环、气泡提示、浮层。
* 弹层类：右键菜单、划词菜单、抽屉、底部面板、弹窗面板、确认弹窗、选择器弹窗。
* 选择器：日期/日期区间/年月/时间/取色器。
* 导航与布局：顶栏、底部导航、侧栏、折叠面板、TOC。
* 反馈：toast 宿主、传输状态条、同步标签。
* 主题系统：主题配置、mesh 背景、玻璃表面与毛玻璃效果、渐变/模糊全局开关、语义色板与间距/圆角/动效 token。
---
* First official release: the full ClipShare UI component set and theme system.
* Basic controls: buttons, icon buttons, inputs, select, checkbox/radio, switch, segmented control, slider.
* Display: card, skeleton, empty state, status tags, progress bar/ring, tooltip, popover.
* Overlays: context menu, selection menu, drawer, bottom sheet, dialog panel, confirm dialog, picker dialog.
* Pickers: date, date range, month, time and color pickers.
* Navigation and layout: app bar, bottom nav, sidebar, fold, TOC.
* Feedback: toast host, transfer status bar, sync chip.
* Theming: theme config, mesh background, glass surfaces with blur effects, gradient/blur toggles, semantic colors and spacing/radius/motion tokens.
