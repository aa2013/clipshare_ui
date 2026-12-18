// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get libraryTitle => 'Component Library';

  @override
  String get libraryDesc =>
      'All components are live interactions (ripples / sliding indicators / 300 ms overlays / async progress are real behavior, not screenshots).';

  @override
  String get toggleGradient => 'Gradient';

  @override
  String get toggleGlass => 'Glass';

  @override
  String get toggleLight => 'Light';

  @override
  String get toggleDark => 'Dark';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonPin => 'Pin';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonExport => 'Export as';

  @override
  String get commonExportJson => 'Export as JSON';

  @override
  String get commonExportText => 'Export as Text';

  @override
  String get commonDisabledAction => 'Unavailable action';

  @override
  String get commonSelectAll => 'Select All';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonAll => 'All';

  @override
  String get commonOnline => 'Online';

  @override
  String get commonOffline => 'Offline';

  @override
  String get commonText => 'Text';

  @override
  String get commonImage => 'Images';

  @override
  String get commonFile => 'File';

  @override
  String get commonSms => 'SMS';

  @override
  String get commonHistory => 'History';

  @override
  String get commonDevices => 'Devices';

  @override
  String get commonRules => 'Rules';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonTransfer => 'Transfer';

  @override
  String get commonWork => 'Work';

  @override
  String get commonLink => 'Links';

  @override
  String get commonFavorite => 'Favorites';

  @override
  String commonCurrent(String value) {
    return 'Current: $value';
  }

  @override
  String commonCurrentCategory(String category) {
    return 'Category: $category';
  }

  @override
  String commonCurrentSelection(String label) {
    return 'Selected: $label';
  }

  @override
  String get toastOpened => 'Opened';

  @override
  String get toastCopied => 'Copied to clipboard';

  @override
  String get toastPinned => 'Pinned';

  @override
  String get toastDeleted => 'Deleted';

  @override
  String get deviceWorkstation => 'Workstation Host';

  @override
  String get deviceKiteMacbook => 'Kite\'s MacBook';

  @override
  String get deviceOldPadUnpaired => 'Old pad (unpaired)';

  @override
  String get deviceRelaySync => 'Relay sync';

  @override
  String get buttonsTitle => 'Buttons';

  @override
  String get buttonsDesc =>
      'Three sizes (L36 / M32 default / S28) · tones: brand / plain / danger · text-style rounded buttons with press ripples';

  @override
  String get buttonsPrimary => 'Primary';

  @override
  String get buttonsPlain => 'Plain';

  @override
  String get buttonsDanger => 'Delete';

  @override
  String get buttonsDisabled => 'Disabled';

  @override
  String get buttonsCaptionLarge => 'Large · 36';

  @override
  String get buttonsCaptionMedium => 'Medium · 32 (default)';

  @override
  String get buttonsCaptionSmall => 'Small · 28';

  @override
  String get buttonsCaptionIcons => 'Icon buttons · 32 / 28';

  @override
  String get buttonsNewRule => 'New Rule';

  @override
  String get buttonsResync => 'Sync Again';

  @override
  String get buttonsMore => 'More';

  @override
  String get buttonsPinned => 'Pinned';

  @override
  String get cardTitle => 'Card';

  @override
  String get cardDesc =>
      'Unified 8 px corners and 12 px content padding; one component offers solid and glass materials with built-in ripples and tap / long-press / right-click events';

  @override
  String get cardSolid => 'Solid';

  @override
  String get cardGlass => 'Glass';

  @override
  String get cardSampleBody =>
      'The card owns surface, corners, padding and ripple; hover / selection stays page-composed.';

  @override
  String get cardInteractiveTitle => 'Interactive Card';

  @override
  String get cardInteractiveBody =>
      'Tap, long-press (0.5 s) and right-click fire separate events; the ripple spreads on pointer down';

  @override
  String get cardTap => 'Tap';

  @override
  String get cardLongPress => 'Long press';

  @override
  String get cardChipRadius => '--r · 8 px radius';

  @override
  String get cardChipContent => 'Content card 12 px';

  @override
  String get cardChipCompact => 'Compact card 8 px';

  @override
  String get cardChipGrouped => 'Grouped list card 0';

  @override
  String get cardChipGap => 'Card gap 12 px';

  @override
  String get chipsTitle => 'Chips and Segments';

  @override
  String get chipsDesc =>
      'Chips can be selectable or static; the segmented controls and tabs below share a 350 ms sliding indicator';

  @override
  String get chipsAllCount => 'All 128';

  @override
  String get chipsTextCount => 'Text 86';

  @override
  String get chipsImageCount => 'Images 24';

  @override
  String get chipsFileCount => 'Files 12';

  @override
  String get chipsSmsCount => 'SMS 6';

  @override
  String get chipsTagLink => '#link';

  @override
  String get chipsTagWork => '#work';

  @override
  String get chipsSegAll => 'All';

  @override
  String get chipsSegOnline => 'Online';

  @override
  String get chipsSegOffline => 'Offline';

  @override
  String get chipsTabHistory => 'History';

  @override
  String get chipsTabRecv => 'Received';

  @override
  String get chipsTabSent => 'Sent';

  @override
  String get inputsTitle => 'Inputs and Switches';

  @override
  String get inputsDesc =>
      'The input focus ring grows 0 → 1.5 px over 250 ms; switches use a large round knob that shows an indeterminate arc while async';

  @override
  String get inputsSearchHint => 'Search clipboard…';

  @override
  String get inputsRuleName => 'Rule name';

  @override
  String get inputsRuleValue => 'Extract links and tag them';

  @override
  String get inputsAutoSync => 'Auto sync';

  @override
  String get inputsRegex => 'Match rule (regex)';

  @override
  String get inputsCloudBackup => 'Cloud backup (5 s async)';

  @override
  String get inputsExpChannel => 'Experimental channel (failure demo)';

  @override
  String get inputsSwitchDesc =>
      'The knob can be dragged across: crossing the midpoint previews the target color and triggers only on release past it (like a tap); dragging back cancels. Async switches glide into place and show a progress arc, rebounding only on failure.';

  @override
  String get choiceTitle => 'Radio and Checkboxes';

  @override
  String get choiceDesc =>
      'Selection controls: unchecked uses a light gray solid fill; checked uses a 135° brand gradient (light blue → light violet, shared with the logo / slider) with white glyphs and no border; tick and dot transitions bounce; checkboxes also support an indeterminate state for select-all syncing';

  @override
  String get choiceTriggerCaption => 'Trigger timing (radio group)';

  @override
  String get choiceAfterCopy => 'After copy';

  @override
  String get choiceNotify => 'On new notification';

  @override
  String get choiceManual => 'Manual trigger';

  @override
  String get choiceDisabledOption => 'Disabled (option disabled)';

  @override
  String get choiceContentCaption => 'Content types (checkbox group)';

  @override
  String get choiceSelectAll => 'Select All';

  @override
  String get choiceDefaultChecked => 'Checked by default';

  @override
  String get choiceDisabledUnchecked => 'Disabled · unchecked';

  @override
  String get choiceDisabledChecked => 'Disabled · checked';

  @override
  String get choiceIndeterminate => 'Indeterminate';

  @override
  String get choiceNote =>
      'Arrow keys move within a radio group; unchecking only reverses the transition—the bounce belongs to checking.';

  @override
  String get sliderTitle => 'Sliders';

  @override
  String get sliderDesc =>
      'Single-value sliders: start and end ticks hug both rail ends, progress and knob stay in sync; hovering, pressing or dragging fades a value bubble above the knob';

  @override
  String get sliderVolume => 'Volume';

  @override
  String get sliderTemp => 'Temperature';

  @override
  String get sliderDisabled => 'Disabled';

  @override
  String get sliderNoTicks => 'No ticks';

  @override
  String get sliderNote =>
      'A value bubble appears on hover, press or drag; arrow keys step, Home / End jump to the ends; start and end ticks can be hidden separately.';

  @override
  String get selectTitle => 'Select';

  @override
  String get selectDesc =>
      'Single select: lightweight text trigger + glass panel; fades in over 250 ms and flips at window edges; supports keyboard, disabled options and empty state on both wide and compact screens';

  @override
  String get selectCategoryLabel => 'Select';

  @override
  String get selectChooseCategory => 'Choose a category';

  @override
  String get selectAllContent => 'All content';

  @override
  String get selectAllStatus => 'All status';

  @override
  String get selectSynced => 'Synced';

  @override
  String get selectPending => 'Pending';

  @override
  String get selectFailed => 'Failed';

  @override
  String get selectSourceDeviceDisabled => 'Source device (disabled)';

  @override
  String get selectAllDevices => 'All devices';

  @override
  String get selectNoOptions => 'No options';

  @override
  String get selectLongList => 'Long list';

  @override
  String selectOption(String n) {
    return 'Option $n';
  }

  @override
  String get selectChooseDevice => 'Choose a device';

  @override
  String get selectSyncStatus => 'Sync status';

  @override
  String get selectNote =>
      'While open, arrow keys move the highlight, Enter commits and Esc closes; scrolling or tapping outside closes it, and long lists scroll inside.';

  @override
  String get dateTitle => 'Date Range';

  @override
  String get dateDesc =>
      'The whole field is one trigger with start and end inline and a shared single-month popover: pick both in one panel, flip months to cross months; picks stay in a draft until Confirm, while Cancel / Esc / outside click discard it';

  @override
  String get dateRangeCaption => 'Range';

  @override
  String get dateStartPlaceholder => 'Start date';

  @override
  String get dateEndPlaceholder => 'End date';

  @override
  String get dateWeekdaySun => 'Su';

  @override
  String get dateWeekdayMon => 'Mo';

  @override
  String get dateWeekdayTue => 'Tu';

  @override
  String get dateWeekdayWed => 'We';

  @override
  String get dateWeekdayThu => 'Th';

  @override
  String get dateWeekdayFri => 'Fr';

  @override
  String get dateWeekdaySat => 'Sa';

  @override
  String get dateSingleCaption => 'Single date';

  @override
  String get dateChooseDate => 'Choose a date';

  @override
  String dateCurrentRange(String start, String end) {
    return 'Current: $start → $end';
  }

  @override
  String get dateNote =>
      'Today uses a soft brand circle; range days use a continuous soft fill and endpoints solid circles; the year view covers 1970–2100 only; picks stay draft until Confirm.';

  @override
  String get monthTitle => 'Month Range';

  @override
  String get monthDesc =>
      'The whole field is one trigger with start and end inline and a shared single-year popover: pick both in one panel, flip years to cross years; picks stay in a draft until Confirm, while Cancel / Esc / outside click discard it';

  @override
  String get monthRangeCaption => 'Range';

  @override
  String get monthStartPlaceholder => 'Start month';

  @override
  String get monthEndPlaceholder => 'End month';

  @override
  String get monthLabel1 => 'Jan';

  @override
  String get monthLabel2 => 'Feb';

  @override
  String get monthLabel3 => 'Mar';

  @override
  String get monthLabel4 => 'Apr';

  @override
  String get monthLabel5 => 'May';

  @override
  String get monthLabel6 => 'Jun';

  @override
  String get monthLabel7 => 'Jul';

  @override
  String get monthLabel8 => 'Aug';

  @override
  String get monthLabel9 => 'Sep';

  @override
  String get monthLabel10 => 'Oct';

  @override
  String get monthLabel11 => 'Nov';

  @override
  String get monthLabel12 => 'Dec';

  @override
  String monthCurrentRange(String start, String end) {
    return 'Current: $start → $end';
  }

  @override
  String get monthNote =>
      'The current month uses a soft brand circle; range months use a continuous soft fill and endpoints solid circles; the year view covers 1970–2100 only; picks stay draft until Confirm.';

  @override
  String get popoverTitle => 'Popover';

  @override
  String get popoverDesc =>
      'Lightweight popover: tapping the trigger opens a glass panel; supports start / end alignment and auto-flips when space is tight; closes on outside tap, Esc or scroll';

  @override
  String get popoverStartAlign => 'Start-aligned';

  @override
  String get popoverEndAlign => 'End-aligned';

  @override
  String get colorTitle => 'Color Swatch';

  @override
  String get colorDesc =>
      'A swatch trigger opens preset colors + a custom entry; custom expands into extra swatches, and the picker key at the end opens the full picker (saturation / value square + vertical hue bar + HEX / RGB / HSL). Picking reports instantly; outside tap, Esc or scroll dismisses.';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBrand => 'Brand';

  @override
  String get colorCustom => 'Custom';

  @override
  String get colorWork => 'Work';

  @override
  String get colorInlineCaption => 'Inline trigger';

  @override
  String get colorEdgeCaption => 'Right-edge trigger';

  @override
  String get colorNote =>
      'Both triggers share one selected value: changing either syncs the other immediately; a custom color takes precedence over presets; the picker key is not limited to the extra swatches and accepts a 6-digit hex value for exact picking.';

  @override
  String get contextMenuTitle => 'Context Menu';

  @override
  String get contextMenuDesc =>
      'Right-click a list row to open the menu: icon items, submenu with hover/tap expansion, disabled item, separator and danger action; click blank area or press Esc to close';

  @override
  String get contextMenuRowTitle => 'Right-click in this area';

  @override
  String get contextMenuRowSub => 'The menu appears at the pointer position';

  @override
  String get contextMenuNote =>
      'Hover or tap the Export as item to expand its submenu; disabled entries are dimmed and ignore input.';

  @override
  String get deviceTitle => 'Device Status and Popover';

  @override
  String get deviceDesc =>
      'Online count tag (8 px radius rim) + tap to open the device list popover; the count and spacing collapse when there are no devices';

  @override
  String get deviceOnlineTitle => 'Online Devices';

  @override
  String get deviceManage => 'Manage Devices';

  @override
  String get toastOpenedPage => 'Opened the corresponding page';

  @override
  String get deviceNone => 'No Devices';

  @override
  String get deviceMany => 'Multiple Digits';

  @override
  String get mobileNavTitle => 'Mobile Navigation';

  @override
  String get mobileNavDesc =>
      'Floating glass navigation at the bottom of compact screens: sliding selection pill (350 ms), icon + label; see the layout section for the full compact shell usage';

  @override
  String get progressTitle => 'Progress Status';

  @override
  String get progressDesc =>
      'Ring progress readout: while running it shows the ring + label + value, then swaps to a check + completion text; the compact top-bar sync pill is its capsule shell, and sidebar sync and file transfer share the same content widget';

  @override
  String get progressChipCaption => 'Sync pill (compact top bar)';

  @override
  String get progressChipDemo =>
      'Demo: tapping the compact top-bar pill opens the sync progress panel';

  @override
  String get progressInlineCaption => 'Inline status 14 px';

  @override
  String get progressSyncing => 'Syncing';

  @override
  String get progressSyncDone => 'Sync Complete';

  @override
  String get progressDeviceRowCaption => 'Device row 16 px';

  @override
  String get progressFileCaption => 'File transfer readout';

  @override
  String get progressFileTransfer => 'Transferring Files';

  @override
  String get progressTransferDone => 'Transfer Complete';

  @override
  String get rowsTitle => 'List Rows and States';

  @override
  String get rowsDesc =>
      'Rows support right-click (see the page menu), inline copy, skeleton rows, swatch rows, brand icons and avatars, and an empty state';

  @override
  String get rowsMeetingTitle => 'Meeting notes: review next Wednesday…';

  @override
  String get rowsWechatMeta => 'WeChat · Pixel 9 · 3 minutes ago';

  @override
  String get rowsChromeMeta => 'Chrome · MacBook · 12 minutes ago';

  @override
  String get rowsAvatarInitial => 'B';

  @override
  String get rowsEmptyTitle => 'No Matching Results';

  @override
  String get rowsEmptySub => 'Try another keyword or clear the filters';

  @override
  String get selectionMenuTitle => 'Text Selection Menu';

  @override
  String get selectionMenuDesc =>
      'Releasing the pointer on selected text floats a menu above the selection: glass menu bar with icon + text in a row; tap blank space, press Esc or collapse the selection to close';

  @override
  String get selectionWordSeg => 'Segment Words';

  @override
  String get selectionShare => 'Share';

  @override
  String get toastWordSegDemo => 'Word segmentation triggered (demo)';

  @override
  String get toastShareDemo => 'Share triggered (demo)';

  @override
  String get selectionSampleText =>
      'Try selecting any part of this text: ClipShare listens to every copy and syncs text, images and files to all devices under the same account; transfers use Diffie–Hellman key exchange and AES encryption, so the relay server only sees ciphertext.';

  @override
  String get selectionNote =>
      'Selection highlight uses global ::selection (brand-soft); handles and magnifier are native selection UI that the web cannot paint, implemented on the Flutter side with TextSelectionControls.';

  @override
  String get sidebarTitle => 'Sidebar';

  @override
  String get sidebarDesc =>
      'Collapsible side-bar shell: it only owns the 240 ↔ 64 width transition and state broadcast; each item defines collapsed / expanded slot UIs, and collapsed hover floats a glass tooltip on the right';

  @override
  String get sidebarColapseTooltip => 'Collapsible Sidebar';

  @override
  String get sidebarColapsedCaption => 'Collapsed';

  @override
  String get sidebarExpandedCaption => 'Expanded';

  @override
  String get skeletonTitle => 'Skeleton';

  @override
  String get skeletonDesc =>
      'Loading placeholders: width / height, corners and circle controlled by props; any outline can be overridden via class / style';

  @override
  String get skeletonBasic => 'Basic Shapes';

  @override
  String get skeletonShapeCircle => 'Circle';

  @override
  String get skeletonShapeRounded => 'Rounded Square';

  @override
  String get skeletonShapeCapsule => 'Capsule';

  @override
  String get skeletonCustomOutline => 'Custom Outline';

  @override
  String get skeletonNote =>
      'Width / height, asymmetric corners and clip-path are all defined by class; the sweep follows the cropped outline automatically';

  @override
  String get skeletonCombo => 'Combo Skeleton';

  @override
  String get toastTitle => 'Toast';

  @override
  String get toastDesc =>
      'A glass capsule above content, auto-dismisses in 2.6 s; success / error / warn / info share one shape, positioned by the host (bottom default / top). Actionable toast: a countdown ring at the head (seconds inside, pauses on hover) and an undo-like action at the tail that works until the countdown hits zero';

  @override
  String get toastPositionCaption => 'Position';

  @override
  String get toastBottom => 'Bottom';

  @override
  String get toastTop => 'Top';

  @override
  String get toastSuccess => 'Success';

  @override
  String get toastFailure => 'Failure';

  @override
  String get toastWarn => 'Warn';

  @override
  String get toastInfo => 'Info';

  @override
  String get toastUndoBar => 'Undo Bar';

  @override
  String get toastSynced => 'Synced to 3 devices';

  @override
  String get toastSyncFail => 'Sync failed; check your network';

  @override
  String get toastStorageLow => 'Only 8% storage left';

  @override
  String get toastCopid => 'Copied to clipboard';

  @override
  String get toastDeletedRows => 'Deleted 3 records';

  @override
  String get toastUndo => 'Undo';

  @override
  String get tooltipTitle => 'Tooltip';

  @override
  String get tooltipDesc =>
      'Shows on hover / touch long press; content is read-only (pointer-events: none); lingers briefly after release or exit; supports above, below, left and right with auto-flip, on a glass backdrop';

  @override
  String get tooltipAbove => 'Tooltip Above';

  @override
  String get tooltipRight => 'Tooltip Right';

  @override
  String get tooltipBelow => 'Tooltip Below';

  @override
  String get tooltipLeft => 'Tooltip Left';

  @override
  String get tooltipGlass => 'Glass Tooltip';

  @override
  String get tooltipSlotDesc =>
      'Supports custom slot content, but receives no interaction';

  @override
  String get tooltipRich => 'Rich Content';

  @override
  String get xferTitle => 'Transfer Progress';

  @override
  String get xferDesc =>
      'Animated dual-layer progress bar: the brand fill clips inverted text with clip-path, both layers aligned';

  @override
  String get xferFileA => 'Quarterly Report.pptx';

  @override
  String get xferFromKite => 'From Kite\'s MacBook';

  @override
  String get xferFromWorkstation => 'From Workstation Host';

  @override
  String xferRemainSeconds(String seconds) {
    return '${seconds}s left';
  }

  @override
  String get xferFileB => 'Assets-Icons.zip';

  @override
  String get choiceIndependentCaption => 'Standalone Checkbox States';

  @override
  String get foldTitle => 'Collapsible Panel';

  @override
  String get foldDesc =>
      'The whole header row is tappable with an optional trailing action; the content height transitions with grid 0fr ↔ 1fr, and a 90° arrow rotation marks the expanded state; ripples match the rest of the library';

  @override
  String get foldQuickBar => 'Quick Bar';

  @override
  String get foldManageQuickBar => 'Manage Quick Bar';

  @override
  String get foldFilters => 'Filters';

  @override
  String get foldTimeRange => 'Time Range';

  @override
  String get foldLast7Days => 'Last 7 Days';

  @override
  String get foldSourceDevice => 'Source Device';

  @override
  String get foldOnline3 => '3 Online';

  @override
  String get foldTags => 'Tags';

  @override
  String get foldWorkLink => 'Work · Links';
}
