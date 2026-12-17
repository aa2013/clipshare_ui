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
