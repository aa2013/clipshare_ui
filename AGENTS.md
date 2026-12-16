# AGENTS

## 1. 项目概览 / Project Overview

- clipshare_ui：纯 Flutter 设计系统与无业务组件库。<br>clipshare_ui: a pure Flutter design system and business-agnostic component library.
- 目录：桶文件 `lib/clipshare_ui.dart`；主题 token 在 `lib/src/theme`；组件在 `lib/src/widgets`；`example/` 为全组件展示（含中英 l10n）；`test/` 为 widget 测试。<br>Layout: barrel file `lib/clipshare_ui.dart`; theme tokens in `lib/src/theme`; components in `lib/src/widgets`; `example/` showcases all components (with zh/en l10n); `test/` holds widget tests.
- 统一从 `package:material_ui/material_ui.dart` 导入，不从 `flutter/material.dart`。<br>Import uniformly from `package:material_ui/material_ui.dart`, never from `flutter/material.dart`.

## 2. 环境与命令 / Environment & Commands

- 要求 Dart `^3.13.0`、Flutter `>=3.50.3`。<br>Requires Dart `^3.13.0` and Flutter `>=3.50.3`.
- 禁止执行 `dart format`。<br>Do not run `dart format`.

## 3. 开发原则 / Development Principles

- **通用化**：改组件不能只满足当前调用点，要做成可复用能力，避免后续越改越乱。<br>**Generalize**: component changes must not be tailored only to the current call site; build reusable capabilities to avoid future sprawl.
- **token 化**：颜色和尺寸一律走 `AppColors`、`CRadii`、`CSpacings`、`CControlSizes`、`CShadows`、`CMotion`、`CTextTheme`，禁止硬编码。<br>**Use tokens**: colors and sizes must come from `AppColors`, `CRadii`, `CSpacings`, `CControlSizes`, `CShadows`, `CMotion`, `CTextTheme`; no hardcoded values.
- **字体继承**：文本样式必须从 `Theme.textTheme.bodyMedium.copyWith` 这类主题样式派生，禁止直接使用 `DefaultTextStyle` 或 `TextStyle`，否则会覆盖主题字体；固定高度的栏或容器里给 `height: CTextTheme.lhTight`。<br>**Font inheritance**: text styles must derive from theme styles such as `Theme.textTheme.bodyMedium.copyWith`; do not use bare `DefaultTextStyle` or `TextStyle`, which drops the theme font; inside fixed-height bars or containers set `height: CTextTheme.lhTight`.
- **渐隐**：不能渐隐到 `Colors.transparent`，否则会中途闪灰；要用同色 alpha 0 或分层淡出 alpha。<br>**Fading**: never fade to `Colors.transparent` (it flashes grey mid-way); fade to the same color with alpha 0 or fade alpha in layers.
- **材质效果**：毛玻璃和渐变统一受 `CMaterialConfig.useBlur` 和 `useGradient` 控制，关闭时按降级定义回退为实色，单个组件参数可以覆盖。<br>**Material effects**: blur and gradient are governed by `CMaterialConfig.useBlur` and `useGradient`; when disabled they fall back to the documented solid-color alternatives, and individual component parameters may override them.
- **注释**：库内注释必须中英双语；只写长期维护价值的内容，不写变更动机。<br>**Comments**: library comments must be bilingual (Chinese and English); include only long-term maintenance value, no change rationale.
- **代码风格**：使用枚举点调用、顶层函数、链式换行对齐、长链抽变量、`if` 必须块换行、短表达式体保持一行、不随意删除代码、不为单个常量新建文件。<br>**Code style**: use dot-shorthand enums, top-level functions, line-broken aligned method chains, extracted variables for long chains, block bodies for `if` (never single-line), single-line short expression bodies, no arbitrary code deletion, and no standalone files for a single constant.

## 4. 测试规范 / Testing Guidelines

- 断言控件尺寸或宽度时，必须固定平台：`flutter_test` 默认 android，而 `CControlSizes` 会随触控平台和桌面平台变化。<br>Pin the platform when asserting control sizes or widths: `flutter_test` defaults to android, and `CControlSizes` varies between touch and desktop platforms.
- `pumpAndSettle` 不会等待纯定时器结束，因此纯定时器需要显式 `pump`。<br>`pumpAndSettle` does not wait out plain timers; pump explicitly for them.
- `flingFrom` 的位移太小时，松手速度始终为 0，不要用它做小位移 fling 断言。<br>`flingFrom` releases with zero velocity when the distance is too small; do not use it for small-distance fling assertions.
- 测试底线：不得改测试掩盖缺陷，也不得在生产代码里加测试白名单。<br>Testing red lines: never alter tests to hide defects, and never add test-specific allowlists to production code.
- 改动或新增组件时，同步更新 example 分区与 `README.md`、`README_EN.md`；新增组件必须补充到 example。<br>When changing or adding components, update the example sections and both `README.md` and `README_EN.md`; new components must be added to example.

## 5. 仓库与提交规范 / Repository & Commit Guidelines

- 提交基于 `dev` 新建分支。<br>Create a new branch from `dev` for changes.
- 提交信息使用英文。<br>Commit messages must be in English.
- 默认只 `git add` 不提交，用户明确说“提交”才 commit。<br>By default only `git add` without committing; commit only when the user explicitly asks.
- 发版：同步 `pubspec.yaml` 的 version、`CHANGELOG.md`（中英双语）和 README，再运行 `publish.bat`。<br>Releasing: update the version in `pubspec.yaml`, `CHANGELOG.md` (bilingual), and README, then run `publish.bat`.
