import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Component Library'**
  String get libraryTitle;

  /// No description provided for @libraryDesc.
  ///
  /// In en, this message translates to:
  /// **'All components are live interactions (ripples / sliding indicators / 300 ms overlays / async progress are real behavior, not screenshots).'**
  String get libraryDesc;

  /// No description provided for @toggleGradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get toggleGradient;

  /// No description provided for @toggleGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get toggleGlass;

  /// No description provided for @toggleLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get toggleLight;

  /// No description provided for @toggleDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get toggleDark;

  /// No description provided for @commonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commonOpen;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get commonPin;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonExport.
  ///
  /// In en, this message translates to:
  /// **'Export as'**
  String get commonExport;

  /// No description provided for @commonExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export as JSON'**
  String get commonExportJson;

  /// No description provided for @commonExportText.
  ///
  /// In en, this message translates to:
  /// **'Export as Text'**
  String get commonExportText;

  /// No description provided for @commonDisabledAction.
  ///
  /// In en, this message translates to:
  /// **'Unavailable action'**
  String get commonDisabledAction;

  /// No description provided for @commonSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get commonSelectAll;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get commonOnline;

  /// No description provided for @commonOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get commonOffline;

  /// No description provided for @commonText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get commonText;

  /// No description provided for @commonImage.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get commonImage;

  /// No description provided for @commonFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get commonFile;

  /// No description provided for @commonSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get commonSms;

  /// No description provided for @commonHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get commonHistory;

  /// No description provided for @commonDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get commonDevices;

  /// No description provided for @commonRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get commonRules;

  /// No description provided for @commonSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No description provided for @commonTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get commonTransfer;

  /// No description provided for @commonWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get commonWork;

  /// No description provided for @commonLink.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get commonLink;

  /// No description provided for @commonFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get commonFavorite;

  /// No description provided for @commonCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: {value}'**
  String commonCurrent(String value);

  /// No description provided for @commonCurrentCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String commonCurrentCategory(String category);

  /// No description provided for @commonCurrentSelection.
  ///
  /// In en, this message translates to:
  /// **'Selected: {label}'**
  String commonCurrentSelection(String label);

  /// No description provided for @toastOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get toastOpened;

  /// No description provided for @toastCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get toastCopied;

  /// No description provided for @toastPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get toastPinned;

  /// No description provided for @toastDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get toastDeleted;

  /// No description provided for @deviceWorkstation.
  ///
  /// In en, this message translates to:
  /// **'Workstation Host'**
  String get deviceWorkstation;

  /// No description provided for @deviceKiteMacbook.
  ///
  /// In en, this message translates to:
  /// **'Kite\'\'s MacBook'**
  String get deviceKiteMacbook;

  /// No description provided for @deviceOldPadUnpaired.
  ///
  /// In en, this message translates to:
  /// **'Old pad (unpaired)'**
  String get deviceOldPadUnpaired;

  /// No description provided for @deviceRelaySync.
  ///
  /// In en, this message translates to:
  /// **'Relay sync'**
  String get deviceRelaySync;

  /// No description provided for @buttonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get buttonsTitle;

  /// No description provided for @buttonsDesc.
  ///
  /// In en, this message translates to:
  /// **'Three sizes (L36 / M32 default / S28) · tones: brand / plain / danger · text-style rounded buttons with press ripples'**
  String get buttonsDesc;

  /// No description provided for @buttonsPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get buttonsPrimary;

  /// No description provided for @buttonsPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get buttonsPlain;

  /// No description provided for @buttonsDanger.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get buttonsDanger;

  /// No description provided for @buttonsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get buttonsDisabled;

  /// No description provided for @buttonsCaptionLarge.
  ///
  /// In en, this message translates to:
  /// **'Large · 36'**
  String get buttonsCaptionLarge;

  /// No description provided for @buttonsCaptionMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium · 32 (default)'**
  String get buttonsCaptionMedium;

  /// No description provided for @buttonsCaptionSmall.
  ///
  /// In en, this message translates to:
  /// **'Small · 28'**
  String get buttonsCaptionSmall;

  /// No description provided for @buttonsCaptionIcons.
  ///
  /// In en, this message translates to:
  /// **'Icon buttons · 32 / 28'**
  String get buttonsCaptionIcons;

  /// No description provided for @buttonsNewRule.
  ///
  /// In en, this message translates to:
  /// **'New Rule'**
  String get buttonsNewRule;

  /// No description provided for @buttonsResync.
  ///
  /// In en, this message translates to:
  /// **'Sync Again'**
  String get buttonsResync;

  /// No description provided for @buttonsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get buttonsMore;

  /// No description provided for @buttonsPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get buttonsPinned;

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get cardTitle;

  /// No description provided for @cardDesc.
  ///
  /// In en, this message translates to:
  /// **'Unified 8 px corners and 12 px content padding; one component offers solid and glass materials with built-in ripples and tap / long-press / right-click events'**
  String get cardDesc;

  /// No description provided for @cardSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get cardSolid;

  /// No description provided for @cardGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get cardGlass;

  /// No description provided for @cardSampleBody.
  ///
  /// In en, this message translates to:
  /// **'The card owns surface, corners, padding and ripple; hover / selection stays page-composed.'**
  String get cardSampleBody;

  /// No description provided for @cardInteractiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive Card'**
  String get cardInteractiveTitle;

  /// No description provided for @cardInteractiveBody.
  ///
  /// In en, this message translates to:
  /// **'Tap, long-press (0.5 s) and right-click fire separate events; the ripple spreads on pointer down'**
  String get cardInteractiveBody;

  /// No description provided for @cardTap.
  ///
  /// In en, this message translates to:
  /// **'Tap'**
  String get cardTap;

  /// No description provided for @cardLongPress.
  ///
  /// In en, this message translates to:
  /// **'Long press'**
  String get cardLongPress;

  /// No description provided for @cardChipRadius.
  ///
  /// In en, this message translates to:
  /// **'--r · 8 px radius'**
  String get cardChipRadius;

  /// No description provided for @cardChipContent.
  ///
  /// In en, this message translates to:
  /// **'Content card 12 px'**
  String get cardChipContent;

  /// No description provided for @cardChipCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact card 8 px'**
  String get cardChipCompact;

  /// No description provided for @cardChipGrouped.
  ///
  /// In en, this message translates to:
  /// **'Grouped list card 0'**
  String get cardChipGrouped;

  /// No description provided for @cardChipGap.
  ///
  /// In en, this message translates to:
  /// **'Card gap 12 px'**
  String get cardChipGap;

  /// No description provided for @chipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chips and Segments'**
  String get chipsTitle;

  /// No description provided for @chipsDesc.
  ///
  /// In en, this message translates to:
  /// **'Chips can be selectable or static; the segmented controls and tabs below share a 350 ms sliding indicator'**
  String get chipsDesc;

  /// No description provided for @chipsAllCount.
  ///
  /// In en, this message translates to:
  /// **'All 128'**
  String get chipsAllCount;

  /// No description provided for @chipsTextCount.
  ///
  /// In en, this message translates to:
  /// **'Text 86'**
  String get chipsTextCount;

  /// No description provided for @chipsImageCount.
  ///
  /// In en, this message translates to:
  /// **'Images 24'**
  String get chipsImageCount;

  /// No description provided for @chipsFileCount.
  ///
  /// In en, this message translates to:
  /// **'Files 12'**
  String get chipsFileCount;

  /// No description provided for @chipsSmsCount.
  ///
  /// In en, this message translates to:
  /// **'SMS 6'**
  String get chipsSmsCount;

  /// No description provided for @chipsTagLink.
  ///
  /// In en, this message translates to:
  /// **'#link'**
  String get chipsTagLink;

  /// No description provided for @chipsTagWork.
  ///
  /// In en, this message translates to:
  /// **'#work'**
  String get chipsTagWork;

  /// No description provided for @chipsSegAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chipsSegAll;

  /// No description provided for @chipsSegOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get chipsSegOnline;

  /// No description provided for @chipsSegOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get chipsSegOffline;

  /// No description provided for @chipsTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get chipsTabHistory;

  /// No description provided for @chipsTabRecv.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get chipsTabRecv;

  /// No description provided for @chipsTabSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chipsTabSent;

  /// No description provided for @inputsTitle.
  ///
  /// In en, this message translates to:
  /// **'Inputs and Switches'**
  String get inputsTitle;

  /// No description provided for @inputsDesc.
  ///
  /// In en, this message translates to:
  /// **'The input focus ring grows 0 → 1.5 px over 250 ms; switches use a large round knob that shows an indeterminate arc while async'**
  String get inputsDesc;

  /// No description provided for @inputsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search clipboard…'**
  String get inputsSearchHint;

  /// No description provided for @inputsRuleName.
  ///
  /// In en, this message translates to:
  /// **'Rule name'**
  String get inputsRuleName;

  /// No description provided for @inputsRuleValue.
  ///
  /// In en, this message translates to:
  /// **'Extract links and tag them'**
  String get inputsRuleValue;

  /// No description provided for @inputsAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto sync'**
  String get inputsAutoSync;

  /// No description provided for @inputsRegex.
  ///
  /// In en, this message translates to:
  /// **'Match rule (regex)'**
  String get inputsRegex;

  /// No description provided for @inputsCloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup (5 s async)'**
  String get inputsCloudBackup;

  /// No description provided for @inputsExpChannel.
  ///
  /// In en, this message translates to:
  /// **'Experimental channel (failure demo)'**
  String get inputsExpChannel;

  /// No description provided for @inputsSwitchDesc.
  ///
  /// In en, this message translates to:
  /// **'The knob can be dragged across: crossing the midpoint previews the target color and triggers only on release past it (like a tap); dragging back cancels. Async switches glide into place and show a progress arc, rebounding only on failure.'**
  String get inputsSwitchDesc;

  /// No description provided for @choiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio and Checkboxes'**
  String get choiceTitle;

  /// No description provided for @choiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Selection controls: unchecked uses a light gray solid fill; checked uses a 135° brand gradient (light blue → light violet, shared with the logo / slider) with white glyphs and no border; tick and dot transitions bounce; checkboxes also support an indeterminate state for select-all syncing'**
  String get choiceDesc;

  /// No description provided for @choiceTriggerCaption.
  ///
  /// In en, this message translates to:
  /// **'Trigger timing (radio group)'**
  String get choiceTriggerCaption;

  /// No description provided for @choiceAfterCopy.
  ///
  /// In en, this message translates to:
  /// **'After copy'**
  String get choiceAfterCopy;

  /// No description provided for @choiceNotify.
  ///
  /// In en, this message translates to:
  /// **'On new notification'**
  String get choiceNotify;

  /// No description provided for @choiceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual trigger'**
  String get choiceManual;

  /// No description provided for @choiceDisabledOption.
  ///
  /// In en, this message translates to:
  /// **'Disabled (option disabled)'**
  String get choiceDisabledOption;

  /// No description provided for @choiceContentCaption.
  ///
  /// In en, this message translates to:
  /// **'Content types (checkbox group)'**
  String get choiceContentCaption;

  /// No description provided for @choiceSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get choiceSelectAll;

  /// No description provided for @choiceDefaultChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked by default'**
  String get choiceDefaultChecked;

  /// No description provided for @choiceDisabledUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Disabled · unchecked'**
  String get choiceDisabledUnchecked;

  /// No description provided for @choiceDisabledChecked.
  ///
  /// In en, this message translates to:
  /// **'Disabled · checked'**
  String get choiceDisabledChecked;

  /// No description provided for @choiceIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'Indeterminate'**
  String get choiceIndeterminate;

  /// No description provided for @choiceNote.
  ///
  /// In en, this message translates to:
  /// **'Arrow keys move within a radio group; unchecking only reverses the transition—the bounce belongs to checking.'**
  String get choiceNote;

  /// No description provided for @sliderTitle.
  ///
  /// In en, this message translates to:
  /// **'Sliders'**
  String get sliderTitle;

  /// No description provided for @sliderDesc.
  ///
  /// In en, this message translates to:
  /// **'Single-value sliders: start and end ticks hug both rail ends, progress and knob stay in sync; hovering, pressing or dragging fades a value bubble above the knob'**
  String get sliderDesc;

  /// No description provided for @sliderVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get sliderVolume;

  /// No description provided for @sliderTemp.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get sliderTemp;

  /// No description provided for @sliderDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get sliderDisabled;

  /// No description provided for @sliderNoTicks.
  ///
  /// In en, this message translates to:
  /// **'No ticks'**
  String get sliderNoTicks;

  /// No description provided for @sliderNote.
  ///
  /// In en, this message translates to:
  /// **'A value bubble appears on hover, press or drag; arrow keys step, Home / End jump to the ends; start and end ticks can be hidden separately.'**
  String get sliderNote;

  /// No description provided for @selectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectTitle;

  /// No description provided for @selectDesc.
  ///
  /// In en, this message translates to:
  /// **'Single select: lightweight text trigger + glass panel; fades in over 250 ms and flips at window edges; supports keyboard, disabled options and empty state on both wide and compact screens'**
  String get selectDesc;

  /// No description provided for @selectCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectCategoryLabel;

  /// No description provided for @selectChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get selectChooseCategory;

  /// No description provided for @selectAllContent.
  ///
  /// In en, this message translates to:
  /// **'All content'**
  String get selectAllContent;

  /// No description provided for @selectAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All status'**
  String get selectAllStatus;

  /// No description provided for @selectSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get selectSynced;

  /// No description provided for @selectPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get selectPending;

  /// No description provided for @selectFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get selectFailed;

  /// No description provided for @selectSourceDeviceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Source device (disabled)'**
  String get selectSourceDeviceDisabled;

  /// No description provided for @selectAllDevices.
  ///
  /// In en, this message translates to:
  /// **'All devices'**
  String get selectAllDevices;

  /// No description provided for @selectNoOptions.
  ///
  /// In en, this message translates to:
  /// **'No options'**
  String get selectNoOptions;

  /// No description provided for @selectLongList.
  ///
  /// In en, this message translates to:
  /// **'Long list'**
  String get selectLongList;

  /// No description provided for @selectOption.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String selectOption(String n);

  /// No description provided for @selectChooseDevice.
  ///
  /// In en, this message translates to:
  /// **'Choose a device'**
  String get selectChooseDevice;

  /// No description provided for @selectSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get selectSyncStatus;

  /// No description provided for @selectNote.
  ///
  /// In en, this message translates to:
  /// **'While open, arrow keys move the highlight, Enter commits and Esc closes; scrolling or tapping outside closes it, and long lists scroll inside.'**
  String get selectNote;

  /// No description provided for @dateTitle.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateTitle;

  /// No description provided for @dateDesc.
  ///
  /// In en, this message translates to:
  /// **'The whole field is one trigger with start and end inline and a shared single-month popover: pick both in one panel, flip months to cross months; picks stay in a draft until Confirm, while Cancel / Esc / outside click discard it'**
  String get dateDesc;

  /// No description provided for @dateRangeCaption.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get dateRangeCaption;

  /// No description provided for @dateStartPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get dateStartPlaceholder;

  /// No description provided for @dateEndPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get dateEndPlaceholder;

  /// No description provided for @dateWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Su'**
  String get dateWeekdaySun;

  /// No description provided for @dateWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mo'**
  String get dateWeekdayMon;

  /// No description provided for @dateWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tu'**
  String get dateWeekdayTue;

  /// No description provided for @dateWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'We'**
  String get dateWeekdayWed;

  /// No description provided for @dateWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Th'**
  String get dateWeekdayThu;

  /// No description provided for @dateWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fr'**
  String get dateWeekdayFri;

  /// No description provided for @dateWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get dateWeekdaySat;

  /// No description provided for @dateSingleCaption.
  ///
  /// In en, this message translates to:
  /// **'Single date'**
  String get dateSingleCaption;

  /// No description provided for @dateChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get dateChooseDate;

  /// No description provided for @dateCurrentRange.
  ///
  /// In en, this message translates to:
  /// **'Current: {start} → {end}'**
  String dateCurrentRange(String start, String end);

  /// No description provided for @dateNote.
  ///
  /// In en, this message translates to:
  /// **'Today uses a soft brand circle; range days use a continuous soft fill and endpoints solid circles; the year view covers 1970–2100 only; picks stay draft until Confirm.'**
  String get dateNote;

  /// No description provided for @monthTitle.
  ///
  /// In en, this message translates to:
  /// **'Month Range'**
  String get monthTitle;

  /// No description provided for @monthDesc.
  ///
  /// In en, this message translates to:
  /// **'The whole field is one trigger with start and end inline and a shared single-year popover: pick both in one panel, flip years to cross years; picks stay in a draft until Confirm, while Cancel / Esc / outside click discard it'**
  String get monthDesc;

  /// No description provided for @monthRangeCaption.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get monthRangeCaption;

  /// No description provided for @monthStartPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Start month'**
  String get monthStartPlaceholder;

  /// No description provided for @monthEndPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'End month'**
  String get monthEndPlaceholder;

  /// No description provided for @monthLabel1.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthLabel1;

  /// No description provided for @monthLabel2.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthLabel2;

  /// No description provided for @monthLabel3.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthLabel3;

  /// No description provided for @monthLabel4.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthLabel4;

  /// No description provided for @monthLabel5.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthLabel5;

  /// No description provided for @monthLabel6.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthLabel6;

  /// No description provided for @monthLabel7.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthLabel7;

  /// No description provided for @monthLabel8.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthLabel8;

  /// No description provided for @monthLabel9.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthLabel9;

  /// No description provided for @monthLabel10.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthLabel10;

  /// No description provided for @monthLabel11.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthLabel11;

  /// No description provided for @monthLabel12.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthLabel12;

  /// No description provided for @monthCurrentRange.
  ///
  /// In en, this message translates to:
  /// **'Current: {start} → {end}'**
  String monthCurrentRange(String start, String end);

  /// No description provided for @monthNote.
  ///
  /// In en, this message translates to:
  /// **'The current month uses a soft brand circle; range months use a continuous soft fill and endpoints solid circles; the year view covers 1970–2100 only; picks stay draft until Confirm.'**
  String get monthNote;

  /// No description provided for @popoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Popover'**
  String get popoverTitle;

  /// No description provided for @popoverDesc.
  ///
  /// In en, this message translates to:
  /// **'Lightweight popover: tapping the trigger opens a glass panel; supports start / end alignment and auto-flips when space is tight; closes on outside tap, Esc or scroll'**
  String get popoverDesc;

  /// No description provided for @popoverStartAlign.
  ///
  /// In en, this message translates to:
  /// **'Start-aligned'**
  String get popoverStartAlign;

  /// No description provided for @popoverEndAlign.
  ///
  /// In en, this message translates to:
  /// **'End-aligned'**
  String get popoverEndAlign;

  /// No description provided for @colorTitle.
  ///
  /// In en, this message translates to:
  /// **'Color Swatch'**
  String get colorTitle;

  /// No description provided for @colorDesc.
  ///
  /// In en, this message translates to:
  /// **'A swatch trigger opens preset colors + a custom entry; custom expands into extra swatches, and the picker key at the end opens the full picker (saturation / value square + vertical hue bar + HEX / RGB / HSL). Picking reports instantly; outside tap, Esc or scroll dismisses.'**
  String get colorDesc;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get colorBrand;

  /// No description provided for @colorCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get colorCustom;

  /// No description provided for @colorWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get colorWork;

  /// No description provided for @colorInlineCaption.
  ///
  /// In en, this message translates to:
  /// **'Inline trigger'**
  String get colorInlineCaption;

  /// No description provided for @colorEdgeCaption.
  ///
  /// In en, this message translates to:
  /// **'Right-edge trigger'**
  String get colorEdgeCaption;

  /// No description provided for @colorNote.
  ///
  /// In en, this message translates to:
  /// **'Both triggers share one selected value: changing either syncs the other immediately; a custom color takes precedence over presets; the picker key is not limited to the extra swatches and accepts a 6-digit hex value for exact picking.'**
  String get colorNote;

  /// No description provided for @contextMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Context Menu'**
  String get contextMenuTitle;

  /// No description provided for @contextMenuDesc.
  ///
  /// In en, this message translates to:
  /// **'Right-click a list row to open the menu: icon items, submenu with hover/tap expansion, disabled item, separator and danger action; click blank area or press Esc to close'**
  String get contextMenuDesc;

  /// No description provided for @contextMenuRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Right-click in this area'**
  String get contextMenuRowTitle;

  /// No description provided for @contextMenuRowSub.
  ///
  /// In en, this message translates to:
  /// **'The menu appears at the pointer position'**
  String get contextMenuRowSub;

  /// No description provided for @contextMenuNote.
  ///
  /// In en, this message translates to:
  /// **'Hover or tap the Export as item to expand its submenu; disabled entries are dimmed and ignore input.'**
  String get contextMenuNote;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Status and Popover'**
  String get deviceTitle;

  /// No description provided for @deviceDesc.
  ///
  /// In en, this message translates to:
  /// **'Online count tag (8 px radius rim) + tap to open the device list popover; the count and spacing collapse when there are no devices'**
  String get deviceDesc;

  /// No description provided for @deviceOnlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Online Devices'**
  String get deviceOnlineTitle;

  /// No description provided for @deviceManage.
  ///
  /// In en, this message translates to:
  /// **'Manage Devices'**
  String get deviceManage;

  /// No description provided for @toastOpenedPage.
  ///
  /// In en, this message translates to:
  /// **'Opened the corresponding page'**
  String get toastOpenedPage;

  /// No description provided for @deviceNone.
  ///
  /// In en, this message translates to:
  /// **'No Devices'**
  String get deviceNone;

  /// No description provided for @deviceMany.
  ///
  /// In en, this message translates to:
  /// **'Multiple Digits'**
  String get deviceMany;

  /// No description provided for @mobileNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile Navigation'**
  String get mobileNavTitle;

  /// No description provided for @mobileNavDesc.
  ///
  /// In en, this message translates to:
  /// **'Floating glass navigation at the bottom of compact screens: sliding selection pill (350 ms), icon + label; see the layout section for the full compact shell usage'**
  String get mobileNavDesc;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress Status'**
  String get progressTitle;

  /// No description provided for @progressDesc.
  ///
  /// In en, this message translates to:
  /// **'Ring progress readout: while running it shows the ring + label + value, then swaps to a check + completion text; the compact top-bar sync pill is its capsule shell, and sidebar sync and file transfer share the same content widget'**
  String get progressDesc;

  /// No description provided for @progressChipCaption.
  ///
  /// In en, this message translates to:
  /// **'Sync pill (compact top bar)'**
  String get progressChipCaption;

  /// No description provided for @progressChipDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo: tapping the compact top-bar pill opens the sync progress panel'**
  String get progressChipDemo;

  /// No description provided for @progressInlineCaption.
  ///
  /// In en, this message translates to:
  /// **'Inline status 14 px'**
  String get progressInlineCaption;

  /// No description provided for @progressSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get progressSyncing;

  /// No description provided for @progressSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Sync Complete'**
  String get progressSyncDone;

  /// No description provided for @progressDeviceRowCaption.
  ///
  /// In en, this message translates to:
  /// **'Device row 16 px'**
  String get progressDeviceRowCaption;

  /// No description provided for @progressFileCaption.
  ///
  /// In en, this message translates to:
  /// **'File transfer readout'**
  String get progressFileCaption;

  /// No description provided for @progressFileTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transferring Files'**
  String get progressFileTransfer;

  /// No description provided for @progressTransferDone.
  ///
  /// In en, this message translates to:
  /// **'Transfer Complete'**
  String get progressTransferDone;

  /// No description provided for @rowsTitle.
  ///
  /// In en, this message translates to:
  /// **'List Rows and States'**
  String get rowsTitle;

  /// No description provided for @rowsDesc.
  ///
  /// In en, this message translates to:
  /// **'Rows support right-click (see the page menu), inline copy, skeleton rows, swatch rows, brand icons and avatars, and an empty state'**
  String get rowsDesc;

  /// No description provided for @rowsMeetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting notes: review next Wednesday…'**
  String get rowsMeetingTitle;

  /// No description provided for @rowsWechatMeta.
  ///
  /// In en, this message translates to:
  /// **'WeChat · Pixel 9 · 3 minutes ago'**
  String get rowsWechatMeta;

  /// No description provided for @rowsChromeMeta.
  ///
  /// In en, this message translates to:
  /// **'Chrome · MacBook · 12 minutes ago'**
  String get rowsChromeMeta;

  /// No description provided for @rowsAvatarInitial.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get rowsAvatarInitial;

  /// No description provided for @rowsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Matching Results'**
  String get rowsEmptyTitle;

  /// No description provided for @rowsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or clear the filters'**
  String get rowsEmptySub;

  /// No description provided for @selectionMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Selection Menu'**
  String get selectionMenuTitle;

  /// No description provided for @selectionMenuDesc.
  ///
  /// In en, this message translates to:
  /// **'Releasing the pointer on selected text floats a menu above the selection: glass menu bar with icon + text in a row; tap blank space, press Esc or collapse the selection to close'**
  String get selectionMenuDesc;

  /// No description provided for @selectionWordSeg.
  ///
  /// In en, this message translates to:
  /// **'Segment Words'**
  String get selectionWordSeg;

  /// No description provided for @selectionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get selectionShare;

  /// No description provided for @toastWordSegDemo.
  ///
  /// In en, this message translates to:
  /// **'Word segmentation triggered (demo)'**
  String get toastWordSegDemo;

  /// No description provided for @toastShareDemo.
  ///
  /// In en, this message translates to:
  /// **'Share triggered (demo)'**
  String get toastShareDemo;

  /// No description provided for @selectionSampleText.
  ///
  /// In en, this message translates to:
  /// **'Try selecting any part of this text: ClipShare listens to every copy and syncs text, images and files to all devices under the same account; transfers use Diffie–Hellman key exchange and AES encryption, so the relay server only sees ciphertext.'**
  String get selectionSampleText;

  /// No description provided for @selectionNote.
  ///
  /// In en, this message translates to:
  /// **'Selection highlight uses global ::selection (brand-soft); handles and magnifier are native selection UI that the web cannot paint, implemented on the Flutter side with TextSelectionControls.'**
  String get selectionNote;

  /// No description provided for @sidebarTitle.
  ///
  /// In en, this message translates to:
  /// **'Sidebar'**
  String get sidebarTitle;

  /// No description provided for @sidebarDesc.
  ///
  /// In en, this message translates to:
  /// **'Collapsible side-bar shell: it only owns the 240 ↔ 64 width transition and state broadcast; each item defines collapsed / expanded slot UIs, and collapsed hover floats a glass tooltip on the right'**
  String get sidebarDesc;

  /// No description provided for @sidebarColapseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Collapsible Sidebar'**
  String get sidebarColapseTooltip;

  /// No description provided for @sidebarColapsedCaption.
  ///
  /// In en, this message translates to:
  /// **'Collapsed'**
  String get sidebarColapsedCaption;

  /// No description provided for @sidebarExpandedCaption.
  ///
  /// In en, this message translates to:
  /// **'Expanded'**
  String get sidebarExpandedCaption;

  /// No description provided for @skeletonTitle.
  ///
  /// In en, this message translates to:
  /// **'Skeleton'**
  String get skeletonTitle;

  /// No description provided for @skeletonDesc.
  ///
  /// In en, this message translates to:
  /// **'Loading placeholders: width / height, corners and circle controlled by props; any outline can be overridden via class / style'**
  String get skeletonDesc;

  /// No description provided for @skeletonBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic Shapes'**
  String get skeletonBasic;

  /// No description provided for @skeletonShapeCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get skeletonShapeCircle;

  /// No description provided for @skeletonShapeRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded Square'**
  String get skeletonShapeRounded;

  /// No description provided for @skeletonShapeCapsule.
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get skeletonShapeCapsule;

  /// No description provided for @skeletonCustomOutline.
  ///
  /// In en, this message translates to:
  /// **'Custom Outline'**
  String get skeletonCustomOutline;

  /// No description provided for @skeletonNote.
  ///
  /// In en, this message translates to:
  /// **'Width / height, asymmetric corners and clip-path are all defined by class; the sweep follows the cropped outline automatically'**
  String get skeletonNote;

  /// No description provided for @skeletonCombo.
  ///
  /// In en, this message translates to:
  /// **'Combo Skeleton'**
  String get skeletonCombo;

  /// No description provided for @toastTitle.
  ///
  /// In en, this message translates to:
  /// **'Toast'**
  String get toastTitle;

  /// No description provided for @toastDesc.
  ///
  /// In en, this message translates to:
  /// **'A glass capsule above content, auto-dismisses in 2.6 s; success / error / warn / info share one shape, positioned by the host (bottom default / top). Actionable toast: a countdown ring at the head (seconds inside, pauses on hover) and an undo-like action at the tail that works until the countdown hits zero'**
  String get toastDesc;

  /// No description provided for @toastPositionCaption.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get toastPositionCaption;

  /// No description provided for @toastBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get toastBottom;

  /// No description provided for @toastTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get toastTop;

  /// No description provided for @toastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get toastSuccess;

  /// No description provided for @toastFailure.
  ///
  /// In en, this message translates to:
  /// **'Failure'**
  String get toastFailure;

  /// No description provided for @toastWarn.
  ///
  /// In en, this message translates to:
  /// **'Warn'**
  String get toastWarn;

  /// No description provided for @toastInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get toastInfo;

  /// No description provided for @toastUndoBar.
  ///
  /// In en, this message translates to:
  /// **'Undo Bar'**
  String get toastUndoBar;

  /// No description provided for @toastSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced to 3 devices'**
  String get toastSynced;

  /// No description provided for @toastSyncFail.
  ///
  /// In en, this message translates to:
  /// **'Sync failed; check your network'**
  String get toastSyncFail;

  /// No description provided for @toastStorageLow.
  ///
  /// In en, this message translates to:
  /// **'Only 8% storage left'**
  String get toastStorageLow;

  /// No description provided for @toastCopid.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get toastCopid;

  /// No description provided for @toastDeletedRows.
  ///
  /// In en, this message translates to:
  /// **'Deleted 3 records'**
  String get toastDeletedRows;

  /// No description provided for @toastUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get toastUndo;

  /// No description provided for @tooltipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tooltip'**
  String get tooltipTitle;

  /// No description provided for @tooltipDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows on hover / touch long press; content is read-only (pointer-events: none); lingers briefly after release or exit; supports above, below, left and right with auto-flip, on a glass backdrop'**
  String get tooltipDesc;

  /// No description provided for @tooltipAbove.
  ///
  /// In en, this message translates to:
  /// **'Tooltip Above'**
  String get tooltipAbove;

  /// No description provided for @tooltipRight.
  ///
  /// In en, this message translates to:
  /// **'Tooltip Right'**
  String get tooltipRight;

  /// No description provided for @tooltipBelow.
  ///
  /// In en, this message translates to:
  /// **'Tooltip Below'**
  String get tooltipBelow;

  /// No description provided for @tooltipLeft.
  ///
  /// In en, this message translates to:
  /// **'Tooltip Left'**
  String get tooltipLeft;

  /// No description provided for @tooltipGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass Tooltip'**
  String get tooltipGlass;

  /// No description provided for @tooltipSlotDesc.
  ///
  /// In en, this message translates to:
  /// **'Supports custom slot content, but receives no interaction'**
  String get tooltipSlotDesc;

  /// No description provided for @tooltipRich.
  ///
  /// In en, this message translates to:
  /// **'Rich Content'**
  String get tooltipRich;

  /// No description provided for @xferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Progress'**
  String get xferTitle;

  /// No description provided for @xferDesc.
  ///
  /// In en, this message translates to:
  /// **'Animated dual-layer progress bar: the brand fill clips inverted text with clip-path, both layers aligned'**
  String get xferDesc;

  /// No description provided for @xferFileA.
  ///
  /// In en, this message translates to:
  /// **'Quarterly Report.pptx'**
  String get xferFileA;

  /// No description provided for @xferFromKite.
  ///
  /// In en, this message translates to:
  /// **'From Kite\'\'s MacBook'**
  String get xferFromKite;

  /// No description provided for @xferFromWorkstation.
  ///
  /// In en, this message translates to:
  /// **'From Workstation Host'**
  String get xferFromWorkstation;

  /// No description provided for @xferRemainSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s left'**
  String xferRemainSeconds(String seconds);

  /// No description provided for @xferFileB.
  ///
  /// In en, this message translates to:
  /// **'Assets-Icons.zip'**
  String get xferFileB;

  /// No description provided for @choiceIndependentCaption.
  ///
  /// In en, this message translates to:
  /// **'Standalone Checkbox States'**
  String get choiceIndependentCaption;

  /// No description provided for @foldTitle.
  ///
  /// In en, this message translates to:
  /// **'Collapsible Panel'**
  String get foldTitle;

  /// No description provided for @foldDesc.
  ///
  /// In en, this message translates to:
  /// **'The whole header row is tappable with an optional trailing action; the content height transitions with grid 0fr ↔ 1fr, and a 90° arrow rotation marks the expanded state; ripples match the rest of the library'**
  String get foldDesc;

  /// No description provided for @foldQuickBar.
  ///
  /// In en, this message translates to:
  /// **'Quick Bar'**
  String get foldQuickBar;

  /// No description provided for @foldManageQuickBar.
  ///
  /// In en, this message translates to:
  /// **'Manage Quick Bar'**
  String get foldManageQuickBar;

  /// No description provided for @foldFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get foldFilters;

  /// No description provided for @foldTimeRange.
  ///
  /// In en, this message translates to:
  /// **'Time Range'**
  String get foldTimeRange;

  /// No description provided for @foldLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get foldLast7Days;

  /// No description provided for @foldSourceDevice.
  ///
  /// In en, this message translates to:
  /// **'Source Device'**
  String get foldSourceDevice;

  /// No description provided for @foldOnline3.
  ///
  /// In en, this message translates to:
  /// **'3 Online'**
  String get foldOnline3;

  /// No description provided for @foldTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get foldTags;

  /// No description provided for @foldWorkLink.
  ///
  /// In en, this message translates to:
  /// **'Work · Links'**
  String get foldWorkLink;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
