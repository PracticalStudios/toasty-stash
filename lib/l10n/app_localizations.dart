import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Toasty Stash'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get navBrowse;

  /// No description provided for @navReels.
  ///
  /// In en, this message translates to:
  /// **'Reels'**
  String get navReels;

  /// No description provided for @navFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navHomeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHomeTooltip;

  /// No description provided for @navBrowseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get navBrowseTooltip;

  /// No description provided for @navReelsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reels'**
  String get navReelsTooltip;

  /// No description provided for @navFeedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeedTooltip;

  /// No description provided for @navSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettingsTooltip;

  /// Shown while the saved server list loads at start-up
  ///
  /// In en, this message translates to:
  /// **'Loading your servers…'**
  String get connectionStartLoading;

  /// No description provided for @connectionAddServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a Stash server'**
  String get connectionAddServerTitle;

  /// No description provided for @connectionEditServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit server'**
  String get connectionEditServerTitle;

  /// No description provided for @connectionIntro.
  ///
  /// In en, this message translates to:
  /// **'Works with Stash {version}.'**
  String connectionIntro(String version);

  /// No description provided for @connectionUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get connectionUrlLabel;

  /// No description provided for @connectionUrlHint.
  ///
  /// In en, this message translates to:
  /// **'http://192.168.1.10:9999'**
  String get connectionUrlHint;

  /// No description provided for @connectionNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get connectionNameLabel;

  /// No description provided for @connectionAuthApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get connectionAuthApiKey;

  /// No description provided for @connectionAuthPassword.
  ///
  /// In en, this message translates to:
  /// **'Username and password'**
  String get connectionAuthPassword;

  /// No description provided for @connectionApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get connectionApiKeyLabel;

  /// No description provided for @connectionApiKeyKeepHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the saved key'**
  String get connectionApiKeyKeepHint;

  /// No description provided for @connectionUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get connectionUsernameLabel;

  /// No description provided for @connectionPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get connectionPasswordLabel;

  /// No description provided for @connectionTestButton.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get connectionTestButton;

  /// No description provided for @connectionTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing connection…'**
  String get connectionTesting;

  /// No description provided for @connectionUrlEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the server address.'**
  String get connectionUrlEmpty;

  /// No description provided for @connectionUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a web address.'**
  String get connectionUrlInvalid;

  /// No description provided for @connectionUrlScheme.
  ///
  /// In en, this message translates to:
  /// **'Start with http:// or https://.'**
  String get connectionUrlScheme;

  /// No description provided for @connectionUrlCredentials.
  ///
  /// In en, this message translates to:
  /// **'Enter the username and password below, not in the address.'**
  String get connectionUrlCredentials;

  /// No description provided for @connectionResultSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionResultSuccessTitle;

  /// No description provided for @connectionResultSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Stash {version} answered at {address}.'**
  String connectionResultSuccessBody(String version, String address);

  /// No description provided for @connectionActionSave.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get connectionActionSave;

  /// No description provided for @connectionResultAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in needed'**
  String get connectionResultAuthTitle;

  /// No description provided for @connectionResultAuthBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the API key, or your username and password.'**
  String get connectionResultAuthBody;

  /// No description provided for @connectionResultAuthRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Sign-in rejected. Check your details and try again.'**
  String get connectionResultAuthRejectedBody;

  /// No description provided for @connectionActionEnterCredentials.
  ///
  /// In en, this message translates to:
  /// **'Enter credentials'**
  String get connectionActionEnterCredentials;

  /// No description provided for @connectionResultSslTitle.
  ///
  /// In en, this message translates to:
  /// **'HTTPS required'**
  String get connectionResultSslTitle;

  /// No description provided for @connectionResultSslBody.
  ///
  /// In en, this message translates to:
  /// **'The server only accepts secure connections.'**
  String get connectionResultSslBody;

  /// No description provided for @connectionActionUseHttps.
  ///
  /// In en, this message translates to:
  /// **'Switch to HTTPS'**
  String get connectionActionUseHttps;

  /// No description provided for @connectionResultSelfSignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate not trusted'**
  String get connectionResultSelfSignedTitle;

  /// No description provided for @connectionResultSelfSignedBody.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t from a known authority. Trust it only after checking the fingerprint.'**
  String get connectionResultSelfSignedBody;

  /// No description provided for @connectionActionReviewCertificate.
  ///
  /// In en, this message translates to:
  /// **'Review certificate'**
  String get connectionActionReviewCertificate;

  /// No description provided for @connectionResultUnsupportedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsupported Stash version'**
  String get connectionResultUnsupportedTitle;

  /// No description provided for @connectionResultUnsupportedBody.
  ///
  /// In en, this message translates to:
  /// **'This server runs Stash {found}. Toasty Stash supports {supported}.'**
  String connectionResultUnsupportedBody(String found, String supported);

  /// Shown when the server answered without any Stash version.
  ///
  /// In en, this message translates to:
  /// **'This server did not report its Stash version. Toasty Stash supports {supported}.'**
  String connectionNoVersionBody(String supported);

  /// No description provided for @connectionUnknownVersion.
  ///
  /// In en, this message translates to:
  /// **'an unknown version'**
  String get connectionUnknownVersion;

  /// Shown on the address step when the server is older than the oldest supported Stash release.
  ///
  /// In en, this message translates to:
  /// **'Stash {found} is too old. Update the server to {minimum} or newer.'**
  String connectionServerTooOld(String found, String minimum);

  /// The supported Stash releases: the oldest one and anything newer, e.g. v0.30.0 or newer.
  ///
  /// In en, this message translates to:
  /// **'{minimum} or newer'**
  String connectionSupportedRange(String minimum);

  /// No description provided for @connectionActionChangeAddress.
  ///
  /// In en, this message translates to:
  /// **'Change address'**
  String get connectionActionChangeAddress;

  /// No description provided for @connectionResultErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect'**
  String get connectionResultErrorTitle;

  /// No description provided for @connectionErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check the address and network.'**
  String get connectionErrorOffline;

  /// No description provided for @connectionErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long. Try again.'**
  String get connectionErrorTimeout;

  /// No description provided for @connectionErrorDns.
  ///
  /// In en, this message translates to:
  /// **'The server name couldn\'t be found.'**
  String get connectionErrorDns;

  /// No description provided for @connectionErrorTls.
  ///
  /// In en, this message translates to:
  /// **'The secure connection failed.'**
  String get connectionErrorTls;

  /// No description provided for @connectionErrorNotStash.
  ///
  /// In en, this message translates to:
  /// **'That address didn\'t answer like a Stash server.'**
  String get connectionErrorNotStash;

  /// No description provided for @connectionErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get connectionErrorGeneric;

  /// No description provided for @connectionActionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get connectionActionRetry;

  /// No description provided for @connectionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get connectionSaveFailed;

  /// No description provided for @trustTitle.
  ///
  /// In en, this message translates to:
  /// **'Trust this certificate?'**
  String get trustTitle;

  /// No description provided for @trustWarning.
  ///
  /// In en, this message translates to:
  /// **'Trust it only if this fingerprint matches the Stash server\'s. Otherwise someone on the network could be posing as it.'**
  String get trustWarning;

  /// No description provided for @trustServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get trustServerLabel;

  /// No description provided for @trustFingerprintLabel.
  ///
  /// In en, this message translates to:
  /// **'SHA-256 fingerprint'**
  String get trustFingerprintLabel;

  /// No description provided for @trustSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Issued to'**
  String get trustSubjectLabel;

  /// No description provided for @trustIssuerLabel.
  ///
  /// In en, this message translates to:
  /// **'Issued by'**
  String get trustIssuerLabel;

  /// No description provided for @trustValidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get trustValidityLabel;

  /// No description provided for @trustValidityRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {until}'**
  String trustValidityRange(String from, String until);

  /// No description provided for @trustAccept.
  ///
  /// In en, this message translates to:
  /// **'Trust for this server'**
  String get trustAccept;

  /// No description provided for @trustCancel.
  ///
  /// In en, this message translates to:
  /// **'Don\'t trust'**
  String get trustCancel;

  /// No description provided for @serversTitle.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get serversTitle;

  /// No description provided for @serversAdd.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get serversAdd;

  /// No description provided for @serversActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get serversActive;

  /// No description provided for @serversSwitch.
  ///
  /// In en, this message translates to:
  /// **'Use this server'**
  String get serversSwitch;

  /// No description provided for @serversEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get serversEdit;

  /// No description provided for @serversSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get serversSignOut;

  /// No description provided for @serversRevokeTrust.
  ///
  /// In en, this message translates to:
  /// **'Stop trusting certificate'**
  String get serversRevokeTrust;

  /// No description provided for @serversDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get serversDelete;

  /// No description provided for @serversSelfSignedWarning.
  ///
  /// In en, this message translates to:
  /// **'Trusted self-signed certificate'**
  String get serversSelfSignedWarning;

  /// No description provided for @serversDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String serversDeleteTitle(String name);

  /// No description provided for @serversDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Saved sign-in is removed. You can also clear this server\'s data on this device.'**
  String get serversDeleteBody;

  /// No description provided for @serversDeleteKeepData.
  ///
  /// In en, this message translates to:
  /// **'Delete, keep local data'**
  String get serversDeleteKeepData;

  /// No description provided for @serversDeleteWipeData.
  ///
  /// In en, this message translates to:
  /// **'Delete and clear data'**
  String get serversDeleteWipeData;

  /// No description provided for @serversSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get serversSignOutTitle;

  /// No description provided for @serversSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'The saved API key is removed from this device.'**
  String get serversSignOutBody;

  /// No description provided for @serversSignOutRevoke.
  ///
  /// In en, this message translates to:
  /// **'Also reset the server\'s API key (other apps lose access)'**
  String get serversSignOutRevoke;

  /// No description provided for @serversSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get serversSignOutConfirm;

  /// No description provided for @serversActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get serversActionFailed;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchHint;

  /// No description provided for @settingsSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get settingsSearchClear;

  /// No description provided for @settingsSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No settings match'**
  String get settingsSearchNoResults;

  /// No description provided for @settingsSearchNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter word.'**
  String get settingsSearchNoResultsHint;

  /// No description provided for @settingsGroupApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsGroupApp;

  /// No description provided for @settingsGroupServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get settingsGroupServer;

  /// No description provided for @settingsGroupActivity.
  ///
  /// In en, this message translates to:
  /// **'Server activity'**
  String get settingsGroupActivity;

  /// No description provided for @settingsChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get settingsChooseCategory;

  /// No description provided for @settingsChooseCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Its settings appear here.'**
  String get settingsChooseCategoryHint;

  /// No description provided for @settingsHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'About this setting'**
  String get settingsHelpTitle;

  /// No description provided for @settingsHelpEmpty.
  ///
  /// In en, this message translates to:
  /// **'Select a setting to see what it does.'**
  String get settingsHelpEmpty;

  /// No description provided for @settingsUnsavedBadge.
  ///
  /// In en, this message translates to:
  /// **'Unsaved'**
  String get settingsUnsavedBadge;

  /// No description provided for @settingsFieldEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get settingsFieldEdited;

  /// No description provided for @settingsFieldRevert.
  ///
  /// In en, this message translates to:
  /// **'Undo change'**
  String get settingsFieldRevert;

  /// No description provided for @settingsUnsavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unsaved change} other{{count} unsaved changes}}'**
  String settingsUnsavedCount(int count);

  /// No description provided for @settingsInvalidCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Fix 1 setting before saving} other{Fix {count} settings before saving}}'**
  String settingsInvalidCount(int count);

  /// No description provided for @settingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSave;

  /// No description provided for @settingsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get settingsSaving;

  /// No description provided for @settingsDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get settingsDiscard;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @settingsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get settingsUndo;

  /// No description provided for @settingsUndone.
  ///
  /// In en, this message translates to:
  /// **'Change undone'**
  String get settingsUndone;

  /// No description provided for @settingsSaveNotKept.
  ///
  /// In en, this message translates to:
  /// **'Not kept by the server'**
  String get settingsSaveNotKept;

  /// No description provided for @settingsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get settingsRetry;

  /// No description provided for @settingsLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load server settings'**
  String get settingsLoadFailedTitle;

  /// No description provided for @settingsLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'App settings still work.'**
  String get settingsLoadFailedBody;

  /// No description provided for @settingsPartialData.
  ///
  /// In en, this message translates to:
  /// **'Some server settings couldn\'t be loaded.'**
  String get settingsPartialData;

  /// No description provided for @settingsNoServerTitle.
  ///
  /// In en, this message translates to:
  /// **'No server connected'**
  String get settingsNoServerTitle;

  /// No description provided for @settingsNoServerBody.
  ///
  /// In en, this message translates to:
  /// **'Add or choose a server.'**
  String get settingsNoServerBody;

  /// No description provided for @settingsActiveServer.
  ///
  /// In en, this message translates to:
  /// **'Active: {name}'**
  String settingsActiveServer(String name);

  /// No description provided for @settingsNoActiveServer.
  ///
  /// In en, this message translates to:
  /// **'No server chosen'**
  String get settingsNoActiveServer;

  /// No description provided for @settingsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsNotSet;

  /// No description provided for @settingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// No description provided for @settingsOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get settingsOk;

  /// No description provided for @settingsCurrentValueUnknown.
  ///
  /// In en, this message translates to:
  /// **'{value} (current)'**
  String settingsCurrentValueUnknown(String value);

  /// No description provided for @settingsValueSpeed.
  ///
  /// In en, this message translates to:
  /// **'{value}×'**
  String settingsValueSpeed(String value);

  /// No description provided for @settingsValueSeconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String settingsValueSeconds(String value);

  /// No description provided for @settingsValueMb.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String settingsValueMb(String value);

  /// No description provided for @settingsValuePercent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String settingsValuePercent(String value);

  /// No description provided for @settingsErrorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get settingsErrorRequired;

  /// No description provided for @settingsErrorNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get settingsErrorNumber;

  /// No description provided for @settingsErrorDecimal.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get settingsErrorDecimal;

  /// No description provided for @settingsErrorRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {min} to {max}'**
  String settingsErrorRange(String min, String max);

  /// No description provided for @settingsErrorFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get settingsErrorFormat;

  /// No description provided for @settingsErrorRegex.
  ///
  /// In en, this message translates to:
  /// **'Invalid regex'**
  String get settingsErrorRegex;

  /// No description provided for @settingsErrorRegexLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: invalid regex'**
  String settingsErrorRegexLine(String line);

  /// No description provided for @settingsErrorItemLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: unexpected value'**
  String settingsErrorItemLine(String line);

  /// No description provided for @settingsErrorJson.
  ///
  /// In en, this message translates to:
  /// **'Not a valid JSON object'**
  String get settingsErrorJson;

  /// No description provided for @settingsErrorSpritesOrder.
  ///
  /// In en, this message translates to:
  /// **'Fewest can\'t be more than most'**
  String get settingsErrorSpritesOrder;

  /// No description provided for @settingsErrorBlobsPath.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get settingsErrorBlobsPath;

  /// No description provided for @settingsErrorMd5Naming.
  ///
  /// In en, this message translates to:
  /// **'Turn on Calculate MD5 to name files by MD5'**
  String get settingsErrorMd5Naming;

  /// No description provided for @settingsErrorMenuEmpty.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one menu item'**
  String get settingsErrorMenuEmpty;

  /// No description provided for @settingsErrorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already in the list'**
  String get settingsErrorDuplicate;

  /// No description provided for @settingsBrowseFolders.
  ///
  /// In en, this message translates to:
  /// **'Browse server folders'**
  String get settingsBrowseFolders;

  /// No description provided for @settingsFolderPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get settingsFolderPickerTitle;

  /// No description provided for @settingsFolderUp.
  ///
  /// In en, this message translates to:
  /// **'Up one level'**
  String get settingsFolderUp;

  /// No description provided for @settingsFolderUse.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get settingsFolderUse;

  /// No description provided for @settingsFolderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No folders here'**
  String get settingsFolderEmpty;

  /// No description provided for @settingsFolderLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t list folders: {message}'**
  String settingsFolderLoadFailed(String message);

  /// No description provided for @settingsLibraryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add folder'**
  String get settingsLibraryAdd;

  /// No description provided for @settingsLibraryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit folder'**
  String get settingsLibraryEdit;

  /// No description provided for @settingsLibraryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove folder'**
  String get settingsLibraryRemove;

  /// No description provided for @settingsLibraryPath.
  ///
  /// In en, this message translates to:
  /// **'Folder path'**
  String get settingsLibraryPath;

  /// No description provided for @settingsLibraryExcludeVideo.
  ///
  /// In en, this message translates to:
  /// **'Skip videos'**
  String get settingsLibraryExcludeVideo;

  /// No description provided for @settingsLibraryExcludeImage.
  ///
  /// In en, this message translates to:
  /// **'Skip images'**
  String get settingsLibraryExcludeImage;

  /// No description provided for @settingsLibraryNoFolders.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get settingsLibraryNoFolders;

  /// No description provided for @settingsMenuItemScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get settingsMenuItemScenes;

  /// No description provided for @settingsMenuItemImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get settingsMenuItemImages;

  /// No description provided for @settingsMenuItemGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get settingsMenuItemGroups;

  /// No description provided for @settingsMenuItemMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get settingsMenuItemMarkers;

  /// No description provided for @settingsMenuItemGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get settingsMenuItemGalleries;

  /// No description provided for @settingsMenuItemPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get settingsMenuItemPerformers;

  /// No description provided for @settingsMenuItemStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get settingsMenuItemStudios;

  /// No description provided for @settingsMenuItemTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get settingsMenuItemTags;

  /// No description provided for @settingsAccentAction.
  ///
  /// In en, this message translates to:
  /// **'Action accent'**
  String get settingsAccentAction;

  /// No description provided for @settingsAccentActionDesc.
  ///
  /// In en, this message translates to:
  /// **'Buttons, links, focus and playback'**
  String get settingsAccentActionDesc;

  /// No description provided for @settingsAccentLike.
  ///
  /// In en, this message translates to:
  /// **'Like accent'**
  String get settingsAccentLike;

  /// No description provided for @settingsAccentLikeDesc.
  ///
  /// In en, this message translates to:
  /// **'Favorites and likes'**
  String get settingsAccentLikeDesc;

  /// No description provided for @settingsAccentPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get settingsAccentPresets;

  /// No description provided for @settingsAccentPresetDefault.
  ///
  /// In en, this message translates to:
  /// **'Theme default'**
  String get settingsAccentPresetDefault;

  /// No description provided for @settingsAccentPresetMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight blue'**
  String get settingsAccentPresetMidnight;

  /// No description provided for @settingsAccentPresetWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get settingsAccentPresetWarm;

  /// No description provided for @settingsAccentPresetLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get settingsAccentPresetLavender;

  /// No description provided for @settingsAccentReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get settingsAccentReset;

  /// No description provided for @settingsAccentHexLabel.
  ///
  /// In en, this message translates to:
  /// **'Color code'**
  String get settingsAccentHexLabel;

  /// No description provided for @settingsAccentHexHint.
  ///
  /// In en, this message translates to:
  /// **'#48AFF0'**
  String get settingsAccentHexHint;

  /// No description provided for @settingsAccentHexInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a code like #48AFF0'**
  String get settingsAccentHexInvalid;

  /// No description provided for @settingsAccentLowContrast.
  ///
  /// In en, this message translates to:
  /// **'Low contrast ({ratio}:1)'**
  String settingsAccentLowContrast(String ratio);

  /// No description provided for @settingsClearImageCache.
  ///
  /// In en, this message translates to:
  /// **'Clear image memory'**
  String get settingsClearImageCache;

  /// No description provided for @settingsClearImageCacheDone.
  ///
  /// In en, this message translates to:
  /// **'Image memory cleared'**
  String get settingsClearImageCacheDone;

  /// No description provided for @settingsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClear;

  /// No description provided for @settingsLoginNone.
  ///
  /// In en, this message translates to:
  /// **'No login. Anyone on the network can use the server.'**
  String get settingsLoginNone;

  /// No description provided for @settingsLoginAs.
  ///
  /// In en, this message translates to:
  /// **'Login required ({name})'**
  String settingsLoginAs(String name);

  /// No description provided for @settingsLoginSet.
  ///
  /// In en, this message translates to:
  /// **'Set login'**
  String get settingsLoginSet;

  /// No description provided for @settingsLoginChange.
  ///
  /// In en, this message translates to:
  /// **'Change login'**
  String get settingsLoginChange;

  /// No description provided for @settingsLoginRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove login'**
  String get settingsLoginRemove;

  /// No description provided for @settingsLoginRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove the login? Anyone who can reach the server can then use it.'**
  String get settingsLoginRemoveConfirm;

  /// No description provided for @settingsLoginUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get settingsLoginUsername;

  /// No description provided for @settingsLoginPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get settingsLoginPassword;

  /// No description provided for @settingsLoginPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get settingsLoginPasswordConfirm;

  /// No description provided for @settingsLoginMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get settingsLoginMismatch;

  /// No description provided for @settingsLoginEnableNote.
  ///
  /// In en, this message translates to:
  /// **'This app stays signed in with an API key.'**
  String get settingsLoginEnableNote;

  /// No description provided for @settingsLoginSaved.
  ///
  /// In en, this message translates to:
  /// **'Login saved'**
  String get settingsLoginSaved;

  /// No description provided for @settingsLoginRemoved.
  ///
  /// In en, this message translates to:
  /// **'Login removed'**
  String get settingsLoginRemoved;

  /// No description provided for @settingsLoginKeyFailed.
  ///
  /// In en, this message translates to:
  /// **'Login saved, but sign-in failed: {message}. Sign in again from Servers.'**
  String settingsLoginKeyFailed(String message);

  /// No description provided for @settingsApiKeyInUse.
  ///
  /// In en, this message translates to:
  /// **'API key in use'**
  String get settingsApiKeyInUse;

  /// No description provided for @settingsApiKeyNone.
  ///
  /// In en, this message translates to:
  /// **'No API key saved'**
  String get settingsApiKeyNone;

  /// No description provided for @settingsApiKeyNeedsLogin.
  ///
  /// In en, this message translates to:
  /// **'Set a login first.'**
  String get settingsApiKeyNeedsLogin;

  /// No description provided for @settingsApiKeyShow.
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get settingsApiKeyShow;

  /// No description provided for @settingsApiKeyHide.
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get settingsApiKeyHide;

  /// No description provided for @settingsApiKeyCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy API key'**
  String get settingsApiKeyCopy;

  /// No description provided for @settingsApiKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'API key copied'**
  String get settingsApiKeyCopied;

  /// No description provided for @settingsApiKeyGenerate.
  ///
  /// In en, this message translates to:
  /// **'New API key'**
  String get settingsApiKeyGenerate;

  /// No description provided for @settingsApiKeyGenerateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Create a new API key? Other apps using the old key lose access.'**
  String get settingsApiKeyGenerateConfirm;

  /// No description provided for @settingsApiKeyGenerated.
  ///
  /// In en, this message translates to:
  /// **'New API key saved'**
  String get settingsApiKeyGenerated;

  /// No description provided for @settingsApiKeyClear.
  ///
  /// In en, this message translates to:
  /// **'Remove API key'**
  String get settingsApiKeyClear;

  /// No description provided for @settingsApiKeyClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove the API key? Every app using it, including this one, loses access.'**
  String get settingsApiKeyClearConfirm;

  /// No description provided for @settingsApiKeyCleared.
  ///
  /// In en, this message translates to:
  /// **'API key removed'**
  String get settingsApiKeyCleared;

  /// No description provided for @settingsStashBoxNone.
  ///
  /// In en, this message translates to:
  /// **'No stash-box instances'**
  String get settingsStashBoxNone;

  /// No description provided for @settingsStashBoxAdd.
  ///
  /// In en, this message translates to:
  /// **'Add instance'**
  String get settingsStashBoxAdd;

  /// No description provided for @settingsStashBoxEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit instance'**
  String get settingsStashBoxEdit;

  /// No description provided for @settingsStashBoxDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete instance'**
  String get settingsStashBoxDelete;

  /// No description provided for @settingsStashBoxDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Its API key is removed from the server.'**
  String settingsStashBoxDeleteConfirm(String name);

  /// No description provided for @settingsStashBoxEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get settingsStashBoxEndpoint;

  /// No description provided for @settingsStashBoxEndpointHint.
  ///
  /// In en, this message translates to:
  /// **'https://stashdb.org/graphql'**
  String get settingsStashBoxEndpointHint;

  /// No description provided for @settingsStashBoxName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsStashBoxName;

  /// No description provided for @settingsStashBoxApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get settingsStashBoxApiKey;

  /// No description provided for @settingsStashBoxApiKeyKeep.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current key'**
  String get settingsStashBoxApiKeyKeep;

  /// No description provided for @settingsStashBoxRate.
  ///
  /// In en, this message translates to:
  /// **'Requests per minute'**
  String get settingsStashBoxRate;

  /// No description provided for @settingsStashBoxValidate.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get settingsStashBoxValidate;

  /// No description provided for @settingsStashBoxValid.
  ///
  /// In en, this message translates to:
  /// **'Credentials work'**
  String get settingsStashBoxValid;

  /// No description provided for @settingsStashBoxInvalid.
  ///
  /// In en, this message translates to:
  /// **'Credentials don\'t work: {status}'**
  String settingsStashBoxInvalid(String status);

  /// No description provided for @settingsStashBoxSaved.
  ///
  /// In en, this message translates to:
  /// **'Stash-box instances saved'**
  String get settingsStashBoxSaved;

  /// No description provided for @settingsStashBoxEndpointInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an http or https address'**
  String get settingsStashBoxEndpointInvalid;

  /// No description provided for @settingsStashBoxNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Name already used'**
  String get settingsStashBoxNameTaken;

  /// No description provided for @settingsDlnaRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get settingsDlnaRunning;

  /// No description provided for @settingsDlnaRunningUntil.
  ///
  /// In en, this message translates to:
  /// **'Running until {time}'**
  String settingsDlnaRunningUntil(String time);

  /// No description provided for @settingsDlnaStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get settingsDlnaStopped;

  /// No description provided for @settingsDlnaStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Stopped, starts at {time}'**
  String settingsDlnaStartsAt(String time);

  /// No description provided for @settingsDlnaRecentIps.
  ///
  /// In en, this message translates to:
  /// **'Recently seen addresses'**
  String get settingsDlnaRecentIps;

  /// No description provided for @settingsDlnaAllowedIps.
  ///
  /// In en, this message translates to:
  /// **'Temporarily allowed addresses'**
  String get settingsDlnaAllowedIps;

  /// No description provided for @settingsDlnaNoIps.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsDlnaNoIps;

  /// No description provided for @settingsDlnaViewOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Start, stop and allow addresses in Stash\'s web interface.'**
  String get settingsDlnaViewOnlyNote;

  /// No description provided for @settingsDlnaStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read DLNA status: {message}'**
  String settingsDlnaStatusFailed(String message);

  /// No description provided for @settingsReadOnlyCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get settingsReadOnlyCopy;

  /// No description provided for @settingsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get settingsCopied;

  /// No description provided for @settingsOfflineSaveBlocked.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Your edits are kept.'**
  String get settingsOfflineSaveBlocked;

  /// No description provided for @setSectionAppearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get setSectionAppearanceLabel;

  /// No description provided for @setSectionAppearanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Theme and accent colors'**
  String get setSectionAppearanceDesc;

  /// No description provided for @setSectionPlaybackLabel.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get setSectionPlaybackLabel;

  /// No description provided for @setSectionPlaybackDesc.
  ///
  /// In en, this message translates to:
  /// **'Autoplay, resume, seeking, captions'**
  String get setSectionPlaybackDesc;

  /// No description provided for @setSectionForYouLabel.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get setSectionForYouLabel;

  /// No description provided for @setSectionForYouDesc.
  ///
  /// In en, this message translates to:
  /// **'How Home, Reels, Feed and Up next pick videos'**
  String get setSectionForYouDesc;

  /// No description provided for @setSectionCacheLabel.
  ///
  /// In en, this message translates to:
  /// **'Data & storage'**
  String get setSectionCacheLabel;

  /// No description provided for @setSectionCacheDesc.
  ///
  /// In en, this message translates to:
  /// **'Caches and previews'**
  String get setSectionCacheDesc;

  /// No description provided for @setSectionPrivacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get setSectionPrivacyLabel;

  /// No description provided for @setSectionPrivacyDesc.
  ///
  /// In en, this message translates to:
  /// **'Screen and search history'**
  String get setSectionPrivacyDesc;

  /// No description provided for @setSectionServersLabel.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get setSectionServersLabel;

  /// No description provided for @setSectionServersDesc.
  ///
  /// In en, this message translates to:
  /// **'Add, switch and edit servers'**
  String get setSectionServersDesc;

  /// No description provided for @setSectionLibraryLabel.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get setSectionLibraryLabel;

  /// No description provided for @setSectionLibraryDesc.
  ///
  /// In en, this message translates to:
  /// **'Folders, file types, exclusions, deleting'**
  String get setSectionLibraryDesc;

  /// No description provided for @setSectionInterfaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Web interface'**
  String get setSectionInterfaceLabel;

  /// No description provided for @setSectionInterfaceDesc.
  ///
  /// In en, this message translates to:
  /// **'Shared with the Stash web UI'**
  String get setSectionInterfaceDesc;

  /// No description provided for @setSectionSecurityLabel.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get setSectionSecurityLabel;

  /// No description provided for @setSectionSecurityDesc.
  ///
  /// In en, this message translates to:
  /// **'Login and API key'**
  String get setSectionSecurityDesc;

  /// No description provided for @setSectionMetadataProvidersLabel.
  ///
  /// In en, this message translates to:
  /// **'Metadata providers'**
  String get setSectionMetadataProvidersLabel;

  /// No description provided for @setSectionMetadataProvidersDesc.
  ///
  /// In en, this message translates to:
  /// **'Stash-boxes and scrapers'**
  String get setSectionMetadataProvidersDesc;

  /// No description provided for @setSectionServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get setSectionServicesLabel;

  /// No description provided for @setSectionServicesDesc.
  ///
  /// In en, this message translates to:
  /// **'DLNA'**
  String get setSectionServicesDesc;

  /// No description provided for @setSectionSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get setSectionSystemLabel;

  /// No description provided for @setSectionSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'Paths, transcoding, previews, sprites, logging'**
  String get setSectionSystemDesc;

  /// No description provided for @setSectionLogsLabel.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get setSectionLogsLabel;

  /// No description provided for @setSectionLogsDesc.
  ///
  /// In en, this message translates to:
  /// **'Server log'**
  String get setSectionLogsDesc;

  /// No description provided for @setSectionChangelogLabel.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get setSectionChangelogLabel;

  /// No description provided for @setSectionChangelogDesc.
  ///
  /// In en, this message translates to:
  /// **'This app\'s release notes'**
  String get setSectionChangelogDesc;

  /// No description provided for @setSectionAboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About Toasty Stash'**
  String get setSectionAboutLabel;

  /// No description provided for @setSectionAboutDesc.
  ///
  /// In en, this message translates to:
  /// **'Version, what\'s new, licenses'**
  String get setSectionAboutDesc;

  /// No description provided for @setSectionSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'Support the app'**
  String get setSectionSupportLabel;

  /// No description provided for @setSectionSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'Patreon'**
  String get setSectionSupportDesc;

  /// No description provided for @setSectionJobsLabel.
  ///
  /// In en, this message translates to:
  /// **'Jobs and logs'**
  String get setSectionJobsLabel;

  /// No description provided for @setSectionJobsDesc.
  ///
  /// In en, this message translates to:
  /// **'Running jobs and server log'**
  String get setSectionJobsDesc;

  /// No description provided for @setSectionStatisticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get setSectionStatisticsLabel;

  /// No description provided for @setSectionStatisticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Library totals'**
  String get setSectionStatisticsDesc;

  /// No description provided for @setGroupAccentLabel.
  ///
  /// In en, this message translates to:
  /// **'Accent colors'**
  String get setGroupAccentLabel;

  /// No description provided for @setGroupPlaybackStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting playback'**
  String get setGroupPlaybackStartLabel;

  /// No description provided for @setGroupPlaybackSeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to seek'**
  String get setGroupPlaybackSeekLabel;

  /// No description provided for @setGroupPlaybackHistoryLabel.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get setGroupPlaybackHistoryLabel;

  /// No description provided for @setGroupCardsLabel.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get setGroupCardsLabel;

  /// No description provided for @setGroupImageCacheLabel.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get setGroupImageCacheLabel;

  /// No description provided for @setGroupLibraryFoldersLabel.
  ///
  /// In en, this message translates to:
  /// **'Library folders'**
  String get setGroupLibraryFoldersLabel;

  /// No description provided for @setGroupFileTypesLabel.
  ///
  /// In en, this message translates to:
  /// **'File types'**
  String get setGroupFileTypesLabel;

  /// No description provided for @setGroupExclusionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Exclusions'**
  String get setGroupExclusionsLabel;

  /// No description provided for @setGroupDeletingLabel.
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get setGroupDeletingLabel;

  /// No description provided for @setGroupImagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get setGroupImagesLabel;

  /// No description provided for @setGroupBasicsLabel.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get setGroupBasicsLabel;

  /// No description provided for @setGroupMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get setGroupMenuLabel;

  /// No description provided for @setGroupRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating system'**
  String get setGroupRatingLabel;

  /// No description provided for @setGroupScenePlayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Scene player'**
  String get setGroupScenePlayerLabel;

  /// No description provided for @setGroupWallLabel.
  ///
  /// In en, this message translates to:
  /// **'Wall and previews'**
  String get setGroupWallLabel;

  /// No description provided for @setGroupLightboxLabel.
  ///
  /// In en, this message translates to:
  /// **'Image viewer'**
  String get setGroupLightboxLabel;

  /// No description provided for @setGroupDetailPagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Detail pages'**
  String get setGroupDetailPagesLabel;

  /// No description provided for @setGroupEditingLabel.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get setGroupEditingLabel;

  /// No description provided for @setGroupInteractiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get setGroupInteractiveLabel;

  /// No description provided for @setGroupCustomizationLabel.
  ///
  /// In en, this message translates to:
  /// **'Web interface customization'**
  String get setGroupCustomizationLabel;

  /// No description provided for @setGroupLoginLabel.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get setGroupLoginLabel;

  /// No description provided for @setGroupApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get setGroupApiKeyLabel;

  /// No description provided for @setGroupSessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get setGroupSessionsLabel;

  /// No description provided for @setGroupStashBoxesLabel.
  ///
  /// In en, this message translates to:
  /// **'Stash-box instances'**
  String get setGroupStashBoxesLabel;

  /// No description provided for @setGroupScrapingLabel.
  ///
  /// In en, this message translates to:
  /// **'Scraping'**
  String get setGroupScrapingLabel;

  /// No description provided for @setGroupDlnaStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'DLNA status'**
  String get setGroupDlnaStatusLabel;

  /// No description provided for @setGroupDlnaLabel.
  ///
  /// In en, this message translates to:
  /// **'DLNA'**
  String get setGroupDlnaLabel;

  /// No description provided for @setGroupPathsLabel.
  ///
  /// In en, this message translates to:
  /// **'Paths'**
  String get setGroupPathsLabel;

  /// No description provided for @setGroupBinariesLabel.
  ///
  /// In en, this message translates to:
  /// **'Programs'**
  String get setGroupBinariesLabel;

  /// No description provided for @setGroupDatabaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Database and blobs'**
  String get setGroupDatabaseLabel;

  /// No description provided for @setGroupHashingLabel.
  ///
  /// In en, this message translates to:
  /// **'Hashing'**
  String get setGroupHashingLabel;

  /// No description provided for @setGroupTranscodingLabel.
  ///
  /// In en, this message translates to:
  /// **'Transcoding'**
  String get setGroupTranscodingLabel;

  /// No description provided for @setGroupPerformanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get setGroupPerformanceLabel;

  /// No description provided for @setGroupPreviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview generation'**
  String get setGroupPreviewsLabel;

  /// No description provided for @setGroupSpritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sprite generation'**
  String get setGroupSpritesLabel;

  /// No description provided for @setGroupHeatmapsLabel.
  ///
  /// In en, this message translates to:
  /// **'Funscript heatmaps'**
  String get setGroupHeatmapsLabel;

  /// No description provided for @setGroupLoggingLabel.
  ///
  /// In en, this message translates to:
  /// **'Logging'**
  String get setGroupLoggingLabel;

  /// No description provided for @setFieldLibraryPathsLabel.
  ///
  /// In en, this message translates to:
  /// **'Library folders'**
  String get setFieldLibraryPathsLabel;

  /// No description provided for @setFieldLibraryPathsDesc.
  ///
  /// In en, this message translates to:
  /// **'Folders Stash scans'**
  String get setFieldLibraryPathsDesc;

  /// No description provided for @setFieldVideoExtensionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Video extensions'**
  String get setFieldVideoExtensionsLabel;

  /// No description provided for @setFieldVideoExtensionsDesc.
  ///
  /// In en, this message translates to:
  /// **'One per line, without the dot'**
  String get setFieldVideoExtensionsDesc;

  /// No description provided for @setFieldImageExtensionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Image extensions'**
  String get setFieldImageExtensionsLabel;

  /// No description provided for @setFieldImageExtensionsDesc.
  ///
  /// In en, this message translates to:
  /// **'One per line, without the dot'**
  String get setFieldImageExtensionsDesc;

  /// No description provided for @setFieldGalleryExtensionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Gallery archive extensions'**
  String get setFieldGalleryExtensionsLabel;

  /// No description provided for @setFieldGalleryExtensionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Archives read as galleries, one per line'**
  String get setFieldGalleryExtensionsDesc;

  /// No description provided for @setFieldCreateGalleriesFromFoldersLabel.
  ///
  /// In en, this message translates to:
  /// **'Create galleries from folders'**
  String get setFieldCreateGalleriesFromFoldersLabel;

  /// No description provided for @setFieldCreateGalleriesFromFoldersDesc.
  ///
  /// In en, this message translates to:
  /// **'Folders that hold images become galleries'**
  String get setFieldCreateGalleriesFromFoldersDesc;

  /// No description provided for @setFieldGalleryCoverRegexLabel.
  ///
  /// In en, this message translates to:
  /// **'Gallery cover pattern'**
  String get setFieldGalleryCoverRegexLabel;

  /// No description provided for @setFieldGalleryCoverRegexDesc.
  ///
  /// In en, this message translates to:
  /// **'Regex matching the cover\'s file name'**
  String get setFieldGalleryCoverRegexDesc;

  /// No description provided for @setFieldVideoExcludesLabel.
  ///
  /// In en, this message translates to:
  /// **'Excluded video paths'**
  String get setFieldVideoExcludesLabel;

  /// No description provided for @setFieldVideoExcludesDesc.
  ///
  /// In en, this message translates to:
  /// **'One regex per line; matching paths are skipped'**
  String get setFieldVideoExcludesDesc;

  /// No description provided for @setFieldImageExcludesLabel.
  ///
  /// In en, this message translates to:
  /// **'Excluded image paths'**
  String get setFieldImageExcludesLabel;

  /// No description provided for @setFieldImageExcludesDesc.
  ///
  /// In en, this message translates to:
  /// **'One regex per line; matching paths are skipped'**
  String get setFieldImageExcludesDesc;

  /// No description provided for @setFieldDeleteFileDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete file by default'**
  String get setFieldDeleteFileDefaultLabel;

  /// No description provided for @setFieldDeleteFileDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Preselect “Delete file” when deleting'**
  String get setFieldDeleteFileDefaultDesc;

  /// No description provided for @setFieldDeleteGeneratedDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete generated files by default'**
  String get setFieldDeleteGeneratedDefaultLabel;

  /// No description provided for @setFieldDeleteGeneratedDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Preselect “Delete generated files” when deleting'**
  String get setFieldDeleteGeneratedDefaultDesc;

  /// No description provided for @setFieldDeleteTrashPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Trash folder'**
  String get setFieldDeleteTrashPathLabel;

  /// No description provided for @setFieldDeleteTrashPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Deleted files move here. Empty deletes them'**
  String get setFieldDeleteTrashPathDesc;

  /// No description provided for @setFieldWriteImageThumbnailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Save image thumbnails'**
  String get setFieldWriteImageThumbnailsLabel;

  /// No description provided for @setFieldWriteImageThumbnailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Save generated thumbnails to disk'**
  String get setFieldWriteImageThumbnailsDesc;

  /// No description provided for @setFieldCreateImageClipsFromVideosLabel.
  ///
  /// In en, this message translates to:
  /// **'Image clips from videos'**
  String get setFieldCreateImageClipsFromVideosLabel;

  /// No description provided for @setFieldCreateImageClipsFromVideosDesc.
  ///
  /// In en, this message translates to:
  /// **'Treat videos as clips in image-only folders'**
  String get setFieldCreateImageClipsFromVideosDesc;

  /// No description provided for @setFieldLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Web interface language'**
  String get setFieldLanguageLabel;

  /// No description provided for @setFieldLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Language code such as en-US'**
  String get setFieldLanguageDesc;

  /// No description provided for @setFieldSfwContentModeLabel.
  ///
  /// In en, this message translates to:
  /// **'SFW mode'**
  String get setFieldSfwContentModeLabel;

  /// No description provided for @setFieldSfwContentModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide adult details'**
  String get setFieldSfwContentModeDesc;

  /// No description provided for @setFieldShowStudioAsTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Studio as text'**
  String get setFieldShowStudioAsTextLabel;

  /// No description provided for @setFieldShowStudioAsTextDesc.
  ///
  /// In en, this message translates to:
  /// **'Show studio names instead of studio logos'**
  String get setFieldShowStudioAsTextDesc;

  /// No description provided for @setFieldAbbreviateCountersLabel.
  ///
  /// In en, this message translates to:
  /// **'Short counters'**
  String get setFieldAbbreviateCountersLabel;

  /// No description provided for @setFieldAbbreviateCountersDesc.
  ///
  /// In en, this message translates to:
  /// **'Show 1.2K instead of 1200'**
  String get setFieldAbbreviateCountersDesc;

  /// No description provided for @setFieldMenuItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Menu items'**
  String get setFieldMenuItemsLabel;

  /// No description provided for @setFieldMenuItemsDesc.
  ///
  /// In en, this message translates to:
  /// **'Shown in the web interface menu'**
  String get setFieldMenuItemsDesc;

  /// No description provided for @setFieldRatingSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating system'**
  String get setFieldRatingSystemLabel;

  /// No description provided for @setFieldRatingSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'How ratings are shown and entered'**
  String get setFieldRatingSystemDesc;

  /// No description provided for @setChoiceRatingSystemStars.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get setChoiceRatingSystemStars;

  /// No description provided for @setChoiceRatingSystemDecimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal (0 to 10)'**
  String get setChoiceRatingSystemDecimal;

  /// No description provided for @setFieldStarPrecisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Star precision'**
  String get setFieldStarPrecisionLabel;

  /// No description provided for @setFieldStarPrecisionDesc.
  ///
  /// In en, this message translates to:
  /// **'Smallest step when rating with stars'**
  String get setFieldStarPrecisionDesc;

  /// No description provided for @setChoiceStarPrecisionFull.
  ///
  /// In en, this message translates to:
  /// **'Full star'**
  String get setChoiceStarPrecisionFull;

  /// No description provided for @setChoiceStarPrecisionHalf.
  ///
  /// In en, this message translates to:
  /// **'Half star'**
  String get setChoiceStarPrecisionHalf;

  /// No description provided for @setChoiceStarPrecisionQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter star'**
  String get setChoiceStarPrecisionQuarter;

  /// No description provided for @setChoiceStarPrecisionTenth.
  ///
  /// In en, this message translates to:
  /// **'Tenth of a star'**
  String get setChoiceStarPrecisionTenth;

  /// No description provided for @setFieldShowScrubberLabel.
  ///
  /// In en, this message translates to:
  /// **'Show scrubber'**
  String get setFieldShowScrubberLabel;

  /// No description provided for @setFieldShowScrubberDesc.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail strip under the player'**
  String get setFieldShowScrubberDesc;

  /// No description provided for @setFieldAutostartVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Autostart video'**
  String get setFieldAutostartVideoLabel;

  /// No description provided for @setFieldAutostartVideoDesc.
  ///
  /// In en, this message translates to:
  /// **'Start playing when a scene opens'**
  String get setFieldAutostartVideoDesc;

  /// No description provided for @setFieldAutostartVideoOnPlaySelectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Autostart from play buttons'**
  String get setFieldAutostartVideoOnPlaySelectedLabel;

  /// No description provided for @setFieldAutostartVideoOnPlaySelectedDesc.
  ///
  /// In en, this message translates to:
  /// **'From Play selected or Play random'**
  String get setFieldAutostartVideoOnPlaySelectedDesc;

  /// No description provided for @setFieldContinuePlaylistDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue playlist'**
  String get setFieldContinuePlaylistDefaultLabel;

  /// No description provided for @setFieldContinuePlaylistDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Play the next scene when one ends'**
  String get setFieldContinuePlaylistDefaultDesc;

  /// No description provided for @setFieldMaximumLoopDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Loop scenes shorter than'**
  String get setFieldMaximumLoopDurationLabel;

  /// No description provided for @setFieldMaximumLoopDurationDesc.
  ///
  /// In en, this message translates to:
  /// **'Seconds. 0 turns looping off'**
  String get setFieldMaximumLoopDurationDesc;

  /// No description provided for @setFieldWallShowTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Titles on the wall'**
  String get setFieldWallShowTitleLabel;

  /// No description provided for @setFieldWallShowTitleDesc.
  ///
  /// In en, this message translates to:
  /// **'Show titles and tags on wall tiles'**
  String get setFieldWallShowTitleDesc;

  /// No description provided for @setFieldWallPlaybackLabel.
  ///
  /// In en, this message translates to:
  /// **'Wall previews'**
  String get setFieldWallPlaybackLabel;

  /// No description provided for @setFieldWallPlaybackDesc.
  ///
  /// In en, this message translates to:
  /// **'What wall tiles play'**
  String get setFieldWallPlaybackDesc;

  /// No description provided for @setChoiceWallPlaybackVideo.
  ///
  /// In en, this message translates to:
  /// **'Video preview'**
  String get setChoiceWallPlaybackVideo;

  /// No description provided for @setChoiceWallPlaybackAnimation.
  ///
  /// In en, this message translates to:
  /// **'Animated image'**
  String get setChoiceWallPlaybackAnimation;

  /// No description provided for @setChoiceWallPlaybackImage.
  ///
  /// In en, this message translates to:
  /// **'Still image'**
  String get setChoiceWallPlaybackImage;

  /// No description provided for @setFieldSoundOnPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Sound on previews'**
  String get setFieldSoundOnPreviewLabel;

  /// No description provided for @setFieldSoundOnPreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Play audio in hover previews'**
  String get setFieldSoundOnPreviewDesc;

  /// No description provided for @setFieldSlideshowDelayLabel.
  ///
  /// In en, this message translates to:
  /// **'Slideshow delay'**
  String get setFieldSlideshowDelayLabel;

  /// No description provided for @setFieldSlideshowDelayDesc.
  ///
  /// In en, this message translates to:
  /// **'Seconds per image'**
  String get setFieldSlideshowDelayDesc;

  /// No description provided for @setFieldLightboxDisplayModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Display mode'**
  String get setFieldLightboxDisplayModeLabel;

  /// No description provided for @setFieldLightboxDisplayModeDesc.
  ///
  /// In en, this message translates to:
  /// **'How images are sized'**
  String get setFieldLightboxDisplayModeDesc;

  /// No description provided for @setChoiceLightboxDisplayModeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original size'**
  String get setChoiceLightboxDisplayModeOriginal;

  /// No description provided for @setChoiceLightboxDisplayModeFitXy.
  ///
  /// In en, this message translates to:
  /// **'Fit to screen'**
  String get setChoiceLightboxDisplayModeFitXy;

  /// No description provided for @setChoiceLightboxDisplayModeFitX.
  ///
  /// In en, this message translates to:
  /// **'Fit to width'**
  String get setChoiceLightboxDisplayModeFitX;

  /// No description provided for @setFieldLightboxScaleUpLabel.
  ///
  /// In en, this message translates to:
  /// **'Enlarge small images'**
  String get setFieldLightboxScaleUpLabel;

  /// No description provided for @setFieldLightboxResetZoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom when moving on'**
  String get setFieldLightboxResetZoomLabel;

  /// No description provided for @setFieldLightboxResetZoomDesc.
  ///
  /// In en, this message translates to:
  /// **'Zoom returns to fit on the next image'**
  String get setFieldLightboxResetZoomDesc;

  /// No description provided for @setFieldLightboxScrollModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Scroll wheel'**
  String get setFieldLightboxScrollModeLabel;

  /// No description provided for @setFieldLightboxScrollModeDesc.
  ///
  /// In en, this message translates to:
  /// **'What scrolling does in the viewer'**
  String get setFieldLightboxScrollModeDesc;

  /// No description provided for @setChoiceLightboxScrollModeZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get setChoiceLightboxScrollModeZoom;

  /// No description provided for @setChoiceLightboxScrollModePanY.
  ///
  /// In en, this message translates to:
  /// **'Move up and down'**
  String get setChoiceLightboxScrollModePanY;

  /// No description provided for @setFieldLightboxScrollAttemptsLabel.
  ///
  /// In en, this message translates to:
  /// **'Scrolls before next image'**
  String get setFieldLightboxScrollAttemptsLabel;

  /// No description provided for @setFieldLightboxScrollAttemptsDesc.
  ///
  /// In en, this message translates to:
  /// **'Scrolls past the edge before changing image'**
  String get setFieldLightboxScrollAttemptsDesc;

  /// No description provided for @setFieldLightboxDisableAnimationLabel.
  ///
  /// In en, this message translates to:
  /// **'No image animation'**
  String get setFieldLightboxDisableAnimationLabel;

  /// No description provided for @setFieldShowAllDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Show all details'**
  String get setFieldShowAllDetailsLabel;

  /// No description provided for @setFieldShowAllDetailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Expand every section on detail pages'**
  String get setFieldShowAllDetailsDesc;

  /// No description provided for @setFieldCompactExpandedDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Compact expanded details'**
  String get setFieldCompactExpandedDetailsLabel;

  /// No description provided for @setFieldCompactExpandedDetailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Tighter layout when details are expanded'**
  String get setFieldCompactExpandedDetailsDesc;

  /// No description provided for @setFieldPerformerBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Performer background image'**
  String get setFieldPerformerBackgroundLabel;

  /// No description provided for @setFieldStudioBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Studio background image'**
  String get setFieldStudioBackgroundLabel;

  /// No description provided for @setFieldTagBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag background image'**
  String get setFieldTagBackgroundLabel;

  /// No description provided for @setFieldGroupBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Group background image'**
  String get setFieldGroupBackgroundLabel;

  /// No description provided for @setFieldShowChildTagContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Include sub-tag content'**
  String get setFieldShowChildTagContentLabel;

  /// No description provided for @setFieldShowChildTagContentDesc.
  ///
  /// In en, this message translates to:
  /// **'Tag pages also list items tagged with sub-tags'**
  String get setFieldShowChildTagContentDesc;

  /// No description provided for @setFieldShowChildStudioContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Include sub-studio content'**
  String get setFieldShowChildStudioContentLabel;

  /// No description provided for @setFieldShowChildStudioContentDesc.
  ///
  /// In en, this message translates to:
  /// **'Studio pages also list items from child studios'**
  String get setFieldShowChildStudioContentDesc;

  /// No description provided for @setFieldShowTagCardOnHoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag card on hover'**
  String get setFieldShowTagCardOnHoverLabel;

  /// No description provided for @setFieldShowTagCardOnHoverDesc.
  ///
  /// In en, this message translates to:
  /// **'Show a tag card when pointing at a tag'**
  String get setFieldShowTagCardOnHoverDesc;

  /// No description provided for @setFieldShowLinksOnPerformerCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Links on performer cards'**
  String get setFieldShowLinksOnPerformerCardLabel;

  /// No description provided for @setFieldDisableCreatePerformerLabel.
  ///
  /// In en, this message translates to:
  /// **'No quick-create for performers'**
  String get setFieldDisableCreatePerformerLabel;

  /// No description provided for @setFieldDisableCreatePerformerDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide \"create new\" in performer pickers'**
  String get setFieldDisableCreatePerformerDesc;

  /// No description provided for @setFieldDisableCreateStudioLabel.
  ///
  /// In en, this message translates to:
  /// **'No quick-create for studios'**
  String get setFieldDisableCreateStudioLabel;

  /// No description provided for @setFieldDisableCreateStudioDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide \"create new\" in studio pickers'**
  String get setFieldDisableCreateStudioDesc;

  /// No description provided for @setFieldDisableCreateTagLabel.
  ///
  /// In en, this message translates to:
  /// **'No quick-create for tags'**
  String get setFieldDisableCreateTagLabel;

  /// No description provided for @setFieldDisableCreateTagDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide \"create new\" in tag pickers'**
  String get setFieldDisableCreateTagDesc;

  /// No description provided for @setFieldDisableCreateGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'No quick-create for groups'**
  String get setFieldDisableCreateGroupLabel;

  /// No description provided for @setFieldDisableCreateGroupDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide \"create new\" in group pickers'**
  String get setFieldDisableCreateGroupDesc;

  /// No description provided for @setFieldDisableCreateGalleryLabel.
  ///
  /// In en, this message translates to:
  /// **'No quick-create for galleries'**
  String get setFieldDisableCreateGalleryLabel;

  /// No description provided for @setFieldDisableCreateGalleryDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide \"create new\" in gallery pickers'**
  String get setFieldDisableCreateGalleryDesc;

  /// No description provided for @setFieldFunscriptOffsetLabel.
  ///
  /// In en, this message translates to:
  /// **'Funscript offset'**
  String get setFieldFunscriptOffsetLabel;

  /// No description provided for @setFieldFunscriptOffsetDesc.
  ///
  /// In en, this message translates to:
  /// **'Milliseconds added to funscript timing'**
  String get setFieldFunscriptOffsetDesc;

  /// No description provided for @setFieldUseStashHostedFunscriptLabel.
  ///
  /// In en, this message translates to:
  /// **'Server-hosted funscripts'**
  String get setFieldUseStashHostedFunscriptLabel;

  /// No description provided for @setFieldCssEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom CSS'**
  String get setFieldCssEnabledLabel;

  /// No description provided for @setFieldCssEnabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Web interface only'**
  String get setFieldCssEnabledDesc;

  /// No description provided for @setFieldCssLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom CSS code'**
  String get setFieldCssLabel;

  /// No description provided for @setFieldJavascriptEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom JavaScript'**
  String get setFieldJavascriptEnabledLabel;

  /// No description provided for @setFieldJavascriptEnabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Web interface only'**
  String get setFieldJavascriptEnabledDesc;

  /// No description provided for @setFieldJavascriptLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom JavaScript code'**
  String get setFieldJavascriptLabel;

  /// No description provided for @setFieldCustomLocalesEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom text'**
  String get setFieldCustomLocalesEnabledLabel;

  /// No description provided for @setFieldCustomLocalesEnabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Web interface only'**
  String get setFieldCustomLocalesEnabledDesc;

  /// No description provided for @setFieldCustomLocalesLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom text overrides'**
  String get setFieldCustomLocalesLabel;

  /// No description provided for @setFieldCustomLocalesDesc.
  ///
  /// In en, this message translates to:
  /// **'JSON object of text overrides'**
  String get setFieldCustomLocalesDesc;

  /// No description provided for @setFieldMaxSessionAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Session length'**
  String get setFieldMaxSessionAgeLabel;

  /// No description provided for @setFieldMaxSessionAgeDesc.
  ///
  /// In en, this message translates to:
  /// **'Seconds a web sign-in stays valid'**
  String get setFieldMaxSessionAgeDesc;

  /// No description provided for @setFieldScraperUserAgentLabel.
  ///
  /// In en, this message translates to:
  /// **'User agent'**
  String get setFieldScraperUserAgentLabel;

  /// No description provided for @setFieldScraperUserAgentDesc.
  ///
  /// In en, this message translates to:
  /// **'Empty uses the default'**
  String get setFieldScraperUserAgentDesc;

  /// No description provided for @setFieldScraperCdpPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Chrome path or address'**
  String get setFieldScraperCdpPathLabel;

  /// No description provided for @setFieldScraperCdpPathDesc.
  ///
  /// In en, this message translates to:
  /// **'For scrapers that need a browser'**
  String get setFieldScraperCdpPathDesc;

  /// No description provided for @setFieldScraperCertCheckLabel.
  ///
  /// In en, this message translates to:
  /// **'Check certificates'**
  String get setFieldScraperCertCheckLabel;

  /// No description provided for @setFieldScraperCertCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Reject invalid certificates when scraping'**
  String get setFieldScraperCertCheckDesc;

  /// No description provided for @setFieldExcludeTagPatternsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ignored tags'**
  String get setFieldExcludeTagPatternsLabel;

  /// No description provided for @setFieldExcludeTagPatternsDesc.
  ///
  /// In en, this message translates to:
  /// **'One regex per line; matching tags are dropped'**
  String get setFieldExcludeTagPatternsDesc;

  /// No description provided for @setFieldDlnaServerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Server name'**
  String get setFieldDlnaServerNameLabel;

  /// No description provided for @setFieldDlnaServerNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Shown on DLNA devices. Empty uses the default'**
  String get setFieldDlnaServerNameDesc;

  /// No description provided for @setFieldDlnaEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Start with the server'**
  String get setFieldDlnaEnabledLabel;

  /// No description provided for @setFieldDlnaPortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get setFieldDlnaPortLabel;

  /// No description provided for @setFieldDlnaWhitelistedIpsLabel.
  ///
  /// In en, this message translates to:
  /// **'Always allowed addresses'**
  String get setFieldDlnaWhitelistedIpsLabel;

  /// No description provided for @setFieldDlnaWhitelistedIpsDesc.
  ///
  /// In en, this message translates to:
  /// **'One IP address per line'**
  String get setFieldDlnaWhitelistedIpsDesc;

  /// No description provided for @setFieldDlnaInterfacesLabel.
  ///
  /// In en, this message translates to:
  /// **'Network interfaces'**
  String get setFieldDlnaInterfacesLabel;

  /// No description provided for @setFieldDlnaInterfacesDesc.
  ///
  /// In en, this message translates to:
  /// **'One per line. Empty uses all'**
  String get setFieldDlnaInterfacesDesc;

  /// No description provided for @setFieldDlnaVideoSortOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Video order'**
  String get setFieldDlnaVideoSortOrderLabel;

  /// No description provided for @setChoiceDlnaVideoSortOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get setChoiceDlnaVideoSortOrderTitle;

  /// No description provided for @setChoiceDlnaVideoSortOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get setChoiceDlnaVideoSortOrderDate;

  /// No description provided for @setChoiceDlnaVideoSortOrderCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get setChoiceDlnaVideoSortOrderCreatedAt;

  /// No description provided for @setChoiceDlnaVideoSortOrderUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Date updated'**
  String get setChoiceDlnaVideoSortOrderUpdatedAt;

  /// No description provided for @setChoiceDlnaVideoSortOrderPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get setChoiceDlnaVideoSortOrderPath;

  /// No description provided for @setChoiceDlnaVideoSortOrderDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get setChoiceDlnaVideoSortOrderDuration;

  /// No description provided for @setChoiceDlnaVideoSortOrderRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get setChoiceDlnaVideoSortOrderRating;

  /// No description provided for @setChoiceDlnaVideoSortOrderRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get setChoiceDlnaVideoSortOrderRandom;

  /// No description provided for @setFieldConfigFilePathLabel.
  ///
  /// In en, this message translates to:
  /// **'Configuration file'**
  String get setFieldConfigFilePathLabel;

  /// No description provided for @setFieldGeneratedPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated files'**
  String get setFieldGeneratedPathLabel;

  /// No description provided for @setFieldGeneratedPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Previews, sprites and transcodes'**
  String get setFieldGeneratedPathDesc;

  /// No description provided for @setFieldCachePathLabel.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get setFieldCachePathLabel;

  /// No description provided for @setFieldCachePathDesc.
  ///
  /// In en, this message translates to:
  /// **'Temporary files'**
  String get setFieldCachePathDesc;

  /// No description provided for @setFieldMetadataPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Metadata'**
  String get setFieldMetadataPathLabel;

  /// No description provided for @setFieldMetadataPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Import and export files'**
  String get setFieldMetadataPathDesc;

  /// No description provided for @setFieldScrapersPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Scrapers'**
  String get setFieldScrapersPathLabel;

  /// No description provided for @setFieldScrapersPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Scraper definitions'**
  String get setFieldScrapersPathDesc;

  /// No description provided for @setFieldBackupDirectoryPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get setFieldBackupDirectoryPathLabel;

  /// No description provided for @setFieldBackupDirectoryPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Empty uses the database folder'**
  String get setFieldBackupDirectoryPathDesc;

  /// No description provided for @setFieldCustomPerformerImageLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Default performer images'**
  String get setFieldCustomPerformerImageLocationLabel;

  /// No description provided for @setFieldCustomPerformerImageLocationDesc.
  ///
  /// In en, this message translates to:
  /// **'Used for performers without an image'**
  String get setFieldCustomPerformerImageLocationDesc;

  /// No description provided for @setFieldFfmpegPathLabel.
  ///
  /// In en, this message translates to:
  /// **'ffmpeg program'**
  String get setFieldFfmpegPathLabel;

  /// No description provided for @setFieldFfmpegPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Empty finds it automatically'**
  String get setFieldFfmpegPathDesc;

  /// No description provided for @setFieldFfprobePathLabel.
  ///
  /// In en, this message translates to:
  /// **'ffprobe program'**
  String get setFieldFfprobePathLabel;

  /// No description provided for @setFieldFfprobePathDesc.
  ///
  /// In en, this message translates to:
  /// **'Empty finds it automatically'**
  String get setFieldFfprobePathDesc;

  /// No description provided for @setFieldPythonPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Python program'**
  String get setFieldPythonPathLabel;

  /// No description provided for @setFieldPythonPathDesc.
  ///
  /// In en, this message translates to:
  /// **'For scrapers and plugins. Empty finds it automatically'**
  String get setFieldPythonPathDesc;

  /// No description provided for @setFieldDatabasePathLabel.
  ///
  /// In en, this message translates to:
  /// **'Database file'**
  String get setFieldDatabasePathLabel;

  /// No description provided for @setFieldDatabasePathDesc.
  ///
  /// In en, this message translates to:
  /// **'Applies after a server restart'**
  String get setFieldDatabasePathDesc;

  /// No description provided for @setFieldBlobsStorageLabel.
  ///
  /// In en, this message translates to:
  /// **'Image storage'**
  String get setFieldBlobsStorageLabel;

  /// No description provided for @setFieldBlobsStorageDesc.
  ///
  /// In en, this message translates to:
  /// **'Where covers and other images are kept'**
  String get setFieldBlobsStorageDesc;

  /// No description provided for @setChoiceBlobsStorageDatabase.
  ///
  /// In en, this message translates to:
  /// **'In the database'**
  String get setChoiceBlobsStorageDatabase;

  /// No description provided for @setChoiceBlobsStorageFilesystem.
  ///
  /// In en, this message translates to:
  /// **'In a folder'**
  String get setChoiceBlobsStorageFilesystem;

  /// No description provided for @setFieldBlobsPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Image storage folder'**
  String get setFieldBlobsPathLabel;

  /// No description provided for @setFieldBlobsPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Needed when images are kept in a folder'**
  String get setFieldBlobsPathDesc;

  /// No description provided for @setFieldCalculateMd5Label.
  ///
  /// In en, this message translates to:
  /// **'Calculate MD5'**
  String get setFieldCalculateMd5Label;

  /// No description provided for @setFieldCalculateMd5Desc.
  ///
  /// In en, this message translates to:
  /// **'Also hash videos with MD5 (slower scans)'**
  String get setFieldCalculateMd5Desc;

  /// No description provided for @setFieldVideoFileNamingAlgorithmLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated file names'**
  String get setFieldVideoFileNamingAlgorithmLabel;

  /// No description provided for @setFieldVideoFileNamingAlgorithmDesc.
  ///
  /// In en, this message translates to:
  /// **'Checksum used to name generated files'**
  String get setFieldVideoFileNamingAlgorithmDesc;

  /// No description provided for @setChoiceVideoFileNamingAlgorithmOshash.
  ///
  /// In en, this message translates to:
  /// **'oshash'**
  String get setChoiceVideoFileNamingAlgorithmOshash;

  /// No description provided for @setChoiceVideoFileNamingAlgorithmMd5.
  ///
  /// In en, this message translates to:
  /// **'MD5'**
  String get setChoiceVideoFileNamingAlgorithmMd5;

  /// No description provided for @setFieldMaxTranscodeSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Largest generated transcode'**
  String get setFieldMaxTranscodeSizeLabel;

  /// No description provided for @setFieldMaxTranscodeSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest resolution for saved transcodes'**
  String get setFieldMaxTranscodeSizeDesc;

  /// No description provided for @setChoiceMaxTranscodeSizeLow.
  ///
  /// In en, this message translates to:
  /// **'240p'**
  String get setChoiceMaxTranscodeSizeLow;

  /// No description provided for @setChoiceMaxTranscodeSizeStandard.
  ///
  /// In en, this message translates to:
  /// **'480p'**
  String get setChoiceMaxTranscodeSizeStandard;

  /// No description provided for @setChoiceMaxTranscodeSizeStandardHd.
  ///
  /// In en, this message translates to:
  /// **'720p'**
  String get setChoiceMaxTranscodeSizeStandardHd;

  /// No description provided for @setChoiceMaxTranscodeSizeFullHd.
  ///
  /// In en, this message translates to:
  /// **'1080p'**
  String get setChoiceMaxTranscodeSizeFullHd;

  /// No description provided for @setChoiceMaxTranscodeSizeFourK.
  ///
  /// In en, this message translates to:
  /// **'4K'**
  String get setChoiceMaxTranscodeSizeFourK;

  /// No description provided for @setChoiceMaxTranscodeSizeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get setChoiceMaxTranscodeSizeOriginal;

  /// No description provided for @setFieldMaxStreamingTranscodeSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Largest live transcode'**
  String get setFieldMaxStreamingTranscodeSizeLabel;

  /// No description provided for @setFieldMaxStreamingTranscodeSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest resolution while streaming'**
  String get setFieldMaxStreamingTranscodeSizeDesc;

  /// No description provided for @setChoiceMaxStreamingTranscodeSizeLow.
  ///
  /// In en, this message translates to:
  /// **'240p'**
  String get setChoiceMaxStreamingTranscodeSizeLow;

  /// No description provided for @setChoiceMaxStreamingTranscodeSizeStandard.
  ///
  /// In en, this message translates to:
  /// **'480p'**
  String get setChoiceMaxStreamingTranscodeSizeStandard;

  /// No description provided for @setChoiceMaxStreamingTranscodeSizeStandardHd.
  ///
  /// In en, this message translates to:
  /// **'720p'**
  String get setChoiceMaxStreamingTranscodeSizeStandardHd;

  /// No description provided for @setChoiceMaxStreamingTranscodeSizeFullHd.
  ///
  /// In en, this message translates to:
  /// **'1080p'**
  String get setChoiceMaxStreamingTranscodeSizeFullHd;

  /// No description provided for @setChoiceMaxStreamingTranscodeSizeFourK.
  ///
  /// In en, this message translates to:
  /// **'4K'**
  String get setChoiceMaxStreamingTranscodeSizeFourK;

  /// No description provided for @setChoiceMaxStreamingTranscodeSizeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get setChoiceMaxStreamingTranscodeSizeOriginal;

  /// No description provided for @setFieldTranscodeHardwareAccelerationLabel.
  ///
  /// In en, this message translates to:
  /// **'Hardware acceleration'**
  String get setFieldTranscodeHardwareAccelerationLabel;

  /// No description provided for @setFieldTranscodeHardwareAccelerationDesc.
  ///
  /// In en, this message translates to:
  /// **'Use the graphics card when available'**
  String get setFieldTranscodeHardwareAccelerationDesc;

  /// No description provided for @setFieldTranscodeInputArgsLabel.
  ///
  /// In en, this message translates to:
  /// **'Transcode input arguments'**
  String get setFieldTranscodeInputArgsLabel;

  /// No description provided for @setFieldTranscodeInputArgsDesc.
  ///
  /// In en, this message translates to:
  /// **'One ffmpeg argument per line, before the input'**
  String get setFieldTranscodeInputArgsDesc;

  /// No description provided for @setFieldTranscodeOutputArgsLabel.
  ///
  /// In en, this message translates to:
  /// **'Transcode output arguments'**
  String get setFieldTranscodeOutputArgsLabel;

  /// No description provided for @setFieldTranscodeOutputArgsDesc.
  ///
  /// In en, this message translates to:
  /// **'One ffmpeg argument per line, before the output'**
  String get setFieldTranscodeOutputArgsDesc;

  /// No description provided for @setFieldLiveTranscodeInputArgsLabel.
  ///
  /// In en, this message translates to:
  /// **'Live transcode input arguments'**
  String get setFieldLiveTranscodeInputArgsLabel;

  /// No description provided for @setFieldLiveTranscodeInputArgsDesc.
  ///
  /// In en, this message translates to:
  /// **'One ffmpeg argument per line for streaming'**
  String get setFieldLiveTranscodeInputArgsDesc;

  /// No description provided for @setFieldLiveTranscodeOutputArgsLabel.
  ///
  /// In en, this message translates to:
  /// **'Live transcode output arguments'**
  String get setFieldLiveTranscodeOutputArgsLabel;

  /// No description provided for @setFieldLiveTranscodeOutputArgsDesc.
  ///
  /// In en, this message translates to:
  /// **'One ffmpeg argument per line for streaming'**
  String get setFieldLiveTranscodeOutputArgsDesc;

  /// No description provided for @setFieldParallelTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Parallel tasks'**
  String get setFieldParallelTasksLabel;

  /// No description provided for @setFieldParallelTasksDesc.
  ///
  /// In en, this message translates to:
  /// **'0 picks automatically'**
  String get setFieldParallelTasksDesc;

  /// No description provided for @setFieldPreviewPresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Encoding speed'**
  String get setFieldPreviewPresetLabel;

  /// No description provided for @setFieldPreviewPresetDesc.
  ///
  /// In en, this message translates to:
  /// **'Slower gives better previews'**
  String get setFieldPreviewPresetDesc;

  /// No description provided for @setChoicePreviewPresetUltrafast.
  ///
  /// In en, this message translates to:
  /// **'Ultra fast'**
  String get setChoicePreviewPresetUltrafast;

  /// No description provided for @setChoicePreviewPresetVeryfast.
  ///
  /// In en, this message translates to:
  /// **'Very fast'**
  String get setChoicePreviewPresetVeryfast;

  /// No description provided for @setChoicePreviewPresetFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get setChoicePreviewPresetFast;

  /// No description provided for @setChoicePreviewPresetMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get setChoicePreviewPresetMedium;

  /// No description provided for @setChoicePreviewPresetSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get setChoicePreviewPresetSlow;

  /// No description provided for @setChoicePreviewPresetSlower.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get setChoicePreviewPresetSlower;

  /// No description provided for @setChoicePreviewPresetVeryslow.
  ///
  /// In en, this message translates to:
  /// **'Very slow'**
  String get setChoicePreviewPresetVeryslow;

  /// No description provided for @setFieldPreviewAudioLabel.
  ///
  /// In en, this message translates to:
  /// **'Include audio'**
  String get setFieldPreviewAudioLabel;

  /// No description provided for @setFieldPreviewSegmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get setFieldPreviewSegmentsLabel;

  /// No description provided for @setFieldPreviewSegmentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Number of clips in a preview'**
  String get setFieldPreviewSegmentsDesc;

  /// No description provided for @setFieldPreviewSegmentDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Segment length'**
  String get setFieldPreviewSegmentDurationLabel;

  /// No description provided for @setFieldPreviewSegmentDurationDesc.
  ///
  /// In en, this message translates to:
  /// **'Seconds per clip'**
  String get setFieldPreviewSegmentDurationDesc;

  /// No description provided for @setFieldPreviewExcludeStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip at start'**
  String get setFieldPreviewExcludeStartLabel;

  /// No description provided for @setFieldPreviewExcludeStartDesc.
  ///
  /// In en, this message translates to:
  /// **'Seconds (10) or percent (5%)'**
  String get setFieldPreviewExcludeStartDesc;

  /// No description provided for @setFieldPreviewExcludeEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip at end'**
  String get setFieldPreviewExcludeEndLabel;

  /// No description provided for @setFieldPreviewExcludeEndDesc.
  ///
  /// In en, this message translates to:
  /// **'Seconds (10) or percent (5%)'**
  String get setFieldPreviewExcludeEndDesc;

  /// No description provided for @setFieldSpriteScreenshotSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail size'**
  String get setFieldSpriteScreenshotSizeLabel;

  /// No description provided for @setFieldSpriteScreenshotSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Longest side, in pixels'**
  String get setFieldSpriteScreenshotSizeDesc;

  /// No description provided for @setFieldUseCustomSpriteIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom spacing'**
  String get setFieldUseCustomSpriteIntervalLabel;

  /// No description provided for @setFieldUseCustomSpriteIntervalDesc.
  ///
  /// In en, this message translates to:
  /// **'Use the values below instead of defaults'**
  String get setFieldUseCustomSpriteIntervalDesc;

  /// No description provided for @setFieldSpriteIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Seconds between thumbnails'**
  String get setFieldSpriteIntervalLabel;

  /// No description provided for @setFieldSpriteIntervalDesc.
  ///
  /// In en, this message translates to:
  /// **'Used with custom spacing'**
  String get setFieldSpriteIntervalDesc;

  /// No description provided for @setFieldMinimumSpritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Fewest thumbnails'**
  String get setFieldMinimumSpritesLabel;

  /// No description provided for @setFieldMinimumSpritesDesc.
  ///
  /// In en, this message translates to:
  /// **'Used with custom spacing'**
  String get setFieldMinimumSpritesDesc;

  /// No description provided for @setFieldMaximumSpritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Most thumbnails'**
  String get setFieldMaximumSpritesLabel;

  /// No description provided for @setFieldMaximumSpritesDesc.
  ///
  /// In en, this message translates to:
  /// **'Used with custom spacing'**
  String get setFieldMaximumSpritesDesc;

  /// No description provided for @setFieldDrawFunscriptHeatmapRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Show range'**
  String get setFieldDrawFunscriptHeatmapRangeLabel;

  /// No description provided for @setFieldDrawFunscriptHeatmapRangeDesc.
  ///
  /// In en, this message translates to:
  /// **'Include the motion range in funscript heatmaps'**
  String get setFieldDrawFunscriptHeatmapRangeDesc;

  /// No description provided for @setFieldLogFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Log file'**
  String get setFieldLogFileLabel;

  /// No description provided for @setFieldLogFileDesc.
  ///
  /// In en, this message translates to:
  /// **'Empty keeps no file'**
  String get setFieldLogFileDesc;

  /// No description provided for @setFieldLogOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Log to console'**
  String get setFieldLogOutLabel;

  /// No description provided for @setFieldLogLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Log level'**
  String get setFieldLogLevelLabel;

  /// No description provided for @setFieldLogLevelDesc.
  ///
  /// In en, this message translates to:
  /// **'Lowest level that is kept'**
  String get setFieldLogLevelDesc;

  /// No description provided for @setChoiceLogLevelTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get setChoiceLogLevelTrace;

  /// No description provided for @setChoiceLogLevelDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get setChoiceLogLevelDebug;

  /// No description provided for @setChoiceLogLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get setChoiceLogLevelInfo;

  /// No description provided for @setChoiceLogLevelWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get setChoiceLogLevelWarning;

  /// No description provided for @setChoiceLogLevelError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get setChoiceLogLevelError;

  /// No description provided for @setFieldLogAccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Log web requests'**
  String get setFieldLogAccessLabel;

  /// No description provided for @setFieldLogFileMaxSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Largest log file'**
  String get setFieldLogFileMaxSizeLabel;

  /// No description provided for @setFieldLogFileMaxSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'In MB. 0 means no limit'**
  String get setFieldLogFileMaxSizeDesc;

  /// No description provided for @setAppAutoplayLabel.
  ///
  /// In en, this message translates to:
  /// **'Autoplay'**
  String get setAppAutoplayLabel;

  /// No description provided for @setAppAutoplayDesc.
  ///
  /// In en, this message translates to:
  /// **'Start playing as soon as a video opens'**
  String get setAppAutoplayDesc;

  /// No description provided for @setAppDefaultSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Default speed'**
  String get setAppDefaultSpeedLabel;

  /// No description provided for @setAppSkipForwardSecondsLabel.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get setAppSkipForwardSecondsLabel;

  /// No description provided for @setAppSkipForwardSecondsDesc.
  ///
  /// In en, this message translates to:
  /// **'Double tap on the right'**
  String get setAppSkipForwardSecondsDesc;

  /// No description provided for @setAppSkipBackSecondsLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get setAppSkipBackSecondsLabel;

  /// No description provided for @setAppSkipBackSecondsDesc.
  ///
  /// In en, this message translates to:
  /// **'Double tap on the left'**
  String get setAppSkipBackSecondsDesc;

  /// No description provided for @setAppSavePlayHistoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Save play history'**
  String get setAppSavePlayHistoryLabel;

  /// No description provided for @setAppSavePlayHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Sync resume point, plays and watch time'**
  String get setAppSavePlayHistoryDesc;

  /// No description provided for @setAppShowOrganizedBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Organized badge'**
  String get setAppShowOrganizedBadgeLabel;

  /// No description provided for @setAppShowOrganizedBadgeDesc.
  ///
  /// In en, this message translates to:
  /// **'Mark organized items on cards'**
  String get setAppShowOrganizedBadgeDesc;

  /// No description provided for @setAppPageSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Items per page'**
  String get setAppPageSizeLabel;

  /// No description provided for @setAppHapticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get setAppHapticsLabel;

  /// No description provided for @setAppHapticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on likes, long presses and refresh'**
  String get setAppHapticsDesc;

  /// No description provided for @setAppPullToRefreshLabel.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh'**
  String get setAppPullToRefreshLabel;

  /// No description provided for @setAppSearchHistoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Remember searches'**
  String get setAppSearchHistoryLabel;

  /// No description provided for @setAppSearchMinCharsLabel.
  ///
  /// In en, this message translates to:
  /// **'Search: minimum characters'**
  String get setAppSearchMinCharsLabel;

  /// No description provided for @setAppSearchMinCharsDesc.
  ///
  /// In en, this message translates to:
  /// **'Letters typed before results appear'**
  String get setAppSearchMinCharsDesc;

  /// No description provided for @setAppImageCacheMbLabel.
  ///
  /// In en, this message translates to:
  /// **'Image cache size'**
  String get setAppImageCacheMbLabel;

  /// No description provided for @setAppImageCacheMbDesc.
  ///
  /// In en, this message translates to:
  /// **'Storage for thumbnails and images'**
  String get setAppImageCacheMbDesc;

  /// No description provided for @setAppBlurInAppSwitcherLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide in app switcher'**
  String get setAppBlurInAppSwitcherLabel;

  /// No description provided for @setAppBlurInAppSwitcherDesc.
  ///
  /// In en, this message translates to:
  /// **'Cover the screen in recent apps'**
  String get setAppBlurInAppSwitcherDesc;

  /// No description provided for @setAppShowAdvancedLabel.
  ///
  /// In en, this message translates to:
  /// **'Show expert options'**
  String get setAppShowAdvancedLabel;

  /// No description provided for @setAppShowAdvancedDesc.
  ///
  /// In en, this message translates to:
  /// **'Adds expert rows to every section'**
  String get setAppShowAdvancedDesc;

  /// No description provided for @settingsFailureOffline.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t go through. Try again.'**
  String get settingsFailureOffline;

  /// No description provided for @settingsFailureAuth.
  ///
  /// In en, this message translates to:
  /// **'Access denied. Sign in again from Servers.'**
  String get settingsFailureAuth;

  /// No description provided for @settingsFailureForbidden.
  ///
  /// In en, this message translates to:
  /// **'The server doesn\'t allow this change.'**
  String get settingsFailureForbidden;

  /// No description provided for @settingsFailureTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long. Try again.'**
  String get settingsFailureTimeout;

  /// No description provided for @settingsFailureServer.
  ///
  /// In en, this message translates to:
  /// **'Change rejected: {message}'**
  String settingsFailureServer(String message);

  /// No description provided for @settingsFailureStale.
  ///
  /// In en, this message translates to:
  /// **'Settings changed on the server. Reload and try again.'**
  String get settingsFailureStale;

  /// No description provided for @settingsFailureCancelled.
  ///
  /// In en, this message translates to:
  /// **'Server switched before saving.'**
  String get settingsFailureCancelled;

  /// No description provided for @settingsFailureGeneric.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get settingsFailureGeneric;

  /// No description provided for @settingsSaveFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Your edits are kept.'**
  String get settingsSaveFailedShort;

  /// No description provided for @settingsSavedSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change saved, the rest failed} other{{count} changes saved, the rest failed}}'**
  String settingsSavedSomeFailed(int count);

  /// No description provided for @settingsNotKeptCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 value not kept by the server} other{{count} values not kept by the server}}'**
  String settingsNotKeptCount(int count);

  /// No description provided for @settingsReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get settingsReload;

  /// No description provided for @browseKindScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get browseKindScenes;

  /// No description provided for @browseKindGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get browseKindGalleries;

  /// No description provided for @browseKindImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get browseKindImages;

  /// No description provided for @browseKindPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get browseKindPerformers;

  /// No description provided for @browseKindStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get browseKindStudios;

  /// No description provided for @browseKindTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get browseKindTags;

  /// No description provided for @browseKindGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get browseKindGroups;

  /// No description provided for @browseKindMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get browseKindMarkers;

  /// No description provided for @browseKindScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get browseKindScene;

  /// No description provided for @browseKindGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get browseKindGallery;

  /// No description provided for @browseKindImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get browseKindImage;

  /// No description provided for @browseKindPerformer.
  ///
  /// In en, this message translates to:
  /// **'Performer'**
  String get browseKindPerformer;

  /// No description provided for @browseKindStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get browseKindStudio;

  /// No description provided for @browseKindTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get browseKindTag;

  /// No description provided for @browseKindGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get browseKindGroup;

  /// No description provided for @browseKindMarker.
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get browseKindMarker;

  /// No description provided for @browseHubLibraryHeading.
  ///
  /// In en, this message translates to:
  /// **'Your library'**
  String get browseHubLibraryHeading;

  /// No description provided for @browseHubSavedHeading.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get browseHubSavedHeading;

  /// No description provided for @browseHubSavedRow.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get browseHubSavedRow;

  /// No description provided for @browseTileHint.
  ///
  /// In en, this message translates to:
  /// **'Long press for shortcuts'**
  String get browseTileHint;

  /// No description provided for @browseTileSemantic.
  ///
  /// In en, this message translates to:
  /// **'{kind}, {count}'**
  String browseTileSemantic(String kind, String count);

  /// No description provided for @browseTileMenuAll.
  ///
  /// In en, this message translates to:
  /// **'Browse all'**
  String get browseTileMenuAll;

  /// No description provided for @browseTileMenuRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get browseTileMenuRecent;

  /// No description provided for @browseTileMenuTop.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get browseTileMenuTop;

  /// No description provided for @browseTileMenuFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get browseTileMenuFavorites;

  /// No description provided for @browseTileMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts for {kind}'**
  String browseTileMenuLabel(String kind);

  /// No description provided for @browseNoServerTitle.
  ///
  /// In en, this message translates to:
  /// **'No server connected'**
  String get browseNoServerTitle;

  /// No description provided for @browseNoServerBody.
  ///
  /// In en, this message translates to:
  /// **'Add a server to browse.'**
  String get browseNoServerBody;

  /// No description provided for @browseSessionLoading.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get browseSessionLoading;

  /// No description provided for @browseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get browseSearchHint;

  /// No description provided for @browseSearchOpen.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get browseSearchOpen;

  /// No description provided for @browseSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get browseSearchClear;

  /// No description provided for @browseSavedPill.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get browseSavedPill;

  /// No description provided for @browseFilterButton.
  ///
  /// In en, this message translates to:
  /// **'Edit filter'**
  String get browseFilterButton;

  /// No description provided for @browseFilterBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 criterion active} other{{count} criteria active}}'**
  String browseFilterBadge(int count);

  /// No description provided for @browseSortButton.
  ///
  /// In en, this message translates to:
  /// **'Sort: {label}'**
  String browseSortButton(String label);

  /// No description provided for @browseDirectionAsc.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get browseDirectionAsc;

  /// No description provided for @browseDirectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get browseDirectionDesc;

  /// D140 Q1 B: title of the one sheet for direction, sort and view, opened by the Browse list header's View & sort button.
  ///
  /// In en, this message translates to:
  /// **'View & sort'**
  String get browseViewSortTitle;

  /// D140 Q1 B: screen-reader name of the Browse header's View & sort button. sort is the sort in effect ("Date"), direction "Ascending" or "Descending".
  ///
  /// In en, this message translates to:
  /// **'View and sort: {sort}, {direction}'**
  String browseViewSortButton(String sort, String direction);

  /// D140 Q1 B: the View & sort button's screen-reader name while the sort is Random (no direction to name).
  ///
  /// In en, this message translates to:
  /// **'View and sort: {sort}'**
  String browseViewSortButtonRandom(String sort);

  /// No description provided for @browseMoreButton.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get browseMoreButton;

  /// No description provided for @browseMenuRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get browseMenuRefresh;

  /// No description provided for @browseMenuJumpToPage.
  ///
  /// In en, this message translates to:
  /// **'Jump to page'**
  String get browseMenuJumpToPage;

  /// No description provided for @browseCountOf.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total}'**
  String browseCountOf(String shown, String total);

  /// No description provided for @browseEntityNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get browseEntityNavLabel;

  /// No description provided for @browseKindPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what to list'**
  String get browseKindPickerHint;

  /// No description provided for @browseChipRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String browseChipRemove(String label);

  /// No description provided for @browseChipLabel.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String browseChipLabel(String label, String value);

  /// Chip for a saved criterion this app cannot read or send
  ///
  /// In en, this message translates to:
  /// **'{label} (not supported)'**
  String browseChipUnsupported(String label);

  /// No description provided for @browseChipSearch.
  ///
  /// In en, this message translates to:
  /// **'Search: {q}'**
  String browseChipSearch(String q);

  /// No description provided for @browseChipSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved filter: {name}'**
  String browseChipSaved(String name);

  /// No description provided for @browseClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get browseClearAll;

  /// No description provided for @browseLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading {kind}…'**
  String browseLoading(String kind);

  /// No description provided for @browseEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No {kind} yet'**
  String browseEmptyTitle(String kind);

  /// No description provided for @browseEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add some in Stash to see them here.'**
  String get browseEmptyBody;

  /// No description provided for @browseNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get browseNoMatchTitle;

  /// No description provided for @browseNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your filters.'**
  String get browseNoMatchBody;

  /// No description provided for @browseClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get browseClearFilters;

  /// No description provided for @browseErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load {kind}'**
  String browseErrorTitle(String kind);

  /// No description provided for @browseErrorBody.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error.'**
  String get browseErrorBody;

  /// No description provided for @browseRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get browseRetry;

  /// No description provided for @browseLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more.'**
  String get browseLoadMoreFailed;

  /// No description provided for @browseLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more…'**
  String get browseLoadingMore;

  /// No description provided for @browseEndOfList.
  ///
  /// In en, this message translates to:
  /// **'No more results'**
  String get browseEndOfList;

  /// No description provided for @browseRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing earlier results.'**
  String get browseRefreshFailed;

  /// No description provided for @browseShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String browseShowing(String shown, String total);

  /// No description provided for @browseJumpTitle.
  ///
  /// In en, this message translates to:
  /// **'Jump to page'**
  String get browseJumpTitle;

  /// No description provided for @browseJumpField.
  ///
  /// In en, this message translates to:
  /// **'Page (1 to {pages})'**
  String browseJumpField(String pages);

  /// No description provided for @browseJumpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a page from 1 to {pages}.'**
  String browseJumpInvalid(String pages);

  /// No description provided for @browseJumpGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get browseJumpGo;

  /// No description provided for @browseCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get browseCancel;

  /// No description provided for @browseSortSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get browseSortSheetTitle;

  /// No description provided for @browseSortDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get browseSortDirection;

  /// No description provided for @browseSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get browseSortBy;

  /// No description provided for @browseReshuffle.
  ///
  /// In en, this message translates to:
  /// **'Reshuffle'**
  String get browseReshuffle;

  /// No description provided for @browseReshuffled.
  ///
  /// In en, this message translates to:
  /// **'Reshuffled'**
  String get browseReshuffled;

  /// No description provided for @browseSortOrganized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get browseSortOrganized;

  /// No description provided for @browseSortDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get browseSortDate;

  /// No description provided for @browseSortFileCount.
  ///
  /// In en, this message translates to:
  /// **'File count'**
  String get browseSortFileCount;

  /// No description provided for @browseSortZipFileCount.
  ///
  /// In en, this message translates to:
  /// **'Zip file count'**
  String get browseSortZipFileCount;

  /// No description provided for @browseSortFileSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get browseSortFileSize;

  /// No description provided for @browseSortDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get browseSortDuration;

  /// No description provided for @browseSortFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame rate'**
  String get browseSortFrameRate;

  /// No description provided for @browseSortBitRate.
  ///
  /// In en, this message translates to:
  /// **'Bit rate'**
  String get browseSortBitRate;

  /// No description provided for @browseSortLastPlayedAt.
  ///
  /// In en, this message translates to:
  /// **'Last played'**
  String get browseSortLastPlayedAt;

  /// No description provided for @browseSortResumeTime.
  ///
  /// In en, this message translates to:
  /// **'Resume time'**
  String get browseSortResumeTime;

  /// No description provided for @browseSortPlayDuration.
  ///
  /// In en, this message translates to:
  /// **'Play duration'**
  String get browseSortPlayDuration;

  /// No description provided for @browseSortPlayCount.
  ///
  /// In en, this message translates to:
  /// **'Play count'**
  String get browseSortPlayCount;

  /// No description provided for @browseSortInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get browseSortInteractive;

  /// No description provided for @browseSortInteractiveSpeed.
  ///
  /// In en, this message translates to:
  /// **'Interactive speed'**
  String get browseSortInteractiveSpeed;

  /// No description provided for @browseSortPerceptualSimilarity.
  ///
  /// In en, this message translates to:
  /// **'Perceptual similarity'**
  String get browseSortPerceptualSimilarity;

  /// No description provided for @browseSortPerformerAge.
  ///
  /// In en, this message translates to:
  /// **'Performer age'**
  String get browseSortPerformerAge;

  /// No description provided for @browseSortStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get browseSortStudio;

  /// No description provided for @browseSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get browseSortTitle;

  /// No description provided for @browseSortPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get browseSortPath;

  /// No description provided for @browseSortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get browseSortRating;

  /// No description provided for @browseSortFileModTime.
  ///
  /// In en, this message translates to:
  /// **'File modified'**
  String get browseSortFileModTime;

  /// No description provided for @browseSortTagCount.
  ///
  /// In en, this message translates to:
  /// **'Tag count'**
  String get browseSortTagCount;

  /// No description provided for @browseSortPerformerCount.
  ///
  /// In en, this message translates to:
  /// **'Performer count'**
  String get browseSortPerformerCount;

  /// No description provided for @browseSortRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get browseSortRandom;

  /// No description provided for @browseSortOCounter.
  ///
  /// In en, this message translates to:
  /// **'O-counter'**
  String get browseSortOCounter;

  /// No description provided for @browseSortLastOAt.
  ///
  /// In en, this message translates to:
  /// **'Last O'**
  String get browseSortLastOAt;

  /// No description provided for @browseSortSceneNumber.
  ///
  /// In en, this message translates to:
  /// **'Scene number'**
  String get browseSortSceneNumber;

  /// No description provided for @browseSortStudioCode.
  ///
  /// In en, this message translates to:
  /// **'Studio code'**
  String get browseSortStudioCode;

  /// No description provided for @browseSortResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get browseSortResolution;

  /// No description provided for @browseSortCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get browseSortCreatedAt;

  /// No description provided for @browseSortUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get browseSortUpdatedAt;

  /// No description provided for @browseSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get browseSortName;

  /// No description provided for @browseSortHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get browseSortHeight;

  /// No description provided for @browseSortBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get browseSortBirthdate;

  /// No description provided for @browseSortPenisLength.
  ///
  /// In en, this message translates to:
  /// **'Penis length'**
  String get browseSortPenisLength;

  /// No description provided for @browseSortCareerStart.
  ///
  /// In en, this message translates to:
  /// **'Career start'**
  String get browseSortCareerStart;

  /// No description provided for @browseSortCareerEnd.
  ///
  /// In en, this message translates to:
  /// **'Career end'**
  String get browseSortCareerEnd;

  /// No description provided for @browseSortWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get browseSortWeight;

  /// No description provided for @browseSortMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get browseSortMeasurements;

  /// No description provided for @browseSortScenesDuration.
  ///
  /// In en, this message translates to:
  /// **'Scenes duration'**
  String get browseSortScenesDuration;

  /// No description provided for @browseSortScenesCount.
  ///
  /// In en, this message translates to:
  /// **'Scene count'**
  String get browseSortScenesCount;

  /// No description provided for @browseSortImagesCount.
  ///
  /// In en, this message translates to:
  /// **'Image count'**
  String get browseSortImagesCount;

  /// No description provided for @browseSortGalleriesCount.
  ///
  /// In en, this message translates to:
  /// **'Gallery count'**
  String get browseSortGalleriesCount;

  /// No description provided for @browseSortLatestScene.
  ///
  /// In en, this message translates to:
  /// **'Latest scene'**
  String get browseSortLatestScene;

  /// No description provided for @browseSortChildCount.
  ///
  /// In en, this message translates to:
  /// **'Sub-studio count'**
  String get browseSortChildCount;

  /// No description provided for @browseSortPerformersCount.
  ///
  /// In en, this message translates to:
  /// **'Performer count'**
  String get browseSortPerformersCount;

  /// No description provided for @browseSortGroupsCount.
  ///
  /// In en, this message translates to:
  /// **'Group count'**
  String get browseSortGroupsCount;

  /// No description provided for @browseSortMarkersCount.
  ///
  /// In en, this message translates to:
  /// **'Marker count'**
  String get browseSortMarkersCount;

  /// No description provided for @browseSortStudiosCount.
  ///
  /// In en, this message translates to:
  /// **'Studio count'**
  String get browseSortStudiosCount;

  /// No description provided for @browseSortSubGroupOrder.
  ///
  /// In en, this message translates to:
  /// **'Sub-group order'**
  String get browseSortSubGroupOrder;

  /// No description provided for @browseSortSeconds.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get browseSortSeconds;

  /// No description provided for @browseSortSceneId.
  ///
  /// In en, this message translates to:
  /// **'Scene ID'**
  String get browseSortSceneId;

  /// No description provided for @browseSortScenesUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Scene updated'**
  String get browseSortScenesUpdatedAt;

  /// No description provided for @browseViewTitle.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get browseViewTitle;

  /// No description provided for @browseViewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get browseViewGrid;

  /// No description provided for @browseViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get browseViewList;

  /// No description provided for @browseDensity.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get browseDensity;

  /// No description provided for @browseDensityDense.
  ///
  /// In en, this message translates to:
  /// **'Dense'**
  String get browseDensityDense;

  /// No description provided for @browseDensityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get browseDensityCompact;

  /// No description provided for @browseDensityCozy.
  ///
  /// In en, this message translates to:
  /// **'Cozy'**
  String get browseDensityCozy;

  /// No description provided for @browseDensityLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get browseDensityLarge;

  /// No description provided for @browseFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter {kind}'**
  String browseFilterTitle(String kind);

  /// No description provided for @browseFilterResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String browseFilterResults(int count);

  /// No description provided for @browseFilterCounting.
  ///
  /// In en, this message translates to:
  /// **'Counting…'**
  String get browseFilterCounting;

  /// No description provided for @browseFilterQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick filters'**
  String get browseFilterQuick;

  /// No description provided for @browseFilterApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied criteria'**
  String get browseFilterApplied;

  /// No description provided for @browseFilterNone.
  ///
  /// In en, this message translates to:
  /// **'No criteria yet'**
  String get browseFilterNone;

  /// No description provided for @browseFilterAdd.
  ///
  /// In en, this message translates to:
  /// **'Add criterion'**
  String get browseFilterAdd;

  /// No description provided for @browseFilterAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get browseFilterAddAction;

  /// No description provided for @browseFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get browseFilterApply;

  /// No description provided for @browseFilterSave.
  ///
  /// In en, this message translates to:
  /// **'Save filter'**
  String get browseFilterSave;

  /// No description provided for @browseFilterPaneTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get browseFilterPaneTitle;

  /// No description provided for @browseFilterCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse filters'**
  String get browseFilterCollapse;

  /// No description provided for @browseFilterExpand.
  ///
  /// In en, this message translates to:
  /// **'Open filters'**
  String get browseFilterExpand;

  /// No description provided for @browseFilterClose.
  ///
  /// In en, this message translates to:
  /// **'Close filters'**
  String get browseFilterClose;

  /// No description provided for @browseFilterSavedSection.
  ///
  /// In en, this message translates to:
  /// **'Saved filter'**
  String get browseFilterSavedSection;

  /// No description provided for @browseFilterSavedNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get browseFilterSavedNone;

  /// No description provided for @browseFilterEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {label}'**
  String browseFilterEdit(String label);

  /// No description provided for @browseFilterUnsupportedNote.
  ///
  /// In en, this message translates to:
  /// **'This app can\'t read this saved criterion. It\'s kept on save but not applied.'**
  String get browseFilterUnsupportedNote;

  /// No description provided for @browseGroupCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get browseGroupCommon;

  /// No description provided for @browseGroupPeople.
  ///
  /// In en, this message translates to:
  /// **'People & tags'**
  String get browseGroupPeople;

  /// No description provided for @browseGroupMedia.
  ///
  /// In en, this message translates to:
  /// **'Media & quality'**
  String get browseGroupMedia;

  /// No description provided for @browseGroupFile.
  ///
  /// In en, this message translates to:
  /// **'File & path'**
  String get browseGroupFile;

  /// No description provided for @browseGroupDates.
  ///
  /// In en, this message translates to:
  /// **'Dates & counts'**
  String get browseGroupDates;

  /// No description provided for @browseGroupTools.
  ///
  /// In en, this message translates to:
  /// **'Duplicates & tools'**
  String get browseGroupTools;

  /// No description provided for @browseCritTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get browseCritTitle;

  /// No description provided for @browseCritName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get browseCritName;

  /// No description provided for @browseCritRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get browseCritRating;

  /// No description provided for @browseCritOrganized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get browseCritOrganized;

  /// No description provided for @browseCritHasMarkers.
  ///
  /// In en, this message translates to:
  /// **'Has markers'**
  String get browseCritHasMarkers;

  /// No description provided for @browseCritResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get browseCritResolution;

  /// No description provided for @browseCritAverageResolution.
  ///
  /// In en, this message translates to:
  /// **'Average resolution'**
  String get browseCritAverageResolution;

  /// No description provided for @browseCritDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get browseCritDuration;

  /// No description provided for @browseCritTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get browseCritTags;

  /// No description provided for @browseCritSceneTags.
  ///
  /// In en, this message translates to:
  /// **'Scene tags'**
  String get browseCritSceneTags;

  /// No description provided for @browseCritPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get browseCritPerformers;

  /// No description provided for @browseCritStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get browseCritStudios;

  /// No description provided for @browseCritGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get browseCritGroups;

  /// No description provided for @browseCritGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get browseCritGalleries;

  /// No description provided for @browseCritScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get browseCritScenes;

  /// No description provided for @browseCritDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get browseCritDate;

  /// No description provided for @browseCritProductionDate.
  ///
  /// In en, this message translates to:
  /// **'Production date'**
  String get browseCritProductionDate;

  /// No description provided for @browseCritCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get browseCritCreated;

  /// No description provided for @browseCritPlayCount.
  ///
  /// In en, this message translates to:
  /// **'Play count'**
  String get browseCritPlayCount;

  /// No description provided for @browseCritOCounter.
  ///
  /// In en, this message translates to:
  /// **'O-counter'**
  String get browseCritOCounter;

  /// No description provided for @browseCritInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get browseCritInteractive;

  /// No description provided for @browseCritPerformerFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite performer'**
  String get browseCritPerformerFavorite;

  /// No description provided for @browseCritOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get browseCritOrientation;

  /// No description provided for @browseCritHasChapters.
  ///
  /// In en, this message translates to:
  /// **'Has chapters'**
  String get browseCritHasChapters;

  /// No description provided for @browseCritImageCount.
  ///
  /// In en, this message translates to:
  /// **'Image count'**
  String get browseCritImageCount;

  /// No description provided for @browseCritFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get browseCritFavorite;

  /// No description provided for @browseCritGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get browseCritGender;

  /// No description provided for @browseCritSceneCount.
  ///
  /// In en, this message translates to:
  /// **'Scene count'**
  String get browseCritSceneCount;

  /// No description provided for @browseCritAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get browseCritAge;

  /// No description provided for @browseCritCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get browseCritCountry;

  /// No description provided for @browseCritParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get browseCritParents;

  /// No description provided for @browseCritChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get browseCritChildren;

  /// No description provided for @browseCritChildCount.
  ///
  /// In en, this message translates to:
  /// **'Child count'**
  String get browseCritChildCount;

  /// No description provided for @browseCritResumeTime.
  ///
  /// In en, this message translates to:
  /// **'Resume time'**
  String get browseCritResumeTime;

  /// No description provided for @browseModEquals.
  ///
  /// In en, this message translates to:
  /// **'is'**
  String get browseModEquals;

  /// No description provided for @browseModNotEquals.
  ///
  /// In en, this message translates to:
  /// **'is not'**
  String get browseModNotEquals;

  /// No description provided for @browseModGreater.
  ///
  /// In en, this message translates to:
  /// **'greater than'**
  String get browseModGreater;

  /// No description provided for @browseModLess.
  ///
  /// In en, this message translates to:
  /// **'less than'**
  String get browseModLess;

  /// No description provided for @browseModIsNull.
  ///
  /// In en, this message translates to:
  /// **'is empty'**
  String get browseModIsNull;

  /// No description provided for @browseModNotNull.
  ///
  /// In en, this message translates to:
  /// **'is not empty'**
  String get browseModNotNull;

  /// No description provided for @browseModIncludesAll.
  ///
  /// In en, this message translates to:
  /// **'includes all'**
  String get browseModIncludesAll;

  /// No description provided for @browseModIncludes.
  ///
  /// In en, this message translates to:
  /// **'includes'**
  String get browseModIncludes;

  /// No description provided for @browseModExcludes.
  ///
  /// In en, this message translates to:
  /// **'excludes'**
  String get browseModExcludes;

  /// No description provided for @browseModRegex.
  ///
  /// In en, this message translates to:
  /// **'matches regex'**
  String get browseModRegex;

  /// No description provided for @browseModNotRegex.
  ///
  /// In en, this message translates to:
  /// **'doesn\'t match regex'**
  String get browseModNotRegex;

  /// No description provided for @browseModBetween.
  ///
  /// In en, this message translates to:
  /// **'between'**
  String get browseModBetween;

  /// No description provided for @browseModNotBetween.
  ///
  /// In en, this message translates to:
  /// **'not between'**
  String get browseModNotBetween;

  /// No description provided for @browseModValue.
  ///
  /// In en, this message translates to:
  /// **'{modifier} {value}'**
  String browseModValue(String modifier, String value);

  /// No description provided for @browseRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String browseRange(String from, String to);

  /// No description provided for @browseMoreNames.
  ///
  /// In en, this message translates to:
  /// **'{names} +{count}'**
  String browseMoreNames(String names, int count);

  /// No description provided for @browseEditorModifier.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get browseEditorModifier;

  /// No description provided for @browseEditorValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get browseEditorValue;

  /// No description provided for @browseEditorFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get browseEditorFrom;

  /// No description provided for @browseEditorTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get browseEditorTo;

  /// No description provided for @browseEditorYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get browseEditorYes;

  /// No description provided for @browseEditorNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get browseEditorNo;

  /// No description provided for @browseEditorApply.
  ///
  /// In en, this message translates to:
  /// **'Apply criterion'**
  String get browseEditorApply;

  /// No description provided for @browseEditorInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get browseEditorInvalidNumber;

  /// No description provided for @browseEditorInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'Use YYYY-MM-DD.'**
  String get browseEditorInvalidDate;

  /// No description provided for @browseEditorInvalidDuration.
  ///
  /// In en, this message translates to:
  /// **'Use m:ss or h:mm:ss.'**
  String get browseEditorInvalidDuration;

  /// No description provided for @browseEditorDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get browseEditorDateHint;

  /// No description provided for @browseEditorDurationHint.
  ///
  /// In en, this message translates to:
  /// **'h:mm:ss'**
  String get browseEditorDurationHint;

  /// No description provided for @browseEditorStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String browseEditorStars(int count);

  /// No description provided for @browseEditorSubItems.
  ///
  /// In en, this message translates to:
  /// **'Include sub-items'**
  String get browseEditorSubItems;

  /// No description provided for @browseEditorNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get browseEditorNoResults;

  /// No description provided for @browseEditorPickRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one.'**
  String get browseEditorPickRequired;

  /// No description provided for @browseEditorEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a value.'**
  String get browseEditorEmptyValue;

  /// No description provided for @browseEditorLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search.'**
  String get browseEditorLookupFailed;

  /// No description provided for @browseGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get browseGenderMale;

  /// No description provided for @browseGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get browseGenderFemale;

  /// No description provided for @browseGenderTransMale.
  ///
  /// In en, this message translates to:
  /// **'Transgender male'**
  String get browseGenderTransMale;

  /// No description provided for @browseGenderTransFemale.
  ///
  /// In en, this message translates to:
  /// **'Transgender female'**
  String get browseGenderTransFemale;

  /// No description provided for @browseGenderIntersex.
  ///
  /// In en, this message translates to:
  /// **'Intersex'**
  String get browseGenderIntersex;

  /// No description provided for @browseGenderNonBinary.
  ///
  /// In en, this message translates to:
  /// **'Non-binary'**
  String get browseGenderNonBinary;

  /// No description provided for @browseOrientLandscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get browseOrientLandscape;

  /// No description provided for @browseOrientPortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get browseOrientPortrait;

  /// No description provided for @browseOrientSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get browseOrientSquare;

  /// No description provided for @browseSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get browseSavedTitle;

  /// No description provided for @browseSavedSaveCurrent.
  ///
  /// In en, this message translates to:
  /// **'Save current filter'**
  String get browseSavedSaveCurrent;

  /// No description provided for @browseSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved filters yet.'**
  String get browseSavedEmpty;

  /// No description provided for @browseSavedRename.
  ///
  /// In en, this message translates to:
  /// **'Rename {name}'**
  String browseSavedRename(String name);

  /// No description provided for @browseSavedRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename saved filter'**
  String get browseSavedRenameTitle;

  /// No description provided for @browseSavedRenameAction.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get browseSavedRenameAction;

  /// No description provided for @browseSavedRenamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed to {name}'**
  String browseSavedRenamed(String name);

  /// No description provided for @browseSavedRenameFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename the saved filter'**
  String get browseSavedRenameFailed;

  /// No description provided for @browseSavedNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Name already used'**
  String get browseSavedNameTaken;

  /// No description provided for @browseSavedDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String browseSavedDelete(String name);

  /// No description provided for @browseSavedDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete saved filter?'**
  String get browseSavedDeleteTitle;

  /// No description provided for @browseSavedDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from the server.'**
  String browseSavedDeleteBody(String name);

  /// No description provided for @browseSavedDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get browseSavedDeleteConfirm;

  /// No description provided for @browseSavedDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted “{name}”'**
  String browseSavedDeleted(String name);

  /// No description provided for @browseSavedSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved “{name}”'**
  String browseSavedSaved(String name);

  /// No description provided for @browseSavedSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save filter'**
  String get browseSavedSaveTitle;

  /// No description provided for @browseSavedFor.
  ///
  /// In en, this message translates to:
  /// **'Saves for {kind}.'**
  String browseSavedFor(String kind);

  /// No description provided for @browseSavedNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get browseSavedNameLabel;

  /// No description provided for @browseSavedNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get browseSavedNameEmpty;

  /// No description provided for @browseSavedSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get browseSavedSaveAction;

  /// No description provided for @browseSavedReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace saved filter?'**
  String get browseSavedReplaceTitle;

  /// No description provided for @browseSavedReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'A filter named “{name}” already exists. Replace it?'**
  String browseSavedReplaceBody(String name);

  /// No description provided for @browseSavedReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get browseSavedReplace;

  /// No description provided for @browseSavedSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the filter.'**
  String get browseSavedSaveFailed;

  /// No description provided for @browseSavedDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the filter.'**
  String get browseSavedDeleteFailed;

  /// No description provided for @browseWriteOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save'**
  String get browseWriteOffline;

  /// No description provided for @browseSavedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load saved filters.'**
  String get browseSavedLoadError;

  /// No description provided for @browseSavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saved filters} =1{1 saved filter} other{{count} saved filters}}'**
  String browseSavedCount(int count);

  /// No description provided for @browseRatingBanner.
  ///
  /// In en, this message translates to:
  /// **'Rating: {value}'**
  String browseRatingBanner(String value);

  /// No description provided for @browseImagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String browseImagesCount(int count);

  /// No description provided for @browseScenesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scene} other{{count} scenes}}'**
  String browseScenesCount(int count);

  /// No description provided for @browseTagsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag} other{{count} tags}}'**
  String browseTagsCount(int count);

  /// No description provided for @browseMarkersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 marker} other{{count} markers}}'**
  String browseMarkersCount(int count);

  /// No description provided for @browsePerformersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 performer} other{{count} performers}}'**
  String browsePerformersCount(int count);

  /// No description provided for @browseGalleriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 gallery} other{{count} galleries}}'**
  String browseGalleriesCount(int count);

  /// No description provided for @browseGroupsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}'**
  String browseGroupsCount(int count);

  /// No description provided for @browseOCount.
  ///
  /// In en, this message translates to:
  /// **'O-count {count}'**
  String browseOCount(int count);

  /// No description provided for @browseOrganized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get browseOrganized;

  /// No description provided for @browseFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get browseFavorite;

  /// No description provided for @browseMarkerSub.
  ///
  /// In en, this message translates to:
  /// **'{scene} · {time}'**
  String browseMarkerSub(String scene, String time);

  /// No description provided for @browseDetailBody.
  ///
  /// In en, this message translates to:
  /// **'More about this {kind} is on the way.'**
  String browseDetailBody(String kind);

  /// No description provided for @browseDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist.'**
  String get browseDetailNotFound;

  /// No description provided for @browseFactDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get browseFactDate;

  /// No description provided for @browseFactDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get browseFactDuration;

  /// No description provided for @browseFactResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get browseFactResolution;

  /// No description provided for @browseFactSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get browseFactSize;

  /// No description provided for @browseFactPlays.
  ///
  /// In en, this message translates to:
  /// **'Plays'**
  String get browseFactPlays;

  /// No description provided for @browseFactStart.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get browseFactStart;

  /// No description provided for @browseBackToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get browseBackToTop;

  /// No description provided for @sceneLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading scene'**
  String get sceneLoading;

  /// No description provided for @sceneNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This scene doesn\'t exist'**
  String get sceneNotFoundTitle;

  /// No description provided for @sceneNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get sceneNotFoundBody;

  /// No description provided for @sceneErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this scene'**
  String get sceneErrorTitle;

  /// No description provided for @sceneErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get sceneErrorBody;

  /// No description provided for @sceneNoServerTitle.
  ///
  /// In en, this message translates to:
  /// **'No server connected'**
  String get sceneNoServerTitle;

  /// No description provided for @sceneNoServerBody.
  ///
  /// In en, this message translates to:
  /// **'Add or choose a server in Settings.'**
  String get sceneNoServerBody;

  /// No description provided for @sceneRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing saved details.'**
  String get sceneRefreshFailed;

  /// No description provided for @sceneUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled scene'**
  String get sceneUntitled;

  /// No description provided for @scenePlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get scenePlay;

  /// Announced on the Play button while the ids of the list the scene was opened from load before the player opens.
  ///
  /// In en, this message translates to:
  /// **'Loading playlist'**
  String get scenePlayLoadingList;

  /// No description provided for @sceneResumeAt.
  ///
  /// In en, this message translates to:
  /// **'Resume {time}'**
  String sceneResumeAt(String time);

  /// No description provided for @scenePlayFromStart.
  ///
  /// In en, this message translates to:
  /// **'Play from start'**
  String get scenePlayFromStart;

  /// No description provided for @scenePlayHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the player'**
  String get scenePlayHint;

  /// No description provided for @sceneRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sceneRating;

  /// No description provided for @sceneRatingValue.
  ///
  /// In en, this message translates to:
  /// **'{value} of 5 stars'**
  String sceneRatingValue(String value);

  /// No description provided for @sceneRatingNone.
  ///
  /// In en, this message translates to:
  /// **'Not rated'**
  String get sceneRatingNone;

  /// No description provided for @sceneRatingSaved.
  ///
  /// In en, this message translates to:
  /// **'Rating saved'**
  String get sceneRatingSaved;

  /// No description provided for @sceneRatingCleared.
  ///
  /// In en, this message translates to:
  /// **'Rating cleared'**
  String get sceneRatingCleared;

  /// No description provided for @sceneRatingRestored.
  ///
  /// In en, this message translates to:
  /// **'Rating restored'**
  String get sceneRatingRestored;

  /// No description provided for @sceneRatingFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save rating'**
  String get sceneRatingFailed;

  /// No description provided for @sceneWriteOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save'**
  String get sceneWriteOffline;

  /// No description provided for @sceneUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get sceneUndo;

  /// No description provided for @sceneOCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No O-count} =1{O-count 1} other{O-count {count}}}'**
  String sceneOCount(int count);

  /// No description provided for @scenePlayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Never played} =1{Played once} other{Played {count} times}}'**
  String scenePlayCount(int count);

  /// No description provided for @sceneOrganized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get sceneOrganized;

  /// No description provided for @sceneNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get sceneNotStarted;

  /// No description provided for @sceneWatchedPercent.
  ///
  /// In en, this message translates to:
  /// **'Watched {percent}%'**
  String sceneWatchedPercent(int percent);

  /// No description provided for @sceneMarkersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No markers} =1{1 marker} other{{count} markers}}'**
  String sceneMarkersCount(int count);

  /// No description provided for @sceneRibbonLabel.
  ///
  /// In en, this message translates to:
  /// **'{progress}, {markers}'**
  String sceneRibbonLabel(String progress, String markers);

  /// No description provided for @sceneSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sceneSectionAbout;

  /// No description provided for @sceneSectionMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get sceneSectionMarkers;

  /// No description provided for @sceneSectionPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get sceneSectionPerformers;

  /// No description provided for @sceneSectionTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get sceneSectionTags;

  /// No description provided for @sceneSectionGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get sceneSectionGroups;

  /// No description provided for @sceneSectionGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get sceneSectionGalleries;

  /// No description provided for @sceneSectionFiles.
  ///
  /// In en, this message translates to:
  /// **'File info'**
  String get sceneSectionFiles;

  /// No description provided for @sceneSectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get sceneSectionDetails;

  /// No description provided for @sceneSectionLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get sceneSectionLinks;

  /// No description provided for @sceneSectionCustomFields.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get sceneSectionCustomFields;

  /// No description provided for @sceneSectionStashIds.
  ///
  /// In en, this message translates to:
  /// **'Stash IDs'**
  String get sceneSectionStashIds;

  /// No description provided for @sceneSectionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sceneSectionHistory;

  /// No description provided for @sceneTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get sceneTabDetails;

  /// No description provided for @sceneTabMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers {count}'**
  String sceneTabMarkers(int count);

  /// No description provided for @sceneTabFiles.
  ///
  /// In en, this message translates to:
  /// **'File info'**
  String get sceneTabFiles;

  /// No description provided for @sceneTabGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries {count}'**
  String sceneTabGalleries(int count);

  /// No description provided for @sceneTabGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups {count}'**
  String sceneTabGroups(int count);

  /// No description provided for @sceneNoMarkers.
  ///
  /// In en, this message translates to:
  /// **'No markers'**
  String get sceneNoMarkers;

  /// No description provided for @sceneNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get sceneNone;

  /// No description provided for @sceneNoGalleries.
  ///
  /// In en, this message translates to:
  /// **'No galleries linked'**
  String get sceneNoGalleries;

  /// No description provided for @sceneNoGroups.
  ///
  /// In en, this message translates to:
  /// **'Not in any group'**
  String get sceneNoGroups;

  /// No description provided for @sceneMarkerSemantic.
  ///
  /// In en, this message translates to:
  /// **'{title}, starts at {time}'**
  String sceneMarkerSemantic(String title, String time);

  /// No description provided for @sceneMarkerHint.
  ///
  /// In en, this message translates to:
  /// **'Plays the scene from this marker'**
  String get sceneMarkerHint;

  /// No description provided for @sceneGroupIndex.
  ///
  /// In en, this message translates to:
  /// **'Scene {index}'**
  String sceneGroupIndex(int index);

  /// No description provided for @sceneOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Opens its details'**
  String get sceneOpenHint;

  /// No description provided for @sceneCardPlayHint.
  ///
  /// In en, this message translates to:
  /// **'Plays the video. Touch and hold for its details'**
  String get sceneCardPlayHint;

  /// No description provided for @galleryCardOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Opens its images. Touch and hold for its details'**
  String get galleryCardOpenHint;

  /// No description provided for @sceneCardMenu.
  ///
  /// In en, this message translates to:
  /// **'More for {title}'**
  String sceneCardMenu(String title);

  /// No description provided for @sceneCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get sceneCardDetails;

  /// No description provided for @sceneStudioSemantic.
  ///
  /// In en, this message translates to:
  /// **'Studio {name}'**
  String sceneStudioSemantic(String name);

  /// No description provided for @scenePerformerSemantic.
  ///
  /// In en, this message translates to:
  /// **'Performer {name}'**
  String scenePerformerSemantic(String name);

  /// No description provided for @sceneTagSemantic.
  ///
  /// In en, this message translates to:
  /// **'Tag {name}'**
  String sceneTagSemantic(String name);

  /// No description provided for @sceneGroupSemantic.
  ///
  /// In en, this message translates to:
  /// **'Group {name}'**
  String sceneGroupSemantic(String name);

  /// No description provided for @sceneMoreTags.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String sceneMoreTags(int count);

  /// No description provided for @sceneMoreTagsSemantic.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more tag} other{{count} more tags}}'**
  String sceneMoreTagsSemantic(int count);

  /// No description provided for @sceneShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get sceneShowMore;

  /// No description provided for @sceneShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get sceneShowLess;

  /// No description provided for @sceneFileTitle.
  ///
  /// In en, this message translates to:
  /// **'File {number}'**
  String sceneFileTitle(int number);

  /// No description provided for @scenePrimaryFile.
  ///
  /// In en, this message translates to:
  /// **'Primary file'**
  String get scenePrimaryFile;

  /// No description provided for @sceneFilePath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get sceneFilePath;

  /// No description provided for @sceneFileSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sceneFileSize;

  /// No description provided for @sceneFileDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get sceneFileDuration;

  /// No description provided for @sceneFileResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get sceneFileResolution;

  /// No description provided for @sceneFileResolutionValue.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} ({label})'**
  String sceneFileResolutionValue(int width, int height, String label);

  /// No description provided for @sceneFileFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get sceneFileFormat;

  /// No description provided for @sceneFileVideoCodec.
  ///
  /// In en, this message translates to:
  /// **'Video encoding'**
  String get sceneFileVideoCodec;

  /// No description provided for @sceneFileAudioCodec.
  ///
  /// In en, this message translates to:
  /// **'Audio encoding'**
  String get sceneFileAudioCodec;

  /// No description provided for @sceneFileFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame rate'**
  String get sceneFileFrameRate;

  /// No description provided for @sceneFileFrameRateValue.
  ///
  /// In en, this message translates to:
  /// **'{fps} fps'**
  String sceneFileFrameRateValue(String fps);

  /// No description provided for @sceneFileBitRate.
  ///
  /// In en, this message translates to:
  /// **'Bit rate'**
  String get sceneFileBitRate;

  /// No description provided for @sceneFileBitRateValue.
  ///
  /// In en, this message translates to:
  /// **'{mbps} Mbps'**
  String sceneFileBitRateValue(String mbps);

  /// No description provided for @sceneFileModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get sceneFileModified;

  /// No description provided for @sceneFileFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint ({type})'**
  String sceneFileFingerprint(String type);

  /// No description provided for @sceneStreams.
  ///
  /// In en, this message translates to:
  /// **'Streams'**
  String get sceneStreams;

  /// No description provided for @sceneCaptions.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get sceneCaptions;

  /// No description provided for @sceneFieldCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get sceneFieldCode;

  /// No description provided for @sceneFieldDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get sceneFieldDirector;

  /// No description provided for @sceneFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sceneFieldDate;

  /// No description provided for @sceneFieldStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get sceneFieldStudio;

  /// No description provided for @sceneFieldInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive speed'**
  String get sceneFieldInteractive;

  /// No description provided for @sceneFieldAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get sceneFieldAdded;

  /// No description provided for @sceneFieldUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get sceneFieldUpdated;

  /// No description provided for @sceneHistoryPlayCount.
  ///
  /// In en, this message translates to:
  /// **'Play count'**
  String get sceneHistoryPlayCount;

  /// No description provided for @sceneHistoryPlayDuration.
  ///
  /// In en, this message translates to:
  /// **'Time watched'**
  String get sceneHistoryPlayDuration;

  /// No description provided for @sceneHistoryResume.
  ///
  /// In en, this message translates to:
  /// **'Resume point'**
  String get sceneHistoryResume;

  /// No description provided for @sceneHistoryLastPlayed.
  ///
  /// In en, this message translates to:
  /// **'Last played'**
  String get sceneHistoryLastPlayed;

  /// No description provided for @sceneHistoryNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get sceneHistoryNever;

  /// No description provided for @sceneHistoryOCount.
  ///
  /// In en, this message translates to:
  /// **'O-count'**
  String get sceneHistoryOCount;

  /// No description provided for @sceneHistoryPlays.
  ///
  /// In en, this message translates to:
  /// **'Play dates'**
  String get sceneHistoryPlays;

  /// No description provided for @sceneHistoryOs.
  ///
  /// In en, this message translates to:
  /// **'O dates'**
  String get sceneHistoryOs;

  /// No description provided for @scenePlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get scenePlayerTitle;

  /// No description provided for @scenePlayerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Playback for scene {id} opens here in a later update.'**
  String scenePlayerPlaceholder(String id);

  /// No description provided for @scenePlayerStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String scenePlayerStartsAt(String time);

  /// No description provided for @scenePlayerClose.
  ///
  /// In en, this message translates to:
  /// **'Close player'**
  String get scenePlayerClose;

  /// No description provided for @entityLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading {kind}'**
  String entityLoading(String kind);

  /// No description provided for @entityNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This {kind} doesn\'t exist'**
  String entityNotFoundTitle(String kind);

  /// No description provided for @entityNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted or merged.'**
  String get entityNotFoundBody;

  /// No description provided for @entityErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this {kind}'**
  String entityErrorTitle(String kind);

  /// No description provided for @entityErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get entityErrorBody;

  /// No description provided for @entityFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get entityFavorite;

  /// No description provided for @entityFavoriteAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get entityFavoriteAdded;

  /// No description provided for @entityFavoriteRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get entityFavoriteRemoved;

  /// No description provided for @entityFavoriteRestored.
  ///
  /// In en, this message translates to:
  /// **'Favorite restored'**
  String get entityFavoriteRestored;

  /// No description provided for @entityFavoriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save favorite'**
  String get entityFavoriteFailed;

  /// No description provided for @entityFavoriteOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save favorite'**
  String get entityFavoriteOffline;

  /// No description provided for @entityShowFront.
  ///
  /// In en, this message translates to:
  /// **'Show front cover'**
  String get entityShowFront;

  /// No description provided for @entityShowBack.
  ///
  /// In en, this message translates to:
  /// **'Show back cover'**
  String get entityShowBack;

  /// No description provided for @entitySince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String entitySince(String date);

  /// No description provided for @entityParentOf.
  ///
  /// In en, this message translates to:
  /// **'Part of {name}'**
  String entityParentOf(String name);

  /// No description provided for @entitySortName.
  ///
  /// In en, this message translates to:
  /// **'Sorted as {name}'**
  String entitySortName(String name);

  /// No description provided for @entityAliases.
  ///
  /// In en, this message translates to:
  /// **'Also known as {names}'**
  String entityAliases(String names);

  /// No description provided for @entityOpenSemantic.
  ///
  /// In en, this message translates to:
  /// **'{kind} {name}'**
  String entityOpenSemantic(String kind, String name);

  /// No description provided for @entityTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get entityTags;

  /// No description provided for @entityPrimaryTag.
  ///
  /// In en, this message translates to:
  /// **'Primary tag'**
  String get entityPrimaryTag;

  /// No description provided for @entityParentStudio.
  ///
  /// In en, this message translates to:
  /// **'Parent studio'**
  String get entityParentStudio;

  /// No description provided for @entityChildStudios.
  ///
  /// In en, this message translates to:
  /// **'Child studios'**
  String get entityChildStudios;

  /// No description provided for @entityParentTags.
  ///
  /// In en, this message translates to:
  /// **'Parent tags'**
  String get entityParentTags;

  /// No description provided for @entityChildTags.
  ///
  /// In en, this message translates to:
  /// **'Sub-tags'**
  String get entityChildTags;

  /// No description provided for @entityStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get entityStudio;

  /// No description provided for @entitySubGroups.
  ///
  /// In en, this message translates to:
  /// **'Sub-groups'**
  String get entitySubGroups;

  /// No description provided for @entityContainingGroups.
  ///
  /// In en, this message translates to:
  /// **'Contained in'**
  String get entityContainingGroups;

  /// No description provided for @entityAppearsWith.
  ///
  /// In en, this message translates to:
  /// **'Appears with'**
  String get entityAppearsWith;

  /// No description provided for @entityMoreFromScene.
  ///
  /// In en, this message translates to:
  /// **'More from this scene'**
  String get entityMoreFromScene;

  /// No description provided for @entityParentScene.
  ///
  /// In en, this message translates to:
  /// **'Parent scene'**
  String get entityParentScene;

  /// No description provided for @entityOpenScene.
  ///
  /// In en, this message translates to:
  /// **'Open scene'**
  String get entityOpenScene;

  /// No description provided for @entityMarkerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play from {time}'**
  String entityMarkerPlay(String time);

  /// No description provided for @entityMarkerRibbon.
  ///
  /// In en, this message translates to:
  /// **'Marker at {time}'**
  String entityMarkerRibbon(String time);

  /// No description provided for @entityIncludeSubStudios.
  ///
  /// In en, this message translates to:
  /// **'Include sub-studio content'**
  String get entityIncludeSubStudios;

  /// No description provided for @entityIncludeSubTags.
  ///
  /// In en, this message translates to:
  /// **'Include sub-tag content'**
  String get entityIncludeSubTags;

  /// No description provided for @entitySeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get entitySeeAll;

  /// TalkBack label for the tappable Browse hub and Saved shelf heading.
  ///
  /// In en, this message translates to:
  /// **'{title}, see all'**
  String browseHubSeeAllSemantic(String title);

  /// No description provided for @entitySeeAllSemantic.
  ///
  /// In en, this message translates to:
  /// **'See all {section}'**
  String entitySeeAllSemantic(String section);

  /// No description provided for @entityMoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more} other{{count} more}}'**
  String entityMoreCount(int count);

  /// No description provided for @entityLoadingSection.
  ///
  /// In en, this message translates to:
  /// **'Loading {section}'**
  String entityLoadingSection(String section);

  /// No description provided for @entitySectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load {section}'**
  String entitySectionFailed(String section);

  /// No description provided for @entitySectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get entitySectionDescription;

  /// No description provided for @entitySectionSynopsis.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String get entitySectionSynopsis;

  /// No description provided for @entitySectionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get entitySectionMore;

  /// No description provided for @entityGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get entityGender;

  /// No description provided for @entityBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get entityBirthdate;

  /// No description provided for @entityBirthdateAge.
  ///
  /// In en, this message translates to:
  /// **'{date} ({age})'**
  String entityBirthdateAge(String date, int age);

  /// No description provided for @entityDeathDate.
  ///
  /// In en, this message translates to:
  /// **'Death date'**
  String get entityDeathDate;

  /// No description provided for @entityCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get entityCountry;

  /// No description provided for @entityEthnicity.
  ///
  /// In en, this message translates to:
  /// **'Ethnicity'**
  String get entityEthnicity;

  /// No description provided for @entityHairColor.
  ///
  /// In en, this message translates to:
  /// **'Hair color'**
  String get entityHairColor;

  /// No description provided for @entityEyeColor.
  ///
  /// In en, this message translates to:
  /// **'Eye color'**
  String get entityEyeColor;

  /// No description provided for @entityHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get entityHeight;

  /// No description provided for @entityWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get entityWeight;

  /// No description provided for @entityCentimeters.
  ///
  /// In en, this message translates to:
  /// **'{value} cm'**
  String entityCentimeters(String value);

  /// No description provided for @entityKilograms.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String entityKilograms(String value);

  /// No description provided for @entityMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get entityMeasurements;

  /// No description provided for @entityFakeTits.
  ///
  /// In en, this message translates to:
  /// **'Fake tits'**
  String get entityFakeTits;

  /// No description provided for @entityPenisLength.
  ///
  /// In en, this message translates to:
  /// **'Penis length'**
  String get entityPenisLength;

  /// No description provided for @entityCircumcised.
  ///
  /// In en, this message translates to:
  /// **'Circumcised'**
  String get entityCircumcised;

  /// No description provided for @entityCircumcisedCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get entityCircumcisedCut;

  /// No description provided for @entityCircumcisedUncut.
  ///
  /// In en, this message translates to:
  /// **'Uncut'**
  String get entityCircumcisedUncut;

  /// No description provided for @entityCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get entityCareer;

  /// No description provided for @entityCareerOngoing.
  ///
  /// In en, this message translates to:
  /// **'{start} – present'**
  String entityCareerOngoing(String start);

  /// No description provided for @entityTattoos.
  ///
  /// In en, this message translates to:
  /// **'Tattoos'**
  String get entityTattoos;

  /// No description provided for @entityPiercings.
  ///
  /// In en, this message translates to:
  /// **'Piercings'**
  String get entityPiercings;

  /// No description provided for @entityDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get entityDuration;

  /// No description provided for @entityStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get entityStart;

  /// No description provided for @entityEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get entityEnd;

  /// No description provided for @entityCountWithChildren.
  ///
  /// In en, this message translates to:
  /// **'{own} ({all} with children)'**
  String entityCountWithChildren(String own, String all);

  /// No description provided for @entityIgnoreAutoTag.
  ///
  /// In en, this message translates to:
  /// **'Ignore auto-tag'**
  String get entityIgnoreAutoTag;

  /// No description provided for @entityYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get entityYes;

  /// No description provided for @entityNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get entityNo;

  /// No description provided for @entityId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get entityId;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playerPlayAgain;

  /// No description provided for @playerSkipBack.
  ///
  /// In en, this message translates to:
  /// **'Back {seconds} seconds'**
  String playerSkipBack(int seconds);

  /// No description provided for @playerSkipForward.
  ///
  /// In en, this message translates to:
  /// **'Forward {seconds} seconds'**
  String playerSkipForward(int seconds);

  /// No description provided for @playerSeekBackLabel.
  ///
  /// In en, this message translates to:
  /// **'−{seconds}'**
  String playerSeekBackLabel(int seconds);

  /// No description provided for @playerSeekForwardLabel.
  ///
  /// In en, this message translates to:
  /// **'+{seconds}'**
  String playerSeekForwardLabel(int seconds);

  /// No description provided for @playerNext.
  ///
  /// In en, this message translates to:
  /// **'Next scene'**
  String get playerNext;

  /// No description provided for @playerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous scene'**
  String get playerPrevious;

  /// No description provided for @playerSeek.
  ///
  /// In en, this message translates to:
  /// **'Seek'**
  String get playerSeek;

  /// No description provided for @playerPositionOf.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String playerPositionOf(String position, String duration);

  /// No description provided for @playerCaptions.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get playerCaptions;

  /// No description provided for @playerCaptionsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get playerCaptionsOff;

  /// No description provided for @playerCaptionOption.
  ///
  /// In en, this message translates to:
  /// **'{language} ({type})'**
  String playerCaptionOption(String language, String type);

  /// No description provided for @playerNoCaptions.
  ///
  /// In en, this message translates to:
  /// **'No captions'**
  String get playerNoCaptions;

  /// No description provided for @playerAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio track'**
  String get playerAudio;

  /// No description provided for @playerAudioTrackN.
  ///
  /// In en, this message translates to:
  /// **'Track {number}'**
  String playerAudioTrackN(int number);

  /// No description provided for @playerNoAudioTracks.
  ///
  /// In en, this message translates to:
  /// **'Only one audio track'**
  String get playerNoAudioTracks;

  /// No description provided for @playerQualityAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get playerQualityAuto;

  /// No description provided for @playerQualityHeight.
  ///
  /// In en, this message translates to:
  /// **'{height}p'**
  String playerQualityHeight(int height);

  /// No description provided for @playerFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get playerFullscreen;

  /// No description provided for @playerExitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get playerExitFullscreen;

  /// No description provided for @playerPane.
  ///
  /// In en, this message translates to:
  /// **'Up next and details'**
  String get playerPane;

  /// No description provided for @playerUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get playerUpNext;

  /// No description provided for @playerUpNextOne.
  ///
  /// In en, this message translates to:
  /// **'Up next: {title}'**
  String playerUpNextOne(String title);

  /// No description provided for @playerUpNextEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing queued'**
  String get playerUpNextEmpty;

  /// No description provided for @playerMarkers.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get playerMarkers;

  /// No description provided for @playerDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get playerDetails;

  /// No description provided for @playerNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get playerNowPlaying;

  /// No description provided for @playerBuffering.
  ///
  /// In en, this message translates to:
  /// **'Buffering'**
  String get playerBuffering;

  /// No description provided for @playerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading video'**
  String get playerLoading;

  /// No description provided for @playerNoServer.
  ///
  /// In en, this message translates to:
  /// **'No server connected'**
  String get playerNoServer;

  /// No description provided for @playerRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get playerRetry;

  /// Stats for nerds: the stream that plays, always the original file (D193).
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get streamOriginal;

  /// No description provided for @playerTrackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t switch tracks'**
  String get playerTrackFailed;

  /// No description provided for @playerCaptionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load captions'**
  String get playerCaptionsFailed;

  /// No description provided for @playerPlayNext.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get playerPlayNext;

  /// No description provided for @playerAddToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get playerAddToQueue;

  /// No description provided for @playerAddedNext.
  ///
  /// In en, this message translates to:
  /// **'Plays next'**
  String get playerAddedNext;

  /// No description provided for @playerAddedToQueue.
  ///
  /// In en, this message translates to:
  /// **'Added to queue'**
  String get playerAddedToQueue;

  /// No description provided for @playerRemoveFromQueue.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get playerRemoveFromQueue;

  /// No description provided for @playerPlays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 play} other{{count} plays}}'**
  String playerPlays(int count);

  /// No description provided for @playerShowControls.
  ///
  /// In en, this message translates to:
  /// **'Show player controls'**
  String get playerShowControls;

  /// No description provided for @playerMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get playerMore;

  /// No description provided for @playerAddO.
  ///
  /// In en, this message translates to:
  /// **'Add O'**
  String get playerAddO;

  /// No description provided for @playerOCount.
  ///
  /// In en, this message translates to:
  /// **'O-count {count}'**
  String playerOCount(int count);

  /// No description provided for @playerOSaved.
  ///
  /// In en, this message translates to:
  /// **'O-count is now {count}'**
  String playerOSaved(int count);

  /// No description provided for @playerOFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save O-count'**
  String get playerOFailed;

  /// No description provided for @playerOOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save O-count'**
  String get playerOOffline;

  /// No description provided for @playerSettings.
  ///
  /// In en, this message translates to:
  /// **'Playback settings'**
  String get playerSettings;

  /// No description provided for @playerVideoScale.
  ///
  /// In en, this message translates to:
  /// **'Video scale'**
  String get playerVideoScale;

  /// No description provided for @playerScaleFit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get playerScaleFit;

  /// No description provided for @playerScaleCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get playerScaleCrop;

  /// No description provided for @playerScaleFill.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get playerScaleFill;

  /// No description provided for @playerShowPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Show playlist'**
  String get playerShowPlaylist;

  /// No description provided for @playerPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get playerPlaylist;

  /// No description provided for @playerSceneDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get playerSceneDetails;

  /// No description provided for @playerOpenScenePage.
  ///
  /// In en, this message translates to:
  /// **'Open scene page'**
  String get playerOpenScenePage;

  /// No description provided for @playerRemaining.
  ///
  /// In en, this message translates to:
  /// **'-{time}'**
  String playerRemaining(String time);

  /// No description provided for @playerDebugStream.
  ///
  /// In en, this message translates to:
  /// **'Stream: {label}'**
  String playerDebugStream(String label);

  /// No description provided for @playerDebugVideo.
  ///
  /// In en, this message translates to:
  /// **'Video: {size}'**
  String playerDebugVideo(String size);

  /// No description provided for @playerDebugFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {labels}'**
  String playerDebugFailed(String labels);

  /// No description provided for @playerYes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get playerYes;

  /// No description provided for @playerNo.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get playerNo;

  /// No description provided for @playerRewind.
  ///
  /// In en, this message translates to:
  /// **'Rewind {seconds} seconds'**
  String playerRewind(int seconds);

  /// No description provided for @playerMarkersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Markers (1)} other{Markers ({count})}}'**
  String playerMarkersCount(int count);

  /// No description provided for @connectionRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent servers'**
  String get connectionRecentTitle;

  /// No description provided for @connectionRecentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from recent servers'**
  String get connectionRecentRemove;

  /// No description provided for @connectionAllowUnencrypted.
  ///
  /// In en, this message translates to:
  /// **'Allow unencrypted connection'**
  String get connectionAllowUnencrypted;

  /// No description provided for @connectionUnencryptedPublicWarning.
  ///
  /// In en, this message translates to:
  /// **'This address isn\'t on your local network, so your API key would be sent unencrypted. Use https:// if you can.'**
  String get connectionUnencryptedPublicWarning;

  /// No description provided for @connectionUnencryptedAllowedWarning.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted connection. Your API key isn\'t protected.'**
  String get connectionUnencryptedAllowedWarning;

  /// No description provided for @connectionUnencryptedBlocked.
  ///
  /// In en, this message translates to:
  /// **'Allow this or use https:// to continue.'**
  String get connectionUnencryptedBlocked;

  /// No description provided for @shellAuthBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign-in rejected by the server.'**
  String get shellAuthBanner;

  /// No description provided for @authRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get authRecoveryTitle;

  /// No description provided for @authRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Enter a new API key or password for this server.'**
  String get authRecoveryBody;

  /// No description provided for @authRecoveryForbiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get authRecoveryForbiddenTitle;

  /// No description provided for @authRecoveryForbiddenBody.
  ///
  /// In en, this message translates to:
  /// **'This sign-in lacks permission. Update it for this server.'**
  String get authRecoveryForbiddenBody;

  /// No description provided for @authRecoveryAction.
  ///
  /// In en, this message translates to:
  /// **'Edit server'**
  String get authRecoveryAction;

  /// No description provided for @stashPublicBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Stash blocks public access'**
  String get stashPublicBlockedTitle;

  /// No description provided for @stashPublicBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Stash blocks public addresses until a username and password are set. Set them in Stash under Settings > Security.'**
  String get stashPublicBlockedBody;

  /// No description provided for @stashUntrustedProxyTitle.
  ///
  /// In en, this message translates to:
  /// **'Stash doesn\'t trust the proxy'**
  String get stashUntrustedProxyTitle;

  /// No description provided for @stashUntrustedProxyBody.
  ///
  /// In en, this message translates to:
  /// **'Stash doesn\'t trust the proxy in front of it. Add the proxy\'s address to trusted_proxies in Stash\'s config.'**
  String get stashUntrustedProxyBody;

  /// No description provided for @shellPublicBlockedBanner.
  ///
  /// In en, this message translates to:
  /// **'Stash blocks public access until a password is set.'**
  String get shellPublicBlockedBanner;

  /// No description provided for @shellUntrustedProxyBanner.
  ///
  /// In en, this message translates to:
  /// **'Stash doesn\'t trust the proxy. Add it to trusted_proxies.'**
  String get shellUntrustedProxyBanner;

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playerSpeed;

  /// No description provided for @playerSpeedOption.
  ///
  /// In en, this message translates to:
  /// **'{speed}x'**
  String playerSpeedOption(String speed);

  /// No description provided for @playerRepeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get playerRepeatOff;

  /// No description provided for @playerRepeatAll.
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get playerRepeatAll;

  /// No description provided for @playerRepeatOne.
  ///
  /// In en, this message translates to:
  /// **'Repeat one'**
  String get playerRepeatOne;

  /// No description provided for @playerShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get playerShuffle;

  /// No description provided for @playerReorder.
  ///
  /// In en, this message translates to:
  /// **'Move item {position}'**
  String playerReorder(int position);

  /// No description provided for @browsePlayAll.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get browsePlayAll;

  /// No description provided for @browsePlayAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start playback. Try again.'**
  String get browsePlayAllFailed;

  /// No description provided for @imageViewerSemantic.
  ///
  /// In en, this message translates to:
  /// **'Image {position} of {total}: {title}'**
  String imageViewerSemantic(int position, int total, String title);

  /// No description provided for @imagePosition.
  ///
  /// In en, this message translates to:
  /// **'{position} of {total}'**
  String imagePosition(int position, int total);

  /// No description provided for @imageLoadingSemantic.
  ///
  /// In en, this message translates to:
  /// **'Loading image'**
  String get imageLoadingSemantic;

  /// No description provided for @imageMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Image file is missing'**
  String get imageMissingTitle;

  /// No description provided for @imageMissingBody.
  ///
  /// In en, this message translates to:
  /// **'The file is gone from the server.'**
  String get imageMissingBody;

  /// No description provided for @imageFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t show this image'**
  String get imageFailedTitle;

  /// No description provided for @imageFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be read.'**
  String get imageFailedBody;

  /// No description provided for @imageNoFileTitle.
  ///
  /// In en, this message translates to:
  /// **'This image has no file'**
  String get imageNoFileTitle;

  /// No description provided for @imageClipTitle.
  ///
  /// In en, this message translates to:
  /// **'Video clip'**
  String get imageClipTitle;

  /// No description provided for @imageClipBody.
  ///
  /// In en, this message translates to:
  /// **'Video clips can\'t play in the image viewer.'**
  String get imageClipBody;

  /// No description provided for @imageListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No images here'**
  String get imageListEmpty;

  /// No description provided for @imageListFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the images'**
  String get imageListFailed;

  /// No description provided for @imageAtStart.
  ///
  /// In en, this message translates to:
  /// **'First image'**
  String get imageAtStart;

  /// No description provided for @imageAtEnd.
  ///
  /// In en, this message translates to:
  /// **'No more images'**
  String get imageAtEnd;

  /// No description provided for @imageClose.
  ///
  /// In en, this message translates to:
  /// **'Close viewer'**
  String get imageClose;

  /// No description provided for @imageRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get imageRotateLeft;

  /// No description provided for @imageRotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get imageRotateRight;

  /// No description provided for @imageResetView.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get imageResetView;

  /// No description provided for @imageSlideshowStart.
  ///
  /// In en, this message translates to:
  /// **'Play slideshow'**
  String get imageSlideshowStart;

  /// No description provided for @imageSlideshowStop.
  ///
  /// In en, this message translates to:
  /// **'Stop slideshow'**
  String get imageSlideshowStop;

  /// No description provided for @imageMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get imageMore;

  /// No description provided for @imageSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort images'**
  String get imageSortTitle;

  /// No description provided for @imageOAdd.
  ///
  /// In en, this message translates to:
  /// **'Add O'**
  String get imageOAdd;

  /// No description provided for @imageOMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'O-count'**
  String get imageOMenuTitle;

  /// No description provided for @imageOIncrement.
  ///
  /// In en, this message translates to:
  /// **'Increment'**
  String get imageOIncrement;

  /// No description provided for @imageODecrement.
  ///
  /// In en, this message translates to:
  /// **'Decrement'**
  String get imageODecrement;

  /// No description provided for @imageOReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get imageOReset;

  /// No description provided for @imageOFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the O-count'**
  String get imageOFailed;

  /// No description provided for @imageORestored.
  ///
  /// In en, this message translates to:
  /// **'O-count restored'**
  String get imageORestored;

  /// No description provided for @sceneOResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset the O-count?'**
  String get sceneOResetTitle;

  /// No description provided for @sceneOResetBody.
  ///
  /// In en, this message translates to:
  /// **'Removes every O for this scene. You can undo.'**
  String get sceneOResetBody;

  /// No description provided for @sceneOMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold to decrement or reset'**
  String get sceneOMenuHint;

  /// No description provided for @imageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get imageRemove;

  /// No description provided for @imageOpenItem.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get imageOpenItem;

  /// No description provided for @imageRelationAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String imageRelationAdded(String name);

  /// No description provided for @imageRelationRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String imageRelationRemoved(String name);

  /// No description provided for @imageRelationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the image'**
  String get imageRelationFailed;

  /// No description provided for @imageRelationRestored.
  ///
  /// In en, this message translates to:
  /// **'Change undone'**
  String get imageRelationRestored;

  /// No description provided for @imageDetailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load details'**
  String get imageDetailsFailed;

  /// No description provided for @imageFieldPhotographer.
  ///
  /// In en, this message translates to:
  /// **'Photographer'**
  String get imageFieldPhotographer;

  /// No description provided for @imageFieldPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get imageFieldPosition;

  /// No description provided for @galleryViewImages.
  ///
  /// In en, this message translates to:
  /// **'View images'**
  String get galleryViewImages;

  /// No description provided for @galleryChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get galleryChapters;

  /// No description provided for @galleryChapterStart.
  ///
  /// In en, this message translates to:
  /// **'Image {index}'**
  String galleryChapterStart(int index);

  /// No description provided for @galleryChapterSemantic.
  ///
  /// In en, this message translates to:
  /// **'Chapter {title}, from image {index}'**
  String galleryChapterSemantic(String title, int index);

  /// No description provided for @galleryImagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'This gallery has no images'**
  String get galleryImagesEmpty;

  /// No description provided for @galleryFieldFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get galleryFieldFolder;

  /// No description provided for @galleryFieldZip.
  ///
  /// In en, this message translates to:
  /// **'Zip file'**
  String get galleryFieldZip;

  /// No description provided for @setupNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get setupNext;

  /// No description provided for @setupBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get setupBack;

  /// No description provided for @setupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get setupDone;

  /// No description provided for @setupAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to Stash'**
  String get setupAddressTitle;

  /// No description provided for @setupAddressHelp.
  ///
  /// In en, this message translates to:
  /// **'Use the address you open Stash with in a browser. Works with Stash {version}.'**
  String setupAddressHelp(String version);

  /// No description provided for @setupCheckingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking server'**
  String get setupCheckingTitle;

  /// No description provided for @setupCheckingHelp.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {address}…'**
  String setupCheckingHelp(String address);

  /// No description provided for @setupUnencryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect without encryption?'**
  String get setupUnencryptedTitle;

  /// No description provided for @setupUseHttps.
  ///
  /// In en, this message translates to:
  /// **'Use https:// instead'**
  String get setupUseHttps;

  /// No description provided for @setupCertificateHelp.
  ///
  /// In en, this message translates to:
  /// **'This certificate isn\'t from a known authority. Trust it only if the fingerprint matches the Stash server\'s.'**
  String get setupCertificateHelp;

  /// No description provided for @setupCertificateDeclined.
  ///
  /// In en, this message translates to:
  /// **'Certificate not trusted. Check the address, or tap Next to review it.'**
  String get setupCertificateDeclined;

  /// No description provided for @setupSslRequired.
  ///
  /// In en, this message translates to:
  /// **'This server needs an https:// address.'**
  String get setupSslRequired;

  /// No description provided for @setupCredentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get setupCredentialsTitle;

  /// No description provided for @setupCredentialsHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the API key, or your Stash username and password.'**
  String get setupCredentialsHelp;

  /// No description provided for @setupCredentialsEditHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave the key empty to keep the saved one.'**
  String get setupCredentialsEditHelp;

  /// No description provided for @setupApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get setupApiKeyLabel;

  /// No description provided for @setupApiKeyHelper.
  ///
  /// In en, this message translates to:
  /// **'In Stash: Settings > Security.'**
  String get setupApiKeyHelper;

  /// No description provided for @setupPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get setupPaste;

  /// No description provided for @setupShowSecret.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get setupShowSecret;

  /// No description provided for @setupHideSecret.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get setupHideSecret;

  /// No description provided for @setupCredentialsMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the API key, or a username and password.'**
  String get setupCredentialsMissing;

  /// No description provided for @setupNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this server'**
  String get setupNameTitle;

  /// No description provided for @setupNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown in the server chooser.'**
  String get setupNameHelp;

  /// No description provided for @setupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Server name'**
  String get setupNameLabel;

  /// No description provided for @setupConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to Stash {version}'**
  String setupConnected(String version);

  /// No description provided for @chooserTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a server'**
  String get chooserTitle;

  /// No description provided for @chooserAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get chooserAddAnother;

  /// No description provided for @chooserManage.
  ///
  /// In en, this message translates to:
  /// **'Manage servers'**
  String get chooserManage;

  /// No description provided for @chooserMore.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String chooserMore(String name);

  /// No description provided for @chooserSwitchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch server'**
  String get chooserSwitchTooltip;

  /// No description provided for @imageFilters.
  ///
  /// In en, this message translates to:
  /// **'Color filters'**
  String get imageFilters;

  /// No description provided for @imageFilterBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get imageFilterBrightness;

  /// No description provided for @imageFilterContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get imageFilterContrast;

  /// No description provided for @imageFilterSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get imageFilterSaturation;

  /// No description provided for @imageFilterRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get imageFilterRed;

  /// No description provided for @imageFilterGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get imageFilterGreen;

  /// No description provided for @imageFilterBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get imageFilterBlue;

  /// No description provided for @imageFilterPercent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String imageFilterPercent(int value);

  /// No description provided for @imageFilterSaveImage.
  ///
  /// In en, this message translates to:
  /// **'Save for this image'**
  String get imageFilterSaveImage;

  /// No description provided for @imageFilterSaveGallery.
  ///
  /// In en, this message translates to:
  /// **'Save for this gallery'**
  String get imageFilterSaveGallery;

  /// No description provided for @imageFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get imageFilterReset;

  /// No description provided for @imageFilterSaved.
  ///
  /// In en, this message translates to:
  /// **'Filters saved'**
  String get imageFilterSaved;

  /// No description provided for @imageClipFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this clip'**
  String get imageClipFailed;

  /// Sorted-by value on a card when the list is sorted by play count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 play} other{{count} plays}}'**
  String cardPlays(int count);

  /// Sorted-by value on a card when the list is sorted by file count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String cardFiles(int count);

  /// Sorted-by value on a card when the list is sorted by date added.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String cardAdded(String date);

  /// Sorted-by value on a card when the list is sorted by date updated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String cardUpdated(String date);

  /// Sorted-by value on a card when the list is sorted by last played.
  ///
  /// In en, this message translates to:
  /// **'Played {date}'**
  String cardPlayed(String date);

  /// Sorted-by value on a card when the list is sorted by resume time.
  ///
  /// In en, this message translates to:
  /// **'Resume {time}'**
  String cardResumeAt(String time);

  /// Sorted-by value on a performer card when the list is sorted by birthdate.
  ///
  /// In en, this message translates to:
  /// **'Born {date}'**
  String cardBorn(String date);

  /// Name of the Reels filter that shows every scene.
  ///
  /// In en, this message translates to:
  /// **'All Scenes'**
  String get reelsAllScenes;

  /// Tooltip of the Reels filter button.
  ///
  /// In en, this message translates to:
  /// **'Filter and playback'**
  String get reelsFilterTooltip;

  /// Tooltip of the Reels sort button.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String reelsSortTooltip(String sort);

  /// Reels top bar info button and the info overlay title for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Scene info'**
  String get reelsInfo;

  /// Close button of a Reels overlay.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get reelsClose;

  /// Reels sort row direction for title and path, ascending.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get reelsSortAz;

  /// Reels sort row direction for title and path, descending.
  ///
  /// In en, this message translates to:
  /// **'Z-A'**
  String get reelsSortZa;

  /// Screen reader label of the selected Reels sort row.
  ///
  /// In en, this message translates to:
  /// **'{sort}, {direction}, selected'**
  String reelsSortRowSelected(String sort, String direction);

  /// Title of the Reels filter overlay.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get reelsFilterTitle;

  /// Shown in the Reels filter overlay when there are no saved scene filters.
  ///
  /// In en, this message translates to:
  /// **'No saved scene filters'**
  String get reelsNoSavedFilters;

  /// Section of the Reels filter overlay with the loop and auto-advance switches.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get reelsPlayback;

  /// Reels switch: repeat the current video.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get reelsLoop;

  /// Reels switch: go to the next video when one ends (only while Loop is off).
  ///
  /// In en, this message translates to:
  /// **'Auto-advance'**
  String get reelsAutoAdvance;

  /// Reels info overlay while the scene loads.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get reelsLoading;

  /// Reels info overlay when the scene could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this scene'**
  String get reelsInfoMissing;

  /// Reels when the filter matches no scene.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get reelsNoResults;

  /// Reels empty state message.
  ///
  /// In en, this message translates to:
  /// **'Try another filter.'**
  String get reelsNoResultsMessage;

  /// Reels empty state action that opens the filter overlay.
  ///
  /// In en, this message translates to:
  /// **'Change filter'**
  String get reelsChangeFilter;

  /// Reels error state title.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Reels'**
  String get reelsErrorTitle;

  /// Reels error and offline state action.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reelsRetry;

  /// Reels when no server is set up.
  ///
  /// In en, this message translates to:
  /// **'Connect a server to watch Reels.'**
  String get reelsNoServer;

  /// Screen reader label of a Reels page that is still loading.
  ///
  /// In en, this message translates to:
  /// **'Loading scene'**
  String get reelsLoadingScene;

  /// Screen reader label of the Reels paused indicator.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get reelsPaused;

  /// Screen reader announcement when Reels playback resumes.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get reelsPlaying;

  /// Screen reader hint of the Reels video.
  ///
  /// In en, this message translates to:
  /// **'Tap to pause or play. Double tap the middle to like, the sides to skip back or forward. Press and hold for 2x speed.'**
  String get reelsVideoHint;

  /// Reels info subtitle part: play count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 play} other{{count} plays}}'**
  String reelsPlays(int count);

  /// Reels info subtitle part: video height.
  ///
  /// In en, this message translates to:
  /// **'{height}p'**
  String reelsHeight(int height);

  /// Reels info section title above the rating stars.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get reelsRatingSection;

  /// Quiet hint at the end of a Reels info row that opens a performer or studio page.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get reelsView;

  /// Reels info section title.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get reelsPerformers;

  /// Reels info section title.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get reelsStudio;

  /// Reels info section title.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get reelsTags;

  /// Reels info row that expands the scene's marker list.
  ///
  /// In en, this message translates to:
  /// **'Markers ({count})'**
  String reelsMarkers(int count);

  /// Reels info marker row: time then marker title.
  ///
  /// In en, this message translates to:
  /// **'{time} {title}'**
  String reelsMarkerRow(String time, String title);

  /// Reels progress bar screen reader value.
  ///
  /// In en, this message translates to:
  /// **'{position} / {duration}'**
  String reelsTimeOf(String position, String duration);

  /// No description provided for @homeSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearchButton;

  /// Accessible action for the Home header logo (top-left corner, D149); scrolls the current list to top without refreshing (D142).
  ///
  /// In en, this message translates to:
  /// **'Scroll current list to top'**
  String get homeScrollToTop;

  /// No description provided for @homeCustomizeButton.
  ///
  /// In en, this message translates to:
  /// **'Customize rows'**
  String get homeCustomizeButton;

  /// No description provided for @homeLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading Home'**
  String get homeLoading;

  /// No description provided for @homeRowLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading {row}'**
  String homeRowLoading(String row);

  /// No description provided for @homeRowRecentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added {objects}'**
  String homeRowRecentlyAdded(String objects);

  /// No description provided for @homeRowRecentlyReleased.
  ///
  /// In en, this message translates to:
  /// **'Recently released {objects}'**
  String homeRowRecentlyReleased(String objects);

  /// No description provided for @homeSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get homeSeeMore;

  /// No description provided for @homeSeeMoreSemantic.
  ///
  /// In en, this message translates to:
  /// **'See more of {row} in Browse'**
  String homeSeeMoreSemantic(String row);

  /// No description provided for @homeRowFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load {row}'**
  String homeRowFailed(String row);

  /// No description provided for @homeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Home'**
  String get homeErrorTitle;

  /// No description provided for @homeErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection.'**
  String get homeErrorBody;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No rows yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add built-in rows or saved filters.'**
  String get homeEmptyBody;

  /// No description provided for @homeRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh Home'**
  String get homeRefreshFailed;

  /// No description provided for @homeShowMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 more} other{Show {count} more}}'**
  String homeShowMore(int count);

  /// No description provided for @homeShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String homeShowing(String shown, String total);

  /// No description provided for @homeRowExpandHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the whole row here'**
  String get homeRowExpandHint;

  /// No description provided for @homeRowMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more of {row}'**
  String homeRowMoreFailed(String row);

  /// No description provided for @homeEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize rows'**
  String get homeEditorTitle;

  /// No description provided for @homeEditorAdd.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get homeEditorAdd;

  /// No description provided for @homeEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get homeEditorSave;

  /// No description provided for @homeEditorCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get homeEditorCancel;

  /// No description provided for @homeEditorRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {row}'**
  String homeEditorRemove(String row);

  /// No description provided for @homeEditorDrag.
  ///
  /// In en, this message translates to:
  /// **'Drag to move {row}'**
  String homeEditorDrag(String row);

  /// No description provided for @homeEditorEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rows yet'**
  String get homeEditorEmpty;

  /// No description provided for @homeEditorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported row'**
  String get homeEditorUnsupported;

  /// No description provided for @homeEditorSavedFilterRow.
  ///
  /// In en, this message translates to:
  /// **'{kind}: {name}'**
  String homeEditorSavedFilterRow(String kind, String name);

  /// No description provided for @homeEditorSaved.
  ///
  /// In en, this message translates to:
  /// **'Rows saved'**
  String get homeEditorSaved;

  /// No description provided for @homeEditorSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving rows'**
  String get homeEditorSaving;

  /// No description provided for @homeEditorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save rows'**
  String get homeEditorSaveFailed;

  /// No description provided for @homeEditorRestored.
  ///
  /// In en, this message translates to:
  /// **'Rows restored'**
  String get homeEditorRestored;

  /// No description provided for @homeEditorAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a row'**
  String get homeEditorAddTitle;

  /// No description provided for @homeEditorBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in rows'**
  String get homeEditorBuiltIn;

  /// No description provided for @homeEditorSavedFilters.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get homeEditorSavedFilters;

  /// No description provided for @homeEditorNoSavedFilters.
  ///
  /// In en, this message translates to:
  /// **'All saved filters are on Home'**
  String get homeEditorNoSavedFilters;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search scenes, performers, tags'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear text'**
  String get searchClear;

  /// No description provided for @searchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get searchClose;

  /// No description provided for @searchRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentTitle;

  /// No description provided for @searchRecentClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchRecentClear;

  /// No description provided for @searchRecentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {query} from recent searches'**
  String searchRecentRemove(String query);

  /// No description provided for @searchRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Search your whole library'**
  String get searchRecentEmpty;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Type at least 1 character} other{Type at least {count} characters}}'**
  String searchMinChars(int count);

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String searchNoResults(String query);

  /// No description provided for @searchNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try different words.'**
  String get searchNoResultsBody;

  /// No description provided for @searchLoading.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get searchLoading;

  /// No description provided for @searchGroupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search {kind}'**
  String searchGroupFailed(String kind);

  /// No description provided for @searchSeeAllSemantic.
  ///
  /// In en, this message translates to:
  /// **'See all {kind} results in Browse'**
  String searchSeeAllSemantic(String kind);

  /// No description provided for @searchHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'Search history cleared'**
  String get searchHistoryCleared;

  /// No description provided for @settingsSearchHistoryGroup.
  ///
  /// In en, this message translates to:
  /// **'Search history'**
  String get settingsSearchHistoryGroup;

  /// No description provided for @settingsClearSearchHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear search history'**
  String get settingsClearSearchHistory;

  /// No description provided for @settingsClearSearchHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'For this server'**
  String get settingsClearSearchHistoryDesc;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search'**
  String get searchFailed;

  /// No description provided for @feedApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get feedApplyFilters;

  /// No description provided for @feedAutoMarker.
  ///
  /// In en, this message translates to:
  /// **'auto: {value}'**
  String feedAutoMarker(int value);

  /// No description provided for @feedBack10.
  ///
  /// In en, this message translates to:
  /// **'Back 10 seconds'**
  String get feedBack10;

  /// No description provided for @feedBackToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get feedBackToTop;

  /// No description provided for @feedBuildGalleries.
  ///
  /// In en, this message translates to:
  /// **'{count} galleries indexed'**
  String feedBuildGalleries(String count);

  /// No description provided for @feedBuildScenes.
  ///
  /// In en, this message translates to:
  /// **'{count} scenes indexed'**
  String feedBuildScenes(String count);

  /// No description provided for @feedBuildingBody.
  ///
  /// In en, this message translates to:
  /// **'One-time setup for fast browsing.'**
  String get feedBuildingBody;

  /// No description provided for @feedBuildingTitle.
  ///
  /// In en, this message translates to:
  /// **'Building the feed'**
  String get feedBuildingTitle;

  /// No description provided for @feedCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get feedCancel;

  /// No description provided for @feedCardMenu.
  ///
  /// In en, this message translates to:
  /// **'More options for {title}'**
  String feedCardMenu(String title);

  /// No description provided for @feedClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get feedClearFilters;

  /// No description provided for @feedCloseSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get feedCloseSearch;

  /// No description provided for @feedCloseTheater.
  ///
  /// In en, this message translates to:
  /// **'Close theater'**
  String get feedCloseTheater;

  /// No description provided for @feedDiscoverVsFamiliar.
  ///
  /// In en, this message translates to:
  /// **'Discover vs familiar'**
  String get feedDiscoverVsFamiliar;

  /// No description provided for @feedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add scenes or galleries to your library.'**
  String get feedEmptyBody;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get feedEmptyTitle;

  /// No description provided for @feedEnd.
  ///
  /// In en, this message translates to:
  /// **'No more results'**
  String get feedEnd;

  /// No description provided for @feedEndFiltered.
  ///
  /// In en, this message translates to:
  /// **'No more matches'**
  String get feedEndFiltered;

  /// No description provided for @feedErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get feedErrorBody;

  /// No description provided for @feedErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the feed'**
  String get feedErrorTitle;

  /// No description provided for @feedFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter feed'**
  String get feedFilter;

  /// No description provided for @feedFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter feed'**
  String get feedFilterTitle;

  /// No description provided for @feedFiltersApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No filters applied} =1{1 filter applied} other{{count} filters applied}}'**
  String feedFiltersApplied(int count);

  /// No description provided for @feedForward10.
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds'**
  String get feedForward10;

  /// No description provided for @feedGalleryMix.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get feedGalleryMix;

  /// No description provided for @feedGridSize.
  ///
  /// In en, this message translates to:
  /// **'{count} images per page'**
  String feedGridSize(int count);

  /// No description provided for @feedGridSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Gallery images per page'**
  String get feedGridSizeLabel;

  /// No description provided for @feedHidden.
  ///
  /// In en, this message translates to:
  /// **'Card hidden'**
  String get feedHidden;

  /// No description provided for @feedHiddenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hidden card} other{{count} hidden cards}}'**
  String feedHiddenCount(int count);

  /// No description provided for @feedInfoAudioCodec.
  ///
  /// In en, this message translates to:
  /// **'Audio encoding'**
  String get feedInfoAudioCodec;

  /// No description provided for @feedInfoBitRate.
  ///
  /// In en, this message translates to:
  /// **'Bit rate'**
  String get feedInfoBitRate;

  /// No description provided for @feedInfoDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get feedInfoDate;

  /// No description provided for @feedInfoDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get feedInfoDuration;

  /// No description provided for @feedInfoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load file info'**
  String get feedInfoFailed;

  /// No description provided for @feedInfoFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame rate'**
  String get feedInfoFrameRate;

  /// No description provided for @feedInfoImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get feedInfoImages;

  /// No description provided for @feedInfoLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading file info'**
  String get feedInfoLoading;

  /// No description provided for @feedInfoModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get feedInfoModified;

  /// No description provided for @feedInfoPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get feedInfoPath;

  /// No description provided for @feedInfoPhotographer.
  ///
  /// In en, this message translates to:
  /// **'Photographer'**
  String get feedInfoPhotographer;

  /// No description provided for @feedInfoResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get feedInfoResolution;

  /// No description provided for @feedInfoSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get feedInfoSize;

  /// No description provided for @feedInfoVideoCodec.
  ///
  /// In en, this message translates to:
  /// **'Video encoding'**
  String get feedInfoVideoCodec;

  /// No description provided for @feedLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get feedLike;

  /// No description provided for @feedLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the feed'**
  String get feedLoading;

  /// No description provided for @feedLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more'**
  String get feedLoadingMore;

  /// No description provided for @feedMeh.
  ///
  /// In en, this message translates to:
  /// **'Not for me'**
  String get feedMeh;

  /// No description provided for @feedMenuDetails.
  ///
  /// In en, this message translates to:
  /// **'Open page'**
  String get feedMenuDetails;

  /// No description provided for @feedMenuHide.
  ///
  /// In en, this message translates to:
  /// **'Hide from feed'**
  String get feedMenuHide;

  /// No description provided for @feedMenuInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get feedMenuInfo;

  /// No description provided for @feedModeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedModeAll;

  /// No description provided for @feedModeGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get feedModeGalleries;

  /// No description provided for @feedModeScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get feedModeScenes;

  /// No description provided for @feedMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more'**
  String get feedMoreFailed;

  /// No description provided for @feedMoreFamiliar.
  ///
  /// In en, this message translates to:
  /// **'More of what I like'**
  String get feedMoreFamiliar;

  /// No description provided for @feedMoreSurprises.
  ///
  /// In en, this message translates to:
  /// **'More surprises'**
  String get feedMoreSurprises;

  /// No description provided for @feedMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get feedMute;

  /// No description provided for @feedNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get feedNoMatches;

  /// No description provided for @feedNoMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Try other filters or words.'**
  String get feedNoMatchesBody;

  /// No description provided for @feedOpenDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the page'**
  String get feedOpenDetailsHint;

  /// No description provided for @feedOpenPlayer.
  ///
  /// In en, this message translates to:
  /// **'Open in player'**
  String get feedOpenPlayer;

  /// No description provided for @feedOpenTheaterHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the theater'**
  String get feedOpenTheaterHint;

  /// No description provided for @feedOpenTheaterPageHint.
  ///
  /// In en, this message translates to:
  /// **'Opens the theater. Touch and hold for its page'**
  String get feedOpenTheaterPageHint;

  /// No description provided for @feedOpenTheaterImages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Open 1 image in the theater} other{Open {count} images in the theater}}'**
  String feedOpenTheaterImages(int count);

  /// No description provided for @feedPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get feedPause;

  /// No description provided for @feedPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get feedPlay;

  /// No description provided for @feedPlaybackOptions.
  ///
  /// In en, this message translates to:
  /// **'Playback options'**
  String get feedPlaybackOptions;

  /// No description provided for @feedPreviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading video'**
  String get feedPreviewLoading;

  /// No description provided for @feedReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get feedReload;

  /// No description provided for @feedReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get feedReset;

  /// No description provided for @feedResetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all preferences'**
  String get feedResetAll;

  /// No description provided for @feedResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sliders, mixes and learned picks reset. Likes, mehs and hidden cards stay.'**
  String get feedResetConfirm;

  /// No description provided for @feedResetDone.
  ///
  /// In en, this message translates to:
  /// **'Feed preferences reset'**
  String get feedResetDone;

  /// No description provided for @feedResetWeights.
  ///
  /// In en, this message translates to:
  /// **'Reset to auto'**
  String get feedResetWeights;

  /// No description provided for @feedSceneMix.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get feedSceneMix;

  /// No description provided for @feedSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the feed'**
  String get feedSearch;

  /// No description provided for @feedSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get feedSearchHint;

  /// No description provided for @feedSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String feedSeconds(int count);

  /// No description provided for @feedSeek.
  ///
  /// In en, this message translates to:
  /// **'Seek'**
  String get feedSeek;

  /// No description provided for @feedSettingsAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get feedSettingsAdvanced;

  /// No description provided for @feedSettingsContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get feedSettingsContent;

  /// No description provided for @feedSettingsDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Discovery'**
  String get feedSettingsDiscovery;

  /// No description provided for @feedSettingsIndex.
  ///
  /// In en, this message translates to:
  /// **'Index'**
  String get feedSettingsIndex;

  /// No description provided for @feedSettingsPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get feedSettingsPlayback;

  /// No description provided for @feedSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Feed settings'**
  String get feedSettingsTitle;

  /// No description provided for @feedShowHidden.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get feedShowHidden;

  /// No description provided for @feedShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get feedShuffle;

  /// No description provided for @feedShuffled.
  ///
  /// In en, this message translates to:
  /// **'Shuffled'**
  String get feedShuffled;

  /// No description provided for @feedSortForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedSortForYou;

  /// No description provided for @feedSortMostViewed.
  ///
  /// In en, this message translates to:
  /// **'Most viewed'**
  String get feedSortMostViewed;

  /// No description provided for @feedSortRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get feedSortRandom;

  /// No description provided for @feedSortRecentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get feedSortRecentlyAdded;

  /// No description provided for @feedSortRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get feedSortRecentlyUpdated;

  /// No description provided for @feedSortSemantic.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String feedSortSemantic(String sort);

  /// No description provided for @feedSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get feedSortTitle;

  /// No description provided for @feedSortTitleSheet.
  ///
  /// In en, this message translates to:
  /// **'Sort feed'**
  String get feedSortTitleSheet;

  /// No description provided for @feedSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get feedSpeed;

  /// No description provided for @feedSpeedValue.
  ///
  /// In en, this message translates to:
  /// **'{speed}×'**
  String feedSpeedValue(String speed);

  /// No description provided for @feedTapToPlay.
  ///
  /// In en, this message translates to:
  /// **'Tap to play with sound'**
  String get feedTapToPlay;

  /// No description provided for @feedTheaterDelay.
  ///
  /// In en, this message translates to:
  /// **'Slideshow delay'**
  String get feedTheaterDelay;

  /// No description provided for @feedTheaterFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load these images'**
  String get feedTheaterFailed;

  /// No description provided for @feedTheaterFullRes.
  ///
  /// In en, this message translates to:
  /// **'Full resolution'**
  String get feedTheaterFullRes;

  /// No description provided for @feedTheaterNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get feedTheaterNext;

  /// No description provided for @feedTheaterOptions.
  ///
  /// In en, this message translates to:
  /// **'Theater options'**
  String get feedTheaterOptions;

  /// No description provided for @feedTheaterPage.
  ///
  /// In en, this message translates to:
  /// **'{page} / {total}'**
  String feedTheaterPage(int page, int total);

  /// No description provided for @feedTheaterPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get feedTheaterPrevious;

  /// No description provided for @feedTheaterSlideshow.
  ///
  /// In en, this message translates to:
  /// **'Slideshow'**
  String get feedTheaterSlideshow;

  /// No description provided for @feedTimeOf.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String feedTimeOf(String position, String duration);

  /// No description provided for @feedUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get feedUndo;

  /// No description provided for @feedUndoMeh.
  ///
  /// In en, this message translates to:
  /// **'Undo not for me'**
  String get feedUndoMeh;

  /// No description provided for @feedUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get feedUnmute;

  /// No description provided for @feedVerifyDone.
  ///
  /// In en, this message translates to:
  /// **'Index verified: {removed} removed, {added} added'**
  String feedVerifyDone(int removed, int added);

  /// No description provided for @feedVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify the index'**
  String get feedVerifyFailed;

  /// No description provided for @feedVerifyIndex.
  ///
  /// In en, this message translates to:
  /// **'Verify feed index'**
  String get feedVerifyIndex;

  /// No description provided for @feedVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying the index'**
  String get feedVerifying;

  /// No description provided for @feedWeightPerformer.
  ///
  /// In en, this message translates to:
  /// **'Performer'**
  String get feedWeightPerformer;

  /// No description provided for @feedWeightRecency.
  ///
  /// In en, this message translates to:
  /// **'Recency'**
  String get feedWeightRecency;

  /// No description provided for @feedWeightStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get feedWeightStudio;

  /// No description provided for @feedWeightTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get feedWeightTag;

  /// No description provided for @homeContinueWatching.
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get homeContinueWatching;

  /// Editor title for an existing item; kind is lower case, e.g. performer
  ///
  /// In en, this message translates to:
  /// **'Edit {kind}'**
  String editTitleEdit(String kind);

  /// Editor title for a new item; kind is lower case
  ///
  /// In en, this message translates to:
  /// **'New {kind}'**
  String editTitleNew(String kind);

  /// No description provided for @editSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get editSave;

  /// No description provided for @editSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get editSaving;

  /// No description provided for @editCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get editCreate;

  /// No description provided for @editClose.
  ///
  /// In en, this message translates to:
  /// **'Close editor'**
  String get editClose;

  /// No description provided for @editDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get editDelete;

  /// No description provided for @editDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get editDiscardTitle;

  /// No description provided for @editDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your edits will be lost.'**
  String get editDiscardBody;

  /// No description provided for @editKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get editKeepEditing;

  /// No description provided for @editDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get editDiscard;

  /// No description provided for @editRestored.
  ///
  /// In en, this message translates to:
  /// **'Unsaved edits restored'**
  String get editRestored;

  /// No description provided for @editStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get editStartOver;

  /// No description provided for @editServerChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed on the server since you started. Only your edits will be saved.'**
  String get editServerChanged;

  /// No description provided for @editSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get editSaved;

  /// No description provided for @editCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get editCreated;

  /// No description provided for @editUnchanged.
  ///
  /// In en, this message translates to:
  /// **'No changes to save'**
  String get editUnchanged;

  /// No description provided for @editFixFields.
  ///
  /// In en, this message translates to:
  /// **'Fix the highlighted fields'**
  String get editFixFields;

  /// No description provided for @editSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {reason}'**
  String editSaveFailed(String reason);

  /// No description provided for @editSaveOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save'**
  String get editSaveOffline;

  /// No description provided for @editUndone.
  ///
  /// In en, this message translates to:
  /// **'Changes undone'**
  String get editUndone;

  /// No description provided for @editUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo'**
  String get editUndoFailed;

  /// No description provided for @editLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this item'**
  String get editLoadFailed;

  /// No description provided for @editLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check the connection.'**
  String get editLoadFailedBody;

  /// No description provided for @editNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists'**
  String get editNotFound;

  /// No description provided for @editNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get editNotFoundBody;

  /// No description provided for @editNoServer.
  ///
  /// In en, this message translates to:
  /// **'No server selected'**
  String get editNoServer;

  /// No description provided for @editSectionBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get editSectionBasics;

  /// No description provided for @editSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get editSectionAppearance;

  /// No description provided for @editSectionCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get editSectionCareer;

  /// No description provided for @editSectionPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get editSectionPeople;

  /// No description provided for @editSectionTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get editSectionTags;

  /// No description provided for @editSectionRelations.
  ///
  /// In en, this message translates to:
  /// **'Relations'**
  String get editSectionRelations;

  /// No description provided for @editSectionLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get editSectionLinks;

  /// No description provided for @editSectionStashIds.
  ///
  /// In en, this message translates to:
  /// **'Stash IDs'**
  String get editSectionStashIds;

  /// No description provided for @editSectionCustomFields.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get editSectionCustomFields;

  /// No description provided for @editSectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get editSectionNotes;

  /// No description provided for @editSectionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Jump to a section'**
  String get editSectionsLabel;

  /// No description provided for @editFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get editFieldTitle;

  /// No description provided for @editFieldCode.
  ///
  /// In en, this message translates to:
  /// **'Studio code'**
  String get editFieldCode;

  /// No description provided for @editFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get editFieldDate;

  /// No description provided for @editFieldDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get editFieldDirector;

  /// No description provided for @editFieldRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get editFieldRating;

  /// No description provided for @editFieldOrganized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get editFieldOrganized;

  /// No description provided for @editFieldStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get editFieldStudio;

  /// No description provided for @editFieldPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get editFieldPerformers;

  /// No description provided for @editFieldTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get editFieldTags;

  /// No description provided for @editFieldGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get editFieldGroups;

  /// No description provided for @editFieldGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get editFieldGalleries;

  /// No description provided for @editFieldScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get editFieldScenes;

  /// No description provided for @editFieldUrls.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get editFieldUrls;

  /// No description provided for @editFieldStashIds.
  ///
  /// In en, this message translates to:
  /// **'Stash IDs'**
  String get editFieldStashIds;

  /// No description provided for @editFieldCustomFields.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get editFieldCustomFields;

  /// No description provided for @editFieldDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get editFieldDetails;

  /// No description provided for @editFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editFieldName;

  /// No description provided for @editFieldDisambiguation.
  ///
  /// In en, this message translates to:
  /// **'Disambiguation'**
  String get editFieldDisambiguation;

  /// No description provided for @editFieldAliases.
  ///
  /// In en, this message translates to:
  /// **'Aliases'**
  String get editFieldAliases;

  /// No description provided for @editFieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get editFieldGender;

  /// No description provided for @editFieldBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get editFieldBirthdate;

  /// No description provided for @editFieldDeathDate.
  ///
  /// In en, this message translates to:
  /// **'Death date'**
  String get editFieldDeathDate;

  /// No description provided for @editFieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get editFieldCountry;

  /// No description provided for @editFieldEthnicity.
  ///
  /// In en, this message translates to:
  /// **'Ethnicity'**
  String get editFieldEthnicity;

  /// No description provided for @editFieldFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get editFieldFavorite;

  /// No description provided for @editFieldIgnoreAutoTag.
  ///
  /// In en, this message translates to:
  /// **'Ignore auto-tag'**
  String get editFieldIgnoreAutoTag;

  /// No description provided for @editFieldHairColor.
  ///
  /// In en, this message translates to:
  /// **'Hair color'**
  String get editFieldHairColor;

  /// No description provided for @editFieldEyeColor.
  ///
  /// In en, this message translates to:
  /// **'Eye color'**
  String get editFieldEyeColor;

  /// No description provided for @editFieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get editFieldHeight;

  /// No description provided for @editFieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get editFieldWeight;

  /// No description provided for @editFieldMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get editFieldMeasurements;

  /// No description provided for @editFieldFakeTits.
  ///
  /// In en, this message translates to:
  /// **'Fake tits'**
  String get editFieldFakeTits;

  /// No description provided for @editFieldPenisLength.
  ///
  /// In en, this message translates to:
  /// **'Penis length (cm)'**
  String get editFieldPenisLength;

  /// No description provided for @editFieldCircumcised.
  ///
  /// In en, this message translates to:
  /// **'Circumcised'**
  String get editFieldCircumcised;

  /// No description provided for @editFieldTattoos.
  ///
  /// In en, this message translates to:
  /// **'Tattoos'**
  String get editFieldTattoos;

  /// No description provided for @editFieldPiercings.
  ///
  /// In en, this message translates to:
  /// **'Piercings'**
  String get editFieldPiercings;

  /// No description provided for @editFieldCareerStart.
  ///
  /// In en, this message translates to:
  /// **'Career start'**
  String get editFieldCareerStart;

  /// No description provided for @editFieldCareerEnd.
  ///
  /// In en, this message translates to:
  /// **'Career end'**
  String get editFieldCareerEnd;

  /// No description provided for @editFieldParentStudio.
  ///
  /// In en, this message translates to:
  /// **'Parent studio'**
  String get editFieldParentStudio;

  /// No description provided for @editFieldSortName.
  ///
  /// In en, this message translates to:
  /// **'Sort name'**
  String get editFieldSortName;

  /// No description provided for @editFieldParentTags.
  ///
  /// In en, this message translates to:
  /// **'Parent tags'**
  String get editFieldParentTags;

  /// No description provided for @editFieldChildTags.
  ///
  /// In en, this message translates to:
  /// **'Sub-tags'**
  String get editFieldChildTags;

  /// No description provided for @editFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get editFieldDescription;

  /// No description provided for @editFieldDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get editFieldDuration;

  /// No description provided for @editFieldContainingGroups.
  ///
  /// In en, this message translates to:
  /// **'Containing groups'**
  String get editFieldContainingGroups;

  /// No description provided for @editFieldSubGroups.
  ///
  /// In en, this message translates to:
  /// **'Sub-groups'**
  String get editFieldSubGroups;

  /// No description provided for @editFieldSynopsis.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String get editFieldSynopsis;

  /// No description provided for @editFieldPhotographer.
  ///
  /// In en, this message translates to:
  /// **'Photographer'**
  String get editFieldPhotographer;

  /// No description provided for @editFieldStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get editFieldStart;

  /// No description provided for @editFieldEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get editFieldEnd;

  /// No description provided for @editFieldPrimaryTag.
  ///
  /// In en, this message translates to:
  /// **'Primary tag'**
  String get editFieldPrimaryTag;

  /// No description provided for @editHintDate.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD, YYYY-MM or YYYY'**
  String get editHintDate;

  /// No description provided for @editHintFullDate.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get editHintFullDate;

  /// No description provided for @editHintDuration.
  ///
  /// In en, this message translates to:
  /// **'h:mm:ss'**
  String get editHintDuration;

  /// No description provided for @editHintTime.
  ///
  /// In en, this message translates to:
  /// **'m:ss or seconds'**
  String get editHintTime;

  /// No description provided for @editHintOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get editHintOptional;

  /// No description provided for @editPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get editPickDate;

  /// No description provided for @editNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get editNone;

  /// No description provided for @editChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get editChoose;

  /// No description provided for @editClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get editClear;

  /// No description provided for @editAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get editAdd;

  /// No description provided for @editAddLink.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get editAddLink;

  /// No description provided for @editAddAlias.
  ///
  /// In en, this message translates to:
  /// **'Add alias'**
  String get editAddAlias;

  /// No description provided for @editAddStashId.
  ///
  /// In en, this message translates to:
  /// **'Add stash ID'**
  String get editAddStashId;

  /// No description provided for @editAddCustomField.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get editAddCustomField;

  /// No description provided for @editRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {item}'**
  String editRemove(String item);

  /// No description provided for @editRemoveRow.
  ///
  /// In en, this message translates to:
  /// **'Remove row {number}'**
  String editRemoveRow(int number);

  /// No description provided for @editStashEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get editStashEndpoint;

  /// No description provided for @editStashId.
  ///
  /// In en, this message translates to:
  /// **'Stash ID'**
  String get editStashId;

  /// No description provided for @editCustomName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editCustomName;

  /// No description provided for @editCustomValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get editCustomValue;

  /// No description provided for @editSceneNumber.
  ///
  /// In en, this message translates to:
  /// **'Scene no.'**
  String get editSceneNumber;

  /// No description provided for @editGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get editGroupDescription;

  /// No description provided for @editIssueRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get editIssueRequired;

  /// No description provided for @editIssueInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'Use YYYY-MM-DD, YYYY-MM or YYYY with a real date'**
  String get editIssueInvalidDate;

  /// No description provided for @editIssueFullDate.
  ///
  /// In en, this message translates to:
  /// **'Use a full date (YYYY-MM-DD)'**
  String get editIssueFullDate;

  /// No description provided for @editIssueWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get editIssueWholeNumber;

  /// No description provided for @editIssueNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get editIssueNumber;

  /// No description provided for @editIssueNegative.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be below zero'**
  String get editIssueNegative;

  /// No description provided for @editIssueDuration.
  ///
  /// In en, this message translates to:
  /// **'Use h:mm:ss, m:ss or seconds'**
  String get editIssueDuration;

  /// No description provided for @editIssueTime.
  ///
  /// In en, this message translates to:
  /// **'Use m:ss, h:mm:ss or seconds (decimals allowed)'**
  String get editIssueTime;

  /// No description provided for @editIssueEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End must be after start'**
  String get editIssueEndBeforeStart;

  /// No description provided for @editIssuePastEnd.
  ///
  /// In en, this message translates to:
  /// **'Past the end of the scene'**
  String get editIssuePastEnd;

  /// No description provided for @editIssueLink.
  ///
  /// In en, this message translates to:
  /// **'Links can\'t contain spaces'**
  String get editIssueLink;

  /// No description provided for @editIssueStashId.
  ///
  /// In en, this message translates to:
  /// **'Fill in endpoint and ID'**
  String get editIssueStashId;

  /// No description provided for @editIssueFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name required'**
  String get editIssueFieldName;

  /// No description provided for @editIssueDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'Name already used'**
  String get editIssueDuplicateName;

  /// No description provided for @editIssueSelf.
  ///
  /// In en, this message translates to:
  /// **'Can\'t link an item to itself'**
  String get editIssueSelf;

  /// No description provided for @editIssueParentAndChild.
  ///
  /// In en, this message translates to:
  /// **'A tag can\'t be both parent and sub-tag'**
  String get editIssueParentAndChild;

  /// No description provided for @editPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose {kind}'**
  String editPickerTitle(String kind);

  /// No description provided for @editPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get editPickerSearch;

  /// No description provided for @editPickerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get editPickerNoResults;

  /// No description provided for @editPickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search'**
  String get editPickerFailed;

  /// No description provided for @editPickerCreate.
  ///
  /// In en, this message translates to:
  /// **'Create \"{name}\"'**
  String editPickerCreate(String name);

  /// No description provided for @editPickerCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create \"{name}\"'**
  String editPickerCreateFailed(String name);

  /// No description provided for @editPickerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get editPickerDone;

  /// No description provided for @editPickerSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String editPickerSelected(int count);

  /// No description provided for @editDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {kind}?'**
  String editDeleteTitle(String kind);

  /// No description provided for @editDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. This can\'t be undone.'**
  String editDeleteBody(String name);

  /// No description provided for @editDeleteFile.
  ///
  /// In en, this message translates to:
  /// **'Delete file from disk'**
  String get editDeleteFile;

  /// No description provided for @editDeleteFileTrash.
  ///
  /// In en, this message translates to:
  /// **'Move file to trash'**
  String get editDeleteFileTrash;

  /// No description provided for @editDeleteGenerated.
  ///
  /// In en, this message translates to:
  /// **'Delete generated files'**
  String get editDeleteGenerated;

  /// No description provided for @editDeleteFilesPermanent.
  ///
  /// In en, this message translates to:
  /// **'These files will be permanently deleted:'**
  String get editDeleteFilesPermanent;

  /// No description provided for @editDeleteFilesTrash.
  ///
  /// In en, this message translates to:
  /// **'These files will move to trash:'**
  String get editDeleteFilesTrash;

  /// No description provided for @editDeleteKeepsFiles.
  ///
  /// In en, this message translates to:
  /// **'Files on disk are kept.'**
  String get editDeleteKeepsFiles;

  /// No description provided for @editDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get editDeleteConfirm;

  /// No description provided for @editDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get editDeleting;

  /// No description provided for @editDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String editDeleted(String name);

  /// No description provided for @editDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {reason}'**
  String editDeleteFailed(String reason);

  /// No description provided for @editDeleteOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete'**
  String get editDeleteOffline;

  /// No description provided for @editDeleteLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking files'**
  String get editDeleteLoading;

  /// No description provided for @editMenuMore.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get editMenuMore;

  /// No description provided for @editMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editMenuEdit;

  /// No description provided for @editMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get editMenuDelete;

  /// No description provided for @editMenuNew.
  ///
  /// In en, this message translates to:
  /// **'New {kind}'**
  String editMenuNew(String kind);

  /// No description provided for @editMarkerScene.
  ///
  /// In en, this message translates to:
  /// **'Scene: {title}'**
  String editMarkerScene(String title);

  /// No description provided for @playerAddMarker.
  ///
  /// In en, this message translates to:
  /// **'Add marker here'**
  String get playerAddMarker;

  /// No description provided for @feedMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get feedMenuDelete;

  /// No description provided for @playerChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get playerChapters;

  /// No description provided for @playerChapterOpen.
  ///
  /// In en, this message translates to:
  /// **'Chapter: {title}. Show chapters'**
  String playerChapterOpen(String title);

  /// No description provided for @playerZoomFill.
  ///
  /// In en, this message translates to:
  /// **'Zoomed to fill'**
  String get playerZoomFill;

  /// No description provided for @playerZoomOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get playerZoomOriginal;

  /// No description provided for @playerZoomFree.
  ///
  /// In en, this message translates to:
  /// **'Zoom {factor}x'**
  String playerZoomFree(String factor);

  /// No description provided for @playerHoldSpeedOn.
  ///
  /// In en, this message translates to:
  /// **'Playing at {speed}x speed'**
  String playerHoldSpeedOn(String speed);

  /// No description provided for @playerAutoplay.
  ///
  /// In en, this message translates to:
  /// **'Autoplay'**
  String get playerAutoplay;

  /// No description provided for @playerAutoplayOn.
  ///
  /// In en, this message translates to:
  /// **'Autoplay is on'**
  String get playerAutoplayOn;

  /// No description provided for @playerAutoplayOff.
  ///
  /// In en, this message translates to:
  /// **'Autoplay is off'**
  String get playerAutoplayOff;

  /// No description provided for @playerMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get playerMuted;

  /// No description provided for @playerUnmuted.
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get playerUnmuted;

  /// No description provided for @playerLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop video'**
  String get playerLoop;

  /// No description provided for @playerOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get playerOn;

  /// No description provided for @playerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get playerOff;

  /// No description provided for @playerCaptionStyle.
  ///
  /// In en, this message translates to:
  /// **'Caption style'**
  String get playerCaptionStyle;

  /// No description provided for @playerCaptionSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get playerCaptionSize;

  /// No description provided for @playerCaptionSizeOption.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String playerCaptionSizeOption(int percent);

  /// No description provided for @playerCaptionBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get playerCaptionBackground;

  /// No description provided for @playerCaptionBgBox.
  ///
  /// In en, this message translates to:
  /// **'Dark box'**
  String get playerCaptionBgBox;

  /// No description provided for @playerCaptionBgOpaque.
  ///
  /// In en, this message translates to:
  /// **'Solid black'**
  String get playerCaptionBgOpaque;

  /// No description provided for @playerCaptionBgNone.
  ///
  /// In en, this message translates to:
  /// **'None (outlined text)'**
  String get playerCaptionBgNone;

  /// No description provided for @playerStats.
  ///
  /// In en, this message translates to:
  /// **'Stats for nerds'**
  String get playerStats;

  /// No description provided for @playerStatsScene.
  ///
  /// In en, this message translates to:
  /// **'Scene: {id}'**
  String playerStatsScene(String id);

  /// No description provided for @playerStatsSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {height}'**
  String playerStatsSource(String height);

  /// No description provided for @playerStatsSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed: {speed}x'**
  String playerStatsSpeed(String speed);

  /// No description provided for @playerStatsBuffering.
  ///
  /// In en, this message translates to:
  /// **'Buffering: {value}'**
  String playerStatsBuffering(String value);

  /// No description provided for @playerStatsViewport.
  ///
  /// In en, this message translates to:
  /// **'Viewport: {size}'**
  String playerStatsViewport(String size);

  /// No description provided for @playerStatsCaptions.
  ///
  /// In en, this message translates to:
  /// **'Captions: {value}'**
  String playerStatsCaptions(String value);

  /// No description provided for @playerSpeedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get playerSpeedNormal;

  /// No description provided for @playerSpeedSlower.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get playerSpeedSlower;

  /// No description provided for @playerSpeedFaster.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get playerSpeedFaster;

  /// No description provided for @playerSpeedCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom speed'**
  String get playerSpeedCustom;

  /// No description provided for @adminViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get adminViewOnly;

  /// No description provided for @adminRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get adminRefresh;

  /// No description provided for @adminLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get adminLoading;

  /// No description provided for @adminLiveConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get adminLiveConnecting;

  /// No description provided for @adminLiveOn.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get adminLiveOn;

  /// No description provided for @adminLivePolling.
  ///
  /// In en, this message translates to:
  /// **'Updating every {seconds} s'**
  String adminLivePolling(int seconds);

  /// No description provided for @adminLiveError.
  ///
  /// In en, this message translates to:
  /// **'Refresh failed'**
  String get adminLiveError;

  /// No description provided for @adminLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get adminLoadFailedTitle;

  /// No description provided for @adminLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check the connection.'**
  String get adminLoadFailedBody;

  /// No description provided for @adminModeJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get adminModeJobs;

  /// No description provided for @adminModeLogs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get adminModeLogs;

  /// No description provided for @adminJobsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No jobs'**
  String get adminJobsEmptyTitle;

  /// No description provided for @adminJobsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Jobs started on the server appear here.'**
  String get adminJobsEmptyBody;

  /// No description provided for @adminJobsReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Start and stop jobs in Stash\'s web interface.'**
  String get adminJobsReadOnlyNote;

  /// No description provided for @adminJobStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get adminJobStatusReady;

  /// No description provided for @adminJobStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get adminJobStatusRunning;

  /// No description provided for @adminJobStatusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get adminJobStatusFinished;

  /// No description provided for @adminJobStatusStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping'**
  String get adminJobStatusStopping;

  /// No description provided for @adminJobStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get adminJobStatusCancelled;

  /// No description provided for @adminJobStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get adminJobStatusFailed;

  /// No description provided for @adminJobStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get adminJobStatusUnknown;

  /// No description provided for @adminJobPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String adminJobPercent(int percent);

  /// No description provided for @adminJobWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get adminJobWorking;

  /// No description provided for @adminJobWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to start'**
  String get adminJobWaiting;

  /// No description provided for @adminJobAddedAt.
  ///
  /// In en, this message translates to:
  /// **'Added {time}'**
  String adminJobAddedAt(String time);

  /// No description provided for @adminJobStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String adminJobStartedAt(String time);

  /// No description provided for @adminJobEndedAt.
  ///
  /// In en, this message translates to:
  /// **'Ended {time}'**
  String adminJobEndedAt(String time);

  /// No description provided for @adminJobStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminJobStatus;

  /// No description provided for @adminJobProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get adminJobProgress;

  /// No description provided for @adminJobAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get adminJobAdded;

  /// No description provided for @adminJobStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get adminJobStarted;

  /// No description provided for @adminJobEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get adminJobEnded;

  /// No description provided for @adminJobDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get adminJobDuration;

  /// No description provided for @adminJobSubTasks.
  ///
  /// In en, this message translates to:
  /// **'Current steps'**
  String get adminJobSubTasks;

  /// No description provided for @adminJobError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get adminJobError;

  /// No description provided for @adminJobRelatedLogs.
  ///
  /// In en, this message translates to:
  /// **'Log lines during this job'**
  String get adminJobRelatedLogs;

  /// No description provided for @adminJobNoRelatedLogs.
  ///
  /// In en, this message translates to:
  /// **'No log lines from this time'**
  String get adminJobNoRelatedLogs;

  /// No description provided for @adminJobSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a job to see details.'**
  String get adminJobSelectHint;

  /// No description provided for @adminBackToJobs.
  ///
  /// In en, this message translates to:
  /// **'All jobs'**
  String get adminBackToJobs;

  /// No description provided for @adminLogLevelTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get adminLogLevelTrace;

  /// No description provided for @adminLogLevelDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get adminLogLevelDebug;

  /// No description provided for @adminLogLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get adminLogLevelInfo;

  /// No description provided for @adminLogLevelProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get adminLogLevelProgress;

  /// No description provided for @adminLogLevelWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get adminLogLevelWarning;

  /// No description provided for @adminLogLevelError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get adminLogLevelError;

  /// No description provided for @adminLogLevelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get adminLogLevelUnknown;

  /// No description provided for @adminLogLevels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get adminLogLevels;

  /// No description provided for @adminLogSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Filter messages'**
  String get adminLogSearchHint;

  /// No description provided for @adminLogSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filter text'**
  String get adminLogSearchClear;

  /// No description provided for @adminLogFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow new lines'**
  String get adminLogFollow;

  /// No description provided for @adminLogPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get adminLogPause;

  /// No description provided for @adminLogResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get adminLogResume;

  /// No description provided for @adminLogResumeNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Resume, 1 new line} other{Resume, {count} new lines}}'**
  String adminLogResumeNew(int count);

  /// No description provided for @adminLogPausedNote.
  ///
  /// In en, this message translates to:
  /// **'Paused. New lines are kept.'**
  String get adminLogPausedNote;

  /// No description provided for @adminLogCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy shown lines'**
  String get adminLogCopy;

  /// No description provided for @adminLogCopied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copied 1 line} other{Copied {count} lines}}'**
  String adminLogCopied(int count);

  /// No description provided for @adminLogClear.
  ///
  /// In en, this message translates to:
  /// **'Clear view'**
  String get adminLogClear;

  /// No description provided for @adminLogEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No log lines'**
  String get adminLogEmptyTitle;

  /// No description provided for @adminLogEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New lines appear here.'**
  String get adminLogEmptyBody;

  /// No description provided for @adminLogNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No lines match'**
  String get adminLogNoMatchTitle;

  /// No description provided for @adminLogNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Change the levels or the filter text.'**
  String get adminLogNoMatchBody;

  /// No description provided for @adminLogGap.
  ///
  /// In en, this message translates to:
  /// **'Some lines may be missing here'**
  String get adminLogGap;

  /// No description provided for @adminLogCopyLine.
  ///
  /// In en, this message translates to:
  /// **'Copy line'**
  String get adminLogCopyLine;

  /// No description provided for @adminLogLineCopied.
  ///
  /// In en, this message translates to:
  /// **'Line copied'**
  String get adminLogLineCopied;

  /// No description provided for @adminLogTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get adminLogTime;

  /// No description provided for @adminLogLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get adminLogLevel;

  /// No description provided for @adminLogMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get adminLogMessage;

  /// No description provided for @adminLogSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a line to see it in full.'**
  String get adminLogSelectHint;

  /// No description provided for @adminBackToLogs.
  ///
  /// In en, this message translates to:
  /// **'All lines'**
  String get adminBackToLogs;

  /// No description provided for @adminStatsLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get adminStatsLibrary;

  /// No description provided for @adminStatsStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get adminStatsStorage;

  /// No description provided for @adminStatsWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get adminStatsWatching;

  /// No description provided for @adminStatScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get adminStatScenes;

  /// No description provided for @adminStatImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get adminStatImages;

  /// No description provided for @adminStatGalleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get adminStatGalleries;

  /// No description provided for @adminStatPerformers.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get adminStatPerformers;

  /// No description provided for @adminStatStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get adminStatStudios;

  /// No description provided for @adminStatGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get adminStatGroups;

  /// No description provided for @adminStatTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get adminStatTags;

  /// No description provided for @adminStatScenesSize.
  ///
  /// In en, this message translates to:
  /// **'Scene files'**
  String get adminStatScenesSize;

  /// No description provided for @adminStatImagesSize.
  ///
  /// In en, this message translates to:
  /// **'Image files'**
  String get adminStatImagesSize;

  /// No description provided for @adminStatTotalSize.
  ///
  /// In en, this message translates to:
  /// **'Total size'**
  String get adminStatTotalSize;

  /// No description provided for @adminStatScenesDuration.
  ///
  /// In en, this message translates to:
  /// **'Total scene length'**
  String get adminStatScenesDuration;

  /// No description provided for @adminStatPlays.
  ///
  /// In en, this message translates to:
  /// **'Plays'**
  String get adminStatPlays;

  /// No description provided for @adminStatScenesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Scenes played'**
  String get adminStatScenesPlayed;

  /// No description provided for @adminStatPlayTime.
  ///
  /// In en, this message translates to:
  /// **'Time watched'**
  String get adminStatPlayTime;

  /// No description provided for @adminStatOCount.
  ///
  /// In en, this message translates to:
  /// **'O-count'**
  String get adminStatOCount;

  /// No description provided for @adminDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{days} d {hours} h'**
  String adminDurationDays(int days, int hours);

  /// No description provided for @adminDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String adminDurationHours(int hours, int minutes);

  /// No description provided for @adminDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min {seconds} s'**
  String adminDurationMinutes(int minutes, int seconds);

  /// No description provided for @adminDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String adminDurationSeconds(int seconds);

  /// No description provided for @adminAboutApp.
  ///
  /// In en, this message translates to:
  /// **'This app'**
  String get adminAboutApp;

  /// No description provided for @adminAboutServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get adminAboutServer;

  /// No description provided for @adminAboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get adminAboutLicenses;

  /// No description provided for @adminAboutName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get adminAboutName;

  /// No description provided for @adminAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get adminAboutVersion;

  /// No description provided for @adminAboutBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get adminAboutBuild;

  /// No description provided for @adminAboutCommit.
  ///
  /// In en, this message translates to:
  /// **'Commit'**
  String get adminAboutCommit;

  /// No description provided for @adminAboutNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get adminAboutNotRecorded;

  /// No description provided for @adminAboutStashVersion.
  ///
  /// In en, this message translates to:
  /// **'Stash version'**
  String get adminAboutStashVersion;

  /// No description provided for @adminAboutStashHash.
  ///
  /// In en, this message translates to:
  /// **'Build hash'**
  String get adminAboutStashHash;

  /// No description provided for @adminAboutStashBuildTime.
  ///
  /// In en, this message translates to:
  /// **'Build time'**
  String get adminAboutStashBuildTime;

  /// No description provided for @adminAboutOs.
  ///
  /// In en, this message translates to:
  /// **'Operating system'**
  String get adminAboutOs;

  /// No description provided for @adminAboutDbSchema.
  ///
  /// In en, this message translates to:
  /// **'Database schema'**
  String get adminAboutDbSchema;

  /// No description provided for @adminAboutSupported.
  ///
  /// In en, this message translates to:
  /// **'Supported server version'**
  String get adminAboutSupported;

  /// No description provided for @adminAboutServerFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load server details'**
  String get adminAboutServerFailed;

  /// No description provided for @adminAboutLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest Stash release'**
  String get adminAboutLatest;

  /// No description provided for @adminAboutLatestHint.
  ///
  /// In en, this message translates to:
  /// **'Checked online by the server'**
  String get adminAboutLatestHint;

  /// No description provided for @adminAboutCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get adminAboutCheck;

  /// No description provided for @adminAboutChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get adminAboutChecking;

  /// No description provided for @adminAboutUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date ({version})'**
  String adminAboutUpToDate(String version);

  /// No description provided for @adminAboutNewer.
  ///
  /// In en, this message translates to:
  /// **'Newer release: {version}, {date}'**
  String adminAboutNewer(String version, String date);

  /// No description provided for @adminAboutCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check. Try again later.'**
  String get adminAboutCheckFailed;

  /// No description provided for @adminAboutOpenLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get adminAboutOpenLicenses;

  /// No description provided for @adminAboutOpenLicensesDesc.
  ///
  /// In en, this message translates to:
  /// **'Packages used by this app'**
  String get adminAboutOpenLicensesDesc;

  /// No description provided for @adminChangelogVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String adminChangelogVersion(String version);

  /// No description provided for @adminChangelogInDevelopment.
  ///
  /// In en, this message translates to:
  /// **'In development'**
  String get adminChangelogInDevelopment;

  /// No description provided for @adminChangelog110PlayAll.
  ///
  /// In en, this message translates to:
  /// **'Play all: play any list of videos from the top, or start at one with “Play from here”'**
  String get adminChangelog110PlayAll;

  /// No description provided for @adminChangelog110Slideshow.
  ///
  /// In en, this message translates to:
  /// **'Slideshow button on image lists and gallery pages'**
  String get adminChangelog110Slideshow;

  /// No description provided for @adminChangelog110ReelsControls.
  ///
  /// In en, this message translates to:
  /// **'Reels controls hide while you watch. Tap to bring them back, or turn this off in Settings'**
  String get adminChangelog110ReelsControls;

  /// No description provided for @adminChangelog110ReelsReload.
  ///
  /// In en, this message translates to:
  /// **'Reels loads again after you sign in again or switch servers'**
  String get adminChangelog110ReelsReload;

  /// No description provided for @adminChangelog110Background.
  ///
  /// In en, this message translates to:
  /// **'Videos pause when you leave the app, and you come back to where you were'**
  String get adminChangelog110Background;

  /// No description provided for @adminChangelog110HomeChips.
  ///
  /// In en, this message translates to:
  /// **'Home loads its chips ahead, so they open faster'**
  String get adminChangelog110HomeChips;

  /// No description provided for @adminChangelog110Stash032.
  ///
  /// In en, this message translates to:
  /// **'If Stash blocks an address or proxy, the app names the setting'**
  String get adminChangelog110Stash032;

  /// No description provided for @adminChangelog101Servers.
  ///
  /// In en, this message translates to:
  /// **'Newer Stash servers are accepted'**
  String get adminChangelog101Servers;

  /// No description provided for @adminChangelog101OlderServers.
  ///
  /// In en, this message translates to:
  /// **'A server older than v0.30.0 now connects, with a notice you can dismiss'**
  String get adminChangelog101OlderServers;

  /// No description provided for @adminChangelog100Connect.
  ///
  /// In en, this message translates to:
  /// **'Connect to your Stash server: one-time setup, sign-in and a server chooser'**
  String get adminChangelog100Connect;

  /// No description provided for @adminChangelog100Home.
  ///
  /// In en, this message translates to:
  /// **'Home rows from the server\'s front page and search across all eight kinds'**
  String get adminChangelog100Home;

  /// No description provided for @adminChangelog100Browse.
  ///
  /// In en, this message translates to:
  /// **'Browse scenes, galleries, images, performers, studios, tags, groups and markers with filters, sorting and saved filters'**
  String get adminChangelog100Browse;

  /// No description provided for @adminChangelog100Player.
  ///
  /// In en, this message translates to:
  /// **'Scene player with marker chapters, zoom, speed, captions and continuous playback'**
  String get adminChangelog100Player;

  /// No description provided for @adminChangelog100Gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery and image viewer with swiping, zoom and slideshow'**
  String get adminChangelog100Gallery;

  /// No description provided for @adminChangelog100Feed.
  ///
  /// In en, this message translates to:
  /// **'Feed built from a local index per server, and Reels with vertical swiping'**
  String get adminChangelog100Feed;

  /// No description provided for @adminChangelog100Edit.
  ///
  /// In en, this message translates to:
  /// **'Edit and delete for scenes, galleries, images, performers, studios, tags, groups and markers'**
  String get adminChangelog100Edit;

  /// No description provided for @adminChangelog100Create.
  ///
  /// In en, this message translates to:
  /// **'Create for performers, studios, tags, groups, galleries and markers'**
  String get adminChangelog100Create;

  /// No description provided for @adminChangelog100Settings.
  ///
  /// In en, this message translates to:
  /// **'Server settings, running and stopping server tasks, a view-only server log, statistics and About'**
  String get adminChangelog100Settings;

  /// No description provided for @adminChangelog100Offline.
  ///
  /// In en, this message translates to:
  /// **'When the server is unreachable, loaded content stays on screen and reloads quietly when it answers'**
  String get adminChangelog100Offline;

  /// No description provided for @browseMenuSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get browseMenuSelect;

  /// No description provided for @browseSelectionClose.
  ///
  /// In en, this message translates to:
  /// **'Leave selection'**
  String get browseSelectionClose;

  /// No description provided for @browseSelectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None selected} =1{1 selected} other{{shown} selected}}'**
  String browseSelectionCount(int count, String shown);

  /// No description provided for @browseSelectionMore.
  ///
  /// In en, this message translates to:
  /// **'Selection options'**
  String get browseSelectionMore;

  /// No description provided for @browseSelectionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit selected'**
  String get browseSelectionEdit;

  /// No description provided for @browseSelectionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get browseSelectionDelete;

  /// No description provided for @browseSelectLoaded.
  ///
  /// In en, this message translates to:
  /// **'Select all loaded ({shown})'**
  String browseSelectLoaded(String shown);

  /// No description provided for @browseSelectMatching.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Select the 1 match} other{Select all {shown} matching}}'**
  String browseSelectMatching(int count, String shown);

  /// No description provided for @browseSelectMatchingUnknown.
  ///
  /// In en, this message translates to:
  /// **'Select all matching'**
  String get browseSelectMatchingUnknown;

  /// No description provided for @browseSelectInvert.
  ///
  /// In en, this message translates to:
  /// **'Invert loaded'**
  String get browseSelectInvert;

  /// No description provided for @browseSelectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get browseSelectNone;

  /// No description provided for @browseSelectingAll.
  ///
  /// In en, this message translates to:
  /// **'Selecting all matching'**
  String get browseSelectingAll;

  /// No description provided for @browseSelectTooMany.
  ///
  /// In en, this message translates to:
  /// **'{shown} items match. Narrow to {max} or fewer to select all.'**
  String browseSelectTooMany(String shown, String max);

  /// No description provided for @browseSelectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t select all'**
  String get browseSelectFailed;

  /// No description provided for @editCountItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{shown} {one}} other{{shown} {many}}}'**
  String editCountItems(int count, String shown, String one, String many);

  /// No description provided for @editBulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {items}'**
  String editBulkTitle(String items);

  /// No description provided for @editBulkModeLeave.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get editBulkModeLeave;

  /// No description provided for @editBulkModeSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get editBulkModeSet;

  /// No description provided for @editBulkModeClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get editBulkModeClear;

  /// No description provided for @editBulkModeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get editBulkModeAdd;

  /// No description provided for @editBulkModeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get editBulkModeRemove;

  /// No description provided for @editBulkNoChanges.
  ///
  /// In en, this message translates to:
  /// **'Change at least one field'**
  String get editBulkNoChanges;

  /// No description provided for @editBulkChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field changes} other{{count} fields change}}'**
  String editBulkChanges(int count);

  /// No description provided for @editBulkUndoAvailable.
  ///
  /// In en, this message translates to:
  /// **'Undo available'**
  String get editBulkUndoAvailable;

  /// No description provided for @editBulkNoUndo.
  ///
  /// In en, this message translates to:
  /// **'No undo for more than {limit} items'**
  String editBulkNoUndo(String limit);

  /// No description provided for @editBulkApply.
  ///
  /// In en, this message translates to:
  /// **'Apply to {items}'**
  String editBulkApply(String items);

  /// No description provided for @editBulkApplying.
  ///
  /// In en, this message translates to:
  /// **'Applying changes'**
  String get editBulkApplying;

  /// No description provided for @editBulkPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get editBulkPickOne;

  /// No description provided for @editBulkUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {items}'**
  String editBulkUpdated(String items);

  /// No description provided for @editBulkUpdatedNoUndo.
  ///
  /// In en, this message translates to:
  /// **'Updated {items}. No undo over {limit} items.'**
  String editBulkUpdatedNoUndo(String items, String limit);

  /// No description provided for @editBulkUpdatedUndoUnread.
  ///
  /// In en, this message translates to:
  /// **'Updated {items}. Undo unavailable.'**
  String editBulkUpdatedUndoUnread(String items);

  /// No description provided for @editBulkUndone.
  ///
  /// In en, this message translates to:
  /// **'Restored {items}'**
  String editBulkUndone(String items);

  /// No description provided for @editBulkUndoPartial.
  ///
  /// In en, this message translates to:
  /// **'Restored {done} of {total}'**
  String editBulkUndoPartial(String done, String total);

  /// No description provided for @editBulkPartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Some items failed'**
  String get editBulkPartialTitle;

  /// No description provided for @editBulkPartialUpdated.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} updated.'**
  String editBulkPartialUpdated(String done, String total);

  /// No description provided for @editBulkPartialDeleted.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} deleted.'**
  String editBulkPartialDeleted(String done, String total);

  /// No description provided for @editBulkReasonLine.
  ///
  /// In en, this message translates to:
  /// **'{items}: {reason}'**
  String editBulkReasonLine(String items, String reason);

  /// No description provided for @editBulkReasonMissing.
  ///
  /// In en, this message translates to:
  /// **'no longer exists'**
  String get editBulkReasonMissing;

  /// Reason after "Couldn't save:" and similar; lower case, no period
  ///
  /// In en, this message translates to:
  /// **'the server took too long'**
  String get failureReasonTimeout;

  /// No description provided for @failureReasonDenied.
  ///
  /// In en, this message translates to:
  /// **'access denied'**
  String get failureReasonDenied;

  /// No description provided for @failureReasonChanged.
  ///
  /// In en, this message translates to:
  /// **'changed on the server, reload and retry'**
  String get failureReasonChanged;

  /// No description provided for @failureReasonGeneric.
  ///
  /// In en, this message translates to:
  /// **'something went wrong'**
  String get failureReasonGeneric;

  /// No description provided for @editBulkRetryFailed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed'**
  String get editBulkRetryFailed;

  /// No description provided for @editBulkDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {items}?'**
  String editBulkDeleteTitle(String items);

  /// No description provided for @editBulkDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{items} will be deleted. This can\'t be undone.'**
  String editBulkDeleteBody(String items);

  /// No description provided for @editBulkDeleteTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type the number to confirm'**
  String get editBulkDeleteTypeLabel;

  /// No description provided for @editBulkDeleteTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type {count} to delete them all'**
  String editBulkDeleteTypeHint(String count);

  /// No description provided for @editBulkDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {items}'**
  String editBulkDeleted(String items);

  /// No description provided for @galleryAddImages.
  ///
  /// In en, this message translates to:
  /// **'Add images'**
  String get galleryAddImages;

  /// No description provided for @galleryImagesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image added} other{{shown} images added}}'**
  String galleryImagesAdded(int count, String shown);

  /// No description provided for @galleryRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove from gallery'**
  String get galleryRemoveImage;

  /// No description provided for @galleryImageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from gallery'**
  String get galleryImageRemoved;

  /// No description provided for @galleryImageRestored.
  ///
  /// In en, this message translates to:
  /// **'Added back'**
  String get galleryImageRestored;

  /// No description provided for @gallerySetCover.
  ///
  /// In en, this message translates to:
  /// **'Set as cover'**
  String get gallerySetCover;

  /// No description provided for @galleryCoverSet.
  ///
  /// In en, this message translates to:
  /// **'Cover set'**
  String get galleryCoverSet;

  /// No description provided for @galleryResetCover.
  ///
  /// In en, this message translates to:
  /// **'Reset cover'**
  String get galleryResetCover;

  /// No description provided for @galleryCoverReset.
  ///
  /// In en, this message translates to:
  /// **'Cover reset'**
  String get galleryCoverReset;

  /// No description provided for @galleryCoverRestored.
  ///
  /// In en, this message translates to:
  /// **'Cover restored'**
  String get galleryCoverRestored;

  /// No description provided for @galleryImagesAddUndone.
  ///
  /// In en, this message translates to:
  /// **'Images removed'**
  String get galleryImagesAddUndone;

  /// No description provided for @galleryAddChapter.
  ///
  /// In en, this message translates to:
  /// **'Add chapter'**
  String get galleryAddChapter;

  /// No description provided for @galleryAddChapterHere.
  ///
  /// In en, this message translates to:
  /// **'Add chapter here'**
  String get galleryAddChapterHere;

  /// No description provided for @galleryEditChapter.
  ///
  /// In en, this message translates to:
  /// **'Edit chapter'**
  String get galleryEditChapter;

  /// No description provided for @galleryDeleteChapter.
  ///
  /// In en, this message translates to:
  /// **'Delete chapter'**
  String get galleryDeleteChapter;

  /// No description provided for @galleryChapterMenu.
  ///
  /// In en, this message translates to:
  /// **'Options for chapter {title}'**
  String galleryChapterMenu(String title);

  /// No description provided for @galleryChapterTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get galleryChapterTitleLabel;

  /// No description provided for @galleryChapterImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Starts at image'**
  String get galleryChapterImageLabel;

  /// No description provided for @galleryChapterImageRange.
  ///
  /// In en, this message translates to:
  /// **'1 to {max}'**
  String galleryChapterImageRange(String max);

  /// No description provided for @galleryChapterSaved.
  ///
  /// In en, this message translates to:
  /// **'Chapter saved'**
  String get galleryChapterSaved;

  /// No description provided for @galleryChapterDeleted.
  ///
  /// In en, this message translates to:
  /// **'Chapter deleted'**
  String get galleryChapterDeleted;

  /// No description provided for @galleryChapterRestored.
  ///
  /// In en, this message translates to:
  /// **'Chapter restored'**
  String get galleryChapterRestored;

  /// No description provided for @galleryChapterDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete chapter?'**
  String get galleryChapterDeleteTitle;

  /// No description provided for @galleryChapterDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be deleted. Images stay in the gallery.'**
  String galleryChapterDeleteBody(String title);

  /// No description provided for @groupReorderScenes.
  ///
  /// In en, this message translates to:
  /// **'Reorder scenes'**
  String get groupReorderScenes;

  /// No description provided for @groupReorderSubGroups.
  ///
  /// In en, this message translates to:
  /// **'Reorder sub-groups'**
  String get groupReorderSubGroups;

  /// No description provided for @groupOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Order saved'**
  String get groupOrderSaved;

  /// No description provided for @groupOrderRestored.
  ///
  /// In en, this message translates to:
  /// **'Order restored'**
  String get groupOrderRestored;

  /// No description provided for @groupOrderNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to reorder'**
  String get groupOrderNothing;

  /// No description provided for @groupOrderTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many to reorder here (max {max}).'**
  String groupOrderTooMany(String max);

  /// No description provided for @groupOrderDrag.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get groupOrderDrag;

  /// No description provided for @groupOrderMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move {title} up'**
  String groupOrderMoveUp(String title);

  /// No description provided for @groupOrderMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move {title} down'**
  String groupOrderMoveDown(String title);

  /// No description provided for @entityImageMenu.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get entityImageMenu;

  /// No description provided for @entityImagesMenu.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get entityImagesMenu;

  /// No description provided for @entityImageChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get entityImageChoose;

  /// No description provided for @entityImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get entityImageRemove;

  /// No description provided for @entityImageChooseFront.
  ///
  /// In en, this message translates to:
  /// **'Choose front image'**
  String get entityImageChooseFront;

  /// No description provided for @entityImageRemoveFront.
  ///
  /// In en, this message translates to:
  /// **'Remove front image'**
  String get entityImageRemoveFront;

  /// No description provided for @entityImageChooseBack.
  ///
  /// In en, this message translates to:
  /// **'Choose back image'**
  String get entityImageChooseBack;

  /// No description provided for @entityImageRemoveBack.
  ///
  /// In en, this message translates to:
  /// **'Remove back image'**
  String get entityImageRemoveBack;

  /// No description provided for @entityImageUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading image'**
  String get entityImageUploading;

  /// No description provided for @entityImageSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved'**
  String get entityImageSaved;

  /// No description provided for @entityImageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Image removed'**
  String get entityImageRemoved;

  /// No description provided for @entityImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image too large'**
  String get entityImageTooLarge;

  /// No description provided for @entityImageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that image'**
  String get entityImageUnreadable;

  /// No description provided for @entityImageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo picker unavailable'**
  String get entityImageUnavailable;

  /// No description provided for @entityImageRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove image?'**
  String get entityImageRemoveTitle;

  /// No description provided for @entityImageRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get entityImageRemoveBody;

  /// No description provided for @entityImageRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get entityImageRemoveConfirm;

  /// No description provided for @serverSetupWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up Stash'**
  String get serverSetupWelcomeTitle;

  /// No description provided for @serverSetupWelcomeHelp.
  ///
  /// In en, this message translates to:
  /// **'This server isn\'t set up yet. These are the same steps as Stash\'s own setup.'**
  String get serverSetupWelcomeHelp;

  /// No description provided for @serverSetupConfigQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where to keep the settings file?'**
  String get serverSetupConfigQuestion;

  /// No description provided for @serverSetupConfigHome.
  ///
  /// In en, this message translates to:
  /// **'In the Stash folder of the server\'s user'**
  String get serverSetupConfigHome;

  /// No description provided for @serverSetupConfigWorking.
  ///
  /// In en, this message translates to:
  /// **'In the folder the server runs from'**
  String get serverSetupConfigWorking;

  /// No description provided for @serverSetupConfigWorkingMac.
  ///
  /// In en, this message translates to:
  /// **'Not available on macOS'**
  String get serverSetupConfigWorkingMac;

  /// No description provided for @serverSetupConfigFixed.
  ///
  /// In en, this message translates to:
  /// **'The server uses this settings file:'**
  String get serverSetupConfigFixed;

  /// No description provided for @serverSetupLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Where is your library?'**
  String get serverSetupLibraryTitle;

  /// No description provided for @serverSetupLibraryHelp.
  ///
  /// In en, this message translates to:
  /// **'Add the server folders with your videos and images.'**
  String get serverSetupLibraryHelp;

  /// No description provided for @serverSetupNoFolders.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get serverSetupNoFolders;

  /// No description provided for @serverSetupAddFolder.
  ///
  /// In en, this message translates to:
  /// **'Add folder'**
  String get serverSetupAddFolder;

  /// No description provided for @serverSetupRemoveFolder.
  ///
  /// In en, this message translates to:
  /// **'Remove folder'**
  String get serverSetupRemoveFolder;

  /// No description provided for @serverSetupFolderVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get serverSetupFolderVideos;

  /// No description provided for @serverSetupFolderImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get serverSetupFolderImages;

  /// No description provided for @serverSetupFolderDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{path} is already in the list.'**
  String serverSetupFolderDuplicate(String path);

  /// No description provided for @serverSetupFolderVideosOnly.
  ///
  /// In en, this message translates to:
  /// **'{path} (videos only)'**
  String serverSetupFolderVideosOnly(String path);

  /// No description provided for @serverSetupFolderImagesOnly.
  ///
  /// In en, this message translates to:
  /// **'{path} (images only)'**
  String serverSetupFolderImagesOnly(String path);

  /// No description provided for @serverSetupFolderNothing.
  ///
  /// In en, this message translates to:
  /// **'{path} (nothing scanned)'**
  String serverSetupFolderNothing(String path);

  /// No description provided for @serverSetupSfwLabel.
  ///
  /// In en, this message translates to:
  /// **'Safe-for-work mode'**
  String get serverSetupSfwLabel;

  /// No description provided for @serverSetupSfwHelp.
  ///
  /// In en, this message translates to:
  /// **'Hide adult features'**
  String get serverSetupSfwHelp;

  /// No description provided for @serverSetupEmptyLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue without a library?'**
  String get serverSetupEmptyLibraryTitle;

  /// No description provided for @serverSetupEmptyLibraryBody.
  ///
  /// In en, this message translates to:
  /// **'Stash finds nothing until you add folders. You can add them later.'**
  String get serverSetupEmptyLibraryBody;

  /// No description provided for @serverSetupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get serverSetupContinue;

  /// No description provided for @serverSetupStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to keep files?'**
  String get serverSetupStorageTitle;

  /// No description provided for @serverSetupStorageHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the default.'**
  String get serverSetupStorageHelp;

  /// No description provided for @serverSetupDatabaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Database file'**
  String get serverSetupDatabaseLabel;

  /// No description provided for @serverSetupGeneratedLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated files (previews, thumbnails)'**
  String get serverSetupGeneratedLabel;

  /// No description provided for @serverSetupCacheLabel.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get serverSetupCacheLabel;

  /// No description provided for @serverSetupBlobsLabel.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get serverSetupBlobsLabel;

  /// No description provided for @serverSetupDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Empty uses {path}'**
  String serverSetupDefaultHint(String path);

  /// No description provided for @serverSetupFixedByServer.
  ///
  /// In en, this message translates to:
  /// **'Set by the server'**
  String get serverSetupFixedByServer;

  /// No description provided for @serverSetupBlobsInDatabase.
  ///
  /// In en, this message translates to:
  /// **'Store images in the database'**
  String get serverSetupBlobsInDatabase;

  /// No description provided for @serverSetupBlobsInDatabaseHelp.
  ///
  /// In en, this message translates to:
  /// **'Easier to back up, but makes the database larger.'**
  String get serverSetupBlobsInDatabaseHelp;

  /// No description provided for @serverSetupBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse folders'**
  String get serverSetupBrowse;

  /// No description provided for @serverSetupSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to set up'**
  String get serverSetupSummaryTitle;

  /// No description provided for @serverSetupSummaryHelp.
  ///
  /// In en, this message translates to:
  /// **'Stash creates these when you continue.'**
  String get serverSetupSummaryHelp;

  /// No description provided for @serverSetupSummaryConfig.
  ///
  /// In en, this message translates to:
  /// **'Settings file'**
  String get serverSetupSummaryConfig;

  /// No description provided for @serverSetupSummaryLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library folders'**
  String get serverSetupSummaryLibrary;

  /// No description provided for @serverSetupSummaryNoFolders.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get serverSetupSummaryNoFolders;

  /// No description provided for @serverSetupSummaryBlobsInDatabase.
  ///
  /// In en, this message translates to:
  /// **'In the database'**
  String get serverSetupSummaryBlobsInDatabase;

  /// No description provided for @serverSetupSummaryOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get serverSetupSummaryOn;

  /// No description provided for @serverSetupRun.
  ///
  /// In en, this message translates to:
  /// **'Set up server'**
  String get serverSetupRun;

  /// No description provided for @serverSetupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up this server?'**
  String get serverSetupConfirmTitle;

  /// No description provided for @serverSetupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Stash creates its settings file and database. This can\'t be undone.'**
  String get serverSetupConfirmBody;

  /// No description provided for @serverSetupRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'Setting up'**
  String get serverSetupRunningTitle;

  /// No description provided for @serverSetupRunningHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open. This can take a minute.'**
  String get serverSetupRunningHelp;

  /// No description provided for @serverSetupReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Server ready'**
  String get serverSetupReadyTitle;

  /// No description provided for @serverSetupReadyHelp.
  ///
  /// In en, this message translates to:
  /// **'Run a library scan in Stash to find your videos.'**
  String get serverSetupReadyHelp;

  /// No description provided for @serverSetupFFmpegMissing.
  ///
  /// In en, this message translates to:
  /// **'The server needs FFmpeg to play and preview videos.'**
  String get serverSetupFFmpegMissing;

  /// No description provided for @serverSetupFFmpegDownload.
  ///
  /// In en, this message translates to:
  /// **'Download FFmpeg to the server'**
  String get serverSetupFFmpegDownload;

  /// No description provided for @serverSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Setup failed: {reason}'**
  String serverSetupFailed(String reason);

  /// No description provided for @serverSetupOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server, so nothing changed. Check it\'s running and try again.'**
  String get serverSetupOffline;

  /// No description provided for @serverSetupFFmpegFailed.
  ///
  /// In en, this message translates to:
  /// **'FFmpeg download failed. Try again, or continue without it.'**
  String get serverSetupFFmpegFailed;

  /// No description provided for @serverSetupPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get serverSetupPickerTitle;

  /// No description provided for @serverSetupPickerPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get serverSetupPickerPathLabel;

  /// No description provided for @serverSetupPickerGo.
  ///
  /// In en, this message translates to:
  /// **'Open this folder'**
  String get serverSetupPickerGo;

  /// No description provided for @serverSetupPickerUp.
  ///
  /// In en, this message translates to:
  /// **'Up one level'**
  String get serverSetupPickerUp;

  /// No description provided for @serverSetupPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No folders here'**
  String get serverSetupPickerEmpty;

  /// No description provided for @serverSetupPickerUse.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get serverSetupPickerUse;

  /// No description provided for @serverSetupPickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this folder. {reason}'**
  String serverSetupPickerFailed(String reason);

  /// No description provided for @serverMigrateTitle.
  ///
  /// In en, this message translates to:
  /// **'Database update needed'**
  String get serverMigrateTitle;

  /// No description provided for @serverMigrateHelp.
  ///
  /// In en, this message translates to:
  /// **'Stash must update the database (version {databaseSchema} to {appSchema}) before use.'**
  String serverMigrateHelp(String databaseSchema, String appSchema);

  /// No description provided for @serverMigrateIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. A backup lets you roll back.'**
  String get serverMigrateIrreversible;

  /// No description provided for @serverMigrateBackupLabel.
  ///
  /// In en, this message translates to:
  /// **'Back up the database first'**
  String get serverMigrateBackupLabel;

  /// No description provided for @serverMigrateBackupPath.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get serverMigrateBackupPath;

  /// No description provided for @serverMigrateBackupHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved next to the database on the server.'**
  String get serverMigrateBackupHelp;

  /// No description provided for @serverMigrateRun.
  ///
  /// In en, this message translates to:
  /// **'Update database'**
  String get serverMigrateRun;

  /// No description provided for @serverMigrateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Update the database?'**
  String get serverMigrateConfirmTitle;

  /// No description provided for @serverMigrateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open until it finishes.'**
  String get serverMigrateConfirmBody;

  /// No description provided for @serverMigrateConfirmNoBackup.
  ///
  /// In en, this message translates to:
  /// **'No backup. If it fails, the library can\'t be restored.'**
  String get serverMigrateConfirmNoBackup;

  /// No description provided for @serverMigratingTitle.
  ///
  /// In en, this message translates to:
  /// **'Updating database'**
  String get serverMigratingTitle;

  /// No description provided for @serverMigratingHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open. This can take a few minutes.'**
  String get serverMigratingHelp;

  /// No description provided for @serverMigrateProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done'**
  String serverMigrateProgress(int percent);

  /// No description provided for @serverMigrateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed: {reason}'**
  String serverMigrateFailed(String reason);

  /// No description provided for @serverMigrateFailedUnknown.
  ///
  /// In en, this message translates to:
  /// **'Update didn\'t finish. Check the server log and try again.'**
  String get serverMigrateFailedUnknown;

  /// No description provided for @feedUnlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get feedUnlike;

  /// No description provided for @forYouLabel.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get forYouLabel;

  /// No description provided for @forYouSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'For you settings'**
  String get forYouSettingsTitle;

  /// No description provided for @forYouSettingsShortcut.
  ///
  /// In en, this message translates to:
  /// **'For you settings'**
  String get forYouSettingsShortcut;

  /// No description provided for @forYouSettingsShortcutDesc.
  ///
  /// In en, this message translates to:
  /// **'Shared with Home and Reels'**
  String get forYouSettingsShortcutDesc;

  /// No description provided for @forYouSettingsHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden cards'**
  String get forYouSettingsHidden;

  /// No description provided for @forYouNoHidden.
  ///
  /// In en, this message translates to:
  /// **'No hidden cards'**
  String get forYouNoHidden;

  /// No description provided for @forYouResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sliders, mixes and learned picks reset on this server. Likes, mehs and hidden cards stay.'**
  String get forYouResetConfirm;

  /// No description provided for @forYouResetDone.
  ///
  /// In en, this message translates to:
  /// **'For you preferences reset'**
  String get forYouResetDone;

  /// No description provided for @homeChipsLabel.
  ///
  /// In en, this message translates to:
  /// **'Home sections'**
  String get homeChipsLabel;

  /// No description provided for @homeChipSelected.
  ///
  /// In en, this message translates to:
  /// **'{chip}, selected'**
  String homeChipSelected(String chip);

  /// No description provided for @homeForYouEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to suggest yet'**
  String get homeForYouEmptyTitle;

  /// No description provided for @homeForYouEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Watch and like scenes to get suggestions.'**
  String get homeForYouEmptyBody;

  /// No description provided for @homeForYouErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load For you'**
  String get homeForYouErrorTitle;

  /// D195 first-load line under the Home header while the first library copy reads videos: items done of the server's total, both already grouped for the locale; count is the total.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{done} of {total} video} other{{done} of {total} videos}}'**
  String homeFirstLoadVideos(int count, String done, String total);

  /// D195 first-load line, second pass (galleries): items done of the server's total, both already grouped for the locale; count is the total.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{done} of {total} gallery} other{{done} of {total} galleries}}'**
  String homeFirstLoadGalleries(int count, String done, String total);

  /// D195 Q4 B: the first-load line for about 5 seconds when the first library copy finishes; never shown again for that server.
  ///
  /// In en, this message translates to:
  /// **'Library ready. For you is now personalized.'**
  String get homeFirstLoadReady;

  /// D195 Q3 A: label at the top of Home's For you while the first library copy runs (its picks are a plain pick from the server).
  ///
  /// In en, this message translates to:
  /// **'Not personalized yet'**
  String get homeForYouNotPersonalized;

  /// No description provided for @homeRowEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {row}'**
  String homeRowEmptyTitle(String row);

  /// No description provided for @homeRowEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No matches right now.'**
  String get homeRowEmptyBody;

  /// No description provided for @homeLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more'**
  String get homeLoadingMore;

  /// No description provided for @homeMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more'**
  String get homeMoreFailed;

  /// No description provided for @homeRefreshed.
  ///
  /// In en, this message translates to:
  /// **'For you refreshed'**
  String get homeRefreshed;

  /// Sort pill label when the server refused the chosen sort and uses its own order.
  ///
  /// In en, this message translates to:
  /// **'Default order'**
  String get browseSortServerDefault;

  /// No description provided for @browseMenuSortAscending.
  ///
  /// In en, this message translates to:
  /// **'Sort ascending'**
  String get browseMenuSortAscending;

  /// No description provided for @browseMenuSortDescending.
  ///
  /// In en, this message translates to:
  /// **'Sort descending'**
  String get browseMenuSortDescending;

  /// No description provided for @shellMigrationBanner.
  ///
  /// In en, this message translates to:
  /// **'Server database needs an update'**
  String get shellMigrationBanner;

  /// No description provided for @shellMigrationAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get shellMigrationAction;

  /// No description provided for @browseViewWall.
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get browseViewWall;

  /// No description provided for @browseWallPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Long press to play a silent preview'**
  String get browseWallPreviewHint;

  /// No description provided for @browseMenuFolders.
  ///
  /// In en, this message translates to:
  /// **'Browse by folder'**
  String get browseMenuFolders;

  /// No description provided for @browseFoldersTitle.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get browseFoldersTitle;

  /// No description provided for @browseFoldersClose.
  ///
  /// In en, this message translates to:
  /// **'Close folders'**
  String get browseFoldersClose;

  /// No description provided for @browseFoldersAll.
  ///
  /// In en, this message translates to:
  /// **'All folders'**
  String get browseFoldersAll;

  /// No description provided for @browseFoldersPath.
  ///
  /// In en, this message translates to:
  /// **'Folder path'**
  String get browseFoldersPath;

  /// No description provided for @browseFoldersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No folders inside this one'**
  String get browseFoldersEmpty;

  /// No description provided for @browseFoldersError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load folders'**
  String get browseFoldersError;

  /// No description provided for @browseFoldersLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more folders'**
  String get browseFoldersLoadMore;

  /// No description provided for @browseFolderRowSemantic.
  ///
  /// In en, this message translates to:
  /// **'{name}, {count}'**
  String browseFolderRowSemantic(String name, String count);

  /// No description provided for @browseFolderChip.
  ///
  /// In en, this message translates to:
  /// **'Folder: {name}'**
  String browseFolderChip(String name);

  /// No description provided for @scrapeAction.
  ///
  /// In en, this message translates to:
  /// **'Scrape'**
  String get scrapeAction;

  /// No description provided for @scrapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scrape {kind}'**
  String scrapeTitle(String kind);

  /// No description provided for @scrapeWorking.
  ///
  /// In en, this message translates to:
  /// **'Scraping…'**
  String get scrapeWorking;

  /// No description provided for @scrapeSourcesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the scrapers'**
  String get scrapeSourcesFailed;

  /// No description provided for @scrapeNoSources.
  ///
  /// In en, this message translates to:
  /// **'No scrapers for {kinds}'**
  String scrapeNoSources(String kinds);

  /// No description provided for @scrapeNoSourcesBody.
  ///
  /// In en, this message translates to:
  /// **'Add scrapers or a stash-box in Stash\'s settings.'**
  String get scrapeNoSourcesBody;

  /// No description provided for @scrapeStashBoxSection.
  ///
  /// In en, this message translates to:
  /// **'Stash-box'**
  String get scrapeStashBoxSection;

  /// No description provided for @scrapeStashBoxNote.
  ///
  /// In en, this message translates to:
  /// **'Look this {kind} up on a stash-box. Matches only fill the editor.'**
  String scrapeStashBoxNote(String kind);

  /// No description provided for @scrapeScrapersSection.
  ///
  /// In en, this message translates to:
  /// **'Scrapers'**
  String get scrapeScrapersSection;

  /// No description provided for @scrapeUrlSection.
  ///
  /// In en, this message translates to:
  /// **'From a link'**
  String get scrapeUrlSection;

  /// No description provided for @scrapeUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Page link'**
  String get scrapeUrlLabel;

  /// No description provided for @scrapeUrlGo.
  ///
  /// In en, this message translates to:
  /// **'Scrape link'**
  String get scrapeUrlGo;

  /// No description provided for @scrapeFingerprints.
  ///
  /// In en, this message translates to:
  /// **'Match fingerprints on {source}'**
  String scrapeFingerprints(String source);

  /// No description provided for @scrapeFingerprintsNote.
  ///
  /// In en, this message translates to:
  /// **'Uses the file fingerprints'**
  String get scrapeFingerprintsNote;

  /// No description provided for @scrapeMatchWith.
  ///
  /// In en, this message translates to:
  /// **'Match with {source}'**
  String scrapeMatchWith(String source);

  /// No description provided for @scrapeMatchNote.
  ///
  /// In en, this message translates to:
  /// **'Uses this {kind}\'s details'**
  String scrapeMatchNote(String kind);

  /// No description provided for @scrapeSearchOn.
  ///
  /// In en, this message translates to:
  /// **'Search {source}'**
  String scrapeSearchOn(String source);

  /// No description provided for @scrapeSearchNote.
  ///
  /// In en, this message translates to:
  /// **'Search by title or name'**
  String get scrapeSearchNote;

  /// No description provided for @scrapeQueryLabel.
  ///
  /// In en, this message translates to:
  /// **'Search for'**
  String get scrapeQueryLabel;

  /// No description provided for @scrapeSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get scrapeSearchButton;

  /// No description provided for @scrapeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t scrape'**
  String get scrapeFailed;

  /// No description provided for @scrapeFullFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the full result. Showing search data.'**
  String get scrapeFullFailed;

  /// No description provided for @scrapeNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get scrapeNoResults;

  /// No description provided for @scrapeNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try other words, another source or a link.'**
  String get scrapeNoResultsBody;

  /// No description provided for @scrapeResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String scrapeResultCount(int count);

  /// No description provided for @scrapeUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get scrapeUntitled;

  /// No description provided for @scrapeCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what to use'**
  String get scrapeCompareTitle;

  /// No description provided for @scrapePickAll.
  ///
  /// In en, this message translates to:
  /// **'Use everything'**
  String get scrapePickAll;

  /// No description provided for @scrapeNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get scrapeNow;

  /// No description provided for @scrapeScraped.
  ///
  /// In en, this message translates to:
  /// **'Scraped'**
  String get scrapeScraped;

  /// No description provided for @scrapeEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get scrapeEmptyValue;

  /// No description provided for @scrapeNotInLibrary.
  ///
  /// In en, this message translates to:
  /// **'{field} not in your library: {names}'**
  String scrapeNotInLibrary(String field, String names);

  /// No description provided for @scrapeCreatedPicked.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" created and picked'**
  String scrapeCreatedPicked(String name);

  /// No description provided for @scrapeNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get scrapeNothingNew;

  /// No description provided for @scrapeNothingNewBody.
  ///
  /// In en, this message translates to:
  /// **'The editor already has all of this.'**
  String get scrapeNothingNewBody;

  /// No description provided for @scrapeApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Apply} =1{Apply 1 change} other{Apply {count} changes}}'**
  String scrapeApply(int count);

  /// No description provided for @scrapeApplyNote.
  ///
  /// In en, this message translates to:
  /// **'Changes go into the editor. Save to keep them.'**
  String get scrapeApplyNote;

  /// No description provided for @scrapeApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change added. Save to keep it.} other{{count} changes added. Save to keep them.}}'**
  String scrapeApplied(int count);

  /// No description provided for @scrapeImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get scrapeImage;

  /// No description provided for @scrapeImageCover.
  ///
  /// In en, this message translates to:
  /// **'Cover image'**
  String get scrapeImageCover;

  /// No description provided for @scrapeImageFront.
  ///
  /// In en, this message translates to:
  /// **'Front image'**
  String get scrapeImageFront;

  /// No description provided for @scrapeImageBack.
  ///
  /// In en, this message translates to:
  /// **'Back image'**
  String get scrapeImageBack;

  /// No description provided for @scrapeImageKeep.
  ///
  /// In en, this message translates to:
  /// **'Current image'**
  String get scrapeImageKeep;

  /// No description provided for @scrapeImagePendingOther.
  ///
  /// In en, this message translates to:
  /// **'Another scraped image'**
  String get scrapeImagePendingOther;

  /// No description provided for @scrapeImagePending.
  ///
  /// In en, this message translates to:
  /// **'New image, sent on save'**
  String get scrapeImagePending;

  /// No description provided for @scrapeImageRemote.
  ///
  /// In en, this message translates to:
  /// **'From {host}, downloaded on save'**
  String scrapeImageRemote(String host);

  /// No description provided for @mergeAction.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeAction;

  /// No description provided for @mergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge {kinds}'**
  String mergeTitle(String kinds);

  /// No description provided for @mergeLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get mergeLoading;

  /// No description provided for @mergeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load items'**
  String get mergeLoadFailed;

  /// No description provided for @mergeInto.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get mergeInto;

  /// No description provided for @mergeIntoNote.
  ///
  /// In en, this message translates to:
  /// **'Pick the one to keep. The other {kinds} are merged into it and deleted.'**
  String mergeIntoNote(String kinds);

  /// No description provided for @mergeKept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get mergeKept;

  /// No description provided for @mergeMergedAway.
  ///
  /// In en, this message translates to:
  /// **'Merged, then deleted'**
  String get mergeMergedAway;

  /// No description provided for @mergeUntitled.
  ///
  /// In en, this message translates to:
  /// **'Item {id}'**
  String mergeUntitled(String id);

  /// No description provided for @mergeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add {kinds}'**
  String mergeAdd(String kinds);

  /// No description provided for @mergeTooMany.
  ///
  /// In en, this message translates to:
  /// **'Merge up to {max} at a time.'**
  String mergeTooMany(int max);

  /// No description provided for @mergeNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Pick at least two {kinds} to merge.'**
  String mergeNeedTwo(String kinds);

  /// No description provided for @mergeValuesSection.
  ///
  /// In en, this message translates to:
  /// **'Values to keep'**
  String get mergeValuesSection;

  /// No description provided for @mergeValuesLocked.
  ///
  /// In en, this message translates to:
  /// **'Values come from the kept item. Stash v0.31 or newer lets you pick.'**
  String get mergeValuesLocked;

  /// No description provided for @mergeValuesSame.
  ///
  /// In en, this message translates to:
  /// **'No differences'**
  String get mergeValuesSame;

  /// No description provided for @mergeFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String mergeFrom(String name);

  /// No description provided for @mergeFromKept.
  ///
  /// In en, this message translates to:
  /// **'From {name} (kept)'**
  String mergeFromKept(String name);

  /// No description provided for @mergeHistorySection.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get mergeHistorySection;

  /// No description provided for @mergePlayHistory.
  ///
  /// In en, this message translates to:
  /// **'Add their play history'**
  String get mergePlayHistory;

  /// No description provided for @mergeOHistory.
  ///
  /// In en, this message translates to:
  /// **'Add their O history'**
  String get mergeOHistory;

  /// No description provided for @mergeRelationsNote.
  ///
  /// In en, this message translates to:
  /// **'Links of the merged {kinds} move to the kept one.'**
  String mergeRelationsNote(String kinds);

  /// No description provided for @mergeCannotUndo.
  ///
  /// In en, this message translates to:
  /// **'Merging can\'t be undone. The other {kinds} are deleted.'**
  String mergeCannotUndo(String kinds);

  /// No description provided for @mergeRun.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeRun;

  /// No description provided for @mergeRunning.
  ///
  /// In en, this message translates to:
  /// **'Merging'**
  String get mergeRunning;

  /// No description provided for @mergeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Merge 1 item into “{name}”?} other{Merge {count} items into “{name}”?}}'**
  String mergeConfirmTitle(int count, String name);

  /// No description provided for @mergeDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Merged 1 item into {name}} other{Merged {count} items into {name}}}'**
  String mergeDone(int count, String name);

  /// No description provided for @mergeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get mergeOpen;

  /// No description provided for @mergePartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Only partly merged'**
  String get mergePartialTitle;

  /// No description provided for @mergePartialBody.
  ///
  /// In en, this message translates to:
  /// **'{merged} merged, {left} not merged: {names}. Check them, then try again.'**
  String mergePartialBody(int merged, int left, String names);

  /// No description provided for @mergeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing was merged'**
  String get mergeFailedTitle;

  /// No description provided for @mergeFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The server said: {reason}'**
  String mergeFailedBody(String reason);

  /// No description provided for @mergeNothingBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed. Try again.'**
  String get mergeNothingBody;

  /// No description provided for @mergeUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm the merge'**
  String get mergeUnknownTitle;

  /// No description provided for @mergeUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'The server timed out. Check the {kinds} list before retrying.'**
  String mergeUnknownBody(String kinds);

  /// No description provided for @browseFiltersServerUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Some filters aren\'t supported by this server'**
  String get browseFiltersServerUnsupported;

  /// No description provided for @imageActionSlideshow.
  ///
  /// In en, this message translates to:
  /// **'Slideshow'**
  String get imageActionSlideshow;

  /// No description provided for @imageActionRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get imageActionRotate;

  /// No description provided for @imageActionFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get imageActionFilters;

  /// No description provided for @imageActionSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get imageActionSort;

  /// No description provided for @imageMoreRotateSub.
  ///
  /// In en, this message translates to:
  /// **'Left or right · 90°'**
  String get imageMoreRotateSub;

  /// No description provided for @imageSlideshowDelay.
  ///
  /// In en, this message translates to:
  /// **'Slideshow delay'**
  String get imageSlideshowDelay;

  /// No description provided for @imageDelayLabel.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get imageDelayLabel;

  /// No description provided for @imageDelaySeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String imageDelaySeconds(int seconds);

  /// No description provided for @imageDelaySemantic.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String imageDelaySemantic(int seconds);

  /// No description provided for @imageDelayUnit.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get imageDelayUnit;

  /// No description provided for @imageDelayNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Delay not saved'**
  String get imageDelayNotSaved;

  /// No description provided for @imageSlideshowHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold for the delay'**
  String get imageSlideshowHoldHint;

  /// No description provided for @imageMoreEditSub.
  ///
  /// In en, this message translates to:
  /// **'Performers, tags, and metadata'**
  String get imageMoreEditSub;

  /// No description provided for @imageEditAddRemove.
  ///
  /// In en, this message translates to:
  /// **'Add / Remove'**
  String get imageEditAddRemove;

  /// No description provided for @imageEditMetadata.
  ///
  /// In en, this message translates to:
  /// **'Title, date, studio, code, details'**
  String get imageEditMetadata;

  /// No description provided for @imagePerformersSaved.
  ///
  /// In en, this message translates to:
  /// **'Performers saved'**
  String get imagePerformersSaved;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeNaturalDark.
  ///
  /// In en, this message translates to:
  /// **'Natural Dark'**
  String get settingsThemeNaturalDark;

  /// No description provided for @settingsThemeNaturalDim.
  ///
  /// In en, this message translates to:
  /// **'Natural Dim'**
  String get settingsThemeNaturalDim;

  /// No description provided for @settingsThemeNaturalLight.
  ///
  /// In en, this message translates to:
  /// **'Natural Light'**
  String get settingsThemeNaturalLight;

  /// No description provided for @settingsThemeClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic Stash'**
  String get settingsThemeClassic;

  /// No description provided for @playerResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue watching?'**
  String get playerResumeTitle;

  /// No description provided for @playerResumeContinueFrom.
  ///
  /// In en, this message translates to:
  /// **'Continue from {time}'**
  String playerResumeContinueFrom(String time);

  /// No description provided for @playerResumeStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get playerResumeStartOver;

  /// No description provided for @playerResumeDontAsk.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get playerResumeDontAsk;

  /// No description provided for @playerResumeSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Change this in Settings > Playback'**
  String get playerResumeSavedHint;

  /// No description provided for @playerResumeSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get playerResumeSettingsAction;

  /// No description provided for @setAppResumeBehaviorLabel.
  ///
  /// In en, this message translates to:
  /// **'Partly watched videos'**
  String get setAppResumeBehaviorLabel;

  /// No description provided for @settingsValueResumeAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get settingsValueResumeAsk;

  /// No description provided for @settingsValueResumeContinue.
  ///
  /// In en, this message translates to:
  /// **'Always continue'**
  String get settingsValueResumeContinue;

  /// No description provided for @settingsValueResumeStartOver.
  ///
  /// In en, this message translates to:
  /// **'Always start over'**
  String get settingsValueResumeStartOver;

  /// No description provided for @sceneResumeFrom.
  ///
  /// In en, this message translates to:
  /// **'Resume from {time}'**
  String sceneResumeFrom(String time);

  /// No description provided for @sceneStartFromBeginning.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get sceneStartFromBeginning;

  /// No description provided for @browseSavedSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Make {name} the default'**
  String browseSavedSetDefault(String name);

  /// No description provided for @browseSavedDefaultSet.
  ///
  /// In en, this message translates to:
  /// **'{name} set as default'**
  String browseSavedDefaultSet(String name);

  /// No description provided for @browseSavedDefaultFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set the default filter'**
  String get browseSavedDefaultFailed;

  /// No description provided for @setGroupVideoStartCacheLabel.
  ///
  /// In en, this message translates to:
  /// **'Video starts'**
  String get setGroupVideoStartCacheLabel;

  /// No description provided for @setAppVideoStartCacheMbLabel.
  ///
  /// In en, this message translates to:
  /// **'Video start cache size'**
  String get setAppVideoStartCacheMbLabel;

  /// No description provided for @setAppVideoStartCacheMbDesc.
  ///
  /// In en, this message translates to:
  /// **'Stores video starts so they play at once. 0 turns it off'**
  String get setAppVideoStartCacheMbDesc;

  /// No description provided for @settingsClearVideoStartCache.
  ///
  /// In en, this message translates to:
  /// **'Clear video start cache'**
  String get settingsClearVideoStartCache;

  /// No description provided for @settingsClearVideoStartCacheDesc.
  ///
  /// In en, this message translates to:
  /// **'For all servers'**
  String get settingsClearVideoStartCacheDesc;

  /// No description provided for @settingsClearVideoStartCacheDone.
  ///
  /// In en, this message translates to:
  /// **'Video start cache cleared'**
  String get settingsClearVideoStartCacheDone;

  /// Title of the Home For you shelf of gallery covers (D45.2, Shorts-style shelf).
  ///
  /// In en, this message translates to:
  /// **'Photo sets'**
  String get homePhotoSetsTitle;

  /// Player Up next list when For you has nothing to recommend (D45.5).
  ///
  /// In en, this message translates to:
  /// **'No recommendations yet'**
  String get playerUpNextNone;

  /// No description provided for @playerUpNextFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Up next'**
  String get playerUpNextFailed;

  /// No description provided for @playerUpNextLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading Up next'**
  String get playerUpNextLoading;

  /// No description provided for @playerTimeToggleHint.
  ///
  /// In en, this message translates to:
  /// **'Switches between elapsed and remaining time'**
  String get playerTimeToggleHint;

  /// No description provided for @playerPanelClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get playerPanelClose;

  /// No description provided for @playerLoopChapter.
  ///
  /// In en, this message translates to:
  /// **'Loop this chapter'**
  String get playerLoopChapter;

  /// No description provided for @playerLoopingChapter.
  ///
  /// In en, this message translates to:
  /// **'Looping {title}'**
  String playerLoopingChapter(String title);

  /// No description provided for @playerAbSetStart.
  ///
  /// In en, this message translates to:
  /// **'Set loop start (A)'**
  String get playerAbSetStart;

  /// No description provided for @playerAbSetEnd.
  ///
  /// In en, this message translates to:
  /// **'Set loop end (B)'**
  String get playerAbSetEnd;

  /// No description provided for @playerAbClear.
  ///
  /// In en, this message translates to:
  /// **'Stop A-B loop'**
  String get playerAbClear;

  /// No description provided for @playerAbStartAt.
  ///
  /// In en, this message translates to:
  /// **'Loop start {time}'**
  String playerAbStartAt(String time);

  /// No description provided for @playerAbRange.
  ///
  /// In en, this message translates to:
  /// **'Looping {start} to {end}'**
  String playerAbRange(String start, String end);

  /// No description provided for @playerAbOff.
  ///
  /// In en, this message translates to:
  /// **'Loop off'**
  String get playerAbOff;

  /// No description provided for @playerCoverFromFrame.
  ///
  /// In en, this message translates to:
  /// **'Set cover from frame'**
  String get playerCoverFromFrame;

  /// No description provided for @playerCoverGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating cover from {time}'**
  String playerCoverGenerating(String time);

  /// No description provided for @playerCoverFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set the cover'**
  String get playerCoverFailed;

  /// No description provided for @sceneRatingDecimalValue.
  ///
  /// In en, this message translates to:
  /// **'{value} of 10'**
  String sceneRatingDecimalValue(String value);

  /// No description provided for @ratingDecimalEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get ratingDecimalEditTitle;

  /// No description provided for @ratingDecimalClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get ratingDecimalClear;

  /// No description provided for @ratingDecimalSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ratingDecimalSave;

  /// No description provided for @ratingDecimalCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ratingDecimalCancel;

  /// No description provided for @ratingDecimalEditHint.
  ///
  /// In en, this message translates to:
  /// **'Edit rating'**
  String get ratingDecimalEditHint;

  /// Title of the duplicate scene finder (D5; web UI 'Duplicate Scenes').
  ///
  /// In en, this message translates to:
  /// **'Duplicate scenes'**
  String get dupesTitle;

  /// No description provided for @dupesAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Search accuracy'**
  String get dupesAccuracy;

  /// No description provided for @dupesAccuracyExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get dupesAccuracyExact;

  /// No description provided for @dupesAccuracyHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get dupesAccuracyHigh;

  /// No description provided for @dupesAccuracyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get dupesAccuracyMedium;

  /// No description provided for @dupesAccuracyLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get dupesAccuracyLow;

  /// No description provided for @dupesAccuracyNote.
  ///
  /// In en, this message translates to:
  /// **'Lower levels are slower and less precise.'**
  String get dupesAccuracyNote;

  /// No description provided for @dupesDuration.
  ///
  /// In en, this message translates to:
  /// **'Largest length difference'**
  String get dupesDuration;

  /// No description provided for @dupesDurationAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get dupesDurationAny;

  /// No description provided for @dupesDurationEqual.
  ///
  /// In en, this message translates to:
  /// **'Equal'**
  String get dupesDurationEqual;

  /// No description provided for @dupesDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String dupesDurationSeconds(int seconds);

  /// No description provided for @dupesMissingPhash.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scene has} other{{countText} scenes have}} no perceptual hash, so {count, plural, =1{it\'s} other{they\'re}} skipped. Generate hashes on the server.'**
  String dupesMissingPhash(int count, String countText);

  /// No description provided for @dupesSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for duplicates'**
  String get dupesSearching;

  /// No description provided for @dupesSearchingSlow.
  ///
  /// In en, this message translates to:
  /// **'Searching. This can take several minutes.'**
  String get dupesSearchingSlow;

  /// No description provided for @dupesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search for duplicates'**
  String get dupesFailed;

  /// No description provided for @dupesNone.
  ///
  /// In en, this message translates to:
  /// **'No duplicates'**
  String get dupesNone;

  /// No description provided for @dupesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 set of duplicates found} other{{countText} sets of duplicates found}}'**
  String dupesFound(int count, String countText);

  /// No description provided for @dupesGroup.
  ///
  /// In en, this message translates to:
  /// **'Set {number} · {count, plural, =1{1 scene} other{{count} scenes}}'**
  String dupesGroup(int number, int count);

  /// No description provided for @dupesCodecsDiffer.
  ///
  /// In en, this message translates to:
  /// **'encodings differ'**
  String get dupesCodecsDiffer;

  /// No description provided for @dupesBitrate.
  ///
  /// In en, this message translates to:
  /// **'{mbps} Mb/s'**
  String dupesBitrate(String mbps);

  /// No description provided for @dupesFiles.
  ///
  /// In en, this message translates to:
  /// **'{count} files'**
  String dupesFiles(int count);

  /// No description provided for @dupesOrganized.
  ///
  /// In en, this message translates to:
  /// **'organized'**
  String get dupesOrganized;

  /// No description provided for @dupesSceneActions.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String dupesSceneActions(String name);

  /// No description provided for @dupesPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get dupesPlay;

  /// No description provided for @dupesMergeInto.
  ///
  /// In en, this message translates to:
  /// **'Keep this, merge others'**
  String get dupesMergeInto;

  /// No description provided for @dupesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get dupesDelete;

  /// No description provided for @dupesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get dupesEdit;

  /// No description provided for @dupesSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get dupesSelect;

  /// No description provided for @dupesPickNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get dupesPickNone;

  /// No description provided for @dupesPickResolution.
  ///
  /// In en, this message translates to:
  /// **'Select all but the highest resolution'**
  String get dupesPickResolution;

  /// No description provided for @dupesPickLargest.
  ///
  /// In en, this message translates to:
  /// **'Select all but the largest file'**
  String get dupesPickLargest;

  /// No description provided for @dupesPickOldest.
  ///
  /// In en, this message translates to:
  /// **'Select all but the oldest file'**
  String get dupesPickOldest;

  /// No description provided for @dupesPickNewest.
  ///
  /// In en, this message translates to:
  /// **'Select all but the newest file'**
  String get dupesPickNewest;

  /// No description provided for @dupesOnlyMatchingCodecs.
  ///
  /// In en, this message translates to:
  /// **'Only in sets where all encodings match'**
  String get dupesOnlyMatchingCodecs;

  /// No description provided for @dupesTicked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{countText} selected}}'**
  String dupesTicked(int count, String countText);

  /// Title of the stash-box batch tagger for scenes (D8).
  ///
  /// In en, this message translates to:
  /// **'Scene tagger'**
  String get taggerTitleScenes;

  /// No description provided for @taggerTitleTags.
  ///
  /// In en, this message translates to:
  /// **'Tag tagger'**
  String get taggerTitleTags;

  /// Browse selection '⋮' menu item that opens the stash-box tagger for the chosen scenes or tags.
  ///
  /// In en, this message translates to:
  /// **'Tag with stash-box'**
  String get taggerAction;

  /// No description provided for @taggerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get taggerLoading;

  /// No description provided for @taggerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the tagger'**
  String get taggerLoadFailed;

  /// No description provided for @taggerNoBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'No stash-box set up'**
  String get taggerNoBoxTitle;

  /// No description provided for @taggerNoBoxBody.
  ///
  /// In en, this message translates to:
  /// **'Add one in Settings > Metadata providers.'**
  String get taggerNoBoxBody;

  /// No description provided for @taggerStashBox.
  ///
  /// In en, this message translates to:
  /// **'Stash-box'**
  String get taggerStashBox;

  /// No description provided for @taggerSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{countText} items}}, {untagged} not tagged on this stash-box'**
  String taggerSummary(int count, String countText, int untagged);

  /// No description provided for @taggerFindMatches.
  ///
  /// In en, this message translates to:
  /// **'Find matches'**
  String get taggerFindMatches;

  /// No description provided for @taggerMatching.
  ///
  /// In en, this message translates to:
  /// **'Finding matches'**
  String get taggerMatching;

  /// No description provided for @taggerMatchFailed.
  ///
  /// In en, this message translates to:
  /// **'Stash-box didn\'t answer for some scenes'**
  String get taggerMatchFailed;

  /// No description provided for @taggerTagged.
  ///
  /// In en, this message translates to:
  /// **'Tagged · {stashId}'**
  String taggerTagged(String stashId);

  /// No description provided for @taggerNotTagged.
  ///
  /// In en, this message translates to:
  /// **'Not tagged on this stash-box'**
  String get taggerNotTagged;

  /// No description provided for @taggerNotSearched.
  ///
  /// In en, this message translates to:
  /// **'Not searched yet'**
  String get taggerNotSearched;

  /// No description provided for @taggerNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No match found'**
  String get taggerNoMatch;

  /// No description provided for @taggerOneMatch.
  ///
  /// In en, this message translates to:
  /// **'1 match: {title}'**
  String taggerOneMatch(String title);

  /// No description provided for @taggerMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String taggerMatches(int count);

  /// No description provided for @taggerTagSaved.
  ///
  /// In en, this message translates to:
  /// **'Updated {name}'**
  String taggerTagSaved(String name);

  /// No description provided for @taggerMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Match {name}'**
  String taggerMatchTitle(String name);

  /// No description provided for @taggerSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Name or stash ID on {box}'**
  String taggerSearchLabel(String box);

  /// No description provided for @taggerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get taggerSearch;

  /// No description provided for @taggerSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get taggerSearching;

  /// No description provided for @taggerSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search the stash-box'**
  String get taggerSearchFailed;

  /// No description provided for @taggerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No tags found.'**
  String get taggerNoResults;

  /// No description provided for @taggerAliases.
  ///
  /// In en, this message translates to:
  /// **'Also: {aliases}'**
  String taggerAliases(String aliases);

  /// No description provided for @taggerInLibrary.
  ///
  /// In en, this message translates to:
  /// **'in your library'**
  String get taggerInLibrary;

  /// No description provided for @taggerChange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String taggerChange(String from, String to);

  /// No description provided for @taggerFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get taggerFieldName;

  /// No description provided for @taggerFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get taggerFieldDescription;

  /// No description provided for @taggerFieldAliases.
  ///
  /// In en, this message translates to:
  /// **'Add aliases'**
  String get taggerFieldAliases;

  /// No description provided for @taggerFieldParent.
  ///
  /// In en, this message translates to:
  /// **'Add parent tag'**
  String get taggerFieldParent;

  /// No description provided for @taggerStashIdRow.
  ///
  /// In en, this message translates to:
  /// **'Stash ID on {box}'**
  String taggerStashIdRow(String box);

  /// No description provided for @taggerNoRemoteId.
  ///
  /// In en, this message translates to:
  /// **'No stash ID, so this can\'t be saved.'**
  String get taggerNoRemoteId;

  /// No description provided for @taggerNothingElse.
  ///
  /// In en, this message translates to:
  /// **'Nothing else differs. Saving links the tag to the stash-box.'**
  String get taggerNothingElse;

  /// No description provided for @taggerParentMissing.
  ///
  /// In en, this message translates to:
  /// **'Parent tag {name} isn\'t in your library. Create it first to link it.'**
  String taggerParentMissing(String name);

  /// No description provided for @taggerSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Saves the chosen values and the stash ID from {box}.'**
  String taggerSaveNote(String box);

  /// No description provided for @taggerSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the tag'**
  String get taggerSaveFailed;

  /// No description provided for @taggerNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another tag is already named {name}'**
  String taggerNameTaken(String name);

  /// No description provided for @taggerTooMany.
  ///
  /// In en, this message translates to:
  /// **'Only the first {max} are open.'**
  String taggerTooMany(int max);

  /// No description provided for @browseSelectionMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get browseSelectionMoreActions;

  /// Browse selection '⋮' item: export the chosen items (C13; web UI 'Export…').
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @exportAllAction.
  ///
  /// In en, this message translates to:
  /// **'Export all'**
  String get exportAllAction;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export {items}'**
  String exportTitle(String items);

  /// No description provided for @exportAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Export all {kinds}'**
  String exportAllTitle(String kinds);

  /// No description provided for @exportBody.
  ///
  /// In en, this message translates to:
  /// **'Saves a zip of the items\' data, without media files.'**
  String get exportBody;

  /// No description provided for @exportRelated.
  ///
  /// In en, this message translates to:
  /// **'Include related items'**
  String get exportRelated;

  /// No description provided for @exportRun.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportRun;

  /// No description provided for @exportPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing export'**
  String get exportPreparing;

  /// No description provided for @exportDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading export'**
  String get exportDownloading;

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String exportSaved(String name);

  /// No description provided for @exportNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Export not saved'**
  String get exportNotSaved;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export'**
  String get exportFailed;

  /// No description provided for @setSectionGeneralLabel.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get setSectionGeneralLabel;

  /// No description provided for @setSectionGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'Start screen, touch'**
  String get setSectionGeneralDesc;

  /// No description provided for @setSectionFeedReelsLabel.
  ///
  /// In en, this message translates to:
  /// **'Feed & Reels'**
  String get setSectionFeedReelsLabel;

  /// No description provided for @setSectionFeedReelsDesc.
  ///
  /// In en, this message translates to:
  /// **'Content, looping'**
  String get setSectionFeedReelsDesc;

  /// No description provided for @setSectionAdvancedLabel.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get setSectionAdvancedLabel;

  /// No description provided for @setSectionAdvancedDesc.
  ///
  /// In en, this message translates to:
  /// **'Expert options, server system settings'**
  String get setSectionAdvancedDesc;

  /// No description provided for @setGroupUpNextLabel.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get setGroupUpNextLabel;

  /// No description provided for @setGroupCaptionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get setGroupCaptionsLabel;

  /// No description provided for @setGroupScreenLabel.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get setGroupScreenLabel;

  /// No description provided for @setAppStartTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Open app on'**
  String get setAppStartTabLabel;

  /// No description provided for @setAppAutoplayNextLabel.
  ///
  /// In en, this message translates to:
  /// **'Autoplay next video'**
  String get setAppAutoplayNextLabel;

  /// No description provided for @setAppAutoplayNextDesc.
  ///
  /// In en, this message translates to:
  /// **'Plays the next video as soon as one ends'**
  String get setAppAutoplayNextDesc;

  /// No description provided for @setAppCaptionsOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Show captions when available'**
  String get setAppCaptionsOnLabel;

  /// No description provided for @setAppCaptionsOnDesc.
  ///
  /// In en, this message translates to:
  /// **'In your device\'s language'**
  String get setAppCaptionsOnDesc;

  /// No description provided for @setAppCaptionStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Caption style'**
  String get setAppCaptionStyleLabel;

  /// No description provided for @setAppIconStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get setAppIconStyleLabel;

  /// No description provided for @setAppIconStyleDesc.
  ///
  /// In en, this message translates to:
  /// **'Toast or Classic navigation icons'**
  String get setAppIconStyleDesc;

  /// No description provided for @setAppIconStyleToast.
  ///
  /// In en, this message translates to:
  /// **'Toast'**
  String get setAppIconStyleToast;

  /// No description provided for @setAppIconStyleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get setAppIconStyleClassic;

  /// No description provided for @setAppBlockScreenshotsLabel.
  ///
  /// In en, this message translates to:
  /// **'Block screenshots'**
  String get setAppBlockScreenshotsLabel;

  /// No description provided for @setAppBlockScreenshotsDesc.
  ///
  /// In en, this message translates to:
  /// **'Also blocks screen recording'**
  String get setAppBlockScreenshotsDesc;

  /// No description provided for @settingsWebUiOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Web UI only'**
  String get settingsWebUiOnlyTitle;

  /// No description provided for @settingsWebUiOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Only the Stash web interface reads these'**
  String get settingsWebUiOnlyDesc;

  /// No description provided for @settingsFeedContentLabel.
  ///
  /// In en, this message translates to:
  /// **'What the Feed shows'**
  String get settingsFeedContentLabel;

  /// No description provided for @settingsFeedAll.
  ///
  /// In en, this message translates to:
  /// **'Scenes and galleries'**
  String get settingsFeedAll;

  /// No description provided for @adminAboutWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get adminAboutWhatsNew;

  /// No description provided for @settingsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get settingsDone;

  /// No description provided for @browseSortResetDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get browseSortResetDefault;

  /// No description provided for @gallerySortUseAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Use as default'**
  String get gallerySortUseAsDefault;

  /// No description provided for @gallerySortIsDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get gallerySortIsDefault;

  /// No description provided for @gallerySortIsDefaultSemantics.
  ///
  /// In en, this message translates to:
  /// **'This order is the default for all galleries'**
  String get gallerySortIsDefaultSemantics;

  /// No description provided for @imageDetailsClose.
  ///
  /// In en, this message translates to:
  /// **'Close details'**
  String get imageDetailsClose;

  /// Title of the Reels sheet with the sort, saved filters and playback switches.
  ///
  /// In en, this message translates to:
  /// **'Filter & sort'**
  String get reelsFilterSortTitle;

  /// Label of the Reels Filter control when no saved filter is on.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get reelsFilterLabel;

  /// Screen reader label of the Reels Filter control.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort: {filter}, {sort}'**
  String reelsFilterSortA11y(String filter, String sort);

  /// No description provided for @reelsSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get reelsSortBy;

  /// No description provided for @reelsSortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get reelsSortOldestFirst;

  /// No description provided for @reelsSortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get reelsSortNewestFirst;

  /// No description provided for @reelsSortShortestFirst.
  ///
  /// In en, this message translates to:
  /// **'Shortest first'**
  String get reelsSortShortestFirst;

  /// No description provided for @reelsSortLongestFirst.
  ///
  /// In en, this message translates to:
  /// **'Longest first'**
  String get reelsSortLongestFirst;

  /// No description provided for @reelsSortSmallestFirst.
  ///
  /// In en, this message translates to:
  /// **'Smallest first'**
  String get reelsSortSmallestFirst;

  /// No description provided for @reelsSortLargestFirst.
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get reelsSortLargestFirst;

  /// No description provided for @reelsSortLeastPlayedFirst.
  ///
  /// In en, this message translates to:
  /// **'Least played first'**
  String get reelsSortLeastPlayedFirst;

  /// No description provided for @reelsSortMostPlayedFirst.
  ///
  /// In en, this message translates to:
  /// **'Most played first'**
  String get reelsSortMostPlayedFirst;

  /// No description provided for @reelsSortLowestFirst.
  ///
  /// In en, this message translates to:
  /// **'Lowest first'**
  String get reelsSortLowestFirst;

  /// No description provided for @reelsSortHighestFirst.
  ///
  /// In en, this message translates to:
  /// **'Highest first'**
  String get reelsSortHighestFirst;

  /// Screen reader label of the Reels sort order button.
  ///
  /// In en, this message translates to:
  /// **'Order: {order}. Flip'**
  String reelsSortOrderFlip(String order);

  /// No description provided for @reelsLoopSub.
  ///
  /// In en, this message translates to:
  /// **'Repeat the current video'**
  String get reelsLoopSub;

  /// No description provided for @reelsAutoAdvanceSub.
  ///
  /// In en, this message translates to:
  /// **'Go to the next video when one ends'**
  String get reelsAutoAdvanceSub;

  /// No description provided for @reelsAutoAdvanceLoopOn.
  ///
  /// In en, this message translates to:
  /// **'Only while Loop is off'**
  String get reelsAutoAdvanceLoopOn;

  /// Screen reader label of the Reels info row: the title, then performer, studio and date.
  ///
  /// In en, this message translates to:
  /// **'{title}, {meta}'**
  String reelsInfoRowA11y(String title, String meta);

  /// No description provided for @reelsDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Shows scene details'**
  String get reelsDetailsHint;

  /// No description provided for @reelsDetails.
  ///
  /// In en, this message translates to:
  /// **'Scene details'**
  String get reelsDetails;

  /// No description provided for @reelsLiked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get reelsLiked;

  /// No description provided for @reelsMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get reelsMute;

  /// No description provided for @reelsUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get reelsUnmute;

  /// Small label while a finger holds a reel at double speed.
  ///
  /// In en, this message translates to:
  /// **'2×'**
  String get reelsSpeedLabel;

  /// Screen reader announcement while a reel plays at double speed.
  ///
  /// In en, this message translates to:
  /// **'Playing at 2 times speed'**
  String get reelsSpeedTwoX;

  /// Screen reader hint on an image card in a Home row (D51.3).
  ///
  /// In en, this message translates to:
  /// **'Opens the image. Touch and hold for its details'**
  String get imageCardOpenHint;

  /// Connect screen heading (D51.1).
  ///
  /// In en, this message translates to:
  /// **'Connect to your Stash'**
  String get landingTitle;

  /// Connect screen intro under the heading.
  ///
  /// In en, this message translates to:
  /// **'This app plays your own Stash library. It needs the address of the PC that runs Stash.'**
  String get landingIntro;

  /// Label of the address field on the connect screen.
  ///
  /// In en, this message translates to:
  /// **'Stash address'**
  String get landingAddressLabel;

  /// Placeholder in the empty address field (an example address).
  ///
  /// In en, this message translates to:
  /// **'192.168.1.20'**
  String get landingAddressExample;

  /// Screen reader hint of the address field.
  ///
  /// In en, this message translates to:
  /// **'Like 192.168.1.20, port 9999 is added for you'**
  String get landingAddressTalkBackHint;

  /// Chip in the empty address field that pastes the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get landingPaste;

  /// Short message when the clipboard holds no address.
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste that looks like an address'**
  String get landingPasteNothing;

  /// Tooltip of the button that empties the address field.
  ///
  /// In en, this message translates to:
  /// **'Clear address'**
  String get landingClear;

  /// Primary button of the connect screen.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get landingConnect;

  /// Link that scans the local network for Stash servers.
  ///
  /// In en, this message translates to:
  /// **'Find Stash on my network'**
  String get landingFindOnNetwork;

  /// Link that explains where the Stash address is.
  ///
  /// In en, this message translates to:
  /// **'Where do I find the address?'**
  String get landingWhereToFind;

  /// Heading of the where-to-find-the-address help.
  ///
  /// In en, this message translates to:
  /// **'Where to find it'**
  String get landingWhereTitle;

  /// Where-to-find help, step 1.
  ///
  /// In en, this message translates to:
  /// **'1. On the PC, open Stash in a browser.'**
  String get landingWhereStep1;

  /// Where-to-find help, step 2.
  ///
  /// In en, this message translates to:
  /// **'2. Copy the start of the address bar:'**
  String get landingWhereStep2;

  /// Where-to-find help, step 3.
  ///
  /// In en, this message translates to:
  /// **'3. Type or paste it here. The rest is ignored.'**
  String get landingWhereStep3;

  /// Example address shown in the drawn browser address bar.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.20:9999'**
  String get landingWhereBarAddress;

  /// Example page part after the address in the drawn browser address bar.
  ///
  /// In en, this message translates to:
  /// **'/scenes'**
  String get landingWhereBarPath;

  /// Button that closes the where-to-find help.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get landingWhereClose;

  /// Status line when the address field is empty.
  ///
  /// In en, this message translates to:
  /// **'Type the address you open Stash with in a browser'**
  String get landingStatusHelpLine;

  /// Second line of the empty-field status.
  ///
  /// In en, this message translates to:
  /// **'Usually your PC\'s address, like 192.168.1.20. Port 9999 is added for you.'**
  String get landingStatusHelpBody;

  /// Status while a valid address is typed, before the check.
  ///
  /// In en, this message translates to:
  /// **'We\'ll look for Stash at {host}'**
  String landingStatusReadyLine(String host);

  /// Status detail when neither port nor http/https was typed.
  ///
  /// In en, this message translates to:
  /// **'Port 9999, https or http: the app checks both.'**
  String get landingStatusReadyBoth;

  /// Status detail when no port was typed.
  ///
  /// In en, this message translates to:
  /// **'Port 9999 is added for you.'**
  String get landingStatusReadyPort;

  /// Status detail when http/https was not typed.
  ///
  /// In en, this message translates to:
  /// **'https or http: the app checks both.'**
  String get landingStatusReadyScheme;

  /// Status detail when the full address was typed.
  ///
  /// In en, this message translates to:
  /// **'Tap Connect to check it.'**
  String get landingStatusReadyExact;

  /// Status while the app checks the address.
  ///
  /// In en, this message translates to:
  /// **'Looking for Stash…'**
  String get landingStatusSearchingLine;

  /// Status detail while checking.
  ///
  /// In en, this message translates to:
  /// **'Trying {host} on port {port}'**
  String landingStatusSearchingBody(String host, String port);

  /// Status when Stash answered.
  ///
  /// In en, this message translates to:
  /// **'Found Stash {version}'**
  String landingStatusFoundLine(String version);

  /// Status when Stash answered without a version.
  ///
  /// In en, this message translates to:
  /// **'Found Stash'**
  String get landingStatusFoundPlainLine;

  /// Which address worked.
  ///
  /// In en, this message translates to:
  /// **'Using {address}'**
  String landingStatusUsing(String address);

  /// Which address worked after a pasted web page was cleaned.
  ///
  /// In en, this message translates to:
  /// **'Using {address} (the page part “{path}” isn’t needed)'**
  String landingStatusUsingDropped(String address, String path);

  /// Status when Stash answered and needs a sign-in.
  ///
  /// In en, this message translates to:
  /// **'Stash found. Sign in to continue.'**
  String get landingStatusLockedLine;

  /// Status when an https server has a self-signed certificate.
  ///
  /// In en, this message translates to:
  /// **'Found Stash, using its own certificate'**
  String get landingStatusOwnCertLine;

  /// Detail under the own-certificate status.
  ///
  /// In en, this message translates to:
  /// **'Connect to see it and trust it.'**
  String get landingStatusOwnCertBody;

  /// Status when the address answered like something else.
  ///
  /// In en, this message translates to:
  /// **'Something answered, but it isn’t Stash'**
  String get landingStatusNotStashLine;

  /// Detail when the address looks like the router.
  ///
  /// In en, this message translates to:
  /// **'{host} is usually your router. Stash runs on the PC where you installed it.'**
  String landingStatusNotStashRouter(String host);

  /// Detail when something else answered.
  ///
  /// In en, this message translates to:
  /// **'Stash normally uses port 9999. Check the port in the address.'**
  String get landingStatusNotStashPort;

  /// Status when nothing answered.
  ///
  /// In en, this message translates to:
  /// **'Nothing answered at {host}'**
  String landingStatusNothingLine(String host);

  /// Detail when nothing answered.
  ///
  /// In en, this message translates to:
  /// **'Is the PC on with Stash running?'**
  String get landingStatusNothingBody;

  /// Extra detail when the address is on another network range.
  ///
  /// In en, this message translates to:
  /// **'This phone is on {prefix}x, a different range, so that address can’t be reached from here.'**
  String landingStatusNothingSubnet(String prefix);

  /// Status when the phone is on mobile data.
  ///
  /// In en, this message translates to:
  /// **'This phone isn’t on Wi-Fi'**
  String get landingStatusOffWifiLine;

  /// Detail of the mobile-data status.
  ///
  /// In en, this message translates to:
  /// **'Addresses like 192.168.… only work on the same Wi-Fi as your PC.'**
  String get landingStatusOffWifiBody;

  /// Status for localhost or 127.x addresses.
  ///
  /// In en, this message translates to:
  /// **'That address means “this phone”. Use the address of the PC that runs Stash instead.'**
  String get landingStatusThisDevice;

  /// Status for the emulator host address.
  ///
  /// In en, this message translates to:
  /// **'10.0.2.2 only works inside the Android emulator.'**
  String get landingStatusEmulatorOnly;

  /// Status for a partial IP address.
  ///
  /// In en, this message translates to:
  /// **'Looks like the start of an address. Add the rest, like 192.168.1.20.'**
  String get landingStatusPartial;

  /// Status for an IP number over 255.
  ///
  /// In en, this message translates to:
  /// **'One of the four numbers is over 255. Check the address.'**
  String get landingStatusOver255;

  /// Status for a non-web scheme such as ftp.
  ///
  /// In en, this message translates to:
  /// **'“{scheme}://” isn’t a web address. Stash uses http or https.'**
  String landingStatusNotWeb(String scheme);

  /// Status for input that cannot be an address.
  ///
  /// In en, this message translates to:
  /// **'That doesn’t look like an address. It should look like 192.168.1.20 or mypc.local.'**
  String get landingStatusInvalid;

  /// Status for a port out of range.
  ///
  /// In en, this message translates to:
  /// **'The port must be between 1 and 65535. Stash normally uses 9999.'**
  String get landingStatusBadPort;

  /// Fix button that tries a suggested address.
  ///
  /// In en, this message translates to:
  /// **'Try {address}'**
  String landingFixTry(String address);

  /// Screen reader label of the suggested-address fix.
  ///
  /// In en, this message translates to:
  /// **'Try {address} instead'**
  String landingFixTrySemantic(String address);

  /// Fix button that scans the local network.
  ///
  /// In en, this message translates to:
  /// **'Find on my network'**
  String get landingFixFind;

  /// Screen reader label of the scan fix button.
  ///
  /// In en, this message translates to:
  /// **'Find Stash on my network'**
  String get landingFixFindSemantic;

  /// Fix button that opens the Wi-Fi settings.
  ///
  /// In en, this message translates to:
  /// **'Open Wi-Fi settings'**
  String get landingFixWifi;

  /// Screen reader label of the dot quick key.
  ///
  /// In en, this message translates to:
  /// **'Type dot'**
  String get landingKeyDotSemantic;

  /// Screen reader label of the colon quick key.
  ///
  /// In en, this message translates to:
  /// **'Type colon'**
  String get landingKeyColonSemantic;

  /// Screen reader label of the :9999 quick key.
  ///
  /// In en, this message translates to:
  /// **'Add port 9999'**
  String get landingKeyPortSemantic;

  /// Screen reader label of the network-prefix quick key.
  ///
  /// In en, this message translates to:
  /// **'Type {prefix}'**
  String landingKeyPrefixSemantic(String prefix);

  /// Address summary once Stash was found.
  ///
  /// In en, this message translates to:
  /// **'Stash {version} found'**
  String landingSummaryFound(String version);

  /// Address summary once Stash was found (no version).
  ///
  /// In en, this message translates to:
  /// **'Stash found'**
  String get landingSummaryFoundPlain;

  /// Address summary above the sign-in step.
  ///
  /// In en, this message translates to:
  /// **'Stash found. Sign in to continue.'**
  String get landingSummaryLocked;

  /// Address summary above the certificate step.
  ///
  /// In en, this message translates to:
  /// **'Stash found. It has its own certificate.'**
  String get landingSummaryOwnCert;

  /// Button on the address summary that goes back to the address.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get landingChange;

  /// Screen reader label of the Change button.
  ///
  /// In en, this message translates to:
  /// **'Change the address'**
  String get landingChangeSemantic;

  /// Sign-in step heading.
  ///
  /// In en, this message translates to:
  /// **'Sign in to this Stash'**
  String get landingSignInTitle;

  /// Sign-in step help.
  ///
  /// In en, this message translates to:
  /// **'Use your Stash web page sign-in. The app swaps it for a key and doesn’t keep your password.'**
  String get landingSignInHelp;

  /// Link on the sign-in step that switches to the API key.
  ///
  /// In en, this message translates to:
  /// **'Use an API key instead'**
  String get landingUseApiKey;

  /// Where the API key is in Stash.
  ///
  /// In en, this message translates to:
  /// **'In Stash: Settings, then Security, then API key'**
  String get landingApiKeyWhere;

  /// Link on the API-key form that switches back.
  ///
  /// In en, this message translates to:
  /// **'Use username and password instead'**
  String get landingUsePassword;

  /// Primary button of the sign-in step.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get landingSignIn;

  /// Certificate step heading.
  ///
  /// In en, this message translates to:
  /// **'Found Stash, using its own certificate'**
  String get landingTrustTitle;

  /// Certificate step explanation.
  ///
  /// In en, this message translates to:
  /// **'Normal for a Stash set up at home with https. Trust it and the app warns you if it changes.'**
  String get landingTrustBody;

  /// Expandable section with the certificate fingerprint.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get landingTrustDetails;

  /// Primary button of the certificate step.
  ///
  /// In en, this message translates to:
  /// **'Trust and connect'**
  String get landingTrustAccept;

  /// Secondary button of the certificate step.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get landingTrustNotNow;

  /// Connected screen heading.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get landingConnectedTitle;

  /// Connected screen line.
  ///
  /// In en, this message translates to:
  /// **'Stash {version} at {address}'**
  String landingConnectedBody(String version, String address);

  /// Label above the server name on the connected screen.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get landingConnectedName;

  /// Button that edits the server name on the connected screen.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get landingRename;

  /// Screen reader label of the Rename button.
  ///
  /// In en, this message translates to:
  /// **'Rename {name}'**
  String landingRenameSemantic(String name);

  /// Line under the progress bar on the connected screen.
  ///
  /// In en, this message translates to:
  /// **'Opening your library…'**
  String get landingOpening;

  /// Start screen link to the server list.
  ///
  /// In en, this message translates to:
  /// **'Use another server'**
  String get startUseAnother;

  /// Heading when the saved server does not answer.
  ///
  /// In en, this message translates to:
  /// **'{name} isn’t answering'**
  String startNotAnsweringTitle(String name);

  /// Line under the not-answering heading.
  ///
  /// In en, this message translates to:
  /// **'Saved address: {address}'**
  String startNotAnsweringBody(String address);

  /// Heading of the checklist when the saved server does not answer.
  ///
  /// In en, this message translates to:
  /// **'Quick checks'**
  String get startQuickChecks;

  /// First quick check.
  ///
  /// In en, this message translates to:
  /// **'Is the PC on and Stash running? Open it in a browser there to check.'**
  String get startCheckPc;

  /// Second quick check.
  ///
  /// In en, this message translates to:
  /// **'Is this phone on the same Wi-Fi as the PC?'**
  String get startCheckWifi;

  /// Second quick check when the phone is on mobile data.
  ///
  /// In en, this message translates to:
  /// **'This phone isn’t on Wi-Fi. Home addresses only work on the same Wi-Fi as the PC.'**
  String get startCheckOffWifi;

  /// Button that scans the local network for the saved server.
  ///
  /// In en, this message translates to:
  /// **'Look for it on my network'**
  String get startLookOnNetwork;

  /// Heading when the scan found the saved server at a new address.
  ///
  /// In en, this message translates to:
  /// **'Found {name}'**
  String startMovedTitle(String name);

  /// Line under the found-at-a-new-address heading.
  ///
  /// In en, this message translates to:
  /// **'Your PC got a new address on the Wi-Fi'**
  String get startMovedBody;

  /// Where the saved server is now.
  ///
  /// In en, this message translates to:
  /// **'Stash {version} at {address}'**
  String startMovedAt(String version, String address);

  /// Where the saved server is now (no version).
  ///
  /// In en, this message translates to:
  /// **'Stash at {address}'**
  String startMovedAtPlain(String address);

  /// Why the app thinks it is the same server.
  ///
  /// In en, this message translates to:
  /// **'It was at {old}. Your saved sign-in works there, so it’s your Stash.'**
  String startMovedExplain(String old);

  /// Moves the saved server to the address found.
  ///
  /// In en, this message translates to:
  /// **'Use new address'**
  String get startUseNewAddress;

  /// Dismisses the address found.
  ///
  /// In en, this message translates to:
  /// **'Not my Stash'**
  String get startNotMine;

  /// Inline message when moving the server failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the new address. Try again.'**
  String get startUseNewFailed;

  /// Heading of the Find-on-my-network sheet.
  ///
  /// In en, this message translates to:
  /// **'Stash on your Wi-Fi'**
  String get scanTitle;

  /// Scan in progress.
  ///
  /// In en, this message translates to:
  /// **'Looking on your Wi-Fi…'**
  String get scanSearching;

  /// Scan progress.
  ///
  /// In en, this message translates to:
  /// **'Checked {checked} of {total} addresses'**
  String scanProgress(int checked, int total);

  /// Scan result count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No Stash on your Wi-Fi} =1{1 Stash server on your Wi-Fi} other{{count} Stash servers on your Wi-Fi}}'**
  String scanFoundCount(int count);

  /// Help when the scan found nothing.
  ///
  /// In en, this message translates to:
  /// **'Only this Wi-Fi is checked. Stash on another port? Try another port or type the address.'**
  String get scanNoneHelp;

  /// Scan cannot run on mobile data.
  ///
  /// In en, this message translates to:
  /// **'Connect to your home Wi-Fi first'**
  String get scanNoWifi;

  /// Scan refused by the system.
  ///
  /// In en, this message translates to:
  /// **'Android blocked this app from your local network. Allow it in the app’s Android settings.'**
  String get scanBlocked;

  /// Scan row detail for an open server.
  ///
  /// In en, this message translates to:
  /// **'Stash {version} · open'**
  String scanOpen(String version);

  /// Scan row detail for an open server without a version.
  ///
  /// In en, this message translates to:
  /// **'Stash · open'**
  String get scanOpenPlain;

  /// Scan row detail for a server that needs sign-in.
  ///
  /// In en, this message translates to:
  /// **'Stash · password-protected'**
  String get scanLocked;

  /// Scan row detail for an https server with a self-signed certificate.
  ///
  /// In en, this message translates to:
  /// **'Stash has its own certificate'**
  String get scanOwnCert;

  /// Scan row note when the saved key works at that address.
  ///
  /// In en, this message translates to:
  /// **'Your saved sign-in works here'**
  String get scanSavedSignIn;

  /// Button that runs the scan again.
  ///
  /// In en, this message translates to:
  /// **'Look again'**
  String get scanLookAgain;

  /// Screen reader label of a scan result row.
  ///
  /// In en, this message translates to:
  /// **'{address}, {detail}'**
  String scanRowSemantic(String address, String detail);

  /// Screen reader label of the loading row at the end of the player's endless Up next list.
  ///
  /// In en, this message translates to:
  /// **'Loading more recommendations'**
  String get playerUpNextLoadingMore;

  /// Row at the end of the player's Up next list when a further page failed; a Try again button follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more recommendations'**
  String get playerUpNextMoreFailed;

  /// Counter shown while scrolling a filtered list (D52.10): position of the last fully visible item out of the server's total, both already grouped for the locale.
  ///
  /// In en, this message translates to:
  /// **'{position} / {total}'**
  String positionCounter(String position, String total);

  /// Screen-reader label and tooltip of the player's collapse chevron when it docks the video into the mini player (D52.8).
  ///
  /// In en, this message translates to:
  /// **'Minimize player'**
  String get playerMinimize;

  /// Screen-reader label of the mini player bar (D52.8); a tap expands it to the full player.
  ///
  /// In en, this message translates to:
  /// **'Mini player, {title}'**
  String miniPlayerLabel(String title);

  /// Screen-reader hint on the mini player bar: a double tap opens the full player again (D52.8).
  ///
  /// In en, this message translates to:
  /// **'Expand player'**
  String get miniPlayerExpand;

  /// Chip of a performer, studio, tag or group page (D52.3, YouTube channel style) that lists its scenes.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get entityChipVideos;

  /// Screen-reader label of the chip row on a performer, studio, tag or group page (D52.3).
  ///
  /// In en, this message translates to:
  /// **'{name} sections'**
  String entityChipsSemantic(String name);

  /// Label of the favorite button on a performer, studio or tag page while it is a favorite (D52.3); a tap removes it.
  ///
  /// In en, this message translates to:
  /// **'Favorited'**
  String get entityFavorited;

  /// Link after the short description on a performer, studio, tag or group page (D52.3); a tap opens the About chip, as YouTube's channel description does.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get entityDescriptionMore;

  /// Screen-reader label of the short description's more link on an entity page (D52.3).
  ///
  /// In en, this message translates to:
  /// **'More about {name}'**
  String entityDescriptionMoreSemantic(String name);

  /// Link at the end of a studio page's open About block (D251 Q2a A); a tap folds the block back into its About row.
  ///
  /// In en, this message translates to:
  /// **'less'**
  String get entityAboutLess;

  /// One part of the folded About row's line on a studio page with no description (D251), which lists what the block holds, for example Aliases, parent studio, details.
  ///
  /// In en, this message translates to:
  /// **'Aliases'**
  String get entityAboutPartAliases;

  /// Shown under the chips of a performer, studio, tag or group page when the selected chip has no items (D52.3).
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get entityNoContent;

  /// Settings > Data & storage row (D54.2, D68, D61): whether card previews play (held thumbnails anywhere; the centre card of one-column lists).
  ///
  /// In en, this message translates to:
  /// **'Preview videos on Home'**
  String get setAppHomePreviewsLabel;

  /// Settings > Data & storage, under Preview videos on Home (D54.2, D68): Off stops both hold-to-preview and autoplay; autoplay runs only in one-column lists.
  ///
  /// In en, this message translates to:
  /// **'Hold a thumbnail to preview it. One-column lists play the video in the middle, muted'**
  String get setAppHomePreviewsDesc;

  /// Preview videos on Home choice (D54.2/D59.9): play previews. A local app, so the choice ignores metered networks and Data Saver.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get setValueHomePreviewsOn;

  /// Preview videos on Home choice (D54.2/D59.9): never.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get setValueHomePreviewsOff;

  /// Screen-reader label of the Reels "Sort by" pill (D60.4).
  ///
  /// In en, this message translates to:
  /// **'Sort by: {sort}, {order}'**
  String reelsSortA11y(String sort, String order);

  /// Screen-reader label of the Reels "Filter" pill (D60.4).
  ///
  /// In en, this message translates to:
  /// **'Filter: {filter}'**
  String reelsFilterA11y(String filter);

  /// Screen-reader label of the Reels anchored sort window (D60.4).
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get reelsSortWindow;

  /// Screen-reader label of the Reels anchored filter window (D60.4).
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get reelsFilterWindow;

  /// Screen-reader announcement of the gallery position counter in the image viewer (D64), read once per page change.
  ///
  /// In en, this message translates to:
  /// **'Image {position} of {total}'**
  String imageCounterSemantic(int position, int total);

  /// Row in the player settings window (D60.3) that opens the video track list (shown only when the file has two or more).
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get playerSettingsQuality;

  /// Row in the player settings window (D60.3) that opens audio track, video scale, caption style and stats for nerds.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get playerSettingsMore;

  /// Screen-reader label of the back chevron at the top of a list inside the player settings window (D60.3).
  ///
  /// In en, this message translates to:
  /// **'Back from {title}'**
  String playerSettingsBack(String title);

  /// Settings > Servers action row and anchored-window title (D59.14): runs the saved-key LAN scan for the active server, which used to live on the removed server-not-answering screen.
  ///
  /// In en, this message translates to:
  /// **'Find my server'**
  String get serversFind;

  /// One quiet line under the Settings > Servers find-my-server scan when the scan finished with no Stash on this network (D59.14). No dialog.
  ///
  /// In en, this message translates to:
  /// **'Not found on this network'**
  String get serversFindNotFound;

  /// Settings > Data & storage row (D61): how much video the Reels and Feed load ahead.
  ///
  /// In en, this message translates to:
  /// **'Preload next videos'**
  String get setAppPreloadNextLabel;

  /// Settings > Data & storage, under Preload next videos (D61).
  ///
  /// In en, this message translates to:
  /// **'Loads the next videos ahead so they start instantly. Turn off on slow networks.'**
  String get setAppPreloadNextDesc;

  /// Preload next videos choice (D61): only the current video.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get setValuePreloadNextOff;

  /// Preload next videos choice (D61): today's behaviour.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get setValuePreloadNextNormal;

  /// Preload next videos choice (D61): loads further ahead where the device allows.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get setValuePreloadNextMore;

  /// Screen-reader label of a performer photo card, studio or tag banner, or group cover that opens the picture full screen when tapped (OC26).
  ///
  /// In en, this message translates to:
  /// **'View image'**
  String get entityViewImage;

  /// Screen-reader button label of a card's small performer circle, which opens that performer's page (D66.1, like YouTube's channel avatar).
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String openPerformerSemantic(String name);

  /// Switch in the player settings window (More) and Settings > Playback: a vertical swipe on the left half of the full-screen video changes this app's screen brightness (D67).
  ///
  /// In en, this message translates to:
  /// **'Swipe for brightness'**
  String get playerSwipeBrightness;

  /// Switch in the player settings window (More) and Settings > Playback: a vertical swipe on the right half of the full-screen video changes the media volume (D67).
  ///
  /// In en, this message translates to:
  /// **'Swipe for volume'**
  String get playerSwipeVolume;

  /// Description under the Swipe for brightness switch in Settings > Playback (D67).
  ///
  /// In en, this message translates to:
  /// **'In full screen, swipe up or down on the left half'**
  String get playerSwipeBrightnessDesc;

  /// Description under the Swipe for volume switch in Settings > Playback (D67).
  ///
  /// In en, this message translates to:
  /// **'In full screen, swipe up or down on the right half'**
  String get playerSwipeVolumeDesc;

  /// Screen-reader hint of a Feed video that is muted or not playing: a tap opens it in the full-screen player (D66.10, like X).
  ///
  /// In en, this message translates to:
  /// **'Plays full screen'**
  String get feedTapFullScreen;

  /// Gallery grid sort bubble (D72.4): plain-word order for a date-like sort in ascending order.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get gallerySortOldest;

  /// Gallery grid sort bubble (D72.4): plain-word order for a date-like sort in descending order.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get gallerySortNewest;

  /// Gallery grid sort bubble (D72.4): order for the "date added" sort in ascending order.
  ///
  /// In en, this message translates to:
  /// **'First added'**
  String get gallerySortFirstAdded;

  /// Gallery grid sort bubble (D72.4): order for the "date added" sort in descending order.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get gallerySortRecentlyAdded;

  /// Gallery grid sort bubble (D72.4): name order, ascending.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get gallerySortAz;

  /// Gallery grid sort bubble (D72.4): name order, descending.
  ///
  /// In en, this message translates to:
  /// **'Z–A'**
  String get gallerySortZa;

  /// Gallery grid sort bubble (D72.4): size/count order, ascending.
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get gallerySortSmallest;

  /// Gallery grid sort bubble (D72.4): size/count order, descending.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get gallerySortLargest;

  /// Gallery grid sort bubble (D72.4): score/count order, ascending.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get gallerySortLowest;

  /// Gallery grid sort bubble (D72.4): score/count order, descending.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get gallerySortHighest;

  /// Gallery grid sort bubble (D72.4): the random sort; it has no direction arrow.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get gallerySortRandom;

  /// Gallery grid sort bubble (D72.4): the sort direction read out in the button label.
  ///
  /// In en, this message translates to:
  /// **'ascending'**
  String get gallerySortDirectionAsc;

  /// Gallery grid sort bubble (D72.4): the sort direction read out in the button label.
  ///
  /// In en, this message translates to:
  /// **'descending'**
  String get gallerySortDirectionDesc;

  /// Screen-reader label of the gallery grid sort bubble (D72.4), e.g. "Sort: Newest, descending".
  ///
  /// In en, this message translates to:
  /// **'Sort: {order}, {direction}'**
  String gallerySortSemantics(String order, String direction);

  /// Browse hub modules (D72.3): heading above the user's own modules, under the Saved filters row.
  ///
  /// In en, this message translates to:
  /// **'Your hub'**
  String get browseHubModulesHeading;

  /// Browse hub modules (D72.3): button that opens the module editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get browseHubEdit;

  /// Browse hub modules (D72.3): screen-reader label of the Edit button.
  ///
  /// In en, this message translates to:
  /// **'Edit your Browse hub'**
  String get browseHubEditSemantic;

  /// Browse hub modules (D72.3): title of the full-page module editor.
  ///
  /// In en, this message translates to:
  /// **'Edit Browse'**
  String get browseHubEditTitle;

  /// Browse hub modules (D72.3): closes the module editor; changes are already kept.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get browseHubEditDone;

  /// Browse hub modules (D72.3): editor section of the modules on the hub, in order.
  ///
  /// In en, this message translates to:
  /// **'Shown in your hub'**
  String get browseHubShown;

  /// Browse hub modules (D72.3): editor section of the modules that can be added.
  ///
  /// In en, this message translates to:
  /// **'Add a module'**
  String get browseHubAddHeading;

  /// Browse hub modules (D72.3): editor action: back to the Balanced module set.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get browseHubReset;

  /// Browse hub modules (D72.3): toast after Reset to default.
  ///
  /// In en, this message translates to:
  /// **'Default modules restored'**
  String get browseHubRestored;

  /// Browse hub modules (D72.3): hub line when the user removed every module.
  ///
  /// In en, this message translates to:
  /// **'No modules yet. Tap Edit to add some.'**
  String get browseHubNoModules;

  /// Browse hub modules (D72.3): editor line when no module is on the hub.
  ///
  /// In en, this message translates to:
  /// **'Nothing shown yet. Add a module below.'**
  String get browseHubEditEmpty;

  /// Browse hub modules (D72.3): screen-reader label of a module row's drag handle.
  ///
  /// In en, this message translates to:
  /// **'Reorder {name}'**
  String browseHubDragSemantic(String name);

  /// Browse hub modules (D72.3): screen-reader label of a module row's remove button.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String browseHubRemoveSemantic(String name);

  /// Browse hub modules (D72.3): screen-reader label of a module in the Add a module list.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String browseHubAddSemantic(String name);

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get browseHubModuleSaved;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Recently added scenes'**
  String get browseHubModuleRecent;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get browseHubModuleContinue;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Random picks'**
  String get browseHubModuleRandom;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get browseHubModuleTop;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'A performer’s latest'**
  String get browseHubModulePerformer;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Tag or studio shelf'**
  String get browseHubModuleShelf;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'On this day'**
  String get browseHubModuleOnThisDay;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Unrated queue'**
  String get browseHubModuleUnrated;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Library stats'**
  String get browseHubModuleStats;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Recently played galleries'**
  String get browseHubModuleGalleries;

  /// Browse hub modules (D72.3): module name.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get browseHubModuleMarkers;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Your saved filters as cards; tap one to open that list.'**
  String get browseHubLineSavedFilters;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'The newest scenes first.'**
  String get browseHubLineRecent;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Scenes you stopped part-way, with their resume point.'**
  String get browseHubLineContinue;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'A random set; Reshuffle gives a new one.'**
  String get browseHubLineRandom;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Your highest-rated scenes, best first.'**
  String get browseHubLineTop;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Pick a performer; shows their newest scenes.'**
  String get browseHubLinePerformer;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Pick a tag or studio; shows what is new in it.'**
  String get browseHubLineShelf;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Scenes dated on today’s day and month in past years.'**
  String get browseHubLineOnThisDay;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Scenes you have not rated yet.'**
  String get browseHubLineUnrated;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Runtime, storage, this week and organized share.'**
  String get browseHubLineStats;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Galleries you opened lately on this device.'**
  String get browseHubLineGalleries;

  /// Browse hub modules (D72.3): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Your newest markers; a tap plays from the marker.'**
  String get browseHubLineMarkers;

  /// Browse hub modules (D72.3): heading of a performer's latest scenes.
  ///
  /// In en, this message translates to:
  /// **'Latest from {name}'**
  String browseHubPerformerTitle(String name);

  /// Browse hub modules (D72.3): heading of a tag or studio shelf.
  ///
  /// In en, this message translates to:
  /// **'New in {name}'**
  String browseHubShelfTitle(String name);

  /// Browse hub modules (D72.3): quiet empty line.
  ///
  /// In en, this message translates to:
  /// **'No saved filters yet'**
  String get browseHubEmptySaved;

  /// Browse hub modules (D72.3): quiet empty line.
  ///
  /// In en, this message translates to:
  /// **'No scenes yet'**
  String get browseHubEmptyScenes;

  /// Browse hub modules (D72.3): quiet empty line of Continue watching.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress'**
  String get browseHubEmptyContinue;

  /// Browse hub modules (D72.3): quiet empty line of Top rated.
  ///
  /// In en, this message translates to:
  /// **'No rated scenes yet'**
  String get browseHubEmptyTop;

  /// Browse hub modules (D72.3): quiet empty line of On this day.
  ///
  /// In en, this message translates to:
  /// **'Nothing from this day in past years'**
  String get browseHubEmptyOnThisDay;

  /// Browse hub modules (D72.3): quiet empty line of Unrated queue.
  ///
  /// In en, this message translates to:
  /// **'Every scene is rated'**
  String get browseHubEmptyUnrated;

  /// Browse hub modules (D72.3): quiet empty line of Recently played galleries.
  ///
  /// In en, this message translates to:
  /// **'Galleries you open show up here'**
  String get browseHubEmptyGalleries;

  /// Browse hub modules (D72.3): quiet empty line of Markers.
  ///
  /// In en, this message translates to:
  /// **'No markers yet'**
  String get browseHubEmptyMarkers;

  /// Browse hub modules (D72.3): quiet empty line of a performer, tag or studio module.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get browseHubEmptyPick;

  /// Browse hub modules (D72.3): quiet one-line failure of a module; a Retry link follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this'**
  String get browseHubLoadFailed;

  /// Browse hub modules (D72.3): Library stats cell: total scene runtime.
  ///
  /// In en, this message translates to:
  /// **'Runtime'**
  String get browseHubStatRuntime;

  /// Browse hub modules (D72.3): Library stats cell: total scene file size.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get browseHubStatStorage;

  /// Browse hub modules (D72.3): Library stats cell: scenes added in the last seven days.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get browseHubStatWeek;

  /// Browse hub modules (D72.3): Library stats cell: share of scenes marked organized.
  ///
  /// In en, this message translates to:
  /// **'Organized'**
  String get browseHubStatOrganized;

  /// Browse hub modules (D72.3): total runtime in whole hours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String browseHubHours(String hours);

  /// Browse hub modules (D72.3): scenes added in the last seven days.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String browseHubWeekValue(String count);

  /// Browse hub modules (D72.3): organized share.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String browseHubPercent(String percent);

  /// Browse hub modules (D72.3): screen-reader label of a Library stats cell.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String browseHubStatSemantic(String label, String value);

  /// Browse hub modules (D72.3): screen-reader label of a saved filter card.
  ///
  /// In en, this message translates to:
  /// **'{name}, {count} results'**
  String browseHubSavedCardSemantic(String name, String count);

  /// Browse hub modules (D72.3): title of the performer picker when adding A performer's latest.
  ///
  /// In en, this message translates to:
  /// **'Pick a performer'**
  String get browseHubPickPerformerTitle;

  /// Browse hub modules (D72.3): title of the picker when adding a Tag or studio shelf.
  ///
  /// In en, this message translates to:
  /// **'Pick a tag or studio'**
  String get browseHubPickShelfTitle;

  /// Settings > Feed & Reels row (D74): how tapping a gallery post in the Feed opens it.
  ///
  /// In en, this message translates to:
  /// **'Gallery posts open in'**
  String get settingsFeedGalleryOpenLabel;

  /// Settings > Feed & Reels, under Gallery posts open in (D74).
  ///
  /// In en, this message translates to:
  /// **'How a gallery post in the Feed opens'**
  String get settingsFeedGalleryOpenDesc;

  /// Gallery posts open in choice (D74): the full-screen theater over the Feed, today's behaviour and the default.
  ///
  /// In en, this message translates to:
  /// **'Theater'**
  String get settingsFeedGalleryOpenTheater;

  /// Gallery posts open in choice (D74): the app's regular gallery page, pushed like any page.
  ///
  /// In en, this message translates to:
  /// **'Gallery page'**
  String get settingsFeedGalleryOpenPage;

  /// Gallery posts open in choice (D74): the full-screen image viewer at the gallery's first image.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get settingsFeedGalleryOpenImages;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get forYouStyleHeading;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Used on Home, Reels and the Feed.'**
  String get forYouStyleSub;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get forYouStyleBalanced;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'A bit of everything.'**
  String get forYouStyleBalancedDesc;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get forYouStyleFresh;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'New and unwatched first.'**
  String get forYouStyleFreshDesc;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get forYouStyleFavorites;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Favorite performers and tags, top rated, close matches.'**
  String get forYouStyleFavoritesDesc;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Deep cuts'**
  String get forYouStyleDeepCuts;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Older, rarely played things you missed.'**
  String get forYouStyleDeepCutsDesc;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get forYouStyleCustom;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change from Balanced} other{{count} changes from Balanced}}'**
  String forYouStyleCustomChanged(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Back to your own settings'**
  String get forYouStyleCustomBack;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Move any slider to make your own'**
  String get forYouStyleCustomEmpty;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get forYouCustomize;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'all on Auto'**
  String get forYouCustomizeAllAuto;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{count} changed'**
  String forYouCustomizeChanged(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get forYouDiscoverFamiliar;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get forYouSliderFavorites;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Unwatched'**
  String get forYouSliderUnwatched;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get forYouSliderRecent;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get forYouSliderRating;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Popular (O-count)'**
  String get forYouSliderPopular;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Similar to what I like'**
  String get forYouSliderSimilar;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get forYouStopOff;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get forYouStopLess;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get forYouStopNormal;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get forYouStopMore;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Most'**
  String get forYouStopMost;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get forYouAuto;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Back to Auto'**
  String get forYouBackToAuto;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Auto is {stop}: {reason}'**
  String forYouAutoHint(String stop, String reason);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Auto would be {stop}.'**
  String forYouOwnHint(String stop);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'On Auto: {reason}'**
  String forYouOnAuto(String reason);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 favorite performer, studio or tag} other{{count} favorite performers, studios and tags}}'**
  String forYouWhyFavorites(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'no favorites yet'**
  String get forYouWhyNoFavorites;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{percent}% of scenes never played'**
  String forYouWhyUnwatched(int percent);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'newer items rank a little higher'**
  String get forYouWhyRecent;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'only {percent}% of scenes are rated'**
  String forYouWhyRatingFew(int percent);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{percent}% of scenes are rated'**
  String forYouWhyRating(int percent);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'few played scenes have an O-count'**
  String get forYouWhyPopularFew;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{percent}% of played scenes have an O-count'**
  String forYouWhyPopular(int percent);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'based on {count} likes and plays'**
  String forYouWhySimilar(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Reset to auto'**
  String get forYouResetSliders;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Home For you'**
  String get forYouHomeHeading;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get forYouHomeVideos;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get forYouHomeGalleries;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'A shelf of tall covers between videos'**
  String get forYouHomeGalleriesSub;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get forYouHomeMix;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{percent}% videos'**
  String forYouHomeMixValue(int percent);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'More galleries'**
  String get forYouHomeMoreGalleries;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'More videos'**
  String get forYouHomeMoreVideos;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Videos only. Keep at least one on.'**
  String get forYouHomeVideosOnly;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Galleries only: For you becomes rows of gallery covers. Keep at least one on.'**
  String get forYouHomeGalleriesOnly;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Keep at least one on'**
  String get forYouKeepOne;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get forYouLearningHeading;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get forYouLearningLabel;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get forYouLearnPaused;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get forYouLearnSlow;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get forYouLearnNormal;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get forYouLearnFast;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Very fast'**
  String get forYouLearnVeryFast;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'How strongly likes, skips and watches change picks.'**
  String get forYouLearningSub;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Nothing is learned while paused. Likes, mehs, More / Less and watches count when you resume.'**
  String get forYouPausedNote;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Never show'**
  String get forYouNeverShow;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get forYouNeverNothing;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 performer} other{{count} performers}}'**
  String forYouNeverPerformerCount(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 studio} other{{count} studios}}'**
  String forYouNeverStudioCount(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag} other{{count} tags}}'**
  String forYouNeverTagCount(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'These never appear in For you, Reels, the Feed or Up next. Browse and search still show them.'**
  String get forYouNeverIntro;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get forYouNeverPerformers;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get forYouNeverStudios;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get forYouNeverTags;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get forYouNeverNone;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Show {name} again'**
  String forYouNeverRemove(String name);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{name} can show again'**
  String forYouNeverCanShow(String name);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Add to Never show'**
  String get forYouNeverAddTitle;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Search performers, studios, tags'**
  String get forYouNeverSearchHint;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get forYouNeverFilterAll;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get forYouNeverAddButton;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get forYouNeverAdded;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{name} added to Never show'**
  String forYouNeverAddedToast(String name);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String forYouNeverRemovedToast(String name);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Performer · {count} scenes'**
  String forYouNeverPerformerResult(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Studio · {count} scenes'**
  String forYouNeverStudioResult(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Tag · {count} scenes'**
  String forYouNeverTagResult(int count);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get forYouNeverSearchEmpty;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Type a name to search'**
  String get forYouNeverSearchStart;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Reset all preferences?'**
  String get forYouResetTitle;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'For you style'**
  String get forYouQuickTitle;

  /// TalkBack custom action on the selected For you chip (D141): opens the algorithm quick window.
  ///
  /// In en, this message translates to:
  /// **'Choose For you algorithm'**
  String get homeForYouAlgorithmAction;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Pause learning'**
  String get forYouPauseLearning;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'All For you settings'**
  String get forYouAllSettings;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Style: {name}'**
  String forYouStyleToast(String name);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Learning paused'**
  String get forYouLearningPaused;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get forYouResume;

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Learning resumed ({speed})'**
  String forYouLearningResumed(String speed);

  /// For you settings (D77)
  ///
  /// In en, this message translates to:
  /// **'Feed mix'**
  String get forYouFeedMixHeading;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Go to performer'**
  String get cardMenuGoPerformer;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Go to studio'**
  String get cardMenuGoStudio;

  /// D216: TalkBack label of the studio name on a video card; tapping it opens the studio page
  ///
  /// In en, this message translates to:
  /// **'Studio: {name}, opens studio'**
  String mediaCardStudioTap(String name);

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Go to tag'**
  String get cardMenuGoTag;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get cardMenuRate;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Clear rating'**
  String get cardMenuClearRating;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'O-counter +1'**
  String get cardMenuOPlus;

  /// Card menu row (D260): play the list from this video
  ///
  /// In en, this message translates to:
  /// **'Play from here'**
  String get cardMenuPlayFromHere;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Open images'**
  String get cardMenuOpenImages;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'More like this'**
  String get forYouMoreLikeThis;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Less like this'**
  String get forYouLessLikeThis;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Never show'**
  String get forYouNeverShowMenu;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'You\'ll see more like this'**
  String get forYouMoreDone;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'You\'ll see less like this'**
  String get forYouLessDone;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Never showing {name}'**
  String forYouNeverShowing(String name);

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Never showing {name} +{count}'**
  String forYouNeverShowingMore(String name, int count);

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Saved. Learning is paused.'**
  String get forYouSavedPaused;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Never show in For you'**
  String get forYouNeverWindowTitle;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Never show'**
  String get forYouNeverConfirm;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Performer'**
  String get forYouNeverKindPerformer;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get forYouNeverKindStudio;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get forYouNeverKindTag;

  /// Card menu and For you feedback (D72.2, D77)
  ///
  /// In en, this message translates to:
  /// **'the library is still being read'**
  String get forYouWhyIndexing;

  /// Card menu of a performer, studio or tag that is a favorite (D72.2 kind variants).
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get cardMenuUnfavorite;

  /// Card menu of an image: opens its gallery (D72.2 kind variants).
  ///
  /// In en, this message translates to:
  /// **'Go to gallery'**
  String get cardMenuGoGallery;

  /// Card and page menu of a performer, studio or tag on the Never show list (D76.3).
  ///
  /// In en, this message translates to:
  /// **'Show in For you again'**
  String get forYouShowAgainMenu;

  /// Settings > Data & storage group holding the Preview videos on Home switch (dd-r2 N6).
  ///
  /// In en, this message translates to:
  /// **'Previews'**
  String get setGroupHomePreviewsLabel;

  /// Settings > Data & storage row (D61 leftover F11): whether the image viewer preloads its neighbours.
  ///
  /// In en, this message translates to:
  /// **'Preload nearby images'**
  String get setAppPreloadImagesLabel;

  /// Settings > Data & storage, under Preload nearby images (D61 leftover F11).
  ///
  /// In en, this message translates to:
  /// **'Loads the images next to the one on screen so swiping is instant. Off loads only the current image.'**
  String get setAppPreloadImagesDesc;

  /// Browse hub modules (D82.13): module name; a shelf of one saved filter's results.
  ///
  /// In en, this message translates to:
  /// **'Saved filter shelf'**
  String get browseHubModuleSavedFilter;

  /// Browse hub modules (D82.13): module description in the editor.
  ///
  /// In en, this message translates to:
  /// **'Pick a saved filter; shows its results as a shelf.'**
  String get browseHubLineSavedFilter;

  /// Browse hub modules (D82.13): quiet empty line of a saved filter shelf.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this saved filter'**
  String get browseHubEmptySavedFilter;

  /// Browse hub modules (D82.13): quiet line when the filter was deleted on the server.
  ///
  /// In en, this message translates to:
  /// **'This saved filter no longer exists'**
  String get browseHubSavedFilterGone;

  /// Browse hub modules (D82.13): action of a gone saved filter shelf, removing the module.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get browseHubSavedFilterRemove;

  /// Browse hub modules (D82.13): title of the saved filter picker when adding a Saved filter shelf.
  ///
  /// In en, this message translates to:
  /// **'Pick a saved filter'**
  String get browseHubPickSavedFilterTitle;

  /// Gallery page (D83.7): screen-reader label of the collapsed details summary line; a tap expands it in place.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get galleryDetailsShowSemantic;

  /// Gallery page (D83.7): screen-reader label of the expanded details summary line; a tap collapses it again.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get galleryDetailsHideSemantic;

  /// Hub module settings (D83.14): heading of the cards-per-shelf choice.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get browseHubSetCards;

  /// Hub module settings (D83.14): heading of the sort choice.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get browseHubSetSort;

  /// Hub module settings (D83.14): heading of the time range choice.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get browseHubSetTimeRange;

  /// Hub module settings (D83.14): sort direction for a date sort.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get browseHubSortNewestFirst;

  /// Hub module settings (D83.14): sort direction for a date sort.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get browseHubSortOldestFirst;

  /// Hub module settings (D83.14): sort direction for a rating sort.
  ///
  /// In en, this message translates to:
  /// **'Highest first'**
  String get browseHubSortHighestFirst;

  /// Hub module settings (D83.14): sort direction for a rating sort.
  ///
  /// In en, this message translates to:
  /// **'Lowest first'**
  String get browseHubSortLowestFirst;

  /// Hub module settings (D83.14): sort direction for a title sort.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get browseHubSortAToZ;

  /// Hub module settings (D83.14): sort direction for a title sort.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get browseHubSortZToA;

  /// Hub module settings (D83.14): time range choice of the last 30 days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get browseHubRangeDays30;

  /// Hub module settings (D83.14): time range choice of the current calendar year.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get browseHubRangeYear;

  /// Hub module settings (D83.14): time range choice of no limit (the default).
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get browseHubRangeAll;

  /// Hub module settings (D83.14): clears this module's settings back to the default.
  ///
  /// In en, this message translates to:
  /// **'Reset this module'**
  String get browseHubResetModule;

  /// Library stats settings (D83.14): one line under the title.
  ///
  /// In en, this message translates to:
  /// **'Pick the numbers to show. Drag to reorder.'**
  String get browseHubStatsSettingsSub;

  /// Library stats settings (D83.14): how many numbers show and the cells per row.
  ///
  /// In en, this message translates to:
  /// **'{shown} shown · {rows} per row'**
  String browseHubStatsShownCount(String shown, String rows);

  /// Library stats module (D83.14): quiet line when the user picked no numbers.
  ///
  /// In en, this message translates to:
  /// **'No numbers chosen yet'**
  String get browseHubStatsNoneShown;

  /// Library stats settings (D83.14): full name of the this-week number.
  ///
  /// In en, this message translates to:
  /// **'Scenes this week'**
  String get browseHubStatWeekLong;

  /// Library stats settings (D83.14): full name of the organized-share number.
  ///
  /// In en, this message translates to:
  /// **'Organized %'**
  String get browseHubStatOrganizedLong;

  /// Library stats (D83.14): total scene count.
  ///
  /// In en, this message translates to:
  /// **'Total scenes'**
  String get browseHubStatScenes;

  /// Library stats (D83.14): scenes at or above the favorite rating.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get browseHubStatFavorites;

  /// Library stats (D83.14): total gallery count.
  ///
  /// In en, this message translates to:
  /// **'Galleries'**
  String get browseHubStatGalleries;

  /// Library stats (D83.14): total image count.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get browseHubStatImages;

  /// Library stats (D83.14): total performer count.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get browseHubStatPerformers;

  /// Library stats (D83.14): scenes with no rating.
  ///
  /// In en, this message translates to:
  /// **'Unrated'**
  String get browseHubStatUnrated;

  /// Edit Browse (D83.14): screen-reader label of a module's settings gear and row.
  ///
  /// In en, this message translates to:
  /// **'Settings for {name}'**
  String browseHubModuleSettingsSemantic(String name);

  /// For you (D83.6): name of the own style kept from the old Custom.
  ///
  /// In en, this message translates to:
  /// **'My style'**
  String get forYouMyStyle;

  /// For you (D83.6): badge on a built-in style the user changed.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get forYouStyleEdited;

  /// For you (D83.6): line under an edited built-in style.
  ///
  /// In en, this message translates to:
  /// **'Edited: {changes}'**
  String forYouStyleEditedLine(String changes);

  /// For you (D83.6): one change, e.g. 'Rating Most'.
  ///
  /// In en, this message translates to:
  /// **'{name} {value}'**
  String forYouStylePart(String name, String value);

  /// For you (D83.6): a changed Discover value, e.g. 'Discover 65'.
  ///
  /// In en, this message translates to:
  /// **'Discover {value}'**
  String forYouStyleDiscoverValue(int value);

  /// For you (D83.6): line under an own style with nothing changed.
  ///
  /// In en, this message translates to:
  /// **'All sliders on Auto'**
  String get forYouStyleOwnAllAuto;

  /// For you (D83.6): heading over the user's own styles.
  ///
  /// In en, this message translates to:
  /// **'Your styles'**
  String get forYouYourStyles;

  /// For you (D83.6): row and dialog title that makes an own style.
  ///
  /// In en, this message translates to:
  /// **'New style'**
  String get forYouNewStyle;

  /// For you (D83.6): style menu item.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get forYouStyleMenuEdit;

  /// For you (D83.6): style menu item.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get forYouStyleMenuDuplicate;

  /// For you (D83.6): built-in style menu item and editor button.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get forYouStyleMenuReset;

  /// For you (D83.6): own style menu item and dialog button.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get forYouStyleMenuRename;

  /// For you (D83.6): own style menu item.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get forYouStyleMenuDelete;

  /// For you (D83.6): screen-reader label of a style's menu button.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String forYouStyleMore(String name);

  /// For you (D83.6): name of a duplicated style.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String forYouStyleCopyName(String name);

  /// For you (D83.6): toast after Duplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String forYouStyleAdded(String name);

  /// For you (D83.6): toast after Delete (with Undo).
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String forYouStyleDeleted(String name);

  /// For you (D83.6): toast after Reset to default.
  ///
  /// In en, this message translates to:
  /// **'{name} is back to its default'**
  String forYouStyleResetDone(String name);

  /// For you (D83.6): line in the New style dialog.
  ///
  /// In en, this message translates to:
  /// **'Starts from {name}. Give it a name.'**
  String forYouStyleNewSub(String name);

  /// For you (D83.6): Rename dialog title.
  ///
  /// In en, this message translates to:
  /// **'Rename style'**
  String get forYouStyleRenameTitle;

  /// For you (D83.6): name field label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get forYouStyleNameLabel;

  /// For you (D83.6): New style dialog button.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get forYouStyleCreate;

  /// For you (D83.6): style editor page title.
  ///
  /// In en, this message translates to:
  /// **'Edit style'**
  String get forYouEditStyleTitle;

  /// For you (D83.6): hint under a slider changed from the built-in's value.
  ///
  /// In en, this message translates to:
  /// **'Default: {value}'**
  String forYouStyleChangedHint(String value);

  /// For you (D83.6): changes from a built-in's default.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No changes} =1{1 change} other{{count} changes}}'**
  String forYouStyleChanges(int count);

  /// For you (D83.6): line under Customize, e.g. 'Fresh · 2 changed'.
  ///
  /// In en, this message translates to:
  /// **'{name}, {state}'**
  String forYouCustomizeStyle(String name, String state);

  /// Reels (D85.2): Filter window action that turns every quick filter off.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get reelsQuickClear;

  /// Reels (D85.2): quick filter that keeps videos shorter than the threshold.
  ///
  /// In en, this message translates to:
  /// **'Under {seconds} s'**
  String reelsQuickShort(String seconds);

  /// Reels (D85.2): quick filter that keeps scenes with no plays.
  ///
  /// In en, this message translates to:
  /// **'Unwatched'**
  String get reelsQuickUnwatched;

  /// Reels (D85.2): quick filter that keeps liked scenes.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get reelsQuickFavorites;

  /// Reels (D85.2): name of the Recently added quick filter in Settings.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get reelsQuickRecentName;

  /// Search (D87, S5): the search field's hint.
  ///
  /// In en, this message translates to:
  /// **'Search your library'**
  String get searchHintLibrary;

  /// Search (D87.1): the kind chip that shows every kind, ranked.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchChipAll;

  /// Search (D87.1): TalkBack label of a kind chip.
  ///
  /// In en, this message translates to:
  /// **'{kind}, {count, plural, =0{no results} =1{1 result} other{{count} results}}'**
  String searchChipSemantic(String kind, int count);

  /// Search (D87.3): first suggestion row, runs the full search for the typed words.
  ///
  /// In en, this message translates to:
  /// **'Search “{query}”'**
  String searchFor(String query);

  /// Search (D87.3): TalkBack label of a suggestion's fill arrow.
  ///
  /// In en, this message translates to:
  /// **'Put {name} in the search field'**
  String searchFillSemantic(String name);

  /// Search (D87.4): shows every recent search.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String searchRecentShowAll(int count);

  /// Search (D87.4): back to the five newest recent searches.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get searchRecentShowFewer;

  /// Search (D87.4): heading of the kind chips before typing.
  ///
  /// In en, this message translates to:
  /// **'Search in'**
  String get searchInTitle;

  /// Search (D87.4): heading of favourite and most played performers.
  ///
  /// In en, this message translates to:
  /// **'Your performers'**
  String get searchYourPerformers;

  /// Search (D87.4): heading of the tags with the most scenes.
  ///
  /// In en, this message translates to:
  /// **'Top tags'**
  String get searchTopTags;

  /// Search (D87.2): top result button that opens the performer, studio, tag or group page.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get searchTopOpen;

  /// Search (D87.2): TalkBack label of the top result row.
  ///
  /// In en, this message translates to:
  /// **'Top result: {name}'**
  String searchTopResultSemantic(String name);

  /// Search (D87.2): TalkBack label of the top result's Play all.
  ///
  /// In en, this message translates to:
  /// **'Play all scenes with {name}'**
  String searchPlayAllSemantic(String name);

  /// Search (D87.2): heading of the top result's scenes, read by id.
  ///
  /// In en, this message translates to:
  /// **'Scenes with {name}'**
  String searchScenesWith(String name);

  /// Search (D87.1): section link that opens the whole list.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String searchAllCount(String count);

  /// Search (D87.1): TalkBack label of a section's All link.
  ///
  /// In en, this message translates to:
  /// **'Show all {kind}'**
  String searchAllSemantic(String kind);

  /// Search (D87.6): shown when a search got no answer after 4 s, with Retry.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search.'**
  String get searchStalled;

  /// Search (S9): nothing matched the words; closest names follow.
  ///
  /// In en, this message translates to:
  /// **'No exact matches'**
  String get searchNoExact;

  /// Search (S9): heading of names that match the first letters.
  ///
  /// In en, this message translates to:
  /// **'Closest names'**
  String get searchClosest;

  /// Search (S9): opens every scene when nothing matched.
  ///
  /// In en, this message translates to:
  /// **'Browse all scenes'**
  String get searchBrowseAllScenes;

  /// Search (D87.1): opens the filter of a kind's list inside search.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get searchFilterLabel;

  /// Search (D87.1): TalkBack label of the sort button of a kind's list.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String searchSortSemantic(String sort);

  /// Scan progress when several ports are tried per host (D85.4).
  ///
  /// In en, this message translates to:
  /// **'Checked {checked} of {total} addresses. Ports: {ports}.'**
  String scanProgressPorts(int checked, int total, String ports);

  /// Scan action that opens the custom-port field (D85.4).
  ///
  /// In en, this message translates to:
  /// **'Try another port'**
  String get scanCustomPort;

  /// Scan action label while a custom port is part of the scan.
  ///
  /// In en, this message translates to:
  /// **'Trying port {port}'**
  String scanCustomPortActive(String port);

  /// Label of the custom-port field in the scan panel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get scanCustomPortLabel;

  /// Button that rescans including the typed port.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanCustomPortGo;

  /// Error under the custom-port field for a bad port.
  ///
  /// In en, this message translates to:
  /// **'Enter a port from 1 to 65535'**
  String get scanCustomPortInvalid;

  /// One-line hint when nothing was found on the LAN and Tailscale is on or the saved server is 100.x (D85.4). Tailnets are never scanned.
  ///
  /// In en, this message translates to:
  /// **'Tailscale is on. Stash on another network? Type its Tailscale name or 100.x address.'**
  String get scanTailscaleHint;

  /// Quiet offer when the saved server is recognised at a new address (D85.4).
  ///
  /// In en, this message translates to:
  /// **'Your Stash moved to {address}'**
  String movedRecoverOffer(String address);

  /// Button that moves the saved server to the found address.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get movedRecoverSwitch;

  /// Search (D87.2, review r2 P3-2): heading of a tag top result's scenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes tagged {name}'**
  String searchScenesTagged(String name);

  /// Search (D87.2, review r2 P3-2): heading of a studio top result's scenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes from {name}'**
  String searchScenesFrom(String name);

  /// Search (D87.2, review r2 P3-2): heading of a group top result's scenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes in {name}'**
  String searchScenesIn(String name);

  /// Search (D87.1, review r2 P3-5): sort button of a kind's list when it is sorted by date, newest first.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get searchSortNewest;

  /// Search (D87.1, review r2 P3-5): sort button of a kind's list when it is sorted by date, oldest first.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get searchSortOldest;

  /// Quiet line when one password-protected Stash answered at another address (D89.4 A). Nothing secret has been sent yet.
  ///
  /// In en, this message translates to:
  /// **'Your Stash may have moved'**
  String get movedRecoverMaybe;

  /// Quiet line when several password-protected Stash servers answered at other addresses (D89.4 A).
  ///
  /// In en, this message translates to:
  /// **'{count} Stash servers answered'**
  String movedRecoverMany(int count);

  /// Button on the quiet moved-server line: only this tap sends the saved sign-in, to the one address checked (D89.4 A).
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get movedRecoverCheck;

  /// Shown while the saved sign-in is tried at the one address the user tapped (D89.4 A).
  ///
  /// In en, this message translates to:
  /// **'Checking {address} with your saved sign-in…'**
  String movedRecoverChecking(String address);

  /// Under the list of answering Stash servers in the moved-server window (D89.4 A).
  ///
  /// In en, this message translates to:
  /// **'Tap one to check it with your saved sign-in.'**
  String get movedRecoverPick;

  /// Shown when the checked address did not prove to be the saved server (D89.4 A).
  ///
  /// In en, this message translates to:
  /// **'That isn’t your Stash. Your saved sign-in didn’t prove it.'**
  String get movedRecoverNotYours;

  /// Player settings window (D89.2): last row of the gear's More list; opens Settings > Playback.
  ///
  /// In en, this message translates to:
  /// **'More player settings'**
  String get playerMoreSettings;

  /// Feed settings sheet (D89.2): last row; opens Settings > Feed & Reels.
  ///
  /// In en, this message translates to:
  /// **'More Feed settings'**
  String get feedMoreSettings;

  /// Suggestion row under a scene title the user opened on this device today (D92 Q2 C): Scene, opened today.
  ///
  /// In en, this message translates to:
  /// **'opened today'**
  String get searchOpenedToday;

  /// Same row, opened yesterday (D92 Q2 C).
  ///
  /// In en, this message translates to:
  /// **'opened yesterday'**
  String get searchOpenedYesterday;

  /// Same row, 2 to 6 days ago (D92 Q2 C).
  ///
  /// In en, this message translates to:
  /// **'opened {days} days ago'**
  String searchOpenedDaysAgo(int days);

  /// Same row, 7 to 13 days ago (D92 Q2 C).
  ///
  /// In en, this message translates to:
  /// **'opened last week'**
  String get searchOpenedLastWeek;

  /// Same row, 14 to 60 days ago (D92 Q2 C).
  ///
  /// In en, this message translates to:
  /// **'opened {weeks} weeks ago'**
  String searchOpenedWeeksAgo(int weeks);

  /// Same row, more than 60 days ago (D92 Q2 C).
  ///
  /// In en, this message translates to:
  /// **'opened a while ago'**
  String get searchOpenedEarlier;

  /// Settings (D90 2b): the Reels row that switches edge-to-edge videos; off fits the whole video between the status bar and the bottom bar.
  ///
  /// In en, this message translates to:
  /// **'Reels fill the screen'**
  String get reelsFillScreen;

  /// Settings (D263): the Reels row that hides the buttons and titles over the video after a few seconds.
  ///
  /// In en, this message translates to:
  /// **'Hide controls while watching'**
  String get reelsHideControls;

  /// Card ⋮ menu (D93 1 A): opens the shared tag picker for a scene or gallery card; greyed offline.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get cardMenuAddTag;

  /// Browse selection bar (D93 6 C): opens the shared tag picker in tri-state mode.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get browseSelectionTag;

  /// Shared tag picker title (D93 2 A).
  ///
  /// In en, this message translates to:
  /// **'Add tags'**
  String get tagPickerAddTitle;

  /// Shared tag picker title over a Browse selection (D93 6 C); {items} is a count with its kind, e.g. "3 scenes".
  ///
  /// In en, this message translates to:
  /// **'Tags of {items}'**
  String tagPickerBulkTitle(String items);

  /// Tag picker section (D93 2): tags this device added lately, stored locally per server.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get tagPickerRecent;

  /// Tag picker section (D93 2): the server's top tags by scene count, one page.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get tagPickerMostUsed;

  /// Tag picker section (D93 2): the name-sorted search results below Recent and Most used.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get tagPickerAllTags;

  /// Tag picker legend in tri-state mode (D93 6 C): live state, and the tap cycle.
  ///
  /// In en, this message translates to:
  /// **'Tap a box to add, remove or keep.'**
  String get tagPickerTriLegend;

  /// Tri-state picker footer (D93 6 C): how many tags will change.
  ///
  /// In en, this message translates to:
  /// **'{count} changes'**
  String tagPickerChanges(int count);

  /// Tri-state picker footer (D93 6 C): nothing ticked; Done is disabled.
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get tagPickerNoChanges;

  /// Confirm before creating a missing tag (D93 3 B).
  ///
  /// In en, this message translates to:
  /// **'Create a new tag?'**
  String get tagPickerCreateTitle;

  /// Body of the create-tag confirmation (D93 3 B).
  ///
  /// In en, this message translates to:
  /// **'It’s added to your Stash and shows in every picker and filter.'**
  String get tagPickerCreateBody;

  /// Card-menu tag toast (D93 5 A): the tags just added, e.g. "Added Golden brown".
  ///
  /// In en, this message translates to:
  /// **'Added {names}'**
  String tagPickerAdded(String names);

  /// Card-menu tag toast (D93 5 A): the tags just removed.
  ///
  /// In en, this message translates to:
  /// **'Removed {names}'**
  String tagPickerRemoved(String names);

  /// Card-menu tag toast (D93 5 A): tags added and removed in one save.
  ///
  /// In en, this message translates to:
  /// **'Tags updated'**
  String get tagPickerUpdated;

  /// Card-menu tag picker (D93 5 A): the write failed; the picker keeps the ticks.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save'**
  String get tagPickerSaveFailed;

  /// Filter window main button (D90 1b A): how many items the pending filter shows; kind is the lowercase singular for 1, plural otherwise.
  ///
  /// In en, this message translates to:
  /// **'Show {count} {kind}'**
  String browseFilterShow(int count, String kind);

  /// Filter window main button while the count is unknown (the count query failed); kind is the lowercase plural.
  ///
  /// In en, this message translates to:
  /// **'Show {kind}'**
  String browseFilterShowUnknown(String kind);

  /// Filter window yes/no editor: no criterion.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get browseFilterAny;

  /// Filter window: first chip, opens the saved filters (D90 1a B).
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get browseFilterSavedChip;

  /// Filter window row whose editor is open: tapping closes it.
  ///
  /// In en, this message translates to:
  /// **'Close {label}'**
  String browseFilterEditorOpen(String label);

  /// Button in the moved-server window naming one address: the only tap that sends the saved sign-in there (D89.4 A).
  ///
  /// In en, this message translates to:
  /// **'Check with your saved sign-in'**
  String get movedRecoverCheckSignIn;

  /// Under the one address the moved-server window names, before anything is sent (D89.4 A).
  ///
  /// In en, this message translates to:
  /// **'Your saved sign-in is sent to this address only when you tap the button below.'**
  String get movedRecoverOneNote;

  /// Reels (D101): short note at the top after a pinch out fills the screen when the picture barely changes; also announced by screen readers.
  ///
  /// In en, this message translates to:
  /// **'Filled'**
  String get reelsPinchFilled;

  /// Reels (D101): short note at the top after a pinch in fits the whole video when the picture barely changes; also announced by screen readers.
  ///
  /// In en, this message translates to:
  /// **'Fitted'**
  String get reelsPinchFitted;

  /// About page (D101 Q4 A): group heading for the project links.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get adminAboutLinks;

  /// About page (D101 Q4 A): opens the project's source repository.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get adminAboutLinkSource;

  /// About page (D101 Q4 A): opens the project's issue tracker.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get adminAboutLinkIssues;

  /// About page (D101 Q4 A): the privacy line under the links.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves your phone except to your Stash server.'**
  String get adminAboutPrivacy;

  /// Support page (D101 Q2 B): app-bar title.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// Support page (D101 Q2 B): heading above the thank-you line.
  ///
  /// In en, this message translates to:
  /// **'Support Toasty Stash'**
  String get supportHero;

  /// Support page (D101 Q2 B): first half of the thank-you line.
  ///
  /// In en, this message translates to:
  /// **'Toasty Stash is free, has no ads and keeps your library to yourself.'**
  String get supportThanks;

  /// Support page (D101 Q2 B): second half of the thank-you line.
  ///
  /// In en, this message translates to:
  /// **'If it is useful to you, you can chip in.'**
  String get supportThanksCta;

  /// Support page (D101 Q2 B): primary button; opens Patreon in the browser.
  ///
  /// In en, this message translates to:
  /// **'Support on Patreon'**
  String get supportPatreonButton;

  /// Support page (D101 Q2 B): note under the button; says the link leaves the app and unlock nothing.
  ///
  /// In en, this message translates to:
  /// **'Opens in your browser. Nothing is unlocked in the app; it is the same for everyone.'**
  String get supportBrowserNote;

  /// Support page: the line at the end of the page.
  ///
  /// In en, this message translates to:
  /// **'Your support helps develop and maintain the app.'**
  String get supportPaysBody;

  /// Gallery posts open in choice (D99.5, was Theater): the viewer showing the gallery's photos in pages. The default.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get settingsFeedGalleryOpenGrid;

  /// Gallery posts open in choice (D99.5, was Images): the viewer at the gallery's first photo.
  ///
  /// In en, this message translates to:
  /// **'First image'**
  String get settingsFeedGalleryOpenFirstImage;

  /// Image viewer details, top right button (D99.3): back to the gallery's photos in pages.
  ///
  /// In en, this message translates to:
  /// **'Show grid'**
  String get imageShowGrid;

  /// Image viewer grid mode (D99): the bar's Options button and its sheet title (full resolution, slideshow, grid size, sort).
  ///
  /// In en, this message translates to:
  /// **'Grid options'**
  String get imageGridOptions;

  /// Image viewer grid mode (D99): the bar's close button, back to the page it was opened from.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get imageGridClose;

  /// Browse search field (D102.5 A): first suggestion row; filters the current list with the typed words, keeping its filters and sort. kind is the lowercase plural kind.
  ///
  /// In en, this message translates to:
  /// **'Filter {kind} by “{query}”'**
  String browseSearchFilterRow(String kind, String query);

  /// Browse search field (D140 Q3 B): last suggestion row; opens global search (every kind) with the typed words. Replaces the More menu's Search everything.
  ///
  /// In en, this message translates to:
  /// **'Search everything for “{query}”'**
  String browseSearchEverythingRow(String query);

  /// About row (D103): idle title; tapping asks GitHub for the latest release.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateCheckTitle;

  /// About row (D103): idle subtitle.
  ///
  /// In en, this message translates to:
  /// **'Only when you tap. Nothing is checked in the background.'**
  String get updateCheckDesc;

  /// About row (D103): while the release lookup runs.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get updateChecking;

  /// About row (D103): the installed version is the newest.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get updateUpToDate;

  /// About row (D103): subtitle after an up-to-date check.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version ({version}). Tap to check again.'**
  String updateUpToDateDesc(String version);

  /// About row (D103): a newer stable release exists (quiet row).
  ///
  /// In en, this message translates to:
  /// **'Update available: {version}'**
  String updateAvailable(String version);

  /// About row (D103): subtitle of the available row.
  ///
  /// In en, this message translates to:
  /// **'Tap to download and install'**
  String get updateAvailableDesc;

  /// About row (D103): while the APK downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloading {version}…'**
  String updateDownloading(String version);

  /// About row (D103): download progress in megabytes.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} MB'**
  String updateProgressMb(String done, String total);

  /// About row (D103): download progress when the total is unknown.
  ///
  /// In en, this message translates to:
  /// **'{done} MB'**
  String updateProgressMbOnly(String done);

  /// About row (D103): tooltip of the cancel button while downloading.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get updateCancel;

  /// About row (D103): the update is with Android's installer.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updateInstalling;

  /// About row (D103): subtitle while installing.
  ///
  /// In en, this message translates to:
  /// **'Android is installing the update. Toasty Stash closes when it is done; open it again afterward.'**
  String get updateInstallingDesc;

  /// About row (D103): install permission missing.
  ///
  /// In en, this message translates to:
  /// **'Allow Toasty Stash to install updates'**
  String get updatePermissionTitle;

  /// About row (D103): explains the install-unknown-apps permission.
  ///
  /// In en, this message translates to:
  /// **'Android asks for your OK once. On the next screen, turn on “Allow from this source”, then come back here.'**
  String get updatePermissionDesc;

  /// About row (D103): button to Android's install-unknown-apps page.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get updatePermissionOpen;

  /// About row (D103): subtitle of a failed step.
  ///
  /// In en, this message translates to:
  /// **'Tap to try again'**
  String get updateTapRetry;

  /// About row (D103): the release lookup could not reach GitHub.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check: no connection'**
  String get updateErrOffline;

  /// About row (D103): GitHub answered with an error or rate limit.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check: GitHub didn\'t answer properly. Try again later.'**
  String get updateErrService;

  /// About row: GitHub answered 404 for the latest release, so none exists yet.
  ///
  /// In en, this message translates to:
  /// **'No release has been published yet'**
  String get updateErrNoRelease;

  /// About row (D103): no APK matches the phone.
  ///
  /// In en, this message translates to:
  /// **'This release has no download for your phone'**
  String get updateErrNoAsset;

  /// About row (D103): the download failed; a retry resumes it.
  ///
  /// In en, this message translates to:
  /// **'The download stopped'**
  String get updateErrDownload;

  /// About row (D103): the APK's signing certificate differs from the installed app's.
  ///
  /// In en, this message translates to:
  /// **'Not installed: the file isn\'t signed by the same key as this app'**
  String get updateErrSignature;

  /// About row (D103): the APK's version code is not higher.
  ///
  /// In en, this message translates to:
  /// **'Not installed: the file isn\'t newer than this version'**
  String get updateErrNotNewer;

  /// About row (D103): the installer failed.
  ///
  /// In en, this message translates to:
  /// **'Android couldn\'t install the update'**
  String get updateErrInstall;

  /// About (D103 Q6 B): small tag on the What's new row until the page is opened.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get updateNewTag;

  /// About page privacy line while the updater is on (D103): names the one tap that contacts GitHub.
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves your phone except to your Stash server, and to GitHub when you tap Check for updates.'**
  String get adminAboutPrivacyUpdates;

  /// Appearance (D96): theme mode row.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeModeDark;

  /// Appearance (D96): theme mode row.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeModeLight;

  /// Appearance (D96.3A): the look follows the phone's dark or light mode.
  ///
  /// In en, this message translates to:
  /// **'Follow phone setting'**
  String get settingsThemeModeSystem;

  /// Appearance: list of dark looks.
  ///
  /// In en, this message translates to:
  /// **'Dark look'**
  String get settingsLookDark;

  /// Appearance: list of light looks.
  ///
  /// In en, this message translates to:
  /// **'Light look'**
  String get settingsLookLight;

  /// Appearance: dark look used while the phone is in dark mode.
  ///
  /// In en, this message translates to:
  /// **'Dark look (phone in dark mode)'**
  String get settingsLookDarkPhone;

  /// Appearance: light look used while the phone is in light mode.
  ///
  /// In en, this message translates to:
  /// **'Light look (phone in light mode)'**
  String get settingsLookLightPhone;

  /// Look name (D96.4): the former Natural Dim.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get settingsLookNavy;

  /// Look name (D96.4): the pre-D40 palette.
  ///
  /// In en, this message translates to:
  /// **'Stash classic'**
  String get settingsLookStashClassic;

  /// Look name (D96.1).
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get settingsLookGraphite;

  /// Look name (D96.1): pure black ground.
  ///
  /// In en, this message translates to:
  /// **'Black (OLED)'**
  String get settingsLookBlack;

  /// Look name (D96.2): grey-white ground.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get settingsLookSoft;

  /// Look name (D96.2): warm light look.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get settingsLookPaper;

  /// Look name (D132.6): the caramel and charcoal look with the amber accent.
  ///
  /// In en, this message translates to:
  /// **'Toasty'**
  String get settingsLookToasty;

  /// Look name (D132.6): the cream light variant of Toasty.
  ///
  /// In en, this message translates to:
  /// **'Toasty Light'**
  String get settingsLookToastyLight;

  /// Theme editor start-from chip.
  ///
  /// In en, this message translates to:
  /// **'Natural Dark'**
  String get settingsThemeChipNaturalDark;

  /// Slider: how light the background ladder is.
  ///
  /// In en, this message translates to:
  /// **'Background depth'**
  String get settingsThemeDepth;

  /// Depth slider value.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String settingsThemeDepthStep(int step, int total);

  /// Slider (D101.3): cool to warm tint of light looks.
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get settingsThemeWarmth;

  /// Warmth slider end label.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get settingsThemeCool;

  /// Warmth slider end label.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get settingsThemeWarm;

  /// Warmth slider value.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get settingsThemeWarmthNeutral;

  /// Warmth slider value at the warm end (the Paper look).
  ///
  /// In en, this message translates to:
  /// **'Warm (Paper)'**
  String get settingsThemeWarmthPaper;

  /// Warmth slider value; n is like +1.
  ///
  /// In en, this message translates to:
  /// **'Warm {n}'**
  String settingsThemeWarmthWarm(String n);

  /// Warmth slider value; n is like -1.
  ///
  /// In en, this message translates to:
  /// **'Cool {n}'**
  String settingsThemeWarmthCool(String n);

  /// Row at the end of the look lists (D101.2).
  ///
  /// In en, this message translates to:
  /// **'New theme'**
  String get settingsThemeNew;

  /// Default name of a new custom theme.
  ///
  /// In en, this message translates to:
  /// **'New theme {n}'**
  String settingsThemeNewName(int n);

  /// Shown on the New theme row when the limit is reached (D101.6).
  ///
  /// In en, this message translates to:
  /// **'Up to {max} themes'**
  String settingsThemeLimit(int max);

  /// Subtitle of a custom theme row.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get settingsThemeCustomTag;

  /// Name of a duplicated custom theme.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String settingsThemeCopyName(String name);

  /// TalkBack label of the menu on a custom theme row.
  ///
  /// In en, this message translates to:
  /// **'Theme options'**
  String get settingsThemeMenuSemantic;

  /// Custom theme menu.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get settingsThemeEdit;

  /// Custom theme menu.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get settingsThemeDuplicate;

  /// Custom theme menu.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get settingsThemeRename;

  /// Custom theme menu.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get settingsThemeDelete;

  /// Toast after a custom theme is deleted (with Undo).
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String settingsThemeDeleted(String name);

  /// Custom theme editor title.
  ///
  /// In en, this message translates to:
  /// **'Edit theme'**
  String get settingsThemeEditTitle;

  /// Custom theme editor.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsThemeSave;

  /// Custom theme editor field.
  ///
  /// In en, this message translates to:
  /// **'Theme name'**
  String get settingsThemeName;

  /// Custom theme editor: built-in looks to start from.
  ///
  /// In en, this message translates to:
  /// **'Start from'**
  String get settingsThemeStartFrom;

  /// Custom theme editor.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get settingsThemeAccent;

  /// TalkBack label of the default accent swatch.
  ///
  /// In en, this message translates to:
  /// **'The look\'s own accent'**
  String get settingsThemeAccentDefault;

  /// TalkBack label of the custom accent swatch.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get settingsThemeAccentCustom;

  /// Custom theme editor slider.
  ///
  /// In en, this message translates to:
  /// **'Text contrast'**
  String get settingsThemeContrast;

  /// Text contrast step.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get settingsThemeContrastStandard;

  /// Text contrast step.
  ///
  /// In en, this message translates to:
  /// **'Higher'**
  String get settingsThemeContrastHigher;

  /// Text contrast step.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get settingsThemeContrastHighest;

  /// Text contrast step description.
  ///
  /// In en, this message translates to:
  /// **'Every text pair 4.5:1 or better'**
  String get settingsThemeContrastStandardDesc;

  /// Text contrast step description.
  ///
  /// In en, this message translates to:
  /// **'Muted text 6.5:1 or better'**
  String get settingsThemeContrastHigherDesc;

  /// Text contrast step description.
  ///
  /// In en, this message translates to:
  /// **'Muted text 8.5:1 or better'**
  String get settingsThemeContrastHighestDesc;

  /// Custom theme editor: opens the palette rows.
  ///
  /// In en, this message translates to:
  /// **'Advanced: full palette'**
  String get settingsThemeAdvanced;

  /// Custom theme editor: clears the advanced colors.
  ///
  /// In en, this message translates to:
  /// **'Reset colors'**
  String get settingsThemeAdvancedReset;

  /// Palette row.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get settingsThemeRoleWall;

  /// Palette row.
  ///
  /// In en, this message translates to:
  /// **'Cards & groups'**
  String get settingsThemeRoleSurface;

  /// Palette row.
  ///
  /// In en, this message translates to:
  /// **'Sheets & menus'**
  String get settingsThemeRoleRaised;

  /// Palette row.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get settingsThemeRoleText;

  /// Palette row.
  ///
  /// In en, this message translates to:
  /// **'Muted text'**
  String get settingsThemeRoleMuted;

  /// Guard-rail note role name.
  ///
  /// In en, this message translates to:
  /// **'Tertiary text'**
  String get settingsThemeRoleTertiary;

  /// Guard-rail note role name.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get settingsThemeRoleLink;

  /// Palette row.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get settingsThemeRoleLike;

  /// Guard-rail note role name.
  ///
  /// In en, this message translates to:
  /// **'Unlit star'**
  String get settingsThemeRoleStarEmpty;

  /// Guard-rail note role name.
  ///
  /// In en, this message translates to:
  /// **'Danger text'**
  String get settingsThemeRoleDanger;

  /// Guard-rail note role name.
  ///
  /// In en, this message translates to:
  /// **'Status colors'**
  String get settingsThemeRoleState;

  /// Guard-rail note role name.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get settingsThemeRoleOther;

  /// Palette row badge: the background is dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeBadgeDark;

  /// Palette row badge: the background is light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeBadgeLight;

  /// Palette row badge: the guard-rails moved this color.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get settingsThemeBadgeFixed;

  /// Palette row badge: contrast ratio.
  ///
  /// In en, this message translates to:
  /// **'{ratio}:1'**
  String settingsThemeBadgeRatio(String ratio);

  /// Palette row badge: how far this differs from the background.
  ///
  /// In en, this message translates to:
  /// **'{ratio}:1 from ground'**
  String settingsThemeBadgeGround(String ratio);

  /// Palette row: the color picked before the guard-rails moved it.
  ///
  /// In en, this message translates to:
  /// **'you chose {hex}'**
  String settingsThemeAdvChosen(String hex);

  /// Custom theme editor: lowest text ratio.
  ///
  /// In en, this message translates to:
  /// **'Lowest text contrast {ratio}:1. Minimum is 4.5:1.'**
  String settingsThemeReadableMin(String ratio);

  /// Custom theme editor: how many colors the guard-rails moved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to fix} =1{1 fixed for you} other{{count} fixed for you}}'**
  String settingsThemeFixedCount(int count);

  /// Custom theme editor: guard-rail note when nothing was moved.
  ///
  /// In en, this message translates to:
  /// **'Nothing needed fixing'**
  String get settingsThemeGuardNone;

  /// Custom theme editor: heading of the list of moved colors.
  ///
  /// In en, this message translates to:
  /// **'Fixed automatically'**
  String get settingsThemeGuardFixed;

  /// Custom theme editor: one moved color.
  ///
  /// In en, this message translates to:
  /// **'{role} {from} to {to} (needs {need}:1)'**
  String settingsThemeFixLine(String role, String from, String to, String need);

  /// Custom theme editor: cards moved away from the background.
  ///
  /// In en, this message translates to:
  /// **'{role} {from} to {to} (cards must differ from the ground)'**
  String settingsThemeFixGround(String role, String from, String to);

  /// Custom theme editor sample.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get settingsThemePreviewHome;

  /// Custom theme editor sample.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get settingsThemePreviewChip;

  /// Custom theme editor sample.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get settingsThemePreviewChipOther;

  /// Custom theme editor sample video title.
  ///
  /// In en, this message translates to:
  /// **'Chrome at Dawn'**
  String get settingsThemePreviewTitle;

  /// Custom theme editor sample video details.
  ///
  /// In en, this message translates to:
  /// **'Crumb & Co. · 1080P'**
  String get settingsThemePreviewMeta;

  /// Custom theme editor sample link.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get settingsThemePreviewLink;

  /// Color picker slider.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get settingsColorHue;

  /// Color picker slider.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get settingsColorSaturation;

  /// Color picker slider.
  ///
  /// In en, this message translates to:
  /// **'Lightness'**
  String get settingsColorLightness;

  /// Save button on a video (watch page, Feed, Reels).
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playlistSave;

  /// Save button label when the video is already in a playlist.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get playlistSaved;

  /// Screen reader hint of the Save button.
  ///
  /// In en, this message translates to:
  /// **'Hold to choose a playlist'**
  String get playlistSaveHint;

  /// Top toast after a Save tap.
  ///
  /// In en, this message translates to:
  /// **'Saved to {name}'**
  String playlistToastSaved(String name);

  /// Toast action that opens Save to….
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get playlistToastChange;

  /// Card menu row and the sheet title.
  ///
  /// In en, this message translates to:
  /// **'Save to'**
  String get playlistSaveTo;

  /// Row and dialog title for making a playlist.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get playlistNewPlaylist;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Playlist name'**
  String get playlistNameLabel;

  /// Button that makes the playlist.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get playlistCreate;

  /// Name of the first playlist (Home row, Saved, Save to…).
  ///
  /// In en, this message translates to:
  /// **'Watch later'**
  String get playlistWatchLater;

  /// Toast when a save failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get playlistSaveFailed;

  /// Toast when a playlist write failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the playlist. Try again.'**
  String get playlistChangeFailed;

  /// Toast after removing a video from a playlist.
  ///
  /// In en, this message translates to:
  /// **'Removed from {name}'**
  String playlistRemovedFrom(String name);

  /// Toast after undoing a removal.
  ///
  /// In en, this message translates to:
  /// **'Put back'**
  String get playlistPutBack;

  /// Title of the Saved screen and the Browse hub tile.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get playlistSavedTitle;

  /// Browse hub tile subtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch later and your playlists'**
  String get playlistSavedSubtitle;

  /// Section heading on the Saved screen.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get playlistsHeading;

  /// Number of videos in a playlist.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No videos} =1{1 video} other{{count} videos}}'**
  String playlistVideoCount(int count);

  /// Empty playlist title.
  ///
  /// In en, this message translates to:
  /// **'No videos yet'**
  String get playlistEmptyTitle;

  /// Empty playlist text.
  ///
  /// In en, this message translates to:
  /// **'Save videos with the Save button and they show up here.'**
  String get playlistEmptyBody;

  /// Saved screen with no playlists.
  ///
  /// In en, this message translates to:
  /// **'Playlists you make show up here.'**
  String get playlistsEmptyBody;

  /// Playlist page when the group was deleted.
  ///
  /// In en, this message translates to:
  /// **'This playlist is gone'**
  String get playlistNotFound;

  /// Saved screen error.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your playlists'**
  String get playlistLoadFailed;

  /// Playlist page button.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get playlistPlayAll;

  /// Playlist page button.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get playlistShuffle;

  /// Row menu.
  ///
  /// In en, this message translates to:
  /// **'Move to top'**
  String get playlistMoveTop;

  /// Row menu.
  ///
  /// In en, this message translates to:
  /// **'Move to bottom'**
  String get playlistMoveBottom;

  /// Row menu.
  ///
  /// In en, this message translates to:
  /// **'Remove from playlist'**
  String get playlistRemove;

  /// Screen reader label of the drag handle.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get playlistDragHandle;

  /// Row menu button label.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get playlistRowMenu;

  /// Playlist page menu button label.
  ///
  /// In en, this message translates to:
  /// **'Playlist options'**
  String get playlistMenu;

  /// Watch later menu row.
  ///
  /// In en, this message translates to:
  /// **'Remove watched videos'**
  String get playlistRemoveWatched;

  /// Confirm dialog title.
  ///
  /// In en, this message translates to:
  /// **'Remove watched videos?'**
  String get playlistRemoveWatchedTitle;

  /// Confirm dialog text.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove 1 video you have watched from Watch later? You can undo this.} other{Remove {count} videos you have watched from Watch later? You can undo this.}}'**
  String playlistRemoveWatchedBody(int count);

  /// Confirm button.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get playlistRemoveWatchedConfirm;

  /// Toast when nothing qualifies.
  ///
  /// In en, this message translates to:
  /// **'No watched videos to remove'**
  String get playlistRemoveWatchedNone;

  /// Toast after removing watched videos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed 1 video} other{Removed {count} videos}}'**
  String playlistRemoveWatchedDone(int count);

  /// Scene page line instead of a group chip.
  ///
  /// In en, this message translates to:
  /// **'In {name}'**
  String playlistInList(String name);

  /// Scene page line when in several playlists.
  ///
  /// In en, this message translates to:
  /// **'In {count} playlists'**
  String playlistInLists(int count);

  /// Position in the playlist that is playing.
  ///
  /// In en, this message translates to:
  /// **'{position} / {total}'**
  String playlistPosition(int position, int total);

  /// Screen reader label of the arrow that opens the playing list.
  ///
  /// In en, this message translates to:
  /// **'Show the list'**
  String get playlistShowList;

  /// Screen reader label of the arrow that closes the playing list.
  ///
  /// In en, this message translates to:
  /// **'Hide the list'**
  String get playlistHideList;

  /// Title over the recommendations shown while a list of videos plays.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get playerSuggestions;

  /// Up next panel button.
  ///
  /// In en, this message translates to:
  /// **'Loop playlist'**
  String get playlistLoop;

  /// Up next panel button.
  ///
  /// In en, this message translates to:
  /// **'Shuffle playlist'**
  String get playlistShuffleToggle;

  /// Up next panel label.
  ///
  /// In en, this message translates to:
  /// **'Playing from {name}'**
  String playlistPlayingFrom(String name);

  /// Confirm before creating a missing item from a picker (D101 create-from-picker); {kind} is the lowercase kind, e.g. "performer".
  ///
  /// In en, this message translates to:
  /// **'Create a new {kind}?'**
  String editPickerCreateTitle(String kind);

  /// Body of the create-from-picker confirm.
  ///
  /// In en, this message translates to:
  /// **'It’s added to your Stash and shows in every picker and filter.'**
  String get editPickerCreateBody;

  /// Warning in the create confirm when a very similar name is already among the names the picker loaded.
  ///
  /// In en, this message translates to:
  /// **'A {kind} called “{name}” already exists.'**
  String editPickerCreateSimilar(String kind, String name);

  /// Create confirm: use the similar item that already exists instead of creating.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get editPickerCreateUseIt;

  /// Create confirm: create despite the similar name.
  ///
  /// In en, this message translates to:
  /// **'Create anyway'**
  String get editPickerCreateAnyway;

  /// Create confirm for performers: why a same-name create needs a disambiguation.
  ///
  /// In en, this message translates to:
  /// **'The server needs one for a second performer with the same name.'**
  String get editPickerCreateDisambiguationHint;

  /// Jobs and logs button above the jobs, and the page it opens (server tasks).
  ///
  /// In en, this message translates to:
  /// **'Run a task'**
  String get tasksRunTask;

  /// Server task name (Stash web UI).
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get tasksScanName;

  /// Server task name (Stash web UI).
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get tasksGenerateName;

  /// Server task name (Stash web UI).
  ///
  /// In en, this message translates to:
  /// **'Auto tag'**
  String get tasksAutoTagName;

  /// Server task name and the Clean confirm button (Stash web UI).
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get tasksCleanName;

  /// Scan description, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Scan for new content and add it to the database.'**
  String get tasksScanAbout;

  /// Generate description, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate supporting image, sprite, video, vtt and other files.'**
  String get tasksGenerateAbout;

  /// Auto tag description and confirm text, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Auto tag content based on file paths.'**
  String get tasksAutoTagAbout;

  /// Clean description, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Check for missing files and remove them from the database. This is a destructive action.'**
  String get tasksCleanAbout;

  /// Owner's clarification (D105.5) shown wherever Clean could read as deleting files.
  ///
  /// In en, this message translates to:
  /// **'Your media files are never deleted. Clean removes library entries and generated files for missing or excluded files.'**
  String get tasksCleanFilesSafe;

  /// Run a task: the tasks the app does not offer.
  ///
  /// In en, this message translates to:
  /// **'Identify, Clean generated files, Optimize, Backup, Import and export, Migrations, Anonymize and Plugin tasks stay in Stash’s web interface.'**
  String get tasksWebOnlyNote;

  /// Run a task when the server has none of the four tasks.
  ///
  /// In en, this message translates to:
  /// **'This server offers none of these tasks.'**
  String get tasksNoneOffered;

  /// Task page: scope group label.
  ///
  /// In en, this message translates to:
  /// **'Where to scan'**
  String get tasksWhereScan;

  /// Task page: scope group label.
  ///
  /// In en, this message translates to:
  /// **'Where to generate'**
  String get tasksWhereGenerate;

  /// Task page: scope group label.
  ///
  /// In en, this message translates to:
  /// **'Where to auto tag'**
  String get tasksWhereAutoTag;

  /// Clean page: scope group label.
  ///
  /// In en, this message translates to:
  /// **'Where to look'**
  String get tasksWhereClean;

  /// Scope choice: only the folders the user adds.
  ///
  /// In en, this message translates to:
  /// **'Chosen folders'**
  String get tasksChosenFolders;

  /// Chosen folders subtitle while none is added (visible text).
  ///
  /// In en, this message translates to:
  /// **'Pick one or more folders'**
  String get tasksChosenFoldersHint;

  /// Row that opens the folder browser.
  ///
  /// In en, this message translates to:
  /// **'Add folders'**
  String get tasksAddFolders;

  /// Scope choice: every library folder.
  ///
  /// In en, this message translates to:
  /// **'Whole library'**
  String get tasksWholeLibrary;

  /// Whole library subtitle naming the library folders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The library folder: {folders}} other{All {count} library folders: {folders}}}'**
  String tasksWholeLibraryDetail(int count, String folders);

  /// The server's task has no folder choice.
  ///
  /// In en, this message translates to:
  /// **'This server can only run it on the whole library.'**
  String get tasksWholeLibraryOnly;

  /// Scan page switch (owner task 3): queue Auto tag right after the scan, on the scan's own scope.
  ///
  /// In en, this message translates to:
  /// **'Also run Auto Tag on the same paths'**
  String get tasksScanAutoTag;

  /// Number of chosen folders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 folder} other{{count} folders}}'**
  String tasksFolderCount(int count);

  /// Task page: switches group label.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get tasksOptions;

  /// Note under the switches (D105.7).
  ///
  /// In en, this message translates to:
  /// **'Changes are saved at once as the default here and in Stash’s web interface.'**
  String get tasksSavedShared;

  /// Note under the Clean switches.
  ///
  /// In en, this message translates to:
  /// **'Not saved, as in the web UI: Clean starts with these off every time.'**
  String get tasksCleanOptionsNote;

  /// Toast when a changed switch could not be saved on the server.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the default'**
  String get tasksDefaultsFailed;

  /// Generate: the preview settings sent.
  ///
  /// In en, this message translates to:
  /// **'Preview settings come from the server, as in the web UI: {segments} segments of {duration} s, preset “{preset}”, nothing excluded.'**
  String tasksPreviewNote(int segments, String duration, String preset);

  /// Generate: the preview settings sent, with start and end cut.
  ///
  /// In en, this message translates to:
  /// **'Preview settings come from the server: {segments} segments of {duration} s, preset “{preset}”, skipping {start} and {end}.'**
  String tasksPreviewNoteExcluding(
    int segments,
    String duration,
    String preset,
    String start,
    String end,
  );

  /// Clean page explanation.
  ///
  /// In en, this message translates to:
  /// **'First a check (Stash’s dry run): nothing is removed, and you see what would be.'**
  String get tasksCleanCheckFirst;

  /// Clean page warning.
  ///
  /// In en, this message translates to:
  /// **'If a drive or network folder isn’t connected, every file on it counts as gone.'**
  String get tasksCleanDriveWarning;

  /// Task page when the server's settings could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the task settings'**
  String get tasksLoadFailed;

  /// Task page load problem detail.
  ///
  /// In en, this message translates to:
  /// **'Check the connection to the server.'**
  String get tasksLoadFailedDetail;

  /// Retry button.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tasksRetry;

  /// Start button while no scope is picked.
  ///
  /// In en, this message translates to:
  /// **'Choose where to scan'**
  String get tasksChooseScan;

  /// Start button while no scope is picked.
  ///
  /// In en, this message translates to:
  /// **'Choose where to generate'**
  String get tasksChooseGenerate;

  /// Start button while no scope is picked.
  ///
  /// In en, this message translates to:
  /// **'Choose where to auto tag'**
  String get tasksChooseAutoTag;

  /// Check button while no scope is picked.
  ///
  /// In en, this message translates to:
  /// **'Choose where to look'**
  String get tasksChooseClean;

  /// Start button naming the scope.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Scan 1 folder} other{Scan {count} folders}}'**
  String tasksStartScan(int count);

  /// Start button naming the scope.
  ///
  /// In en, this message translates to:
  /// **'Scan whole library'**
  String get tasksStartScanAll;

  /// Start button naming the scope.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Generate 1 folder} other{Generate {count} folders}}'**
  String tasksStartGenerate(int count);

  /// Start button naming the scope.
  ///
  /// In en, this message translates to:
  /// **'Generate whole library'**
  String get tasksStartGenerateAll;

  /// Start button naming the scope; a confirm follows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Auto tag 1 folder} other{Auto tag {count} folders}}'**
  String tasksStartAutoTag(int count);

  /// Start button naming the scope; a confirm follows.
  ///
  /// In en, this message translates to:
  /// **'Auto tag whole library'**
  String get tasksStartAutoTagAll;

  /// Clean: starts the check (dry run) on the scope.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Check 1 folder} other{Check {count} folders}}'**
  String tasksStartCheck(int count);

  /// Clean: starts the check (dry run) on the whole library.
  ///
  /// In en, this message translates to:
  /// **'Check whole library'**
  String get tasksStartCheckAll;

  /// Above Start while the server is busy.
  ///
  /// In en, this message translates to:
  /// **'Starts after the current task ({task})'**
  String tasksStartsAfter(String task);

  /// Above Start while the server is busy.
  ///
  /// In en, this message translates to:
  /// **'Starts after the current task ({task}, {percent} %)'**
  String tasksStartsAfterPercent(String task, int percent);

  /// Toast after a task was queued.
  ///
  /// In en, this message translates to:
  /// **'{task} added to the queue'**
  String tasksQueued(String task);

  /// Toast after a scan and its Auto tag follow-up were both queued (owner task 3).
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} added to the queue'**
  String tasksQueuedPair(String first, String second);

  /// Toast when a task could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the server'**
  String get tasksStartFailedGeneric;

  /// A refused task or stop, with the server's own message.
  ///
  /// In en, this message translates to:
  /// **'The server said: {message}'**
  String tasksServerSaid(String message);

  /// Clean check group label.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get tasksCheckHeading;

  /// Clean check result group label.
  ///
  /// In en, this message translates to:
  /// **'Check result'**
  String get tasksCheckResultHeading;

  /// Clean check in progress.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get tasksCheckingButton;

  /// Clean check in progress with its progress.
  ///
  /// In en, this message translates to:
  /// **'Checking… {percent}%'**
  String tasksCheckingPercent(int percent);

  /// Under the check progress.
  ///
  /// In en, this message translates to:
  /// **'Stash’s dry run: nothing is removed.'**
  String get tasksCheckDryRunNote;

  /// Check result headline.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry would be removed} other{{count} entries would be removed}}'**
  String tasksCheckFound(int count);

  /// Check result: before the path list.
  ///
  /// In en, this message translates to:
  /// **'Nothing was removed. Entries for files that are missing or excluded:'**
  String get tasksCheckFoundDetail;

  /// Clean confirm: how many entries the check found.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry found by the check} other{{count} entries found by the check}}'**
  String tasksCheckFoundCount(int count);

  /// Opens the full list of found entries.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String tasksCheckShowAll(int count);

  /// Check result when nothing is missing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to clean'**
  String get tasksCheckNothing;

  /// Check result detail when nothing is missing.
  ///
  /// In en, this message translates to:
  /// **'The check found no missing files here.'**
  String get tasksCheckNothingDetail;

  /// Check result when the dry-run switch is on.
  ///
  /// In en, this message translates to:
  /// **'Only a dry run: nothing will be removed.'**
  String get tasksCheckDryRunOnly;

  /// Check result: Clean is refused while a library folder is missing (D105.5).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{folder} looks emptied or disconnected, so the phone won’t clean it. Clean it from Stash’s web page.} other{{folder} looks emptied or disconnected, so the phone won’t clean it. Clean it from Stash’s web page.}}'**
  String tasksCheckMissing(String folder, int count);

  /// Check result: the library folders could not be confirmed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t confirm the library folders are connected. Try again.'**
  String get tasksCheckFoldersUnknown;

  /// Disabled Clean button (D105.5).
  ///
  /// In en, this message translates to:
  /// **'Can’t clean: a folder looks disconnected'**
  String get tasksCantCleanMissing;

  /// Real Clean button after the check; a confirm follows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Clean 1 entry} other{Clean {count} entries}}'**
  String tasksCleanEntries(int count);

  /// The check cannot be trusted; no Clean is offered.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check'**
  String get tasksCheckUnavailable;

  /// Why the check cannot run.
  ///
  /// In en, this message translates to:
  /// **'The server logs only warnings and errors. Set its log level to Info to check.'**
  String get tasksCheckLogLevel;

  /// Why the check cannot run.
  ///
  /// In en, this message translates to:
  /// **'The server’s live log isn’t available, so the check can’t be read.'**
  String get tasksCheckNoLiveLog;

  /// Why the check cannot be trusted.
  ///
  /// In en, this message translates to:
  /// **'The live log stopped during the check. Try again.'**
  String get tasksCheckLiveLogDropped;

  /// Why the check cannot be trusted.
  ///
  /// In en, this message translates to:
  /// **'The check couldn’t be followed. Try again.'**
  String get tasksCheckJobLost;

  /// The dry run job failed.
  ///
  /// In en, this message translates to:
  /// **'The check didn’t finish'**
  String get tasksCheckFailedHeadline;

  /// The dry run job was stopped.
  ///
  /// In en, this message translates to:
  /// **'Check stopped'**
  String get tasksCheckStopped;

  /// Jobs list: marks the Clean check (dry run) this phone started.
  ///
  /// In en, this message translates to:
  /// **'check'**
  String get tasksCheckMark;

  /// After a found path that is a whole library folder.
  ///
  /// In en, this message translates to:
  /// **'(library folder)'**
  String get tasksLibraryFolderMark;

  /// Auto tag confirm button (Stash web UI).
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get tasksConfirm;

  /// Auto tag confirm, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'This will attempt to match your content against existing metadata.'**
  String get tasksAutoTagConfirmMatch;

  /// Auto tag confirm warning, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'This process cannot be undone and may produce incorrect matches.'**
  String get tasksAutoTagConfirmWarn;

  /// Clean confirm, the Stash web UI's words (part 1 of 3).
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to Clean?'**
  String get tasksCleanConfirmAsk;

  /// Clean confirm, the Stash web UI's words (part 2 of 3).
  ///
  /// In en, this message translates to:
  /// **'This will delete database information and generated content'**
  String get tasksCleanConfirmBody1;

  /// Clean confirm, the Stash web UI's words (part 3 of 3).
  ///
  /// In en, this message translates to:
  /// **'for all scenes and galleries that are no longer found in the filesystem.'**
  String get tasksCleanConfirmBody2;

  /// Folder browser page.
  ///
  /// In en, this message translates to:
  /// **'Choose folders'**
  String get tasksPickerTitle;

  /// Folder browser: chosen folders label.
  ///
  /// In en, this message translates to:
  /// **'Chosen'**
  String get tasksPickerChosen;

  /// Folder browser with no folder added.
  ///
  /// In en, this message translates to:
  /// **'Nothing chosen yet'**
  String get tasksPickerNothing;

  /// Folder browser with no folder added.
  ///
  /// In en, this message translates to:
  /// **'Open a folder, then tap + to add it'**
  String get tasksPickerNothingDetail;

  /// Folder browser label on the first level.
  ///
  /// In en, this message translates to:
  /// **'Library folders'**
  String get tasksPickerLibrary;

  /// Folder browser label inside a folder.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get tasksPickerBrowse;

  /// Folder browser path field (the web UI's words).
  ///
  /// In en, this message translates to:
  /// **'File path'**
  String get tasksPickerPath;

  /// Folder browser + button.
  ///
  /// In en, this message translates to:
  /// **'Add this folder'**
  String get tasksPickerAddSemantic;

  /// Folder browser row (the web UI's words).
  ///
  /// In en, this message translates to:
  /// **'Up a directory'**
  String get tasksPickerUp;

  /// Folder browser: first-level row subtitle.
  ///
  /// In en, this message translates to:
  /// **'Library folder'**
  String get tasksPickerLibraryFolder;

  /// Folder browser: an empty folder.
  ///
  /// In en, this message translates to:
  /// **'No folders here'**
  String get tasksPickerEmpty;

  /// Folder browser: the server could not list it.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open this folder'**
  String get tasksPickerFailed;

  /// Folder browser button.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasksPickerDone;

  /// Folder browser button with the number chosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Done · 1 folder} other{Done · {count} folders}}'**
  String tasksPickerDoneCount(int count);

  /// Folder chip remove button.
  ///
  /// In en, this message translates to:
  /// **'Remove {folder}'**
  String tasksRemoveFolderSemantic(String folder);

  /// D151: the confirm button of 'Stop this Scan on the server?' (a running or waiting job on Stash), and Stop on the Clean check.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get tasksStop;

  /// Stop button in a job's details.
  ///
  /// In en, this message translates to:
  /// **'Stop this task'**
  String get tasksStopThis;

  /// Toast when Stop failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t stop the task'**
  String get tasksStopFailed;

  /// Jobs list: a job this phone started.
  ///
  /// In en, this message translates to:
  /// **'From this phone'**
  String get tasksFromPhone;

  /// Job details label.
  ///
  /// In en, this message translates to:
  /// **'Started from'**
  String get tasksStartedFrom;

  /// Job details value.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get tasksThisPhone;

  /// Job details label.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get tasksTimeLeft;

  /// Jobs list: estimated time left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{about 1 min left} other{about {count} min left}}'**
  String tasksMinutesLeft(int count);

  /// Job details: estimated time left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{about 1 min} other{about {count} min}}'**
  String tasksAboutMinutes(int count);

  /// Toast when a task this phone started finished.
  ///
  /// In en, this message translates to:
  /// **'{task} finished'**
  String tasksEndedFinished(String task);

  /// Toast when a task this phone started failed.
  ///
  /// In en, this message translates to:
  /// **'{task} failed'**
  String tasksEndedFailed(String task);

  /// Toast when a task this phone started was stopped.
  ///
  /// In en, this message translates to:
  /// **'{task} stopped'**
  String tasksEndedStopped(String task);

  /// Toast action: open the job.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tasksDetails;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate scene covers'**
  String get tasksOptScanGenerateCovers;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate previews'**
  String get tasksOptScanGeneratePreviews;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate animated image previews'**
  String get tasksOptScanGenerateImagePreviews;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate scrubber sprites'**
  String get tasksOptScanGenerateSprites;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate video perceptual hashes'**
  String get tasksOptScanGeneratePhashes;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate thumbnails for images'**
  String get tasksOptScanGenerateThumbnails;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate image perceptual hashes'**
  String get tasksOptScanGenerateImagePhashes;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate previews for image clips'**
  String get tasksOptScanGenerateClipPreviews;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Rescan files'**
  String get tasksOptRescan;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Scene covers'**
  String get tasksOptCovers;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Previews'**
  String get tasksOptPreviews;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Animated image previews'**
  String get tasksOptImagePreviews;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Scene scrubber sprites'**
  String get tasksOptSprites;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Marker previews'**
  String get tasksOptMarkers;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Marker animated image previews'**
  String get tasksOptMarkerImagePreviews;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Marker screenshots'**
  String get tasksOptMarkerScreenshots;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Transcodes'**
  String get tasksOptTranscodes;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Video perceptual hashes'**
  String get tasksOptPhashes;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Generate heatmaps and speeds for interactive scenes'**
  String get tasksOptInteractiveHeatmapsSpeeds;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Image clip previews'**
  String get tasksOptClipPreviews;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Image thumbnails'**
  String get tasksOptImageThumbnails;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Image perceptual hashes'**
  String get tasksOptImagePhashes;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing files'**
  String get tasksOptOverwrite;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Performers'**
  String get tasksOptPerformers;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get tasksOptStudios;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tasksOptTags;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Ignore zip file contents'**
  String get tasksOptIgnoreZipFileContents;

  /// Server task switch, the Stash web UI's words.
  ///
  /// In en, this message translates to:
  /// **'Only perform a dry run. Don’t remove anything'**
  String get tasksOptDryRun;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Generate video previews which play when hovering over a scene'**
  String get tasksHelpPreviewsScan;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Video previews which play when hovering over a scene'**
  String get tasksHelpPreviews;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Also generate animated (webp) previews. Only with previews.'**
  String get tasksHelpImagePreviews;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'The set of images displayed below the video player for easy navigation.'**
  String get tasksHelpSprites;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'For deduplication and scene identification.'**
  String get tasksHelpVideoPhashesScan;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'For deduplication and scene identification'**
  String get tasksHelpVideoPhashes;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'For deduplication and identification.'**
  String get tasksHelpImagePhashesScan;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'For deduplication and identification'**
  String get tasksHelpImagePhashes;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Rescan every file in the path. Used to force update file metadata and rescan zip files.'**
  String get tasksHelpRescan;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'20 second videos which begin at the given timecode.'**
  String get tasksHelpMarkers;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Also generate animated (webp) previews.'**
  String get tasksHelpMarkerImagePreviews;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Marker static JPG images'**
  String get tasksHelpMarkerScreenshots;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Transcodes will be pre-generated for all content; useful for slow CPUs but requires much more disk space'**
  String get tasksHelpTranscodes;

  /// Server task switch help, the Stash web UI's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Faster but will miss files removed inside zip files. Safe to enable if you don’t delete files within zips.'**
  String get tasksHelpIgnoreZip;

  /// Settings > Data & storage > Images row: where the gallery line sits in the image viewer.
  ///
  /// In en, this message translates to:
  /// **'Gallery line'**
  String get setAppGalleryLineLabel;

  /// Settings > Data & storage > Images row description (gallery line placement).
  ///
  /// In en, this message translates to:
  /// **'Where the line of photos sits in the image viewer'**
  String get setAppGalleryLineDesc;

  /// Gallery line placement choice: the line sits at the bottom of the viewer (the default).
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get setValueGalleryLineBottom;

  /// Gallery line placement choice: the line sits at the top of the viewer.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get setValueGalleryLineTop;

  /// Why the check cannot be trusted (its first or last log line is missing).
  ///
  /// In en, this message translates to:
  /// **'The log didn’t show the whole check, so the count may be short. Try again.'**
  String get tasksCheckLogIncomplete;

  /// Why the check cannot run: the server has no findFiles query (Stash before v0.29.0), so the phone cannot count tracked files (D105 r8 P2-A, D122 shape).
  ///
  /// In en, this message translates to:
  /// **'This Stash version is too old for the phone’s check. Clean from Stash’s web page.'**
  String get tasksCheckServerTooOld;

  /// The finished check is too old, a task ran since, or the connection was renewed.
  ///
  /// In en, this message translates to:
  /// **'This check is out of date. Check again before cleaning.'**
  String get tasksCheckStale;

  /// Check result: empty galleries the Clean would remove (named, not paths).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Also 1 gallery with no images} other{Also {count} galleries with no images}}'**
  String tasksCheckEmptyGalleries(int count);

  /// Saved screen button that links deleted-root playlists back.
  ///
  /// In en, this message translates to:
  /// **'Restore playlists'**
  String get playlistRestore;

  /// About row (D103): the install was handed to Android but no status arrived in time.
  ///
  /// In en, this message translates to:
  /// **'Android didn’t report back. Tap to try again.'**
  String get updateInstallTimedOut;

  /// D107: a task was refused because a chosen folder is outside the library folders.
  ///
  /// In en, this message translates to:
  /// **'Pick folders inside the library.'**
  String get tasksOutsideLibrary;

  /// Settings > Library > Library folders (D107): the folder list is view only, so point to the Stash web interface.
  ///
  /// In en, this message translates to:
  /// **'Change library folders in the Stash web interface.'**
  String get settingsLibraryChangeInWebInterface;

  /// Screen-reader hint of a tag chip: double-tap and hold opens the Go to tag / Remove menu (D93 4 D).
  ///
  /// In en, this message translates to:
  /// **'Double-tap and hold for tag options'**
  String get tagChipHoldHint;

  /// Undo of a save that created an item kept it because something else still links it (D101 5 B).
  ///
  /// In en, this message translates to:
  /// **'{name} is in use, kept'**
  String editUndoKeptInUse(String name);

  /// Find my server (D106.3, review P2-1): the check could not run because no saved key is stored; nothing was sent.
  ///
  /// In en, this message translates to:
  /// **'Your saved sign-in isn’t on this phone anymore.'**
  String get findCheckNoSavedKey;

  /// Find my server (D106.3, review P2-1): the phone left the /24 the hit was found on; nothing was sent.
  ///
  /// In en, this message translates to:
  /// **'The Wi-Fi changed since the scan. Reconnect and try again.'**
  String get findCheckWifiChanged;

  /// Find my server (D106.3, review P1-1/P2-1): saving or checking an http address when the saved server is https is refused; nothing was sent.
  ///
  /// In en, this message translates to:
  /// **'This address is http, but your saved server uses https.'**
  String get findCheckNoDowngrade;

  /// Find my server (D106.3, review P2-1): the check timed out or the answer proved nothing, so it was not a key refusal.
  ///
  /// In en, this message translates to:
  /// **'The address didn’t answer.'**
  String get findCheckNoAnswer;

  /// Image viewer grid: screen-reader label of the page counter, whose visible text is "{page} / {total}".
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String imageGridPageSemantic(int page, int total);

  /// Settings > Accent note (OC194 F1): a custom theme in use wins over the global accent and like.
  ///
  /// In en, this message translates to:
  /// **'This custom theme sets its own accent and like.'**
  String get settingsAccentCustomThemeNote;

  /// Theme editor: leaving with unsaved edits asks this (OC194 F6).
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get settingsThemeDiscardTitle;

  /// Theme editor: discard dialog, stay on the page.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get settingsThemeKeepEditing;

  /// Theme editor: discard dialog, leave without saving.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get settingsThemeDiscard;

  /// Theme editor: confirmation before the Advanced reset drops the picked colors (OC194 F6).
  ///
  /// In en, this message translates to:
  /// **'Reset advanced colors?'**
  String get settingsThemeAdvancedResetTitle;

  /// Theme editor: the depth slider is off while an Advanced background color is set (OC194 F6).
  ///
  /// In en, this message translates to:
  /// **'Fixed by the background color in Advanced'**
  String get settingsThemeDepthLocked;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get settingsColorBlue;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get settingsColorViolet;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get settingsColorLavender;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get settingsColorPink;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get settingsColorOrange;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get settingsColorAmber;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get settingsColorYellow;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get settingsColorGreen;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get settingsColorTeal;

  /// Accent swatch name (OC194 F7).
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get settingsColorSlate;

  /// Runs the Clean check again (after a drive was reconnected).
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get tasksCheckAgain;

  /// r3: the check found entries outside the chosen folders (Stash matches look-alike folder names); Clean is refused on the phone.
  ///
  /// In en, this message translates to:
  /// **'Stash would also clean folders you didn’t choose: {folders}. To include them on purpose, choose their parent folder.'**
  String tasksCheckOutsideScope(String folders);

  /// Disabled Clean button when the check reaches other folders.
  ///
  /// In en, this message translates to:
  /// **'Can’t clean: it reaches folders you didn’t choose'**
  String get tasksCantCleanOutside;

  /// D109 M3: Settings > General row that opens the front-page row editor (same editor as the Home Customize chip).
  ///
  /// In en, this message translates to:
  /// **'Home rows'**
  String get settingsHomeRows;

  /// Subtitle of the Home rows row in Settings > General.
  ///
  /// In en, this message translates to:
  /// **'Choose, order and hide the rows on Home'**
  String get settingsHomeRowsDesc;

  /// D109 Q7: About row that opens the build, commit, Stash hash, build time, OS, database schema and supported-version facts.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get adminAboutTechnicalDetails;

  /// D109 M10 C: Settings > Feed & Reels group heading for the photo viewer (holds the gallery line choice).
  ///
  /// In en, this message translates to:
  /// **'Photo viewer'**
  String get setGroupPhotoViewerLabel;

  /// D113.3 r1: extra line in the Auto Tag confirm when it is queued behind a scan (Scan page option).
  ///
  /// In en, this message translates to:
  /// **'Auto Tag runs right after the scan, on the same folders.'**
  String get tasksAutoTagAfterScanConfirm;

  /// D113.3 r1: toast when the scan was queued but its Auto Tag follow-up could not be.
  ///
  /// In en, this message translates to:
  /// **'{first} queued, but {second} failed: {reason}'**
  String tasksQueuedTagFailed(String first, String second, String reason);

  /// D113.3 r1: Jobs list origin line mark for an Auto Tag this phone queued behind a scan (stopping the scan stops it).
  ///
  /// In en, this message translates to:
  /// **'after the scan'**
  String get tasksAfterScanMark;

  /// D105 r4 B1 / r5 P1-B, P3-4: Auto tag or Clean refused because Stash's own path filter (SQL LIKE: _ and % are wildcards, case ignored) reaches items outside the chosen folders, which it names.
  ///
  /// In en, this message translates to:
  /// **'Stash would also reach look-alike folders of {folders} that you didn’t choose. Choose their parent folder.'**
  String tasksWiderThanChosen(String folders);

  /// D105 r4 B1: the look-alike reach counts could not be read, so Auto tag was not sent.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check which folders Stash would reach. Try again.'**
  String get tasksReachUnknown;

  /// D105 r4 P3-1: Generate warning when Stash's path filter reaches look-alike folders.
  ///
  /// In en, this message translates to:
  /// **'Stash would also generate for folders you didn’t choose (look-alike names): {folders}.'**
  String tasksGenerateWider(String folders);

  /// D105 r4 P3-1: Generate warning when the reach counts could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check whether Stash would also reach folders you didn’t choose.'**
  String get tasksGenerateReachUnknown;

  /// D105 r4 P3-1: confirm button of the Generate look-alike warning.
  ///
  /// In en, this message translates to:
  /// **'Generate anyway'**
  String get tasksGenerateAnyway;

  /// D105 r4 P3-2: Stash's Clean filter cannot reach inside this chosen folder (trailing separator, drive root, forward slashes on Windows).
  ///
  /// In en, this message translates to:
  /// **'Stash can’t clean inside {folders} from a chosen-folder task. Use Whole library or a subfolder.'**
  String tasksCheckNarrow(String folders);

  /// D105 r4 P3-2: refused Clean button label.
  ///
  /// In en, this message translates to:
  /// **'Can’t clean inside this folder'**
  String get tasksCantCleanNarrow;

  /// D105 r4 P1-1: a folder the check saw is no longer listed (or lost sub-folders) when the Clean re-checked.
  ///
  /// In en, this message translates to:
  /// **'{folder} changed on the server since the check (a folder in it is gone). Is the drive connected?'**
  String tasksCheckGoneNow(String folder);

  /// D105 r5 P3-3: a scope folder the Clean check itself could not list (or its parent did not name it).
  ///
  /// In en, this message translates to:
  /// **'{folder} can’t be seen on the server. Is the drive connected?'**
  String tasksCheckNotSeen(String folder);

  /// D122: small link on the Clean page; opens the notes that used to stand on the page (check first, files are safe, drives, options not saved).
  ///
  /// In en, this message translates to:
  /// **'How Clean works'**
  String get tasksCleanHow;

  /// D105 r5 P2-A / r7 P3-3: Auto tag on chosen folders or the real Clean refused while other jobs are queued or running.
  ///
  /// In en, this message translates to:
  /// **'Other jobs are running. Try again when they’re done.'**
  String get tasksQueueBusy;

  /// D105 r7 P3-3: the job queue could not be read, so the task was not sent.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the server’s job list. Try again.'**
  String get tasksQueueUnknown;

  /// D115: Server edit › Advanced section header (closed by default) with the reverse-proxy settings.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get proxyAdvancedTitle;

  /// D115: line under the Advanced header.
  ///
  /// In en, this message translates to:
  /// **'For servers behind a reverse proxy'**
  String get proxyAdvancedSubtitle;

  /// D115: group label above the proxy username and password (basic auth).
  ///
  /// In en, this message translates to:
  /// **'Proxy sign-in (optional)'**
  String get proxySignInHeader;

  /// D115: proxy sign-in username field.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get proxyUsernameLabel;

  /// D115: proxy sign-in password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get proxyPasswordLabel;

  /// D115: help under the proxy sign-in fields.
  ///
  /// In en, this message translates to:
  /// **'For proxies that ask for a username and password (basic auth).'**
  String get proxySignInHelp;

  /// D115: group label above the custom header rows.
  ///
  /// In en, this message translates to:
  /// **'Custom headers'**
  String get proxyHeadersHeader;

  /// D115: custom header name field.
  ///
  /// In en, this message translates to:
  /// **'Header name'**
  String get proxyHeaderNameLabel;

  /// D115: custom header value field (hidden like a password).
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get proxyHeaderValueLabel;

  /// D115: adds a custom header row.
  ///
  /// In en, this message translates to:
  /// **'Add header'**
  String get proxyAddHeader;

  /// D115: tooltip/TalkBack of a header row's remove button.
  ///
  /// In en, this message translates to:
  /// **'Remove header {name}'**
  String proxyRemoveHeaderSemantic(String name);

  /// D115: eye toggle that reveals a hidden header value or password.
  ///
  /// In en, this message translates to:
  /// **'Show value'**
  String get proxyShowValueSemantic;

  /// D115: eye toggle that hides a revealed header value or password.
  ///
  /// In en, this message translates to:
  /// **'Hide value'**
  String get proxyHideValueSemantic;

  /// D115: where the proxy headers go.
  ///
  /// In en, this message translates to:
  /// **'Sent only to {host}, never to other sites or after a redirect. Stored like the API key.'**
  String proxyScopeHelp(String host);

  /// D115: stands in for the host in proxyScopeHelp before an address is typed.
  ///
  /// In en, this message translates to:
  /// **'this server'**
  String get proxyThisServer;

  /// D115: shown under Advanced for a plain http:// address outside the local network.
  ///
  /// In en, this message translates to:
  /// **'This address isn\'t encrypted: anyone on the way can read these values.'**
  String get proxyCleartextWarning;

  /// D115 Q4: link that opens the note on letting the app through a login-page proxy.
  ///
  /// In en, this message translates to:
  /// **'How?'**
  String get proxyHowLink;

  /// D115 Q4: title of the note for login-page (SSO) proxies.
  ///
  /// In en, this message translates to:
  /// **'Let the app through'**
  String get proxyHowTitle;

  /// D115 Q4: first line of the note.
  ///
  /// In en, this message translates to:
  /// **'Apps can\'t fill in login pages. Whoever runs the proxy can let the app through in one of two ways.'**
  String get proxyHowIntro;

  /// D115 Q4: first fix; {paths} is the list of Stash paths (/graphql and the media paths).
  ///
  /// In en, this message translates to:
  /// **'Skip the login page for the app\'s paths: {paths}.'**
  String proxyHowPaths(String paths);

  /// D115 Q4: second fix.
  ///
  /// In en, this message translates to:
  /// **'Or give the app a token (header login in Authentik or Authelia) and add its headers above.'**
  String get proxyHowToken;

  /// D115 Q4: the Cloudflare Access case.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare Access: create a service token, allow it with a Service Auth rule, then add its two headers.'**
  String get proxyHowCloudflare;

  /// D115 Q4: reminder to keep Stash's own authentication.
  ///
  /// In en, this message translates to:
  /// **'Keep Stash\'s own password on: with the login page skipped, it is what protects those paths.'**
  String get proxyHowKeepPassword;

  /// D115: a header row has a value but no name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for each header.'**
  String get proxyProblemEmptyName;

  /// D115: a header name has characters a header can't have.
  ///
  /// In en, this message translates to:
  /// **'Header names use letters, digits and dashes only.'**
  String get proxyProblemBadName;

  /// D115: a reserved header name (ApiKey, Host, Range, Content-Type, WebSocket ones).
  ///
  /// In en, this message translates to:
  /// **'The app sets {name} itself. Use another header.'**
  String proxyProblemReserved(String name);

  /// D115: two rows with the same header name.
  ///
  /// In en, this message translates to:
  /// **'{name} is listed twice.'**
  String proxyProblemDuplicate(String name);

  /// D115: a custom Authorization header next to the proxy sign-in.
  ///
  /// In en, this message translates to:
  /// **'Proxy sign-in already sends Authorization. Remove one of them.'**
  String get proxyProblemAuthorization;

  /// D115: a header row without a value.
  ///
  /// In en, this message translates to:
  /// **'Enter a value for {name}.'**
  String proxyProblemEmptyValue(String name);

  /// D115: a value with control or non-ASCII characters.
  ///
  /// In en, this message translates to:
  /// **'Values can\'t contain line breaks or special characters.'**
  String get proxyProblemBadValue;

  /// D115: basic auth usernames can't hold ':'.
  ///
  /// In en, this message translates to:
  /// **'The proxy username can\'t contain a colon.'**
  String get proxyProblemColon;

  /// D115: a proxy password without a username.
  ///
  /// In en, this message translates to:
  /// **'Enter the proxy username too.'**
  String get proxyProblemNoUser;

  /// D115: a basic-auth proxy answered 401 (WWW-Authenticate: Basic).
  ///
  /// In en, this message translates to:
  /// **'The proxy asks for its own username and password. Enter them under Advanced.'**
  String get proxyErrorSignIn;

  /// D115: the proxy, not Stash, answered 401.
  ///
  /// In en, this message translates to:
  /// **'The proxy refused the request ({status}). Check the headers or proxy sign-in under Advanced.'**
  String proxyErrorRefused(int status);

  /// D115: the proxy answered 403 to the app's headers.
  ///
  /// In en, this message translates to:
  /// **'The proxy blocked the request ({status}). Check the header values under Advanced.'**
  String proxyErrorBlocked(int status);

  /// D115: the proxy redirected to a login page on another host.
  ///
  /// In en, this message translates to:
  /// **'The proxy wants a login page ({host}). Add a service token, or let the app\'s paths through.'**
  String proxyErrorLoginPage(String host);

  /// D115: status line title when a reverse proxy refused the check.
  ///
  /// In en, this message translates to:
  /// **'A proxy answered for the server.'**
  String get landingStatusProxyLine;

  /// D115: Connected screen; a thumbnail through the proxy was refused.
  ///
  /// In en, this message translates to:
  /// **'Connected, but the proxy blocks thumbnails ({status}). It may let only some paths through.'**
  String proxyReachMediaBlocked(int status);

  /// D115: Connected screen; the WebSocket through the proxy failed.
  ///
  /// In en, this message translates to:
  /// **'Connected. The proxy doesn\'t pass live updates, so Jobs and Logs refresh every few seconds.'**
  String get proxyReachLiveBlocked;

  /// D115: shell banner when a reverse proxy refuses mid-session.
  ///
  /// In en, this message translates to:
  /// **'The proxy in front of the server refused the app.'**
  String get shellProxyBanner;

  /// D115: error block title for a proxy refusal mid-session.
  ///
  /// In en, this message translates to:
  /// **'The proxy refused the app'**
  String get authRecoveryProxyTitle;

  /// D115: error block body for a proxy refusal mid-session.
  ///
  /// In en, this message translates to:
  /// **'A reverse proxy in front of Stash said no. Check the proxy settings under Advanced.'**
  String get authRecoveryProxyBody;

  /// D115 review M1: the address moved to another host; saved proxy secrets were cleared.
  ///
  /// In en, this message translates to:
  /// **'Enter the values again for {host}. Saved ones stay with the old address.'**
  String proxyProblemReenter(String host);

  /// D115 review L2: reason in "Couldn't save: {reason}" when a reverse proxy refused.
  ///
  /// In en, this message translates to:
  /// **'the proxy in front of the server refused'**
  String get failureReasonProxy;

  /// D115 review L2: settings save failed because a reverse proxy refused.
  ///
  /// In en, this message translates to:
  /// **'The proxy in front of the server refused. Check its settings under Servers.'**
  String get settingsFailureProxy;

  /// D246 Q1 A: grey hint line under the More options row on the first-run page.
  ///
  /// In en, this message translates to:
  /// **'Behind a reverse proxy? Open More options, then Advanced.'**
  String get landingProxyHint;

  /// D246 Q2 A: headline when a plain http address redirects to https on the same host.
  ///
  /// In en, this message translates to:
  /// **'This address redirects to HTTPS.'**
  String get setupRedirectsHttpsTitle;

  /// D246 Q2 A: reason line naming the https address the server redirects to.
  ///
  /// In en, this message translates to:
  /// **'The address redirects to {target}.'**
  String setupRedirectsHttpsBody(String target);

  /// D246 Q2 A: reason line when the server answered 404 at an address without a folder.
  ///
  /// In en, this message translates to:
  /// **'Stash was not found here. If Stash runs in a folder, add it to the address, like /stash.'**
  String get setupStashNotFoundFolder;

  /// D246 Q3 A: a proxy sign-in was sent and the basic-auth proxy still answered 401.
  ///
  /// In en, this message translates to:
  /// **'The proxy did not accept the username or password. Check them under Advanced.'**
  String get proxyErrorSignInRejected;

  /// D246 Q3 A: the user:pass typed in the address moved to Proxy sign-in because the proxy asks for one.
  ///
  /// In en, this message translates to:
  /// **'The user name and password from the address are now under Advanced as the proxy sign-in.'**
  String get proxySignInMovedFromAddress;

  /// D246 Q5 A: banner and error block headline when the server shows another certificate than the trusted one.
  ///
  /// In en, this message translates to:
  /// **'The server\'s certificate changed.'**
  String get certificateChangedTitle;

  /// D246 Q5 A: error block reason for a changed server certificate.
  ///
  /// In en, this message translates to:
  /// **'It is not the certificate you trusted before. Check the new one before you trust it.'**
  String get certificateChangedBody;

  /// D246 Q5 A: opens the certificate step with the new fingerprint; nothing is trusted until Trust and connect.
  ///
  /// In en, this message translates to:
  /// **'Review certificate'**
  String get certificateChangedAction;

  /// D157 Q1 A: the one row on the landing page that opens the less-used functions (Find on my network, Where do I find the address?, Advanced); also the window's title.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get landingMoreOptions;

  /// D157 Q1 A: second line of the More options row that opens the network scan window.
  ///
  /// In en, this message translates to:
  /// **'See every server on your Wi-Fi, look again, try another port'**
  String get landingMoreScanHelp;

  /// D157 Q1 A: second line of the More options row that opens the where-to-find help.
  ///
  /// In en, this message translates to:
  /// **'Three steps, with a picture'**
  String get landingMoreWhereHelp;

  /// D157 Q1 A / D115: More options row that opens the reverse-proxy section on the landing page (shown once that section exists).
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get landingAdvanced;

  /// D157 Q1 A: second line of the More options Advanced row.
  ///
  /// In en, this message translates to:
  /// **'For servers behind a reverse proxy'**
  String get landingAdvancedHelp;

  /// D157 Q1 A: the one muted helper line under the empty address field.
  ///
  /// In en, this message translates to:
  /// **'Usually your PC’s address, like 192.168.1.20'**
  String get landingMinimalHelp;

  /// D157 Q2 Y: the one reason line when the address is on a different range than the phone. prefix is like 192.168.1. (with the trailing dot).
  ///
  /// In en, this message translates to:
  /// **'This phone is on {prefix}x, so that address can’t be reached from here.'**
  String landingMinimalSubnet(String prefix);

  /// D157 Q3 Y: the Connect button's label (with a spinner) while the address is being checked on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get landingConnecting;

  /// D134: Jobs row title of a Scan with its Auto tag behind it, sent from this phone (e.g. 'Scan + Auto tag').
  ///
  /// In en, this message translates to:
  /// **'{first} + {second}'**
  String tasksPairName(String first, String second);

  /// D134.2: toast when the Scan + Auto tag pair was not sent (Cancel in the Auto tag confirm, or the checks refused).
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} not sent.'**
  String tasksNotSentPair(String first, String second);

  /// D134: toast when an Auto tag alone was not sent (the checks refused or the server could not be reached).
  ///
  /// In en, this message translates to:
  /// **'{task} not sent.'**
  String tasksNotSentOne(String task);

  /// D134.1: toast (wherever the user is) once the Scan and its Auto tag were sent after the background checks.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} sent to Stash.'**
  String tasksSentPair(String first, String second);

  /// D134: toast once an Auto tag alone was sent after the background checks.
  ///
  /// In en, this message translates to:
  /// **'{task} sent to Stash.'**
  String tasksSentOne(String task);

  /// D134.3: toast on the next start when the app closed while a Scan + Auto tag was still being checked or waiting; nothing was sent.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} weren’t sent. The app closed before they could be.'**
  String tasksAppClosedPair(String first, String second);

  /// D134.3: toast on the next start when the app closed while an Auto tag was still being checked or waiting; nothing was sent.
  ///
  /// In en, this message translates to:
  /// **'{task} wasn’t sent. The app closed before it could be.'**
  String tasksAppClosedOne(String task);

  /// D134.1: Jobs row status while the safety checks run for a send this phone confirmed (whole library).
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get tasksSending;

  /// D134.1: Jobs row status while the safety checks run for a send on chosen folders.
  ///
  /// In en, this message translates to:
  /// **'Sending… checking the chosen folders'**
  String get tasksSendingChecking;

  /// D134.4: Jobs row status while an Auto tag on chosen folders waits in the app for Stash's queue to empty (the checks then run again and it is sent).
  ///
  /// In en, this message translates to:
  /// **'Waiting for the current task to finish'**
  String get tasksWaitingCurrent;

  /// D134: status pill of a Jobs row for a confirmed send that did not reach the server.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get tasksNotSentMark;

  /// D134: second line of a 'Not sent' Jobs row when nothing reached the server.
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed.'**
  String get tasksNothingChanged;

  /// D134: small button that removes a 'Not sent' row from the Jobs list.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get tasksDismiss;

  /// D151: small Cancel button on every Jobs row that can still be cancelled (not sent yet, being sent, waiting or running on Stash); it always asks first. Also the confirm button of 'Cancel this Scan?'.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get tasksCancelSend;

  /// D151: screen-reader label of a Jobs row's Cancel button and of the confirm's Cancel (e.g. 'Cancel Scan + Auto tag'; for a job started elsewhere, the job's description).
  ///
  /// In en, this message translates to:
  /// **'Cancel {task}'**
  String tasksCancelSendLabel(String task);

  /// D151: title of the small confirm before cancelling a Jobs row this phone has not sent yet (e.g. 'Cancel this Scan + Auto tag?'). Buttons: Keep / Cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel this {task}?'**
  String tasksCancelConfirmTitle(String task);

  /// D151: title of the small confirm before stopping a waiting or running job this phone started (e.g. 'Stop this Auto tag on the server?'). Buttons: Keep / Stop.
  ///
  /// In en, this message translates to:
  /// **'Stop this {task} on the server?'**
  String tasksStopConfirmTitle(String task);

  /// D151: title of the small confirm before stopping a job started elsewhere (the web UI); the job's description is shown under it. Buttons: Keep / Stop.
  ///
  /// In en, this message translates to:
  /// **'Stop this task on the server?'**
  String get tasksStopConfirmAny;

  /// D151: screen-reader label of the confirm's Stop button (e.g. 'Stop Scan').
  ///
  /// In en, this message translates to:
  /// **'Stop {task}'**
  String tasksStopLabel(String task);

  /// D151: the button of the Cancel / Stop confirm that closes it and changes nothing.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get tasksKeep;

  /// D151: the one label of a Jobs row the user cancelled before it was sent (replaces 'Not sent' and 'Cancelled. Nothing was changed.').
  ///
  /// In en, this message translates to:
  /// **'Not sent: cancelled'**
  String get tasksNotSentCancelledMark;

  /// D223: error block title when the device's secure storage did not answer, so the saved sign-in was never read (not rejected).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the saved sign-in'**
  String get credentialsUnreadTitle;

  /// D223: error block body for an unread saved sign-in.
  ///
  /// In en, this message translates to:
  /// **'The saved sign-in couldn\'t be read on this device.'**
  String get credentialsUnreadBody;

  /// D223: shell strip text for an unread saved sign-in.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the saved sign-in.'**
  String get credentialsUnreadBanner;

  /// D223: re-reads the saved sign-in; never writes or deletes.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get credentialsUnreadRetry;

  /// Reels (D229): section of the Filter window with the picked performers, studios, groups, tags and the saved filter; also the title of the picker page.
  ///
  /// In en, this message translates to:
  /// **'Filter by'**
  String get reelsFilterBy;

  /// Reels (D229): TalkBack label of Clear under Filter by, which removes the picks and the active saved filter.
  ///
  /// In en, this message translates to:
  /// **'Clear the picks and the saved filter'**
  String get reelsFilterByClearA11y;

  /// Reels (D229): chip after two lines of picked chips. In the Filter by row it opens the picker; in the picker it expands the chips in place.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String reelsFilterByMore(int count);

  /// Reels (D229): TalkBack label of the +N more chip.
  ///
  /// In en, this message translates to:
  /// **'{count} more picked. Show all.'**
  String reelsFilterByMoreA11y(int count);

  /// Reels (D229): kind chip of the picker page that lists the server's saved filters.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get reelsKindSaved;

  /// Reels (D229, D253): line over the saved-filter list in the Filter window (D229 wording).
  ///
  /// In en, this message translates to:
  /// **'One saved filter at a time'**
  String get reelsSavedNote;

  /// Reels (D229): small line under the saved filter that is on.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get reelsSavedActive;

  /// Reels (D229): count line over the picker's saved-filter list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved filter} other{{count} saved filters}}'**
  String reelsSavedCount(int count);

  /// Reels (D229): count line of the picker while a search is typed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String reelsPickerMatches(int count);

  /// Reels (D229): count line of the picker's Performers kind with no search typed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 performer} other{{count} performers}}'**
  String reelsPickerPerformers(int count);

  /// Reels (D229): count line of the picker's Studios kind with no search typed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 studio} other{{count} studios}}'**
  String reelsPickerStudios(int count);

  /// Reels (D229): count line of the picker's Groups kind with no search typed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}'**
  String reelsPickerGroups(int count);

  /// Reels (D229): count line of the picker's Tags kind with no search typed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag} other{{count} tags}}'**
  String reelsPickerTags(int count);

  /// Reels (D229): the picker's saved-filter list is empty.
  ///
  /// In en, this message translates to:
  /// **'No saved scene filters on this server yet.'**
  String get reelsSavedNone;

  /// D240 Q3 B: what a screen reader says for a size shown as '1920 × 1080'.
  ///
  /// In en, this message translates to:
  /// **'{width} by {height}'**
  String spokenDimensions(String width, String height);

  /// D240 Q3 B: what a screen reader says for a speed shown as '2×'.
  ///
  /// In en, this message translates to:
  /// **'{value} times'**
  String spokenTimes(String value);

  /// D240 Q5 B: what a screen reader says for a range shown with an en dash, e.g. '2024 – 2026'.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String spokenRange(String from, String to);

  /// D240 Q5 B: what a screen reader says for '2018 – present'.
  ///
  /// In en, this message translates to:
  /// **'{start} to present'**
  String spokenRangeOngoing(String start);

  /// D240 Q5 B: spoken form of the A–Z sort label.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get gallerySortAzSpoken;

  /// D240 Q5 B: spoken form of the Z–A sort label.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get gallerySortZaSpoken;

  /// Reels Filter window (D253): action on the Filter by heading that removes every filter and the saved filter.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get reelsFilterClearAll;

  /// Reels Filter window (D253 Q6 A): hint of the search field on top of the window, after the search icon.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get reelsFilterSearchHint;

  /// Reels Filter window (D253): first suggestion row; adds the typed text as a Title filter.
  ///
  /// In en, this message translates to:
  /// **'Title contains “{text}”'**
  String reelsFilterTitleContains(String text);

  /// Reels Filter window (D253 Q2 A): row that sets the video length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get reelsFilterLength;

  /// Reels Filter window (D253): line under the Favorites switch.
  ///
  /// In en, this message translates to:
  /// **'Liked in this app'**
  String get reelsFilterFavoritesSub;

  /// Reels Filter window (D253): row that opens the less used filters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get reelsFilterMore;

  /// Reels Filter window (D253): line under More filters.
  ///
  /// In en, this message translates to:
  /// **'Rating, resolution and {count} more'**
  String reelsFilterMoreSub(int count);

  /// Reels Filter window (D253): title of the saved-filter list inside the window.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get reelsFilterSavedTitle;

  /// Reels Filter window (D253 Q3 B): line under the chips while a saved filter is on and nothing was added to it.
  ///
  /// In en, this message translates to:
  /// **'“{name}” applies as one block. Edit its own conditions in Browse.'**
  String reelsFilterBlock(String name);

  /// Reels Filter window (D253 Q3 B): line under the chips while filters were added on top of the saved filter.
  ///
  /// In en, this message translates to:
  /// **'Changed since saved'**
  String get reelsFilterChanged;

  /// Reels Filter window (D253): Length choice that sets no length.
  ///
  /// In en, this message translates to:
  /// **'Any length'**
  String get reelsFilterAnyLength;

  /// Reels Filter window (D253): Length choice, e.g. 'Under 3 min'.
  ///
  /// In en, this message translates to:
  /// **'Under {minutes} min'**
  String reelsFilterUnderMinutes(String minutes);

  /// Reels Filter window (D253): Length choice with From and To fields.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get reelsFilterCustomRange;

  /// Reels Filter window (D253): line under Custom range.
  ///
  /// In en, this message translates to:
  /// **'From and To, in seconds'**
  String get reelsFilterCustomRangeSub;

  /// Reels Filter window (D253): chip of a custom length range.
  ///
  /// In en, this message translates to:
  /// **'Length: {from} to {to} s'**
  String reelsFilterLengthRange(String from, String to);

  /// Reels Filter window (D253): chip of a custom length with only From set.
  ///
  /// In en, this message translates to:
  /// **'Length: {from} s or more'**
  String reelsFilterLengthFrom(String from);

  /// Reels Filter window (D253): chip of a custom length with only To set.
  ///
  /// In en, this message translates to:
  /// **'Length: up to {to} s'**
  String reelsFilterLengthTo(String to);

  /// Reels Filter window (D253): Orientation choice that sets none.
  ///
  /// In en, this message translates to:
  /// **'Any orientation'**
  String get reelsFilterAnyOrientation;

  /// Reels Filter window (D253): Recently added choice that sets none.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get reelsFilterAnyTime;

  /// Reels Filter window (D253): Recently added choice and chip, e.g. 'Last 30 days'.
  ///
  /// In en, this message translates to:
  /// **'Last {days} days'**
  String reelsFilterLastDays(String days);

  /// Reels Filter window (D253): row under the Rating stars that removes the rating filter.
  ///
  /// In en, this message translates to:
  /// **'Clear rating'**
  String get reelsFilterClearRating;

  /// Reels Filter window (D253): Resolution condition that keeps the size and bigger.
  ///
  /// In en, this message translates to:
  /// **'at least'**
  String get reelsFilterAtLeast;

  /// Reels Filter window (D253): Resolution choice that sets none.
  ///
  /// In en, this message translates to:
  /// **'Any resolution'**
  String get reelsFilterAnyResolution;

  /// Reels Filter window (D253): Resolution row that shows the less used sizes.
  ///
  /// In en, this message translates to:
  /// **'More sizes'**
  String get reelsFilterMoreSizes;

  /// Reels Filter window (D253): line under More sizes while they are folded.
  ///
  /// In en, this message translates to:
  /// **'144p, 240p, 540p, 1920p, 5K to 8K, Huge'**
  String get reelsFilterMoreSizesSub;

  /// Reels Filter window (D253): line under the 1920p size (Stash counts 1920p inside 4K).
  ///
  /// In en, this message translates to:
  /// **'Part of 4K'**
  String get reelsFilterPartOf4k;

  /// Reels Filter window (D253): Resolution line while no size is set.
  ///
  /// In en, this message translates to:
  /// **'Stash compares the shorter side of the video.'**
  String get reelsFilterResolutionNote;

  /// Reels Filter window (D253): Resolution line for at least.
  ///
  /// In en, this message translates to:
  /// **'At least {size}: the shorter side is {min} or more.'**
  String reelsFilterResAtLeast(String size, String min);

  /// Reels Filter window (D253): Resolution line for is.
  ///
  /// In en, this message translates to:
  /// **'Is {size}: the shorter side is {min} to {max}.'**
  String reelsFilterResIs(String size, String min, String max);

  /// Reels Filter window (D253): Resolution line for is not.
  ///
  /// In en, this message translates to:
  /// **'Is not {size}: the shorter side is under {min} or over {max}.'**
  String reelsFilterResIsNot(String size, String min, String max);

  /// Reels Filter window (D253): Resolution line for less than.
  ///
  /// In en, this message translates to:
  /// **'Less than {size}: the shorter side is under {min}.'**
  String reelsFilterResLess(String size, String min);

  /// Reels Filter window (D253): hint of the field in the Title editor.
  ///
  /// In en, this message translates to:
  /// **'Title contains'**
  String get reelsFilterTitleHint;

  /// Reels Filter window (D253): Title editor row that adds the typed text.
  ///
  /// In en, this message translates to:
  /// **'Add “{text}”'**
  String reelsFilterTitleAdd(String text);

  /// Reels Filter window (D253): Title editor row for typed text that is already added; a tap removes it.
  ///
  /// In en, this message translates to:
  /// **'Added “{text}”'**
  String reelsFilterTitleAdded(String text);

  /// Reels Filter window (D253): Title editor line for includes.
  ///
  /// In en, this message translates to:
  /// **'Scenes whose title has any of these'**
  String get reelsFilterTitleAny;

  /// Reels Filter window (D253): Title editor line for includes all.
  ///
  /// In en, this message translates to:
  /// **'Scenes whose title has all of these'**
  String get reelsFilterTitleAll;

  /// Reels Filter window (D253): Title editor line for excludes.
  ///
  /// In en, this message translates to:
  /// **'Scenes whose title has none of these'**
  String get reelsFilterTitleNone;

  /// Reels Filter window (D253): Title editor line while no title is added.
  ///
  /// In en, this message translates to:
  /// **'Each one matches anywhere in the title, upper or lower case.'**
  String get reelsFilterTitleHelp;

  /// Reels Filter window (D253): chip of one title.
  ///
  /// In en, this message translates to:
  /// **'“{text}”'**
  String reelsFilterChipTitle(String text);

  /// Reels Filter window (D253): chip of an excluded title, performer, studio, tag or group.
  ///
  /// In en, this message translates to:
  /// **'Not {name}'**
  String reelsFilterChipNot(String name);

  /// Reels Filter window (D253): chip of a filter with a value, e.g. 'Rating: greater than 3 stars'.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String reelsFilterChipValue(String label, String value);

  /// Reels Filter window (D253): chip after all the chips once +N more was tapped; folds them to two lines.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get reelsFilterShowLess;

  /// Reels Filter window (D253): arrow on a sub-view's heading that goes back one view.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get reelsFilterBack;

  /// Reels Filter window (D253): TalkBack label of a chip; a tap opens its editor.
  ///
  /// In en, this message translates to:
  /// **'{kind}: {name}. Tap to edit.'**
  String reelsFilterChipA11y(String kind, String name);

  /// Reels Filter window (D253): TalkBack label of a row whose filter is set (the dot).
  ///
  /// In en, this message translates to:
  /// **'{row}, in use'**
  String reelsFilterRowInUse(String row);

  /// Reels Filter window (D253): TalkBack label of a search suggestion that is already a filter; a tap removes it.
  ///
  /// In en, this message translates to:
  /// **'{label}, picked'**
  String reelsFilterPickedA11y(String label);

  /// Edit server: heading of the list of the server's addresses (home network, Tailscale, internet).
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addrSectionTitle;

  /// Edit server: tag of a private (local network) address.
  ///
  /// In en, this message translates to:
  /// **'Home network'**
  String get addrKindHome;

  /// Edit server: tag of a Tailscale address.
  ///
  /// In en, this message translates to:
  /// **'Tailscale'**
  String get addrKindTailscale;

  /// Edit server: tag of a public address.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get addrKindInternet;

  /// Edit server: mark on the address the app reaches the server at now.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get addrInUse;

  /// Edit server: line on an address that a check found to belong to another server; adding it again checks it again.
  ///
  /// In en, this message translates to:
  /// **'Not used: another server answered here'**
  String get addrMarked;

  /// Edit server: removes one extra address of the server.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get addrRemove;

  /// Edit server: opens the window to add another address of this same server.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addrAdd;

  /// Title of the window that adds another address to a server.
  ///
  /// In en, this message translates to:
  /// **'Add an address'**
  String get addrAddTitle;

  /// Help line in the add-address window.
  ///
  /// In en, this message translates to:
  /// **'Another way to reach this same server, such as its Tailscale or home network address.'**
  String get addrAddHelp;

  /// Button that checks and adds the typed address.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addrAddAction;

  /// Add-address window: the typed address is being checked.
  ///
  /// In en, this message translates to:
  /// **'Checking {address}…'**
  String addrChecking(String address);

  /// Add-address window: the address did not answer as Stash.
  ///
  /// In en, this message translates to:
  /// **'Nothing answered at {address}.'**
  String addrNoAnswer(String address);

  /// Add-address window: the address belongs to another Stash.
  ///
  /// In en, this message translates to:
  /// **'That is a different server, so it was not added.'**
  String get addrNotSame;

  /// Add-address window: the typed address is already in the list.
  ///
  /// In en, this message translates to:
  /// **'This server already has that address.'**
  String get addrAlready;

  /// Add-address window and server setup: the address belongs to another saved server and was not taken over.
  ///
  /// In en, this message translates to:
  /// **'That address is saved as {name}.'**
  String addrSavedAs(String name);

  /// Server setup: an edit to an address this app marked as another server cannot be saved until the server's key is typed.
  ///
  /// In en, this message translates to:
  /// **'Enter this server\'s key to use that address.'**
  String get addrKeyNeeded;

  /// Server setup: an edit to an address this app marked as another server was refused although a key was typed; the address could not be shown to be the same server.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t prove this address is this server.'**
  String get addrNotProven;

  /// Add-address window: saving failed.
  ///
  /// In en, this message translates to:
  /// **'The address could not be saved. Try again.'**
  String get addrSaveFailed;

  /// Add-address window: trusts the self-signed certificate of this address only.
  ///
  /// In en, this message translates to:
  /// **'Trust this certificate'**
  String get addrTrustCert;

  /// Question when the app cannot prove that an address is a saved server.
  ///
  /// In en, this message translates to:
  /// **'Is this the same server?'**
  String get sameServerTitle;

  /// Why the question is asked, with the scene count the address reports.
  ///
  /// In en, this message translates to:
  /// **'{address} has {count, plural, =0{no scenes} =1{1 scene} other{{count} scenes}}, so the app can’t tell if it is {name}. If it is, its data is shared.'**
  String sameServerBody(String address, int count, String name);

  /// Why the question is asked when the scene count could not be read.
  ///
  /// In en, this message translates to:
  /// **'The app could not read {address}, so it can’t tell if it is {name}. If it is, data is shared.'**
  String sameServerBodyUnread(String address, String name);

  /// Why the question is asked when the identity proof matched only part of what was remembered.
  ///
  /// In en, this message translates to:
  /// **'{address} looks like {name}, but only part of it could be checked. If it is the same, data is shared.'**
  String sameServerBodyPartly(String address, String name);

  /// Adds the address to the saved server.
  ///
  /// In en, this message translates to:
  /// **'Yes, same server'**
  String get sameServerYes;

  /// Keeps them as two servers (the default).
  ///
  /// In en, this message translates to:
  /// **'No, a different server'**
  String get sameServerNo;

  /// Offer after a server was added that proved to be one already saved.
  ///
  /// In en, this message translates to:
  /// **'Same server as {name}?'**
  String sameServerFoundTitle(String name);

  /// Body of the offer to add an address instead of a second server.
  ///
  /// In en, this message translates to:
  /// **'{address} is {name}, which is already saved. Add it as another address, so it is one server?'**
  String sameServerFoundBody(String address, String name);

  /// Adds the new address to the saved server (the default).
  ///
  /// In en, this message translates to:
  /// **'Add as address'**
  String get sameServerAddAddress;

  /// Saves it as its own server.
  ///
  /// In en, this message translates to:
  /// **'Keep as new server'**
  String get sameServerKeepSeparate;

  /// Find my server: keeps the saved address and adds the found one as a second way in.
  ///
  /// In en, this message translates to:
  /// **'Add as another address'**
  String get startAddAsAddress;

  /// Body of the offer to merge two saved servers that proved to be one.
  ///
  /// In en, this message translates to:
  /// **'{address} is {name}, which is already saved separately. Merge {name} into {into}, so it is one server?'**
  String srvMergeFoundBody(String address, String name, String into);

  /// Merges the two saved servers (the default of the offer).
  ///
  /// In en, this message translates to:
  /// **'Merge servers'**
  String get srvMergeAction;

  /// Leaves the two saved servers as they are.
  ///
  /// In en, this message translates to:
  /// **'Keep both servers'**
  String get srvMergeKeepBoth;

  /// Title while two saved servers are merged.
  ///
  /// In en, this message translates to:
  /// **'Merging servers'**
  String get srvMergeRunningTitle;

  /// Shown while the merge runs.
  ///
  /// In en, this message translates to:
  /// **'Moving {from} into {into}. Keep the app open until this finishes.'**
  String srvMergeRunningBody(String from, String into);

  /// Title after the merge finished.
  ///
  /// In en, this message translates to:
  /// **'Servers merged'**
  String get srvMergeDoneTitle;

  /// Result of a finished merge.
  ///
  /// In en, this message translates to:
  /// **'{into} now has both addresses and the data of both.'**
  String srvMergeDoneBody(String into);

  /// Title when the merge stopped before the end.
  ///
  /// In en, this message translates to:
  /// **'The merge did not finish'**
  String get srvMergeFailedTitle;

  /// Result of a merge that stopped; a journal, when one was written, finishes it at the next start.
  ///
  /// In en, this message translates to:
  /// **'Nothing was lost. Try again. If part was done, the app finishes it at the next start.'**
  String get srvMergeFailedBody;

  /// Closes the merge result.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get srvMergeClose;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
