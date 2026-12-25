// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Toasty Stash';

  @override
  String get navHome => 'Home';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navReels => 'Reels';

  @override
  String get navFeed => 'Feed';

  @override
  String get navSettings => 'Settings';

  @override
  String get navHomeTooltip => 'Home';

  @override
  String get navBrowseTooltip => 'Browse';

  @override
  String get navReelsTooltip => 'Reels';

  @override
  String get navFeedTooltip => 'Feed';

  @override
  String get navSettingsTooltip => 'Settings';

  @override
  String get connectionStartLoading => 'Loading your servers…';

  @override
  String get connectionAddServerTitle => 'Add a Stash server';

  @override
  String get connectionEditServerTitle => 'Edit server';

  @override
  String connectionIntro(String version) {
    return 'Works with Stash $version.';
  }

  @override
  String get connectionUrlLabel => 'Server address';

  @override
  String get connectionUrlHint => 'http://192.168.1.10:9999';

  @override
  String get connectionNameLabel => 'Name (optional)';

  @override
  String get connectionAuthApiKey => 'API key';

  @override
  String get connectionAuthPassword => 'Username and password';

  @override
  String get connectionApiKeyLabel => 'API key (optional)';

  @override
  String get connectionApiKeyKeepHint => 'Leave empty to keep the saved key';

  @override
  String get connectionUsernameLabel => 'Username';

  @override
  String get connectionPasswordLabel => 'Password';

  @override
  String get connectionTestButton => 'Test connection';

  @override
  String get connectionTesting => 'Testing connection…';

  @override
  String get connectionUrlEmpty => 'Enter the server address.';

  @override
  String get connectionUrlInvalid => 'That doesn\'t look like a web address.';

  @override
  String get connectionUrlScheme => 'Start with http:// or https://.';

  @override
  String get connectionUrlCredentials =>
      'Enter the username and password below, not in the address.';

  @override
  String get connectionResultSuccessTitle => 'Connected';

  @override
  String connectionResultSuccessBody(String version, String address) {
    return 'Stash $version answered at $address.';
  }

  @override
  String get connectionActionSave => 'Save and continue';

  @override
  String get connectionResultAuthTitle => 'Sign-in needed';

  @override
  String get connectionResultAuthBody =>
      'Enter the API key, or your username and password.';

  @override
  String get connectionResultAuthRejectedBody =>
      'Sign-in rejected. Check your details and try again.';

  @override
  String get connectionActionEnterCredentials => 'Enter credentials';

  @override
  String get connectionResultSslTitle => 'HTTPS required';

  @override
  String get connectionResultSslBody =>
      'The server only accepts secure connections.';

  @override
  String get connectionActionUseHttps => 'Switch to HTTPS';

  @override
  String get connectionResultSelfSignedTitle => 'Certificate not trusted';

  @override
  String get connectionResultSelfSignedBody =>
      'It isn\'t from a known authority. Trust it only after checking the fingerprint.';

  @override
  String get connectionActionReviewCertificate => 'Review certificate';

  @override
  String get connectionResultUnsupportedTitle => 'Unsupported Stash version';

  @override
  String connectionResultUnsupportedBody(String found, String supported) {
    return 'This server runs Stash $found. Toasty Stash supports $supported.';
  }

  @override
  String connectionNoVersionBody(String supported) {
    return 'This server did not report its Stash version. Toasty Stash supports $supported.';
  }

  @override
  String get connectionUnknownVersion => 'an unknown version';

  @override
  String connectionServerTooOld(String found, String minimum) {
    return 'Stash $found is too old. Update the server to $minimum or newer.';
  }

  @override
  String connectionSupportedRange(String minimum) {
    return '$minimum or newer';
  }

  @override
  String get connectionActionChangeAddress => 'Change address';

  @override
  String get connectionResultErrorTitle => 'Couldn\'t connect';

  @override
  String get connectionErrorOffline =>
      'Can\'t reach the server. Check the address and network.';

  @override
  String get connectionErrorTimeout => 'The server took too long. Try again.';

  @override
  String get connectionErrorDns => 'The server name couldn\'t be found.';

  @override
  String get connectionErrorTls => 'The secure connection failed.';

  @override
  String get connectionErrorNotStash =>
      'That address didn\'t answer like a Stash server.';

  @override
  String get connectionErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get connectionActionRetry => 'Try again';

  @override
  String get connectionSaveFailed => 'Couldn\'t save. Try again.';

  @override
  String get trustTitle => 'Trust this certificate?';

  @override
  String get trustWarning =>
      'Trust it only if this fingerprint matches the Stash server\'s. Otherwise someone on the network could be posing as it.';

  @override
  String get trustServerLabel => 'Server';

  @override
  String get trustFingerprintLabel => 'SHA-256 fingerprint';

  @override
  String get trustSubjectLabel => 'Issued to';

  @override
  String get trustIssuerLabel => 'Issued by';

  @override
  String get trustValidityLabel => 'Valid';

  @override
  String trustValidityRange(String from, String until) {
    return '$from – $until';
  }

  @override
  String get trustAccept => 'Trust for this server';

  @override
  String get trustCancel => 'Don\'t trust';

  @override
  String get serversTitle => 'Servers';

  @override
  String get serversAdd => 'Add server';

  @override
  String get serversActive => 'Active';

  @override
  String get serversSwitch => 'Use this server';

  @override
  String get serversEdit => 'Edit';

  @override
  String get serversSignOut => 'Sign out';

  @override
  String get serversRevokeTrust => 'Stop trusting certificate';

  @override
  String get serversDelete => 'Delete';

  @override
  String get serversSelfSignedWarning => 'Trusted self-signed certificate';

  @override
  String serversDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get serversDeleteBody =>
      'Saved sign-in is removed. You can also clear this server\'s data on this device.';

  @override
  String get serversDeleteKeepData => 'Delete, keep local data';

  @override
  String get serversDeleteWipeData => 'Delete and clear data';

  @override
  String get serversSignOutTitle => 'Sign out?';

  @override
  String get serversSignOutBody =>
      'The saved API key is removed from this device.';

  @override
  String get serversSignOutRevoke =>
      'Also reset the server\'s API key (other apps lose access)';

  @override
  String get serversSignOutConfirm => 'Sign out';

  @override
  String get serversActionFailed => 'That didn\'t work. Try again.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsSearchClear => 'Clear search';

  @override
  String get settingsSearchNoResults => 'No settings match';

  @override
  String get settingsSearchNoResultsHint => 'Try a shorter word.';

  @override
  String get settingsGroupApp => 'App';

  @override
  String get settingsGroupServer => 'Server';

  @override
  String get settingsGroupActivity => 'Server activity';

  @override
  String get settingsChooseCategory => 'Choose a category';

  @override
  String get settingsChooseCategoryHint => 'Its settings appear here.';

  @override
  String get settingsHelpTitle => 'About this setting';

  @override
  String get settingsHelpEmpty => 'Select a setting to see what it does.';

  @override
  String get settingsUnsavedBadge => 'Unsaved';

  @override
  String get settingsFieldEdited => 'Edited';

  @override
  String get settingsFieldRevert => 'Undo change';

  @override
  String settingsUnsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsaved changes',
      one: '1 unsaved change',
    );
    return '$_temp0';
  }

  @override
  String settingsInvalidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fix $count settings before saving',
      one: 'Fix 1 setting before saving',
    );
    return '$_temp0';
  }

  @override
  String get settingsSave => 'Save';

  @override
  String get settingsSaving => 'Saving…';

  @override
  String get settingsDiscard => 'Discard';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get settingsUndo => 'Undo';

  @override
  String get settingsUndone => 'Change undone';

  @override
  String get settingsSaveNotKept => 'Not kept by the server';

  @override
  String get settingsRetry => 'Try again';

  @override
  String get settingsLoadFailedTitle => 'Couldn\'t load server settings';

  @override
  String get settingsLoadFailedBody => 'App settings still work.';

  @override
  String get settingsPartialData => 'Some server settings couldn\'t be loaded.';

  @override
  String get settingsNoServerTitle => 'No server connected';

  @override
  String get settingsNoServerBody => 'Add or choose a server.';

  @override
  String settingsActiveServer(String name) {
    return 'Active: $name';
  }

  @override
  String get settingsNoActiveServer => 'No server chosen';

  @override
  String get settingsNotSet => 'Not set';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsOk => 'OK';

  @override
  String settingsCurrentValueUnknown(String value) {
    return '$value (current)';
  }

  @override
  String settingsValueSpeed(String value) {
    return '$value×';
  }

  @override
  String settingsValueSeconds(String value) {
    return '$value s';
  }

  @override
  String settingsValueMb(String value) {
    return '$value MB';
  }

  @override
  String settingsValuePercent(String value) {
    return '$value%';
  }

  @override
  String get settingsErrorRequired => 'Required';

  @override
  String get settingsErrorNumber => 'Enter a whole number';

  @override
  String get settingsErrorDecimal => 'Enter a number';

  @override
  String settingsErrorRange(String min, String max) {
    return 'Enter a value from $min to $max';
  }

  @override
  String get settingsErrorFormat => 'Invalid format';

  @override
  String get settingsErrorRegex => 'Invalid regex';

  @override
  String settingsErrorRegexLine(String line) {
    return 'Line $line: invalid regex';
  }

  @override
  String settingsErrorItemLine(String line) {
    return 'Line $line: unexpected value';
  }

  @override
  String get settingsErrorJson => 'Not a valid JSON object';

  @override
  String get settingsErrorSpritesOrder => 'Fewest can\'t be more than most';

  @override
  String get settingsErrorBlobsPath => 'Choose a folder';

  @override
  String get settingsErrorMd5Naming =>
      'Turn on Calculate MD5 to name files by MD5';

  @override
  String get settingsErrorMenuEmpty => 'Keep at least one menu item';

  @override
  String get settingsErrorDuplicate => 'Already in the list';

  @override
  String get settingsBrowseFolders => 'Browse server folders';

  @override
  String get settingsFolderPickerTitle => 'Choose a folder';

  @override
  String get settingsFolderUp => 'Up one level';

  @override
  String get settingsFolderUse => 'Use this folder';

  @override
  String get settingsFolderEmpty => 'No folders here';

  @override
  String settingsFolderLoadFailed(String message) {
    return 'Couldn\'t list folders: $message';
  }

  @override
  String get settingsLibraryAdd => 'Add folder';

  @override
  String get settingsLibraryEdit => 'Edit folder';

  @override
  String get settingsLibraryRemove => 'Remove folder';

  @override
  String get settingsLibraryPath => 'Folder path';

  @override
  String get settingsLibraryExcludeVideo => 'Skip videos';

  @override
  String get settingsLibraryExcludeImage => 'Skip images';

  @override
  String get settingsLibraryNoFolders => 'No folders yet';

  @override
  String get settingsMenuItemScenes => 'Scenes';

  @override
  String get settingsMenuItemImages => 'Images';

  @override
  String get settingsMenuItemGroups => 'Groups';

  @override
  String get settingsMenuItemMarkers => 'Markers';

  @override
  String get settingsMenuItemGalleries => 'Galleries';

  @override
  String get settingsMenuItemPerformers => 'Performers';

  @override
  String get settingsMenuItemStudios => 'Studios';

  @override
  String get settingsMenuItemTags => 'Tags';

  @override
  String get settingsAccentAction => 'Action accent';

  @override
  String get settingsAccentActionDesc => 'Buttons, links, focus and playback';

  @override
  String get settingsAccentLike => 'Like accent';

  @override
  String get settingsAccentLikeDesc => 'Favorites and likes';

  @override
  String get settingsAccentPresets => 'Presets';

  @override
  String get settingsAccentPresetDefault => 'Theme default';

  @override
  String get settingsAccentPresetMidnight => 'Midnight blue';

  @override
  String get settingsAccentPresetWarm => 'Warm';

  @override
  String get settingsAccentPresetLavender => 'Lavender';

  @override
  String get settingsAccentReset => 'Reset to defaults';

  @override
  String get settingsAccentHexLabel => 'Color code';

  @override
  String get settingsAccentHexHint => '#48AFF0';

  @override
  String get settingsAccentHexInvalid => 'Use a code like #48AFF0';

  @override
  String settingsAccentLowContrast(String ratio) {
    return 'Low contrast ($ratio:1)';
  }

  @override
  String get settingsClearImageCache => 'Clear image memory';

  @override
  String get settingsClearImageCacheDone => 'Image memory cleared';

  @override
  String get settingsClear => 'Clear';

  @override
  String get settingsLoginNone =>
      'No login. Anyone on the network can use the server.';

  @override
  String settingsLoginAs(String name) {
    return 'Login required ($name)';
  }

  @override
  String get settingsLoginSet => 'Set login';

  @override
  String get settingsLoginChange => 'Change login';

  @override
  String get settingsLoginRemove => 'Remove login';

  @override
  String get settingsLoginRemoveConfirm =>
      'Remove the login? Anyone who can reach the server can then use it.';

  @override
  String get settingsLoginUsername => 'Username';

  @override
  String get settingsLoginPassword => 'New password';

  @override
  String get settingsLoginPasswordConfirm => 'Confirm new password';

  @override
  String get settingsLoginMismatch => 'Passwords do not match';

  @override
  String get settingsLoginEnableNote =>
      'This app stays signed in with an API key.';

  @override
  String get settingsLoginSaved => 'Login saved';

  @override
  String get settingsLoginRemoved => 'Login removed';

  @override
  String settingsLoginKeyFailed(String message) {
    return 'Login saved, but sign-in failed: $message. Sign in again from Servers.';
  }

  @override
  String get settingsApiKeyInUse => 'API key in use';

  @override
  String get settingsApiKeyNone => 'No API key saved';

  @override
  String get settingsApiKeyNeedsLogin => 'Set a login first.';

  @override
  String get settingsApiKeyShow => 'Show API key';

  @override
  String get settingsApiKeyHide => 'Hide API key';

  @override
  String get settingsApiKeyCopy => 'Copy API key';

  @override
  String get settingsApiKeyCopied => 'API key copied';

  @override
  String get settingsApiKeyGenerate => 'New API key';

  @override
  String get settingsApiKeyGenerateConfirm =>
      'Create a new API key? Other apps using the old key lose access.';

  @override
  String get settingsApiKeyGenerated => 'New API key saved';

  @override
  String get settingsApiKeyClear => 'Remove API key';

  @override
  String get settingsApiKeyClearConfirm =>
      'Remove the API key? Every app using it, including this one, loses access.';

  @override
  String get settingsApiKeyCleared => 'API key removed';

  @override
  String get settingsStashBoxNone => 'No stash-box instances';

  @override
  String get settingsStashBoxAdd => 'Add instance';

  @override
  String get settingsStashBoxEdit => 'Edit instance';

  @override
  String get settingsStashBoxDelete => 'Delete instance';

  @override
  String settingsStashBoxDeleteConfirm(String name) {
    return 'Delete $name? Its API key is removed from the server.';
  }

  @override
  String get settingsStashBoxEndpoint => 'Endpoint';

  @override
  String get settingsStashBoxEndpointHint => 'https://stashdb.org/graphql';

  @override
  String get settingsStashBoxName => 'Name';

  @override
  String get settingsStashBoxApiKey => 'API key';

  @override
  String get settingsStashBoxApiKeyKeep =>
      'Leave empty to keep the current key';

  @override
  String get settingsStashBoxRate => 'Requests per minute';

  @override
  String get settingsStashBoxValidate => 'Test';

  @override
  String get settingsStashBoxValid => 'Credentials work';

  @override
  String settingsStashBoxInvalid(String status) {
    return 'Credentials don\'t work: $status';
  }

  @override
  String get settingsStashBoxSaved => 'Stash-box instances saved';

  @override
  String get settingsStashBoxEndpointInvalid =>
      'Enter an http or https address';

  @override
  String get settingsStashBoxNameTaken => 'Name already used';

  @override
  String get settingsDlnaRunning => 'Running';

  @override
  String settingsDlnaRunningUntil(String time) {
    return 'Running until $time';
  }

  @override
  String get settingsDlnaStopped => 'Stopped';

  @override
  String settingsDlnaStartsAt(String time) {
    return 'Stopped, starts at $time';
  }

  @override
  String get settingsDlnaRecentIps => 'Recently seen addresses';

  @override
  String get settingsDlnaAllowedIps => 'Temporarily allowed addresses';

  @override
  String get settingsDlnaNoIps => 'None';

  @override
  String get settingsDlnaViewOnlyNote =>
      'Start, stop and allow addresses in Stash\'s web interface.';

  @override
  String settingsDlnaStatusFailed(String message) {
    return 'Couldn\'t read DLNA status: $message';
  }

  @override
  String get settingsReadOnlyCopy => 'Copy';

  @override
  String get settingsCopied => 'Copied';

  @override
  String get settingsOfflineSaveBlocked =>
      'Couldn\'t save. Your edits are kept.';

  @override
  String get setSectionAppearanceLabel => 'Appearance';

  @override
  String get setSectionAppearanceDesc => 'Theme and accent colors';

  @override
  String get setSectionPlaybackLabel => 'Playback';

  @override
  String get setSectionPlaybackDesc => 'Autoplay, resume, seeking, captions';

  @override
  String get setSectionForYouLabel => 'For you';

  @override
  String get setSectionForYouDesc =>
      'How Home, Reels, Feed and Up next pick videos';

  @override
  String get setSectionCacheLabel => 'Data & storage';

  @override
  String get setSectionCacheDesc => 'Caches and previews';

  @override
  String get setSectionPrivacyLabel => 'Privacy & security';

  @override
  String get setSectionPrivacyDesc => 'Screen and search history';

  @override
  String get setSectionServersLabel => 'Servers';

  @override
  String get setSectionServersDesc => 'Add, switch and edit servers';

  @override
  String get setSectionLibraryLabel => 'Library';

  @override
  String get setSectionLibraryDesc =>
      'Folders, file types, exclusions, deleting';

  @override
  String get setSectionInterfaceLabel => 'Web interface';

  @override
  String get setSectionInterfaceDesc => 'Shared with the Stash web UI';

  @override
  String get setSectionSecurityLabel => 'Security';

  @override
  String get setSectionSecurityDesc => 'Login and API key';

  @override
  String get setSectionMetadataProvidersLabel => 'Metadata providers';

  @override
  String get setSectionMetadataProvidersDesc => 'Stash-boxes and scrapers';

  @override
  String get setSectionServicesLabel => 'Services';

  @override
  String get setSectionServicesDesc => 'DLNA';

  @override
  String get setSectionSystemLabel => 'System';

  @override
  String get setSectionSystemDesc =>
      'Paths, transcoding, previews, sprites, logging';

  @override
  String get setSectionLogsLabel => 'Logs';

  @override
  String get setSectionLogsDesc => 'Server log';

  @override
  String get setSectionChangelogLabel => 'What\'s new';

  @override
  String get setSectionChangelogDesc => 'This app\'s release notes';

  @override
  String get setSectionAboutLabel => 'About Toasty Stash';

  @override
  String get setSectionAboutDesc => 'Version, what\'s new, licenses';

  @override
  String get setSectionSupportLabel => 'Support the app';

  @override
  String get setSectionSupportDesc => 'Patreon';

  @override
  String get setSectionJobsLabel => 'Jobs and logs';

  @override
  String get setSectionJobsDesc => 'Running jobs and server log';

  @override
  String get setSectionStatisticsLabel => 'Statistics';

  @override
  String get setSectionStatisticsDesc => 'Library totals';

  @override
  String get setGroupAccentLabel => 'Accent colors';

  @override
  String get setGroupPlaybackStartLabel => 'Starting playback';

  @override
  String get setGroupPlaybackSeekLabel => 'Double-tap to seek';

  @override
  String get setGroupPlaybackHistoryLabel => 'History';

  @override
  String get setGroupCardsLabel => 'Cards';

  @override
  String get setGroupImageCacheLabel => 'Images';

  @override
  String get setGroupLibraryFoldersLabel => 'Library folders';

  @override
  String get setGroupFileTypesLabel => 'File types';

  @override
  String get setGroupExclusionsLabel => 'Exclusions';

  @override
  String get setGroupDeletingLabel => 'Deleting';

  @override
  String get setGroupImagesLabel => 'Images';

  @override
  String get setGroupBasicsLabel => 'Basics';

  @override
  String get setGroupMenuLabel => 'Menu';

  @override
  String get setGroupRatingLabel => 'Rating system';

  @override
  String get setGroupScenePlayerLabel => 'Scene player';

  @override
  String get setGroupWallLabel => 'Wall and previews';

  @override
  String get setGroupLightboxLabel => 'Image viewer';

  @override
  String get setGroupDetailPagesLabel => 'Detail pages';

  @override
  String get setGroupEditingLabel => 'Editing';

  @override
  String get setGroupInteractiveLabel => 'Interactive';

  @override
  String get setGroupCustomizationLabel => 'Web interface customization';

  @override
  String get setGroupLoginLabel => 'Login';

  @override
  String get setGroupApiKeyLabel => 'API key';

  @override
  String get setGroupSessionsLabel => 'Sessions';

  @override
  String get setGroupStashBoxesLabel => 'Stash-box instances';

  @override
  String get setGroupScrapingLabel => 'Scraping';

  @override
  String get setGroupDlnaStatusLabel => 'DLNA status';

  @override
  String get setGroupDlnaLabel => 'DLNA';

  @override
  String get setGroupPathsLabel => 'Paths';

  @override
  String get setGroupBinariesLabel => 'Programs';

  @override
  String get setGroupDatabaseLabel => 'Database and blobs';

  @override
  String get setGroupHashingLabel => 'Hashing';

  @override
  String get setGroupTranscodingLabel => 'Transcoding';

  @override
  String get setGroupPerformanceLabel => 'Performance';

  @override
  String get setGroupPreviewsLabel => 'Preview generation';

  @override
  String get setGroupSpritesLabel => 'Sprite generation';

  @override
  String get setGroupHeatmapsLabel => 'Funscript heatmaps';

  @override
  String get setGroupLoggingLabel => 'Logging';

  @override
  String get setFieldLibraryPathsLabel => 'Library folders';

  @override
  String get setFieldLibraryPathsDesc => 'Folders Stash scans';

  @override
  String get setFieldVideoExtensionsLabel => 'Video extensions';

  @override
  String get setFieldVideoExtensionsDesc => 'One per line, without the dot';

  @override
  String get setFieldImageExtensionsLabel => 'Image extensions';

  @override
  String get setFieldImageExtensionsDesc => 'One per line, without the dot';

  @override
  String get setFieldGalleryExtensionsLabel => 'Gallery archive extensions';

  @override
  String get setFieldGalleryExtensionsDesc =>
      'Archives read as galleries, one per line';

  @override
  String get setFieldCreateGalleriesFromFoldersLabel =>
      'Create galleries from folders';

  @override
  String get setFieldCreateGalleriesFromFoldersDesc =>
      'Folders that hold images become galleries';

  @override
  String get setFieldGalleryCoverRegexLabel => 'Gallery cover pattern';

  @override
  String get setFieldGalleryCoverRegexDesc =>
      'Regex matching the cover\'s file name';

  @override
  String get setFieldVideoExcludesLabel => 'Excluded video paths';

  @override
  String get setFieldVideoExcludesDesc =>
      'One regex per line; matching paths are skipped';

  @override
  String get setFieldImageExcludesLabel => 'Excluded image paths';

  @override
  String get setFieldImageExcludesDesc =>
      'One regex per line; matching paths are skipped';

  @override
  String get setFieldDeleteFileDefaultLabel => 'Delete file by default';

  @override
  String get setFieldDeleteFileDefaultDesc =>
      'Preselect “Delete file” when deleting';

  @override
  String get setFieldDeleteGeneratedDefaultLabel =>
      'Delete generated files by default';

  @override
  String get setFieldDeleteGeneratedDefaultDesc =>
      'Preselect “Delete generated files” when deleting';

  @override
  String get setFieldDeleteTrashPathLabel => 'Trash folder';

  @override
  String get setFieldDeleteTrashPathDesc =>
      'Deleted files move here. Empty deletes them';

  @override
  String get setFieldWriteImageThumbnailsLabel => 'Save image thumbnails';

  @override
  String get setFieldWriteImageThumbnailsDesc =>
      'Save generated thumbnails to disk';

  @override
  String get setFieldCreateImageClipsFromVideosLabel =>
      'Image clips from videos';

  @override
  String get setFieldCreateImageClipsFromVideosDesc =>
      'Treat videos as clips in image-only folders';

  @override
  String get setFieldLanguageLabel => 'Web interface language';

  @override
  String get setFieldLanguageDesc => 'Language code such as en-US';

  @override
  String get setFieldSfwContentModeLabel => 'SFW mode';

  @override
  String get setFieldSfwContentModeDesc => 'Hide adult details';

  @override
  String get setFieldShowStudioAsTextLabel => 'Studio as text';

  @override
  String get setFieldShowStudioAsTextDesc =>
      'Show studio names instead of studio logos';

  @override
  String get setFieldAbbreviateCountersLabel => 'Short counters';

  @override
  String get setFieldAbbreviateCountersDesc => 'Show 1.2K instead of 1200';

  @override
  String get setFieldMenuItemsLabel => 'Menu items';

  @override
  String get setFieldMenuItemsDesc => 'Shown in the web interface menu';

  @override
  String get setFieldRatingSystemLabel => 'Rating system';

  @override
  String get setFieldRatingSystemDesc => 'How ratings are shown and entered';

  @override
  String get setChoiceRatingSystemStars => 'Stars';

  @override
  String get setChoiceRatingSystemDecimal => 'Decimal (0 to 10)';

  @override
  String get setFieldStarPrecisionLabel => 'Star precision';

  @override
  String get setFieldStarPrecisionDesc =>
      'Smallest step when rating with stars';

  @override
  String get setChoiceStarPrecisionFull => 'Full star';

  @override
  String get setChoiceStarPrecisionHalf => 'Half star';

  @override
  String get setChoiceStarPrecisionQuarter => 'Quarter star';

  @override
  String get setChoiceStarPrecisionTenth => 'Tenth of a star';

  @override
  String get setFieldShowScrubberLabel => 'Show scrubber';

  @override
  String get setFieldShowScrubberDesc => 'Thumbnail strip under the player';

  @override
  String get setFieldAutostartVideoLabel => 'Autostart video';

  @override
  String get setFieldAutostartVideoDesc => 'Start playing when a scene opens';

  @override
  String get setFieldAutostartVideoOnPlaySelectedLabel =>
      'Autostart from play buttons';

  @override
  String get setFieldAutostartVideoOnPlaySelectedDesc =>
      'From Play selected or Play random';

  @override
  String get setFieldContinuePlaylistDefaultLabel => 'Continue playlist';

  @override
  String get setFieldContinuePlaylistDefaultDesc =>
      'Play the next scene when one ends';

  @override
  String get setFieldMaximumLoopDurationLabel => 'Loop scenes shorter than';

  @override
  String get setFieldMaximumLoopDurationDesc => 'Seconds. 0 turns looping off';

  @override
  String get setFieldWallShowTitleLabel => 'Titles on the wall';

  @override
  String get setFieldWallShowTitleDesc => 'Show titles and tags on wall tiles';

  @override
  String get setFieldWallPlaybackLabel => 'Wall previews';

  @override
  String get setFieldWallPlaybackDesc => 'What wall tiles play';

  @override
  String get setChoiceWallPlaybackVideo => 'Video preview';

  @override
  String get setChoiceWallPlaybackAnimation => 'Animated image';

  @override
  String get setChoiceWallPlaybackImage => 'Still image';

  @override
  String get setFieldSoundOnPreviewLabel => 'Sound on previews';

  @override
  String get setFieldSoundOnPreviewDesc => 'Play audio in hover previews';

  @override
  String get setFieldSlideshowDelayLabel => 'Slideshow delay';

  @override
  String get setFieldSlideshowDelayDesc => 'Seconds per image';

  @override
  String get setFieldLightboxDisplayModeLabel => 'Display mode';

  @override
  String get setFieldLightboxDisplayModeDesc => 'How images are sized';

  @override
  String get setChoiceLightboxDisplayModeOriginal => 'Original size';

  @override
  String get setChoiceLightboxDisplayModeFitXy => 'Fit to screen';

  @override
  String get setChoiceLightboxDisplayModeFitX => 'Fit to width';

  @override
  String get setFieldLightboxScaleUpLabel => 'Enlarge small images';

  @override
  String get setFieldLightboxResetZoomLabel => 'Reset zoom when moving on';

  @override
  String get setFieldLightboxResetZoomDesc =>
      'Zoom returns to fit on the next image';

  @override
  String get setFieldLightboxScrollModeLabel => 'Scroll wheel';

  @override
  String get setFieldLightboxScrollModeDesc =>
      'What scrolling does in the viewer';

  @override
  String get setChoiceLightboxScrollModeZoom => 'Zoom';

  @override
  String get setChoiceLightboxScrollModePanY => 'Move up and down';

  @override
  String get setFieldLightboxScrollAttemptsLabel => 'Scrolls before next image';

  @override
  String get setFieldLightboxScrollAttemptsDesc =>
      'Scrolls past the edge before changing image';

  @override
  String get setFieldLightboxDisableAnimationLabel => 'No image animation';

  @override
  String get setFieldShowAllDetailsLabel => 'Show all details';

  @override
  String get setFieldShowAllDetailsDesc =>
      'Expand every section on detail pages';

  @override
  String get setFieldCompactExpandedDetailsLabel => 'Compact expanded details';

  @override
  String get setFieldCompactExpandedDetailsDesc =>
      'Tighter layout when details are expanded';

  @override
  String get setFieldPerformerBackgroundLabel => 'Performer background image';

  @override
  String get setFieldStudioBackgroundLabel => 'Studio background image';

  @override
  String get setFieldTagBackgroundLabel => 'Tag background image';

  @override
  String get setFieldGroupBackgroundLabel => 'Group background image';

  @override
  String get setFieldShowChildTagContentLabel => 'Include sub-tag content';

  @override
  String get setFieldShowChildTagContentDesc =>
      'Tag pages also list items tagged with sub-tags';

  @override
  String get setFieldShowChildStudioContentLabel =>
      'Include sub-studio content';

  @override
  String get setFieldShowChildStudioContentDesc =>
      'Studio pages also list items from child studios';

  @override
  String get setFieldShowTagCardOnHoverLabel => 'Tag card on hover';

  @override
  String get setFieldShowTagCardOnHoverDesc =>
      'Show a tag card when pointing at a tag';

  @override
  String get setFieldShowLinksOnPerformerCardLabel =>
      'Links on performer cards';

  @override
  String get setFieldDisableCreatePerformerLabel =>
      'No quick-create for performers';

  @override
  String get setFieldDisableCreatePerformerDesc =>
      'Hide \"create new\" in performer pickers';

  @override
  String get setFieldDisableCreateStudioLabel => 'No quick-create for studios';

  @override
  String get setFieldDisableCreateStudioDesc =>
      'Hide \"create new\" in studio pickers';

  @override
  String get setFieldDisableCreateTagLabel => 'No quick-create for tags';

  @override
  String get setFieldDisableCreateTagDesc =>
      'Hide \"create new\" in tag pickers';

  @override
  String get setFieldDisableCreateGroupLabel => 'No quick-create for groups';

  @override
  String get setFieldDisableCreateGroupDesc =>
      'Hide \"create new\" in group pickers';

  @override
  String get setFieldDisableCreateGalleryLabel =>
      'No quick-create for galleries';

  @override
  String get setFieldDisableCreateGalleryDesc =>
      'Hide \"create new\" in gallery pickers';

  @override
  String get setFieldFunscriptOffsetLabel => 'Funscript offset';

  @override
  String get setFieldFunscriptOffsetDesc =>
      'Milliseconds added to funscript timing';

  @override
  String get setFieldUseStashHostedFunscriptLabel => 'Server-hosted funscripts';

  @override
  String get setFieldCssEnabledLabel => 'Custom CSS';

  @override
  String get setFieldCssEnabledDesc => 'Web interface only';

  @override
  String get setFieldCssLabel => 'Custom CSS code';

  @override
  String get setFieldJavascriptEnabledLabel => 'Custom JavaScript';

  @override
  String get setFieldJavascriptEnabledDesc => 'Web interface only';

  @override
  String get setFieldJavascriptLabel => 'Custom JavaScript code';

  @override
  String get setFieldCustomLocalesEnabledLabel => 'Custom text';

  @override
  String get setFieldCustomLocalesEnabledDesc => 'Web interface only';

  @override
  String get setFieldCustomLocalesLabel => 'Custom text overrides';

  @override
  String get setFieldCustomLocalesDesc => 'JSON object of text overrides';

  @override
  String get setFieldMaxSessionAgeLabel => 'Session length';

  @override
  String get setFieldMaxSessionAgeDesc => 'Seconds a web sign-in stays valid';

  @override
  String get setFieldScraperUserAgentLabel => 'User agent';

  @override
  String get setFieldScraperUserAgentDesc => 'Empty uses the default';

  @override
  String get setFieldScraperCdpPathLabel => 'Chrome path or address';

  @override
  String get setFieldScraperCdpPathDesc => 'For scrapers that need a browser';

  @override
  String get setFieldScraperCertCheckLabel => 'Check certificates';

  @override
  String get setFieldScraperCertCheckDesc =>
      'Reject invalid certificates when scraping';

  @override
  String get setFieldExcludeTagPatternsLabel => 'Ignored tags';

  @override
  String get setFieldExcludeTagPatternsDesc =>
      'One regex per line; matching tags are dropped';

  @override
  String get setFieldDlnaServerNameLabel => 'Server name';

  @override
  String get setFieldDlnaServerNameDesc =>
      'Shown on DLNA devices. Empty uses the default';

  @override
  String get setFieldDlnaEnabledLabel => 'Start with the server';

  @override
  String get setFieldDlnaPortLabel => 'Port';

  @override
  String get setFieldDlnaWhitelistedIpsLabel => 'Always allowed addresses';

  @override
  String get setFieldDlnaWhitelistedIpsDesc => 'One IP address per line';

  @override
  String get setFieldDlnaInterfacesLabel => 'Network interfaces';

  @override
  String get setFieldDlnaInterfacesDesc => 'One per line. Empty uses all';

  @override
  String get setFieldDlnaVideoSortOrderLabel => 'Video order';

  @override
  String get setChoiceDlnaVideoSortOrderTitle => 'Title';

  @override
  String get setChoiceDlnaVideoSortOrderDate => 'Date';

  @override
  String get setChoiceDlnaVideoSortOrderCreatedAt => 'Date added';

  @override
  String get setChoiceDlnaVideoSortOrderUpdatedAt => 'Date updated';

  @override
  String get setChoiceDlnaVideoSortOrderPath => 'Path';

  @override
  String get setChoiceDlnaVideoSortOrderDuration => 'Duration';

  @override
  String get setChoiceDlnaVideoSortOrderRating => 'Rating';

  @override
  String get setChoiceDlnaVideoSortOrderRandom => 'Random';

  @override
  String get setFieldConfigFilePathLabel => 'Configuration file';

  @override
  String get setFieldGeneratedPathLabel => 'Generated files';

  @override
  String get setFieldGeneratedPathDesc => 'Previews, sprites and transcodes';

  @override
  String get setFieldCachePathLabel => 'Cache';

  @override
  String get setFieldCachePathDesc => 'Temporary files';

  @override
  String get setFieldMetadataPathLabel => 'Metadata';

  @override
  String get setFieldMetadataPathDesc => 'Import and export files';

  @override
  String get setFieldScrapersPathLabel => 'Scrapers';

  @override
  String get setFieldScrapersPathDesc => 'Scraper definitions';

  @override
  String get setFieldBackupDirectoryPathLabel => 'Backups';

  @override
  String get setFieldBackupDirectoryPathDesc =>
      'Empty uses the database folder';

  @override
  String get setFieldCustomPerformerImageLocationLabel =>
      'Default performer images';

  @override
  String get setFieldCustomPerformerImageLocationDesc =>
      'Used for performers without an image';

  @override
  String get setFieldFfmpegPathLabel => 'ffmpeg program';

  @override
  String get setFieldFfmpegPathDesc => 'Empty finds it automatically';

  @override
  String get setFieldFfprobePathLabel => 'ffprobe program';

  @override
  String get setFieldFfprobePathDesc => 'Empty finds it automatically';

  @override
  String get setFieldPythonPathLabel => 'Python program';

  @override
  String get setFieldPythonPathDesc =>
      'For scrapers and plugins. Empty finds it automatically';

  @override
  String get setFieldDatabasePathLabel => 'Database file';

  @override
  String get setFieldDatabasePathDesc => 'Applies after a server restart';

  @override
  String get setFieldBlobsStorageLabel => 'Image storage';

  @override
  String get setFieldBlobsStorageDesc =>
      'Where covers and other images are kept';

  @override
  String get setChoiceBlobsStorageDatabase => 'In the database';

  @override
  String get setChoiceBlobsStorageFilesystem => 'In a folder';

  @override
  String get setFieldBlobsPathLabel => 'Image storage folder';

  @override
  String get setFieldBlobsPathDesc => 'Needed when images are kept in a folder';

  @override
  String get setFieldCalculateMd5Label => 'Calculate MD5';

  @override
  String get setFieldCalculateMd5Desc =>
      'Also hash videos with MD5 (slower scans)';

  @override
  String get setFieldVideoFileNamingAlgorithmLabel => 'Generated file names';

  @override
  String get setFieldVideoFileNamingAlgorithmDesc =>
      'Checksum used to name generated files';

  @override
  String get setChoiceVideoFileNamingAlgorithmOshash => 'oshash';

  @override
  String get setChoiceVideoFileNamingAlgorithmMd5 => 'MD5';

  @override
  String get setFieldMaxTranscodeSizeLabel => 'Largest generated transcode';

  @override
  String get setFieldMaxTranscodeSizeDesc =>
      'Highest resolution for saved transcodes';

  @override
  String get setChoiceMaxTranscodeSizeLow => '240p';

  @override
  String get setChoiceMaxTranscodeSizeStandard => '480p';

  @override
  String get setChoiceMaxTranscodeSizeStandardHd => '720p';

  @override
  String get setChoiceMaxTranscodeSizeFullHd => '1080p';

  @override
  String get setChoiceMaxTranscodeSizeFourK => '4K';

  @override
  String get setChoiceMaxTranscodeSizeOriginal => 'Original';

  @override
  String get setFieldMaxStreamingTranscodeSizeLabel => 'Largest live transcode';

  @override
  String get setFieldMaxStreamingTranscodeSizeDesc =>
      'Highest resolution while streaming';

  @override
  String get setChoiceMaxStreamingTranscodeSizeLow => '240p';

  @override
  String get setChoiceMaxStreamingTranscodeSizeStandard => '480p';

  @override
  String get setChoiceMaxStreamingTranscodeSizeStandardHd => '720p';

  @override
  String get setChoiceMaxStreamingTranscodeSizeFullHd => '1080p';

  @override
  String get setChoiceMaxStreamingTranscodeSizeFourK => '4K';

  @override
  String get setChoiceMaxStreamingTranscodeSizeOriginal => 'Original';

  @override
  String get setFieldTranscodeHardwareAccelerationLabel =>
      'Hardware acceleration';

  @override
  String get setFieldTranscodeHardwareAccelerationDesc =>
      'Use the graphics card when available';

  @override
  String get setFieldTranscodeInputArgsLabel => 'Transcode input arguments';

  @override
  String get setFieldTranscodeInputArgsDesc =>
      'One ffmpeg argument per line, before the input';

  @override
  String get setFieldTranscodeOutputArgsLabel => 'Transcode output arguments';

  @override
  String get setFieldTranscodeOutputArgsDesc =>
      'One ffmpeg argument per line, before the output';

  @override
  String get setFieldLiveTranscodeInputArgsLabel =>
      'Live transcode input arguments';

  @override
  String get setFieldLiveTranscodeInputArgsDesc =>
      'One ffmpeg argument per line for streaming';

  @override
  String get setFieldLiveTranscodeOutputArgsLabel =>
      'Live transcode output arguments';

  @override
  String get setFieldLiveTranscodeOutputArgsDesc =>
      'One ffmpeg argument per line for streaming';

  @override
  String get setFieldParallelTasksLabel => 'Parallel tasks';

  @override
  String get setFieldParallelTasksDesc => '0 picks automatically';

  @override
  String get setFieldPreviewPresetLabel => 'Encoding speed';

  @override
  String get setFieldPreviewPresetDesc => 'Slower gives better previews';

  @override
  String get setChoicePreviewPresetUltrafast => 'Ultra fast';

  @override
  String get setChoicePreviewPresetVeryfast => 'Very fast';

  @override
  String get setChoicePreviewPresetFast => 'Fast';

  @override
  String get setChoicePreviewPresetMedium => 'Medium';

  @override
  String get setChoicePreviewPresetSlow => 'Slow';

  @override
  String get setChoicePreviewPresetSlower => 'Slower';

  @override
  String get setChoicePreviewPresetVeryslow => 'Very slow';

  @override
  String get setFieldPreviewAudioLabel => 'Include audio';

  @override
  String get setFieldPreviewSegmentsLabel => 'Segments';

  @override
  String get setFieldPreviewSegmentsDesc => 'Number of clips in a preview';

  @override
  String get setFieldPreviewSegmentDurationLabel => 'Segment length';

  @override
  String get setFieldPreviewSegmentDurationDesc => 'Seconds per clip';

  @override
  String get setFieldPreviewExcludeStartLabel => 'Skip at start';

  @override
  String get setFieldPreviewExcludeStartDesc => 'Seconds (10) or percent (5%)';

  @override
  String get setFieldPreviewExcludeEndLabel => 'Skip at end';

  @override
  String get setFieldPreviewExcludeEndDesc => 'Seconds (10) or percent (5%)';

  @override
  String get setFieldSpriteScreenshotSizeLabel => 'Thumbnail size';

  @override
  String get setFieldSpriteScreenshotSizeDesc => 'Longest side, in pixels';

  @override
  String get setFieldUseCustomSpriteIntervalLabel => 'Custom spacing';

  @override
  String get setFieldUseCustomSpriteIntervalDesc =>
      'Use the values below instead of defaults';

  @override
  String get setFieldSpriteIntervalLabel => 'Seconds between thumbnails';

  @override
  String get setFieldSpriteIntervalDesc => 'Used with custom spacing';

  @override
  String get setFieldMinimumSpritesLabel => 'Fewest thumbnails';

  @override
  String get setFieldMinimumSpritesDesc => 'Used with custom spacing';

  @override
  String get setFieldMaximumSpritesLabel => 'Most thumbnails';

  @override
  String get setFieldMaximumSpritesDesc => 'Used with custom spacing';

  @override
  String get setFieldDrawFunscriptHeatmapRangeLabel => 'Show range';

  @override
  String get setFieldDrawFunscriptHeatmapRangeDesc =>
      'Include the motion range in funscript heatmaps';

  @override
  String get setFieldLogFileLabel => 'Log file';

  @override
  String get setFieldLogFileDesc => 'Empty keeps no file';

  @override
  String get setFieldLogOutLabel => 'Log to console';

  @override
  String get setFieldLogLevelLabel => 'Log level';

  @override
  String get setFieldLogLevelDesc => 'Lowest level that is kept';

  @override
  String get setChoiceLogLevelTrace => 'Trace';

  @override
  String get setChoiceLogLevelDebug => 'Debug';

  @override
  String get setChoiceLogLevelInfo => 'Info';

  @override
  String get setChoiceLogLevelWarning => 'Warning';

  @override
  String get setChoiceLogLevelError => 'Error';

  @override
  String get setFieldLogAccessLabel => 'Log web requests';

  @override
  String get setFieldLogFileMaxSizeLabel => 'Largest log file';

  @override
  String get setFieldLogFileMaxSizeDesc => 'In MB. 0 means no limit';

  @override
  String get setAppAutoplayLabel => 'Autoplay';

  @override
  String get setAppAutoplayDesc => 'Start playing as soon as a video opens';

  @override
  String get setAppDefaultSpeedLabel => 'Default speed';

  @override
  String get setAppSkipForwardSecondsLabel => 'Forward';

  @override
  String get setAppSkipForwardSecondsDesc => 'Double tap on the right';

  @override
  String get setAppSkipBackSecondsLabel => 'Back';

  @override
  String get setAppSkipBackSecondsDesc => 'Double tap on the left';

  @override
  String get setAppSavePlayHistoryLabel => 'Save play history';

  @override
  String get setAppSavePlayHistoryDesc =>
      'Sync resume point, plays and watch time';

  @override
  String get setAppShowOrganizedBadgeLabel => 'Organized badge';

  @override
  String get setAppShowOrganizedBadgeDesc => 'Mark organized items on cards';

  @override
  String get setAppPageSizeLabel => 'Items per page';

  @override
  String get setAppHapticsLabel => 'Haptics';

  @override
  String get setAppHapticsDesc => 'Vibrate on likes, long presses and refresh';

  @override
  String get setAppPullToRefreshLabel => 'Pull to refresh';

  @override
  String get setAppSearchHistoryLabel => 'Remember searches';

  @override
  String get setAppSearchMinCharsLabel => 'Search: minimum characters';

  @override
  String get setAppSearchMinCharsDesc => 'Letters typed before results appear';

  @override
  String get setAppImageCacheMbLabel => 'Image cache size';

  @override
  String get setAppImageCacheMbDesc => 'Storage for thumbnails and images';

  @override
  String get setAppBlurInAppSwitcherLabel => 'Hide in app switcher';

  @override
  String get setAppBlurInAppSwitcherDesc => 'Cover the screen in recent apps';

  @override
  String get setAppShowAdvancedLabel => 'Show expert options';

  @override
  String get setAppShowAdvancedDesc => 'Adds expert rows to every section';

  @override
  String get settingsFailureOffline => 'That didn\'t go through. Try again.';

  @override
  String get settingsFailureAuth =>
      'Access denied. Sign in again from Servers.';

  @override
  String get settingsFailureForbidden =>
      'The server doesn\'t allow this change.';

  @override
  String get settingsFailureTimeout => 'The server took too long. Try again.';

  @override
  String settingsFailureServer(String message) {
    return 'Change rejected: $message';
  }

  @override
  String get settingsFailureStale =>
      'Settings changed on the server. Reload and try again.';

  @override
  String get settingsFailureCancelled => 'Server switched before saving.';

  @override
  String get settingsFailureGeneric => 'That didn\'t work. Try again.';

  @override
  String get settingsSaveFailedShort => 'Couldn\'t save. Your edits are kept.';

  @override
  String settingsSavedSomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes saved, the rest failed',
      one: '1 change saved, the rest failed',
    );
    return '$_temp0';
  }

  @override
  String settingsNotKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count values not kept by the server',
      one: '1 value not kept by the server',
    );
    return '$_temp0';
  }

  @override
  String get settingsReload => 'Reload';

  @override
  String get browseKindScenes => 'Scenes';

  @override
  String get browseKindGalleries => 'Galleries';

  @override
  String get browseKindImages => 'Images';

  @override
  String get browseKindPerformers => 'Performers';

  @override
  String get browseKindStudios => 'Studios';

  @override
  String get browseKindTags => 'Tags';

  @override
  String get browseKindGroups => 'Groups';

  @override
  String get browseKindMarkers => 'Markers';

  @override
  String get browseKindScene => 'Scene';

  @override
  String get browseKindGallery => 'Gallery';

  @override
  String get browseKindImage => 'Image';

  @override
  String get browseKindPerformer => 'Performer';

  @override
  String get browseKindStudio => 'Studio';

  @override
  String get browseKindTag => 'Tag';

  @override
  String get browseKindGroup => 'Group';

  @override
  String get browseKindMarker => 'Marker';

  @override
  String get browseHubLibraryHeading => 'Your library';

  @override
  String get browseHubSavedHeading => 'Saved filters';

  @override
  String get browseHubSavedRow => 'Saved filters';

  @override
  String get browseTileHint => 'Long press for shortcuts';

  @override
  String browseTileSemantic(String kind, String count) {
    return '$kind, $count';
  }

  @override
  String get browseTileMenuAll => 'Browse all';

  @override
  String get browseTileMenuRecent => 'Recently added';

  @override
  String get browseTileMenuTop => 'Top rated';

  @override
  String get browseTileMenuFavorites => 'Favorites';

  @override
  String browseTileMenuLabel(String kind) {
    return 'Shortcuts for $kind';
  }

  @override
  String get browseNoServerTitle => 'No server connected';

  @override
  String get browseNoServerBody => 'Add a server to browse.';

  @override
  String get browseSessionLoading => 'Connecting…';

  @override
  String get browseSearchHint => 'Search';

  @override
  String get browseSearchOpen => 'Search';

  @override
  String get browseSearchClear => 'Clear search';

  @override
  String get browseSavedPill => 'Saved';

  @override
  String get browseFilterButton => 'Edit filter';

  @override
  String browseFilterBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count criteria active',
      one: '1 criterion active',
    );
    return '$_temp0';
  }

  @override
  String browseSortButton(String label) {
    return 'Sort: $label';
  }

  @override
  String get browseDirectionAsc => 'Ascending';

  @override
  String get browseDirectionDesc => 'Descending';

  @override
  String get browseViewSortTitle => 'View & sort';

  @override
  String browseViewSortButton(String sort, String direction) {
    return 'View and sort: $sort, $direction';
  }

  @override
  String browseViewSortButtonRandom(String sort) {
    return 'View and sort: $sort';
  }

  @override
  String get browseMoreButton => 'More';

  @override
  String get browseMenuRefresh => 'Refresh';

  @override
  String get browseMenuJumpToPage => 'Jump to page';

  @override
  String browseCountOf(String shown, String total) {
    return '$shown of $total';
  }

  @override
  String get browseEntityNavLabel => 'Type';

  @override
  String get browseKindPickerHint => 'Choose what to list';

  @override
  String browseChipRemove(String label) {
    return 'Remove $label';
  }

  @override
  String browseChipLabel(String label, String value) {
    return '$label: $value';
  }

  @override
  String browseChipUnsupported(String label) {
    return '$label (not supported)';
  }

  @override
  String browseChipSearch(String q) {
    return 'Search: $q';
  }

  @override
  String browseChipSaved(String name) {
    return 'Saved filter: $name';
  }

  @override
  String get browseClearAll => 'Clear all';

  @override
  String browseLoading(String kind) {
    return 'Loading $kind…';
  }

  @override
  String browseEmptyTitle(String kind) {
    return 'No $kind yet';
  }

  @override
  String get browseEmptyBody => 'Add some in Stash to see them here.';

  @override
  String get browseNoMatchTitle => 'Nothing matches';

  @override
  String get browseNoMatchBody => 'Try clearing your filters.';

  @override
  String get browseClearFilters => 'Clear filters';

  @override
  String browseErrorTitle(String kind) {
    return 'Couldn\'t load $kind';
  }

  @override
  String get browseErrorBody => 'The server returned an error.';

  @override
  String get browseRetry => 'Try again';

  @override
  String get browseLoadMoreFailed => 'Couldn\'t load more.';

  @override
  String get browseLoadingMore => 'Loading more…';

  @override
  String get browseEndOfList => 'No more results';

  @override
  String get browseRefreshFailed =>
      'Couldn\'t refresh. Showing earlier results.';

  @override
  String browseShowing(String shown, String total) {
    return 'Showing $shown of $total';
  }

  @override
  String get browseJumpTitle => 'Jump to page';

  @override
  String browseJumpField(String pages) {
    return 'Page (1 to $pages)';
  }

  @override
  String browseJumpInvalid(String pages) {
    return 'Enter a page from 1 to $pages.';
  }

  @override
  String get browseJumpGo => 'Go';

  @override
  String get browseCancel => 'Cancel';

  @override
  String get browseSortSheetTitle => 'Sort';

  @override
  String get browseSortDirection => 'Direction';

  @override
  String get browseSortBy => 'Sort by';

  @override
  String get browseReshuffle => 'Reshuffle';

  @override
  String get browseReshuffled => 'Reshuffled';

  @override
  String get browseSortOrganized => 'Organized';

  @override
  String get browseSortDate => 'Date';

  @override
  String get browseSortFileCount => 'File count';

  @override
  String get browseSortZipFileCount => 'Zip file count';

  @override
  String get browseSortFileSize => 'File size';

  @override
  String get browseSortDuration => 'Duration';

  @override
  String get browseSortFrameRate => 'Frame rate';

  @override
  String get browseSortBitRate => 'Bit rate';

  @override
  String get browseSortLastPlayedAt => 'Last played';

  @override
  String get browseSortResumeTime => 'Resume time';

  @override
  String get browseSortPlayDuration => 'Play duration';

  @override
  String get browseSortPlayCount => 'Play count';

  @override
  String get browseSortInteractive => 'Interactive';

  @override
  String get browseSortInteractiveSpeed => 'Interactive speed';

  @override
  String get browseSortPerceptualSimilarity => 'Perceptual similarity';

  @override
  String get browseSortPerformerAge => 'Performer age';

  @override
  String get browseSortStudio => 'Studio';

  @override
  String get browseSortTitle => 'Title';

  @override
  String get browseSortPath => 'Path';

  @override
  String get browseSortRating => 'Rating';

  @override
  String get browseSortFileModTime => 'File modified';

  @override
  String get browseSortTagCount => 'Tag count';

  @override
  String get browseSortPerformerCount => 'Performer count';

  @override
  String get browseSortRandom => 'Random';

  @override
  String get browseSortOCounter => 'O-counter';

  @override
  String get browseSortLastOAt => 'Last O';

  @override
  String get browseSortSceneNumber => 'Scene number';

  @override
  String get browseSortStudioCode => 'Studio code';

  @override
  String get browseSortResolution => 'Resolution';

  @override
  String get browseSortCreatedAt => 'Created';

  @override
  String get browseSortUpdatedAt => 'Updated';

  @override
  String get browseSortName => 'Name';

  @override
  String get browseSortHeight => 'Height';

  @override
  String get browseSortBirthdate => 'Birthdate';

  @override
  String get browseSortPenisLength => 'Penis length';

  @override
  String get browseSortCareerStart => 'Career start';

  @override
  String get browseSortCareerEnd => 'Career end';

  @override
  String get browseSortWeight => 'Weight';

  @override
  String get browseSortMeasurements => 'Measurements';

  @override
  String get browseSortScenesDuration => 'Scenes duration';

  @override
  String get browseSortScenesCount => 'Scene count';

  @override
  String get browseSortImagesCount => 'Image count';

  @override
  String get browseSortGalleriesCount => 'Gallery count';

  @override
  String get browseSortLatestScene => 'Latest scene';

  @override
  String get browseSortChildCount => 'Sub-studio count';

  @override
  String get browseSortPerformersCount => 'Performer count';

  @override
  String get browseSortGroupsCount => 'Group count';

  @override
  String get browseSortMarkersCount => 'Marker count';

  @override
  String get browseSortStudiosCount => 'Studio count';

  @override
  String get browseSortSubGroupOrder => 'Sub-group order';

  @override
  String get browseSortSeconds => 'Start time';

  @override
  String get browseSortSceneId => 'Scene ID';

  @override
  String get browseSortScenesUpdatedAt => 'Scene updated';

  @override
  String get browseViewTitle => 'View';

  @override
  String get browseViewGrid => 'Grid';

  @override
  String get browseViewList => 'List';

  @override
  String get browseDensity => 'Density';

  @override
  String get browseDensityDense => 'Dense';

  @override
  String get browseDensityCompact => 'Compact';

  @override
  String get browseDensityCozy => 'Cozy';

  @override
  String get browseDensityLarge => 'Large';

  @override
  String browseFilterTitle(String kind) {
    return 'Filter $kind';
  }

  @override
  String browseFilterResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get browseFilterCounting => 'Counting…';

  @override
  String get browseFilterQuick => 'Quick filters';

  @override
  String get browseFilterApplied => 'Applied criteria';

  @override
  String get browseFilterNone => 'No criteria yet';

  @override
  String get browseFilterAdd => 'Add criterion';

  @override
  String get browseFilterAddAction => 'Add';

  @override
  String get browseFilterApply => 'Apply';

  @override
  String get browseFilterSave => 'Save filter';

  @override
  String get browseFilterPaneTitle => 'Filters';

  @override
  String get browseFilterCollapse => 'Collapse filters';

  @override
  String get browseFilterExpand => 'Open filters';

  @override
  String get browseFilterClose => 'Close filters';

  @override
  String get browseFilterSavedSection => 'Saved filter';

  @override
  String get browseFilterSavedNone => 'None';

  @override
  String browseFilterEdit(String label) {
    return 'Edit $label';
  }

  @override
  String get browseFilterUnsupportedNote =>
      'This app can\'t read this saved criterion. It\'s kept on save but not applied.';

  @override
  String get browseGroupCommon => 'Common';

  @override
  String get browseGroupPeople => 'People & tags';

  @override
  String get browseGroupMedia => 'Media & quality';

  @override
  String get browseGroupFile => 'File & path';

  @override
  String get browseGroupDates => 'Dates & counts';

  @override
  String get browseGroupTools => 'Duplicates & tools';

  @override
  String get browseCritTitle => 'Title';

  @override
  String get browseCritName => 'Name';

  @override
  String get browseCritRating => 'Rating';

  @override
  String get browseCritOrganized => 'Organized';

  @override
  String get browseCritHasMarkers => 'Has markers';

  @override
  String get browseCritResolution => 'Resolution';

  @override
  String get browseCritAverageResolution => 'Average resolution';

  @override
  String get browseCritDuration => 'Duration';

  @override
  String get browseCritTags => 'Tags';

  @override
  String get browseCritSceneTags => 'Scene tags';

  @override
  String get browseCritPerformers => 'Performers';

  @override
  String get browseCritStudios => 'Studios';

  @override
  String get browseCritGroups => 'Groups';

  @override
  String get browseCritGalleries => 'Galleries';

  @override
  String get browseCritScenes => 'Scenes';

  @override
  String get browseCritDate => 'Date';

  @override
  String get browseCritProductionDate => 'Production date';

  @override
  String get browseCritCreated => 'Created';

  @override
  String get browseCritPlayCount => 'Play count';

  @override
  String get browseCritOCounter => 'O-counter';

  @override
  String get browseCritInteractive => 'Interactive';

  @override
  String get browseCritPerformerFavorite => 'Favorite performer';

  @override
  String get browseCritOrientation => 'Orientation';

  @override
  String get browseCritHasChapters => 'Has chapters';

  @override
  String get browseCritImageCount => 'Image count';

  @override
  String get browseCritFavorite => 'Favorite';

  @override
  String get browseCritGender => 'Gender';

  @override
  String get browseCritSceneCount => 'Scene count';

  @override
  String get browseCritAge => 'Age';

  @override
  String get browseCritCountry => 'Country';

  @override
  String get browseCritParents => 'Parents';

  @override
  String get browseCritChildren => 'Children';

  @override
  String get browseCritChildCount => 'Child count';

  @override
  String get browseCritResumeTime => 'Resume time';

  @override
  String get browseModEquals => 'is';

  @override
  String get browseModNotEquals => 'is not';

  @override
  String get browseModGreater => 'greater than';

  @override
  String get browseModLess => 'less than';

  @override
  String get browseModIsNull => 'is empty';

  @override
  String get browseModNotNull => 'is not empty';

  @override
  String get browseModIncludesAll => 'includes all';

  @override
  String get browseModIncludes => 'includes';

  @override
  String get browseModExcludes => 'excludes';

  @override
  String get browseModRegex => 'matches regex';

  @override
  String get browseModNotRegex => 'doesn\'t match regex';

  @override
  String get browseModBetween => 'between';

  @override
  String get browseModNotBetween => 'not between';

  @override
  String browseModValue(String modifier, String value) {
    return '$modifier $value';
  }

  @override
  String browseRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String browseMoreNames(String names, int count) {
    return '$names +$count';
  }

  @override
  String get browseEditorModifier => 'Condition';

  @override
  String get browseEditorValue => 'Value';

  @override
  String get browseEditorFrom => 'From';

  @override
  String get browseEditorTo => 'To';

  @override
  String get browseEditorYes => 'Yes';

  @override
  String get browseEditorNo => 'No';

  @override
  String get browseEditorApply => 'Apply criterion';

  @override
  String get browseEditorInvalidNumber => 'Enter a number.';

  @override
  String get browseEditorInvalidDate => 'Use YYYY-MM-DD.';

  @override
  String get browseEditorInvalidDuration => 'Use m:ss or h:mm:ss.';

  @override
  String get browseEditorDateHint => 'YYYY-MM-DD';

  @override
  String get browseEditorDurationHint => 'h:mm:ss';

  @override
  String browseEditorStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get browseEditorSubItems => 'Include sub-items';

  @override
  String get browseEditorNoResults => 'No matches';

  @override
  String get browseEditorPickRequired => 'Pick at least one.';

  @override
  String get browseEditorEmptyValue => 'Enter a value.';

  @override
  String get browseEditorLookupFailed => 'Couldn\'t search.';

  @override
  String get browseGenderMale => 'Male';

  @override
  String get browseGenderFemale => 'Female';

  @override
  String get browseGenderTransMale => 'Transgender male';

  @override
  String get browseGenderTransFemale => 'Transgender female';

  @override
  String get browseGenderIntersex => 'Intersex';

  @override
  String get browseGenderNonBinary => 'Non-binary';

  @override
  String get browseOrientLandscape => 'Landscape';

  @override
  String get browseOrientPortrait => 'Portrait';

  @override
  String get browseOrientSquare => 'Square';

  @override
  String get browseSavedTitle => 'Saved filters';

  @override
  String get browseSavedSaveCurrent => 'Save current filter';

  @override
  String get browseSavedEmpty => 'No saved filters yet.';

  @override
  String browseSavedRename(String name) {
    return 'Rename $name';
  }

  @override
  String get browseSavedRenameTitle => 'Rename saved filter';

  @override
  String get browseSavedRenameAction => 'Rename';

  @override
  String browseSavedRenamed(String name) {
    return 'Renamed to $name';
  }

  @override
  String get browseSavedRenameFailed => 'Couldn\'t rename the saved filter';

  @override
  String get browseSavedNameTaken => 'Name already used';

  @override
  String browseSavedDelete(String name) {
    return 'Delete $name';
  }

  @override
  String get browseSavedDeleteTitle => 'Delete saved filter?';

  @override
  String browseSavedDeleteBody(String name) {
    return '“$name” will be removed from the server.';
  }

  @override
  String get browseSavedDeleteConfirm => 'Delete';

  @override
  String browseSavedDeleted(String name) {
    return 'Deleted “$name”';
  }

  @override
  String browseSavedSaved(String name) {
    return 'Saved “$name”';
  }

  @override
  String get browseSavedSaveTitle => 'Save filter';

  @override
  String browseSavedFor(String kind) {
    return 'Saves for $kind.';
  }

  @override
  String get browseSavedNameLabel => 'Name';

  @override
  String get browseSavedNameEmpty => 'Enter a name.';

  @override
  String get browseSavedSaveAction => 'Save';

  @override
  String get browseSavedReplaceTitle => 'Replace saved filter?';

  @override
  String browseSavedReplaceBody(String name) {
    return 'A filter named “$name” already exists. Replace it?';
  }

  @override
  String get browseSavedReplace => 'Replace';

  @override
  String get browseSavedSaveFailed => 'Couldn\'t save the filter.';

  @override
  String get browseSavedDeleteFailed => 'Couldn\'t delete the filter.';

  @override
  String get browseWriteOffline => 'Couldn\'t save';

  @override
  String get browseSavedLoadError => 'Couldn\'t load saved filters.';

  @override
  String browseSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved filters',
      one: '1 saved filter',
      zero: 'No saved filters',
    );
    return '$_temp0';
  }

  @override
  String browseRatingBanner(String value) {
    return 'Rating: $value';
  }

  @override
  String browseImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String browseScenesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
    );
    return '$_temp0';
  }

  @override
  String browseTagsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String browseMarkersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count markers',
      one: '1 marker',
    );
    return '$_temp0';
  }

  @override
  String browsePerformersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count performers',
      one: '1 performer',
    );
    return '$_temp0';
  }

  @override
  String browseGalleriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count galleries',
      one: '1 gallery',
    );
    return '$_temp0';
  }

  @override
  String browseGroupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String browseOCount(int count) {
    return 'O-count $count';
  }

  @override
  String get browseOrganized => 'Organized';

  @override
  String get browseFavorite => 'Favorite';

  @override
  String browseMarkerSub(String scene, String time) {
    return '$scene · $time';
  }

  @override
  String browseDetailBody(String kind) {
    return 'More about this $kind is on the way.';
  }

  @override
  String get browseDetailNotFound => 'This page doesn\'t exist.';

  @override
  String get browseFactDate => 'Date';

  @override
  String get browseFactDuration => 'Duration';

  @override
  String get browseFactResolution => 'Resolution';

  @override
  String get browseFactSize => 'Size';

  @override
  String get browseFactPlays => 'Plays';

  @override
  String get browseFactStart => 'Starts at';

  @override
  String get browseBackToTop => 'Back to top';

  @override
  String get sceneLoading => 'Loading scene';

  @override
  String get sceneNotFoundTitle => 'This scene doesn\'t exist';

  @override
  String get sceneNotFoundBody => 'It may have been deleted.';

  @override
  String get sceneErrorTitle => 'Couldn\'t load this scene';

  @override
  String get sceneErrorBody => 'Something went wrong.';

  @override
  String get sceneNoServerTitle => 'No server connected';

  @override
  String get sceneNoServerBody => 'Add or choose a server in Settings.';

  @override
  String get sceneRefreshFailed => 'Couldn\'t refresh. Showing saved details.';

  @override
  String get sceneUntitled => 'Untitled scene';

  @override
  String get scenePlay => 'Play';

  @override
  String get scenePlayLoadingList => 'Loading playlist';

  @override
  String sceneResumeAt(String time) {
    return 'Resume $time';
  }

  @override
  String get scenePlayFromStart => 'Play from start';

  @override
  String get scenePlayHint => 'Opens the player';

  @override
  String get sceneRating => 'Rating';

  @override
  String sceneRatingValue(String value) {
    return '$value of 5 stars';
  }

  @override
  String get sceneRatingNone => 'Not rated';

  @override
  String get sceneRatingSaved => 'Rating saved';

  @override
  String get sceneRatingCleared => 'Rating cleared';

  @override
  String get sceneRatingRestored => 'Rating restored';

  @override
  String get sceneRatingFailed => 'Couldn\'t save rating';

  @override
  String get sceneWriteOffline => 'Couldn\'t save';

  @override
  String get sceneUndo => 'Undo';

  @override
  String sceneOCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'O-count $count',
      one: 'O-count 1',
      zero: 'No O-count',
    );
    return '$_temp0';
  }

  @override
  String scenePlayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Played $count times',
      one: 'Played once',
      zero: 'Never played',
    );
    return '$_temp0';
  }

  @override
  String get sceneOrganized => 'Organized';

  @override
  String get sceneNotStarted => 'Not started';

  @override
  String sceneWatchedPercent(int percent) {
    return 'Watched $percent%';
  }

  @override
  String sceneMarkersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count markers',
      one: '1 marker',
      zero: 'No markers',
    );
    return '$_temp0';
  }

  @override
  String sceneRibbonLabel(String progress, String markers) {
    return '$progress, $markers';
  }

  @override
  String get sceneSectionAbout => 'About';

  @override
  String get sceneSectionMarkers => 'Markers';

  @override
  String get sceneSectionPerformers => 'Performers';

  @override
  String get sceneSectionTags => 'Tags';

  @override
  String get sceneSectionGroups => 'Groups';

  @override
  String get sceneSectionGalleries => 'Galleries';

  @override
  String get sceneSectionFiles => 'File info';

  @override
  String get sceneSectionDetails => 'Details';

  @override
  String get sceneSectionLinks => 'Links';

  @override
  String get sceneSectionCustomFields => 'Custom fields';

  @override
  String get sceneSectionStashIds => 'Stash IDs';

  @override
  String get sceneSectionHistory => 'History';

  @override
  String get sceneTabDetails => 'Details';

  @override
  String sceneTabMarkers(int count) {
    return 'Markers $count';
  }

  @override
  String get sceneTabFiles => 'File info';

  @override
  String sceneTabGalleries(int count) {
    return 'Galleries $count';
  }

  @override
  String sceneTabGroups(int count) {
    return 'Groups $count';
  }

  @override
  String get sceneNoMarkers => 'No markers';

  @override
  String get sceneNone => 'None';

  @override
  String get sceneNoGalleries => 'No galleries linked';

  @override
  String get sceneNoGroups => 'Not in any group';

  @override
  String sceneMarkerSemantic(String title, String time) {
    return '$title, starts at $time';
  }

  @override
  String get sceneMarkerHint => 'Plays the scene from this marker';

  @override
  String sceneGroupIndex(int index) {
    return 'Scene $index';
  }

  @override
  String get sceneOpenHint => 'Opens its details';

  @override
  String get sceneCardPlayHint =>
      'Plays the video. Touch and hold for its details';

  @override
  String get galleryCardOpenHint =>
      'Opens its images. Touch and hold for its details';

  @override
  String sceneCardMenu(String title) {
    return 'More for $title';
  }

  @override
  String get sceneCardDetails => 'Details';

  @override
  String sceneStudioSemantic(String name) {
    return 'Studio $name';
  }

  @override
  String scenePerformerSemantic(String name) {
    return 'Performer $name';
  }

  @override
  String sceneTagSemantic(String name) {
    return 'Tag $name';
  }

  @override
  String sceneGroupSemantic(String name) {
    return 'Group $name';
  }

  @override
  String sceneMoreTags(int count) {
    return '+$count';
  }

  @override
  String sceneMoreTagsSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more tags',
      one: '1 more tag',
    );
    return '$_temp0';
  }

  @override
  String get sceneShowMore => 'Show more';

  @override
  String get sceneShowLess => 'Show less';

  @override
  String sceneFileTitle(int number) {
    return 'File $number';
  }

  @override
  String get scenePrimaryFile => 'Primary file';

  @override
  String get sceneFilePath => 'Path';

  @override
  String get sceneFileSize => 'Size';

  @override
  String get sceneFileDuration => 'Duration';

  @override
  String get sceneFileResolution => 'Resolution';

  @override
  String sceneFileResolutionValue(int width, int height, String label) {
    return '$width × $height ($label)';
  }

  @override
  String get sceneFileFormat => 'Format';

  @override
  String get sceneFileVideoCodec => 'Video encoding';

  @override
  String get sceneFileAudioCodec => 'Audio encoding';

  @override
  String get sceneFileFrameRate => 'Frame rate';

  @override
  String sceneFileFrameRateValue(String fps) {
    return '$fps fps';
  }

  @override
  String get sceneFileBitRate => 'Bit rate';

  @override
  String sceneFileBitRateValue(String mbps) {
    return '$mbps Mbps';
  }

  @override
  String get sceneFileModified => 'Modified';

  @override
  String sceneFileFingerprint(String type) {
    return 'Fingerprint ($type)';
  }

  @override
  String get sceneStreams => 'Streams';

  @override
  String get sceneCaptions => 'Captions';

  @override
  String get sceneFieldCode => 'Code';

  @override
  String get sceneFieldDirector => 'Director';

  @override
  String get sceneFieldDate => 'Date';

  @override
  String get sceneFieldStudio => 'Studio';

  @override
  String get sceneFieldInteractive => 'Interactive speed';

  @override
  String get sceneFieldAdded => 'Added';

  @override
  String get sceneFieldUpdated => 'Updated';

  @override
  String get sceneHistoryPlayCount => 'Play count';

  @override
  String get sceneHistoryPlayDuration => 'Time watched';

  @override
  String get sceneHistoryResume => 'Resume point';

  @override
  String get sceneHistoryLastPlayed => 'Last played';

  @override
  String get sceneHistoryNever => 'Never';

  @override
  String get sceneHistoryOCount => 'O-count';

  @override
  String get sceneHistoryPlays => 'Play dates';

  @override
  String get sceneHistoryOs => 'O dates';

  @override
  String get scenePlayerTitle => 'Player';

  @override
  String scenePlayerPlaceholder(String id) {
    return 'Playback for scene $id opens here in a later update.';
  }

  @override
  String scenePlayerStartsAt(String time) {
    return 'Starts at $time';
  }

  @override
  String get scenePlayerClose => 'Close player';

  @override
  String entityLoading(String kind) {
    return 'Loading $kind';
  }

  @override
  String entityNotFoundTitle(String kind) {
    return 'This $kind doesn\'t exist';
  }

  @override
  String get entityNotFoundBody => 'It may have been deleted or merged.';

  @override
  String entityErrorTitle(String kind) {
    return 'Couldn\'t load this $kind';
  }

  @override
  String get entityErrorBody => 'Something went wrong.';

  @override
  String get entityFavorite => 'Favorite';

  @override
  String get entityFavoriteAdded => 'Added to favorites';

  @override
  String get entityFavoriteRemoved => 'Removed from favorites';

  @override
  String get entityFavoriteRestored => 'Favorite restored';

  @override
  String get entityFavoriteFailed => 'Couldn\'t save favorite';

  @override
  String get entityFavoriteOffline => 'Couldn\'t save favorite';

  @override
  String get entityShowFront => 'Show front cover';

  @override
  String get entityShowBack => 'Show back cover';

  @override
  String entitySince(String date) {
    return 'since $date';
  }

  @override
  String entityParentOf(String name) {
    return 'Part of $name';
  }

  @override
  String entitySortName(String name) {
    return 'Sorted as $name';
  }

  @override
  String entityAliases(String names) {
    return 'Also known as $names';
  }

  @override
  String entityOpenSemantic(String kind, String name) {
    return '$kind $name';
  }

  @override
  String get entityTags => 'Tags';

  @override
  String get entityPrimaryTag => 'Primary tag';

  @override
  String get entityParentStudio => 'Parent studio';

  @override
  String get entityChildStudios => 'Child studios';

  @override
  String get entityParentTags => 'Parent tags';

  @override
  String get entityChildTags => 'Sub-tags';

  @override
  String get entityStudio => 'Studio';

  @override
  String get entitySubGroups => 'Sub-groups';

  @override
  String get entityContainingGroups => 'Contained in';

  @override
  String get entityAppearsWith => 'Appears with';

  @override
  String get entityMoreFromScene => 'More from this scene';

  @override
  String get entityParentScene => 'Parent scene';

  @override
  String get entityOpenScene => 'Open scene';

  @override
  String entityMarkerPlay(String time) {
    return 'Play from $time';
  }

  @override
  String entityMarkerRibbon(String time) {
    return 'Marker at $time';
  }

  @override
  String get entityIncludeSubStudios => 'Include sub-studio content';

  @override
  String get entityIncludeSubTags => 'Include sub-tag content';

  @override
  String get entitySeeAll => 'See all';

  @override
  String browseHubSeeAllSemantic(String title) {
    return '$title, see all';
  }

  @override
  String entitySeeAllSemantic(String section) {
    return 'See all $section';
  }

  @override
  String entityMoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more',
      one: '1 more',
    );
    return '$_temp0';
  }

  @override
  String entityLoadingSection(String section) {
    return 'Loading $section';
  }

  @override
  String entitySectionFailed(String section) {
    return 'Couldn\'t load $section';
  }

  @override
  String get entitySectionDescription => 'Description';

  @override
  String get entitySectionSynopsis => 'Synopsis';

  @override
  String get entitySectionMore => 'More';

  @override
  String get entityGender => 'Gender';

  @override
  String get entityBirthdate => 'Birthdate';

  @override
  String entityBirthdateAge(String date, int age) {
    return '$date ($age)';
  }

  @override
  String get entityDeathDate => 'Death date';

  @override
  String get entityCountry => 'Country';

  @override
  String get entityEthnicity => 'Ethnicity';

  @override
  String get entityHairColor => 'Hair color';

  @override
  String get entityEyeColor => 'Eye color';

  @override
  String get entityHeight => 'Height';

  @override
  String get entityWeight => 'Weight';

  @override
  String entityCentimeters(String value) {
    return '$value cm';
  }

  @override
  String entityKilograms(String value) {
    return '$value kg';
  }

  @override
  String get entityMeasurements => 'Measurements';

  @override
  String get entityFakeTits => 'Fake tits';

  @override
  String get entityPenisLength => 'Penis length';

  @override
  String get entityCircumcised => 'Circumcised';

  @override
  String get entityCircumcisedCut => 'Cut';

  @override
  String get entityCircumcisedUncut => 'Uncut';

  @override
  String get entityCareer => 'Career';

  @override
  String entityCareerOngoing(String start) {
    return '$start – present';
  }

  @override
  String get entityTattoos => 'Tattoos';

  @override
  String get entityPiercings => 'Piercings';

  @override
  String get entityDuration => 'Duration';

  @override
  String get entityStart => 'Start';

  @override
  String get entityEnd => 'End';

  @override
  String entityCountWithChildren(String own, String all) {
    return '$own ($all with children)';
  }

  @override
  String get entityIgnoreAutoTag => 'Ignore auto-tag';

  @override
  String get entityYes => 'Yes';

  @override
  String get entityNo => 'No';

  @override
  String get entityId => 'ID';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerPlayAgain => 'Play again';

  @override
  String playerSkipBack(int seconds) {
    return 'Back $seconds seconds';
  }

  @override
  String playerSkipForward(int seconds) {
    return 'Forward $seconds seconds';
  }

  @override
  String playerSeekBackLabel(int seconds) {
    return '−$seconds';
  }

  @override
  String playerSeekForwardLabel(int seconds) {
    return '+$seconds';
  }

  @override
  String get playerNext => 'Next scene';

  @override
  String get playerPrevious => 'Previous scene';

  @override
  String get playerSeek => 'Seek';

  @override
  String playerPositionOf(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get playerCaptions => 'Captions';

  @override
  String get playerCaptionsOff => 'Off';

  @override
  String playerCaptionOption(String language, String type) {
    return '$language ($type)';
  }

  @override
  String get playerNoCaptions => 'No captions';

  @override
  String get playerAudio => 'Audio track';

  @override
  String playerAudioTrackN(int number) {
    return 'Track $number';
  }

  @override
  String get playerNoAudioTracks => 'Only one audio track';

  @override
  String get playerQualityAuto => 'Auto';

  @override
  String playerQualityHeight(int height) {
    return '${height}p';
  }

  @override
  String get playerFullscreen => 'Full screen';

  @override
  String get playerExitFullscreen => 'Exit full screen';

  @override
  String get playerPane => 'Up next and details';

  @override
  String get playerUpNext => 'Up next';

  @override
  String playerUpNextOne(String title) {
    return 'Up next: $title';
  }

  @override
  String get playerUpNextEmpty => 'Nothing queued';

  @override
  String get playerMarkers => 'Markers';

  @override
  String get playerDetails => 'Details';

  @override
  String get playerNowPlaying => 'Now playing';

  @override
  String get playerBuffering => 'Buffering';

  @override
  String get playerLoading => 'Loading video';

  @override
  String get playerNoServer => 'No server connected';

  @override
  String get playerRetry => 'Try again';

  @override
  String get streamOriginal => 'Original';

  @override
  String get playerTrackFailed => 'Couldn\'t switch tracks';

  @override
  String get playerCaptionsFailed => 'Couldn\'t load captions';

  @override
  String get playerPlayNext => 'Play next';

  @override
  String get playerAddToQueue => 'Add to queue';

  @override
  String get playerAddedNext => 'Plays next';

  @override
  String get playerAddedToQueue => 'Added to queue';

  @override
  String get playerRemoveFromQueue => 'Remove from queue';

  @override
  String playerPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '1 play',
    );
    return '$_temp0';
  }

  @override
  String get playerShowControls => 'Show player controls';

  @override
  String get playerMore => 'More options';

  @override
  String get playerAddO => 'Add O';

  @override
  String playerOCount(int count) {
    return 'O-count $count';
  }

  @override
  String playerOSaved(int count) {
    return 'O-count is now $count';
  }

  @override
  String get playerOFailed => 'Couldn\'t save O-count';

  @override
  String get playerOOffline => 'Couldn\'t save O-count';

  @override
  String get playerSettings => 'Playback settings';

  @override
  String get playerVideoScale => 'Video scale';

  @override
  String get playerScaleFit => 'Fit';

  @override
  String get playerScaleCrop => 'Crop';

  @override
  String get playerScaleFill => 'Stretch';

  @override
  String get playerShowPlaylist => 'Show playlist';

  @override
  String get playerPlaylist => 'Playlist';

  @override
  String get playerSceneDetails => 'Details';

  @override
  String get playerOpenScenePage => 'Open scene page';

  @override
  String playerRemaining(String time) {
    return '-$time';
  }

  @override
  String playerDebugStream(String label) {
    return 'Stream: $label';
  }

  @override
  String playerDebugVideo(String size) {
    return 'Video: $size';
  }

  @override
  String playerDebugFailed(String labels) {
    return 'Failed: $labels';
  }

  @override
  String get playerYes => 'yes';

  @override
  String get playerNo => 'no';

  @override
  String playerRewind(int seconds) {
    return 'Rewind $seconds seconds';
  }

  @override
  String playerMarkersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Markers ($count)',
      one: 'Markers (1)',
    );
    return '$_temp0';
  }

  @override
  String get connectionRecentTitle => 'Recent servers';

  @override
  String get connectionRecentRemove => 'Remove from recent servers';

  @override
  String get connectionAllowUnencrypted => 'Allow unencrypted connection';

  @override
  String get connectionUnencryptedPublicWarning =>
      'This address isn\'t on your local network, so your API key would be sent unencrypted. Use https:// if you can.';

  @override
  String get connectionUnencryptedAllowedWarning =>
      'Unencrypted connection. Your API key isn\'t protected.';

  @override
  String get connectionUnencryptedBlocked =>
      'Allow this or use https:// to continue.';

  @override
  String get shellAuthBanner => 'Sign-in rejected by the server.';

  @override
  String get authRecoveryTitle => 'Sign in again';

  @override
  String get authRecoveryBody =>
      'Enter a new API key or password for this server.';

  @override
  String get authRecoveryForbiddenTitle => 'Access denied';

  @override
  String get authRecoveryForbiddenBody =>
      'This sign-in lacks permission. Update it for this server.';

  @override
  String get authRecoveryAction => 'Edit server';

  @override
  String get stashPublicBlockedTitle => 'Stash blocks public access';

  @override
  String get stashPublicBlockedBody =>
      'Stash blocks public addresses until a username and password are set. Set them in Stash under Settings > Security.';

  @override
  String get stashUntrustedProxyTitle => 'Stash doesn\'t trust the proxy';

  @override
  String get stashUntrustedProxyBody =>
      'Stash doesn\'t trust the proxy in front of it. Add the proxy\'s address to trusted_proxies in Stash\'s config.';

  @override
  String get shellPublicBlockedBanner =>
      'Stash blocks public access until a password is set.';

  @override
  String get shellUntrustedProxyBanner =>
      'Stash doesn\'t trust the proxy. Add it to trusted_proxies.';

  @override
  String get playerSpeed => 'Playback speed';

  @override
  String playerSpeedOption(String speed) {
    return '${speed}x';
  }

  @override
  String get playerRepeatOff => 'Repeat off';

  @override
  String get playerRepeatAll => 'Repeat all';

  @override
  String get playerRepeatOne => 'Repeat one';

  @override
  String get playerShuffle => 'Shuffle';

  @override
  String playerReorder(int position) {
    return 'Move item $position';
  }

  @override
  String get browsePlayAll => 'Play all';

  @override
  String get browsePlayAllFailed => 'Couldn\'t start playback. Try again.';

  @override
  String imageViewerSemantic(int position, int total, String title) {
    return 'Image $position of $total: $title';
  }

  @override
  String imagePosition(int position, int total) {
    return '$position of $total';
  }

  @override
  String get imageLoadingSemantic => 'Loading image';

  @override
  String get imageMissingTitle => 'Image file is missing';

  @override
  String get imageMissingBody => 'The file is gone from the server.';

  @override
  String get imageFailedTitle => 'Couldn\'t show this image';

  @override
  String get imageFailedBody => 'The file couldn\'t be read.';

  @override
  String get imageNoFileTitle => 'This image has no file';

  @override
  String get imageClipTitle => 'Video clip';

  @override
  String get imageClipBody => 'Video clips can\'t play in the image viewer.';

  @override
  String get imageListEmpty => 'No images here';

  @override
  String get imageListFailed => 'Couldn\'t load the images';

  @override
  String get imageAtStart => 'First image';

  @override
  String get imageAtEnd => 'No more images';

  @override
  String get imageClose => 'Close viewer';

  @override
  String get imageRotateLeft => 'Rotate left';

  @override
  String get imageRotateRight => 'Rotate right';

  @override
  String get imageResetView => 'Reset view';

  @override
  String get imageSlideshowStart => 'Play slideshow';

  @override
  String get imageSlideshowStop => 'Stop slideshow';

  @override
  String get imageMore => 'More';

  @override
  String get imageSortTitle => 'Sort images';

  @override
  String get imageOAdd => 'Add O';

  @override
  String get imageOMenuTitle => 'O-count';

  @override
  String get imageOIncrement => 'Increment';

  @override
  String get imageODecrement => 'Decrement';

  @override
  String get imageOReset => 'Reset';

  @override
  String get imageOFailed => 'Couldn\'t change the O-count';

  @override
  String get imageORestored => 'O-count restored';

  @override
  String get sceneOResetTitle => 'Reset the O-count?';

  @override
  String get sceneOResetBody => 'Removes every O for this scene. You can undo.';

  @override
  String get sceneOMenuHint => 'Touch and hold to decrement or reset';

  @override
  String get imageRemove => 'Remove';

  @override
  String get imageOpenItem => 'Open';

  @override
  String imageRelationAdded(String name) {
    return 'Added $name';
  }

  @override
  String imageRelationRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get imageRelationFailed => 'Couldn\'t update the image';

  @override
  String get imageRelationRestored => 'Change undone';

  @override
  String get imageDetailsFailed => 'Couldn\'t load details';

  @override
  String get imageFieldPhotographer => 'Photographer';

  @override
  String get imageFieldPosition => 'Position';

  @override
  String get galleryViewImages => 'View images';

  @override
  String get galleryChapters => 'Chapters';

  @override
  String galleryChapterStart(int index) {
    return 'Image $index';
  }

  @override
  String galleryChapterSemantic(String title, int index) {
    return 'Chapter $title, from image $index';
  }

  @override
  String get galleryImagesEmpty => 'This gallery has no images';

  @override
  String get galleryFieldFolder => 'Folder';

  @override
  String get galleryFieldZip => 'Zip file';

  @override
  String get setupNext => 'Next';

  @override
  String get setupBack => 'Back';

  @override
  String get setupDone => 'Done';

  @override
  String get setupAddressTitle => 'Connect to Stash';

  @override
  String setupAddressHelp(String version) {
    return 'Use the address you open Stash with in a browser. Works with Stash $version.';
  }

  @override
  String get setupCheckingTitle => 'Checking server';

  @override
  String setupCheckingHelp(String address) {
    return 'Connecting to $address…';
  }

  @override
  String get setupUnencryptedTitle => 'Connect without encryption?';

  @override
  String get setupUseHttps => 'Use https:// instead';

  @override
  String get setupCertificateHelp =>
      'This certificate isn\'t from a known authority. Trust it only if the fingerprint matches the Stash server\'s.';

  @override
  String get setupCertificateDeclined =>
      'Certificate not trusted. Check the address, or tap Next to review it.';

  @override
  String get setupSslRequired => 'This server needs an https:// address.';

  @override
  String get setupCredentialsTitle => 'Sign in';

  @override
  String get setupCredentialsHelp =>
      'Enter the API key, or your Stash username and password.';

  @override
  String get setupCredentialsEditHelp =>
      'Leave the key empty to keep the saved one.';

  @override
  String get setupApiKeyLabel => 'API key';

  @override
  String get setupApiKeyHelper => 'In Stash: Settings > Security.';

  @override
  String get setupPaste => 'Paste';

  @override
  String get setupShowSecret => 'Show';

  @override
  String get setupHideSecret => 'Hide';

  @override
  String get setupCredentialsMissing =>
      'Enter the API key, or a username and password.';

  @override
  String get setupNameTitle => 'Name this server';

  @override
  String get setupNameHelp => 'Shown in the server chooser.';

  @override
  String get setupNameLabel => 'Server name';

  @override
  String setupConnected(String version) {
    return 'Connected to Stash $version';
  }

  @override
  String get chooserTitle => 'Choose a server';

  @override
  String get chooserAddAnother => 'Add server';

  @override
  String get chooserManage => 'Manage servers';

  @override
  String chooserMore(String name) {
    return 'More for $name';
  }

  @override
  String get chooserSwitchTooltip => 'Switch server';

  @override
  String get imageFilters => 'Color filters';

  @override
  String get imageFilterBrightness => 'Brightness';

  @override
  String get imageFilterContrast => 'Contrast';

  @override
  String get imageFilterSaturation => 'Saturation';

  @override
  String get imageFilterRed => 'Red';

  @override
  String get imageFilterGreen => 'Green';

  @override
  String get imageFilterBlue => 'Blue';

  @override
  String imageFilterPercent(int value) {
    return '$value%';
  }

  @override
  String get imageFilterSaveImage => 'Save for this image';

  @override
  String get imageFilterSaveGallery => 'Save for this gallery';

  @override
  String get imageFilterReset => 'Reset';

  @override
  String get imageFilterSaved => 'Filters saved';

  @override
  String get imageClipFailed => 'Couldn\'t play this clip';

  @override
  String cardPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '1 play',
    );
    return '$_temp0';
  }

  @override
  String cardFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String cardAdded(String date) {
    return 'Added $date';
  }

  @override
  String cardUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String cardPlayed(String date) {
    return 'Played $date';
  }

  @override
  String cardResumeAt(String time) {
    return 'Resume $time';
  }

  @override
  String cardBorn(String date) {
    return 'Born $date';
  }

  @override
  String get reelsAllScenes => 'All Scenes';

  @override
  String get reelsFilterTooltip => 'Filter and playback';

  @override
  String reelsSortTooltip(String sort) {
    return 'Sort: $sort';
  }

  @override
  String get reelsInfo => 'Scene info';

  @override
  String get reelsClose => 'Close';

  @override
  String get reelsSortAz => 'A-Z';

  @override
  String get reelsSortZa => 'Z-A';

  @override
  String reelsSortRowSelected(String sort, String direction) {
    return '$sort, $direction, selected';
  }

  @override
  String get reelsFilterTitle => 'Filter';

  @override
  String get reelsNoSavedFilters => 'No saved scene filters';

  @override
  String get reelsPlayback => 'Playback';

  @override
  String get reelsLoop => 'Loop';

  @override
  String get reelsAutoAdvance => 'Auto-advance';

  @override
  String get reelsLoading => 'Loading…';

  @override
  String get reelsInfoMissing => 'Couldn\'t load this scene';

  @override
  String get reelsNoResults => 'No results found';

  @override
  String get reelsNoResultsMessage => 'Try another filter.';

  @override
  String get reelsChangeFilter => 'Change filter';

  @override
  String get reelsErrorTitle => 'Couldn\'t load Reels';

  @override
  String get reelsRetry => 'Try again';

  @override
  String get reelsNoServer => 'Connect a server to watch Reels.';

  @override
  String get reelsLoadingScene => 'Loading scene';

  @override
  String get reelsPaused => 'Paused';

  @override
  String get reelsPlaying => 'Playing';

  @override
  String get reelsVideoHint =>
      'Tap to pause or play. Double tap the middle to like, the sides to skip back or forward. Press and hold for 2x speed.';

  @override
  String reelsPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '1 play',
    );
    return '$_temp0';
  }

  @override
  String reelsHeight(int height) {
    return '${height}p';
  }

  @override
  String get reelsRatingSection => 'Rating';

  @override
  String get reelsView => 'View';

  @override
  String get reelsPerformers => 'Performers';

  @override
  String get reelsStudio => 'Studio';

  @override
  String get reelsTags => 'Tags';

  @override
  String reelsMarkers(int count) {
    return 'Markers ($count)';
  }

  @override
  String reelsMarkerRow(String time, String title) {
    return '$time $title';
  }

  @override
  String reelsTimeOf(String position, String duration) {
    return '$position / $duration';
  }

  @override
  String get homeSearchButton => 'Search';

  @override
  String get homeScrollToTop => 'Scroll current list to top';

  @override
  String get homeCustomizeButton => 'Customize rows';

  @override
  String get homeLoading => 'Loading Home';

  @override
  String homeRowLoading(String row) {
    return 'Loading $row';
  }

  @override
  String homeRowRecentlyAdded(String objects) {
    return 'Recently added $objects';
  }

  @override
  String homeRowRecentlyReleased(String objects) {
    return 'Recently released $objects';
  }

  @override
  String get homeSeeMore => 'See more';

  @override
  String homeSeeMoreSemantic(String row) {
    return 'See more of $row in Browse';
  }

  @override
  String homeRowFailed(String row) {
    return 'Couldn\'t load $row';
  }

  @override
  String get homeErrorTitle => 'Couldn\'t load Home';

  @override
  String get homeErrorBody => 'Check your connection.';

  @override
  String get homeEmptyTitle => 'No rows yet';

  @override
  String get homeEmptyBody => 'Add built-in rows or saved filters.';

  @override
  String get homeRefreshFailed => 'Couldn\'t refresh Home';

  @override
  String homeShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count more',
      one: 'Show 1 more',
    );
    return '$_temp0';
  }

  @override
  String homeShowing(String shown, String total) {
    return 'Showing $shown of $total';
  }

  @override
  String get homeRowExpandHint => 'Shows the whole row here';

  @override
  String homeRowMoreFailed(String row) {
    return 'Couldn\'t load more of $row';
  }

  @override
  String get homeEditorTitle => 'Customize rows';

  @override
  String get homeEditorAdd => 'Add row';

  @override
  String get homeEditorSave => 'Save';

  @override
  String get homeEditorCancel => 'Cancel';

  @override
  String homeEditorRemove(String row) {
    return 'Remove $row';
  }

  @override
  String homeEditorDrag(String row) {
    return 'Drag to move $row';
  }

  @override
  String get homeEditorEmpty => 'No rows yet';

  @override
  String get homeEditorUnsupported => 'Unsupported row';

  @override
  String homeEditorSavedFilterRow(String kind, String name) {
    return '$kind: $name';
  }

  @override
  String get homeEditorSaved => 'Rows saved';

  @override
  String get homeEditorSaving => 'Saving rows';

  @override
  String get homeEditorSaveFailed => 'Couldn\'t save rows';

  @override
  String get homeEditorRestored => 'Rows restored';

  @override
  String get homeEditorAddTitle => 'Add a row';

  @override
  String get homeEditorBuiltIn => 'Built-in rows';

  @override
  String get homeEditorSavedFilters => 'Saved filters';

  @override
  String get homeEditorNoSavedFilters => 'All saved filters are on Home';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search scenes, performers, tags';

  @override
  String get searchClear => 'Clear text';

  @override
  String get searchClose => 'Close search';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchRecentClear => 'Clear';

  @override
  String searchRecentRemove(String query) {
    return 'Remove $query from recent searches';
  }

  @override
  String get searchRecentEmpty => 'Search your whole library';

  @override
  String searchMinChars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Type at least $count characters',
      one: 'Type at least 1 character',
    );
    return '$_temp0';
  }

  @override
  String searchNoResults(String query) {
    return 'No results for “$query”';
  }

  @override
  String get searchNoResultsBody => 'Try different words.';

  @override
  String get searchLoading => 'Searching';

  @override
  String searchGroupFailed(String kind) {
    return 'Couldn\'t search $kind';
  }

  @override
  String searchSeeAllSemantic(String kind) {
    return 'See all $kind results in Browse';
  }

  @override
  String get searchHistoryCleared => 'Search history cleared';

  @override
  String get settingsSearchHistoryGroup => 'Search history';

  @override
  String get settingsClearSearchHistory => 'Clear search history';

  @override
  String get settingsClearSearchHistoryDesc => 'For this server';

  @override
  String get searchFailed => 'Couldn\'t search';

  @override
  String get feedApplyFilters => 'Apply';

  @override
  String feedAutoMarker(int value) {
    return 'auto: $value';
  }

  @override
  String get feedBack10 => 'Back 10 seconds';

  @override
  String get feedBackToTop => 'Back to top';

  @override
  String feedBuildGalleries(String count) {
    return '$count galleries indexed';
  }

  @override
  String feedBuildScenes(String count) {
    return '$count scenes indexed';
  }

  @override
  String get feedBuildingBody => 'One-time setup for fast browsing.';

  @override
  String get feedBuildingTitle => 'Building the feed';

  @override
  String get feedCancel => 'Cancel';

  @override
  String feedCardMenu(String title) {
    return 'More options for $title';
  }

  @override
  String get feedClearFilters => 'Clear filters';

  @override
  String get feedCloseSearch => 'Close search';

  @override
  String get feedCloseTheater => 'Close theater';

  @override
  String get feedDiscoverVsFamiliar => 'Discover vs familiar';

  @override
  String get feedEmptyBody => 'Add scenes or galleries to your library.';

  @override
  String get feedEmptyTitle => 'Nothing to show yet';

  @override
  String get feedEnd => 'No more results';

  @override
  String get feedEndFiltered => 'No more matches';

  @override
  String get feedErrorBody => 'Something went wrong. Try again.';

  @override
  String get feedErrorTitle => 'Couldn\'t load the feed';

  @override
  String get feedFilter => 'Filter feed';

  @override
  String get feedFilterTitle => 'Filter feed';

  @override
  String feedFiltersApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters applied',
      one: '1 filter applied',
      zero: 'No filters applied',
    );
    return '$_temp0';
  }

  @override
  String get feedForward10 => 'Forward 10 seconds';

  @override
  String get feedGalleryMix => 'Galleries';

  @override
  String feedGridSize(int count) {
    return '$count images per page';
  }

  @override
  String get feedGridSizeLabel => 'Gallery images per page';

  @override
  String get feedHidden => 'Card hidden';

  @override
  String feedHiddenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hidden cards',
      one: '1 hidden card',
    );
    return '$_temp0';
  }

  @override
  String get feedInfoAudioCodec => 'Audio encoding';

  @override
  String get feedInfoBitRate => 'Bit rate';

  @override
  String get feedInfoDate => 'Date';

  @override
  String get feedInfoDuration => 'Duration';

  @override
  String get feedInfoFailed => 'Couldn\'t load file info';

  @override
  String get feedInfoFrameRate => 'Frame rate';

  @override
  String get feedInfoImages => 'Images';

  @override
  String get feedInfoLoading => 'Loading file info';

  @override
  String get feedInfoModified => 'Modified';

  @override
  String get feedInfoPath => 'Path';

  @override
  String get feedInfoPhotographer => 'Photographer';

  @override
  String get feedInfoResolution => 'Resolution';

  @override
  String get feedInfoSize => 'Size';

  @override
  String get feedInfoVideoCodec => 'Video encoding';

  @override
  String get feedLike => 'Like';

  @override
  String get feedLoading => 'Loading the feed';

  @override
  String get feedLoadingMore => 'Loading more';

  @override
  String get feedMeh => 'Not for me';

  @override
  String get feedMenuDetails => 'Open page';

  @override
  String get feedMenuHide => 'Hide from feed';

  @override
  String get feedMenuInfo => 'Info';

  @override
  String get feedModeAll => 'All';

  @override
  String get feedModeGalleries => 'Galleries';

  @override
  String get feedModeScenes => 'Scenes';

  @override
  String get feedMoreFailed => 'Couldn\'t load more';

  @override
  String get feedMoreFamiliar => 'More of what I like';

  @override
  String get feedMoreSurprises => 'More surprises';

  @override
  String get feedMute => 'Mute';

  @override
  String get feedNoMatches => 'No matches';

  @override
  String get feedNoMatchesBody => 'Try other filters or words.';

  @override
  String get feedOpenDetailsHint => 'Opens the page';

  @override
  String get feedOpenPlayer => 'Open in player';

  @override
  String get feedOpenTheaterHint => 'Opens the theater';

  @override
  String get feedOpenTheaterPageHint =>
      'Opens the theater. Touch and hold for its page';

  @override
  String feedOpenTheaterImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Open $count images in the theater',
      one: 'Open 1 image in the theater',
    );
    return '$_temp0';
  }

  @override
  String get feedPause => 'Pause';

  @override
  String get feedPlay => 'Play';

  @override
  String get feedPlaybackOptions => 'Playback options';

  @override
  String get feedPreviewLoading => 'Loading video';

  @override
  String get feedReload => 'Reload';

  @override
  String get feedReset => 'Reset';

  @override
  String get feedResetAll => 'Reset all preferences';

  @override
  String get feedResetConfirm =>
      'Sliders, mixes and learned picks reset. Likes, mehs and hidden cards stay.';

  @override
  String get feedResetDone => 'Feed preferences reset';

  @override
  String get feedResetWeights => 'Reset to auto';

  @override
  String get feedSceneMix => 'Scenes';

  @override
  String get feedSearch => 'Search the feed';

  @override
  String get feedSearchHint => 'Search';

  @override
  String feedSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get feedSeek => 'Seek';

  @override
  String get feedSettingsAdvanced => 'Advanced';

  @override
  String get feedSettingsContent => 'Content';

  @override
  String get feedSettingsDiscovery => 'Discovery';

  @override
  String get feedSettingsIndex => 'Index';

  @override
  String get feedSettingsPlayback => 'Playback';

  @override
  String get feedSettingsTitle => 'Feed settings';

  @override
  String get feedShowHidden => 'Show again';

  @override
  String get feedShuffle => 'Shuffle';

  @override
  String get feedShuffled => 'Shuffled';

  @override
  String get feedSortForYou => 'For you';

  @override
  String get feedSortMostViewed => 'Most viewed';

  @override
  String get feedSortRandom => 'Random';

  @override
  String get feedSortRecentlyAdded => 'Recently added';

  @override
  String get feedSortRecentlyUpdated => 'Recently updated';

  @override
  String feedSortSemantic(String sort) {
    return 'Sort: $sort';
  }

  @override
  String get feedSortTitle => 'Title';

  @override
  String get feedSortTitleSheet => 'Sort feed';

  @override
  String get feedSpeed => 'Speed';

  @override
  String feedSpeedValue(String speed) {
    return '$speed×';
  }

  @override
  String get feedTapToPlay => 'Tap to play with sound';

  @override
  String get feedTheaterDelay => 'Slideshow delay';

  @override
  String get feedTheaterFailed => 'Couldn\'t load these images';

  @override
  String get feedTheaterFullRes => 'Full resolution';

  @override
  String get feedTheaterNext => 'Next page';

  @override
  String get feedTheaterOptions => 'Theater options';

  @override
  String feedTheaterPage(int page, int total) {
    return '$page / $total';
  }

  @override
  String get feedTheaterPrevious => 'Previous page';

  @override
  String get feedTheaterSlideshow => 'Slideshow';

  @override
  String feedTimeOf(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get feedUndo => 'Undo';

  @override
  String get feedUndoMeh => 'Undo not for me';

  @override
  String get feedUnmute => 'Unmute';

  @override
  String feedVerifyDone(int removed, int added) {
    return 'Index verified: $removed removed, $added added';
  }

  @override
  String get feedVerifyFailed => 'Couldn\'t verify the index';

  @override
  String get feedVerifyIndex => 'Verify feed index';

  @override
  String get feedVerifying => 'Verifying the index';

  @override
  String get feedWeightPerformer => 'Performer';

  @override
  String get feedWeightRecency => 'Recency';

  @override
  String get feedWeightStudio => 'Studio';

  @override
  String get feedWeightTag => 'Tag';

  @override
  String get homeContinueWatching => 'Continue watching';

  @override
  String editTitleEdit(String kind) {
    return 'Edit $kind';
  }

  @override
  String editTitleNew(String kind) {
    return 'New $kind';
  }

  @override
  String get editSave => 'Save';

  @override
  String get editSaving => 'Saving';

  @override
  String get editCreate => 'Create';

  @override
  String get editClose => 'Close editor';

  @override
  String get editDelete => 'Delete';

  @override
  String get editDiscardTitle => 'Discard changes?';

  @override
  String get editDiscardBody => 'Your edits will be lost.';

  @override
  String get editKeepEditing => 'Keep editing';

  @override
  String get editDiscard => 'Discard';

  @override
  String get editRestored => 'Unsaved edits restored';

  @override
  String get editStartOver => 'Start over';

  @override
  String get editServerChanged =>
      'Changed on the server since you started. Only your edits will be saved.';

  @override
  String get editSaved => 'Saved';

  @override
  String get editCreated => 'Created';

  @override
  String get editUnchanged => 'No changes to save';

  @override
  String get editFixFields => 'Fix the highlighted fields';

  @override
  String editSaveFailed(String reason) {
    return 'Couldn\'t save: $reason';
  }

  @override
  String get editSaveOffline => 'Couldn\'t save';

  @override
  String get editUndone => 'Changes undone';

  @override
  String get editUndoFailed => 'Couldn\'t undo';

  @override
  String get editLoadFailed => 'Couldn\'t load this item';

  @override
  String get editLoadFailedBody => 'Check the connection.';

  @override
  String get editNotFound => 'This item no longer exists';

  @override
  String get editNotFoundBody => 'It may have been deleted.';

  @override
  String get editNoServer => 'No server selected';

  @override
  String get editSectionBasics => 'Basics';

  @override
  String get editSectionAppearance => 'Appearance';

  @override
  String get editSectionCareer => 'Career';

  @override
  String get editSectionPeople => 'People';

  @override
  String get editSectionTags => 'Tags';

  @override
  String get editSectionRelations => 'Relations';

  @override
  String get editSectionLinks => 'Links';

  @override
  String get editSectionStashIds => 'Stash IDs';

  @override
  String get editSectionCustomFields => 'Custom fields';

  @override
  String get editSectionNotes => 'Notes';

  @override
  String get editSectionsLabel => 'Jump to a section';

  @override
  String get editFieldTitle => 'Title';

  @override
  String get editFieldCode => 'Studio code';

  @override
  String get editFieldDate => 'Date';

  @override
  String get editFieldDirector => 'Director';

  @override
  String get editFieldRating => 'Rating';

  @override
  String get editFieldOrganized => 'Organized';

  @override
  String get editFieldStudio => 'Studio';

  @override
  String get editFieldPerformers => 'Performers';

  @override
  String get editFieldTags => 'Tags';

  @override
  String get editFieldGroups => 'Groups';

  @override
  String get editFieldGalleries => 'Galleries';

  @override
  String get editFieldScenes => 'Scenes';

  @override
  String get editFieldUrls => 'Links';

  @override
  String get editFieldStashIds => 'Stash IDs';

  @override
  String get editFieldCustomFields => 'Custom fields';

  @override
  String get editFieldDetails => 'Details';

  @override
  String get editFieldName => 'Name';

  @override
  String get editFieldDisambiguation => 'Disambiguation';

  @override
  String get editFieldAliases => 'Aliases';

  @override
  String get editFieldGender => 'Gender';

  @override
  String get editFieldBirthdate => 'Birthdate';

  @override
  String get editFieldDeathDate => 'Death date';

  @override
  String get editFieldCountry => 'Country';

  @override
  String get editFieldEthnicity => 'Ethnicity';

  @override
  String get editFieldFavorite => 'Favorite';

  @override
  String get editFieldIgnoreAutoTag => 'Ignore auto-tag';

  @override
  String get editFieldHairColor => 'Hair color';

  @override
  String get editFieldEyeColor => 'Eye color';

  @override
  String get editFieldHeight => 'Height (cm)';

  @override
  String get editFieldWeight => 'Weight (kg)';

  @override
  String get editFieldMeasurements => 'Measurements';

  @override
  String get editFieldFakeTits => 'Fake tits';

  @override
  String get editFieldPenisLength => 'Penis length (cm)';

  @override
  String get editFieldCircumcised => 'Circumcised';

  @override
  String get editFieldTattoos => 'Tattoos';

  @override
  String get editFieldPiercings => 'Piercings';

  @override
  String get editFieldCareerStart => 'Career start';

  @override
  String get editFieldCareerEnd => 'Career end';

  @override
  String get editFieldParentStudio => 'Parent studio';

  @override
  String get editFieldSortName => 'Sort name';

  @override
  String get editFieldParentTags => 'Parent tags';

  @override
  String get editFieldChildTags => 'Sub-tags';

  @override
  String get editFieldDescription => 'Description';

  @override
  String get editFieldDuration => 'Duration';

  @override
  String get editFieldContainingGroups => 'Containing groups';

  @override
  String get editFieldSubGroups => 'Sub-groups';

  @override
  String get editFieldSynopsis => 'Synopsis';

  @override
  String get editFieldPhotographer => 'Photographer';

  @override
  String get editFieldStart => 'Start';

  @override
  String get editFieldEnd => 'End';

  @override
  String get editFieldPrimaryTag => 'Primary tag';

  @override
  String get editHintDate => 'YYYY-MM-DD, YYYY-MM or YYYY';

  @override
  String get editHintFullDate => 'YYYY-MM-DD';

  @override
  String get editHintDuration => 'h:mm:ss';

  @override
  String get editHintTime => 'm:ss or seconds';

  @override
  String get editHintOptional => 'Optional';

  @override
  String get editPickDate => 'Pick a date';

  @override
  String get editNone => 'None';

  @override
  String get editChoose => 'Choose';

  @override
  String get editClear => 'Clear';

  @override
  String get editAdd => 'Add';

  @override
  String get editAddLink => 'Add link';

  @override
  String get editAddAlias => 'Add alias';

  @override
  String get editAddStashId => 'Add stash ID';

  @override
  String get editAddCustomField => 'Add field';

  @override
  String editRemove(String item) {
    return 'Remove $item';
  }

  @override
  String editRemoveRow(int number) {
    return 'Remove row $number';
  }

  @override
  String get editStashEndpoint => 'Endpoint';

  @override
  String get editStashId => 'Stash ID';

  @override
  String get editCustomName => 'Name';

  @override
  String get editCustomValue => 'Value';

  @override
  String get editSceneNumber => 'Scene no.';

  @override
  String get editGroupDescription => 'Description';

  @override
  String get editIssueRequired => 'Required';

  @override
  String get editIssueInvalidDate =>
      'Use YYYY-MM-DD, YYYY-MM or YYYY with a real date';

  @override
  String get editIssueFullDate => 'Use a full date (YYYY-MM-DD)';

  @override
  String get editIssueWholeNumber => 'Enter a whole number';

  @override
  String get editIssueNumber => 'Enter a number';

  @override
  String get editIssueNegative => 'Can\'t be below zero';

  @override
  String get editIssueDuration => 'Use h:mm:ss, m:ss or seconds';

  @override
  String get editIssueTime => 'Use m:ss, h:mm:ss or seconds (decimals allowed)';

  @override
  String get editIssueEndBeforeStart => 'End must be after start';

  @override
  String get editIssuePastEnd => 'Past the end of the scene';

  @override
  String get editIssueLink => 'Links can\'t contain spaces';

  @override
  String get editIssueStashId => 'Fill in endpoint and ID';

  @override
  String get editIssueFieldName => 'Name required';

  @override
  String get editIssueDuplicateName => 'Name already used';

  @override
  String get editIssueSelf => 'Can\'t link an item to itself';

  @override
  String get editIssueParentAndChild =>
      'A tag can\'t be both parent and sub-tag';

  @override
  String editPickerTitle(String kind) {
    return 'Choose $kind';
  }

  @override
  String get editPickerSearch => 'Search by name';

  @override
  String get editPickerNoResults => 'No matches';

  @override
  String get editPickerFailed => 'Couldn\'t search';

  @override
  String editPickerCreate(String name) {
    return 'Create \"$name\"';
  }

  @override
  String editPickerCreateFailed(String name) {
    return 'Couldn\'t create \"$name\"';
  }

  @override
  String get editPickerDone => 'Done';

  @override
  String editPickerSelected(int count) {
    return '$count selected';
  }

  @override
  String editDeleteTitle(String kind) {
    return 'Delete $kind?';
  }

  @override
  String editDeleteBody(String name) {
    return '\"$name\" will be deleted. This can\'t be undone.';
  }

  @override
  String get editDeleteFile => 'Delete file from disk';

  @override
  String get editDeleteFileTrash => 'Move file to trash';

  @override
  String get editDeleteGenerated => 'Delete generated files';

  @override
  String get editDeleteFilesPermanent =>
      'These files will be permanently deleted:';

  @override
  String get editDeleteFilesTrash => 'These files will move to trash:';

  @override
  String get editDeleteKeepsFiles => 'Files on disk are kept.';

  @override
  String get editDeleteConfirm => 'Delete';

  @override
  String get editDeleting => 'Deleting';

  @override
  String editDeleted(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String editDeleteFailed(String reason) {
    return 'Couldn\'t delete: $reason';
  }

  @override
  String get editDeleteOffline => 'Couldn\'t delete';

  @override
  String get editDeleteLoading => 'Checking files';

  @override
  String get editMenuMore => 'More actions';

  @override
  String get editMenuEdit => 'Edit';

  @override
  String get editMenuDelete => 'Delete';

  @override
  String editMenuNew(String kind) {
    return 'New $kind';
  }

  @override
  String editMarkerScene(String title) {
    return 'Scene: $title';
  }

  @override
  String get playerAddMarker => 'Add marker here';

  @override
  String get feedMenuDelete => 'Delete';

  @override
  String get playerChapters => 'Chapters';

  @override
  String playerChapterOpen(String title) {
    return 'Chapter: $title. Show chapters';
  }

  @override
  String get playerZoomFill => 'Zoomed to fill';

  @override
  String get playerZoomOriginal => 'Original';

  @override
  String playerZoomFree(String factor) {
    return 'Zoom ${factor}x';
  }

  @override
  String playerHoldSpeedOn(String speed) {
    return 'Playing at ${speed}x speed';
  }

  @override
  String get playerAutoplay => 'Autoplay';

  @override
  String get playerAutoplayOn => 'Autoplay is on';

  @override
  String get playerAutoplayOff => 'Autoplay is off';

  @override
  String get playerMuted => 'Muted';

  @override
  String get playerUnmuted => 'Sound on';

  @override
  String get playerLoop => 'Loop video';

  @override
  String get playerOn => 'On';

  @override
  String get playerOff => 'Off';

  @override
  String get playerCaptionStyle => 'Caption style';

  @override
  String get playerCaptionSize => 'Text size';

  @override
  String playerCaptionSizeOption(int percent) {
    return '$percent%';
  }

  @override
  String get playerCaptionBackground => 'Background';

  @override
  String get playerCaptionBgBox => 'Dark box';

  @override
  String get playerCaptionBgOpaque => 'Solid black';

  @override
  String get playerCaptionBgNone => 'None (outlined text)';

  @override
  String get playerStats => 'Stats for nerds';

  @override
  String playerStatsScene(String id) {
    return 'Scene: $id';
  }

  @override
  String playerStatsSource(String height) {
    return 'Source: $height';
  }

  @override
  String playerStatsSpeed(String speed) {
    return 'Speed: ${speed}x';
  }

  @override
  String playerStatsBuffering(String value) {
    return 'Buffering: $value';
  }

  @override
  String playerStatsViewport(String size) {
    return 'Viewport: $size';
  }

  @override
  String playerStatsCaptions(String value) {
    return 'Captions: $value';
  }

  @override
  String get playerSpeedNormal => 'Normal';

  @override
  String get playerSpeedSlower => 'Slower';

  @override
  String get playerSpeedFaster => 'Faster';

  @override
  String get playerSpeedCustom => 'Custom speed';

  @override
  String get adminViewOnly => 'View only';

  @override
  String get adminRefresh => 'Refresh';

  @override
  String get adminLoading => 'Loading';

  @override
  String get adminLiveConnecting => 'Connecting';

  @override
  String get adminLiveOn => 'Live';

  @override
  String adminLivePolling(int seconds) {
    return 'Updating every $seconds s';
  }

  @override
  String get adminLiveError => 'Refresh failed';

  @override
  String get adminLoadFailedTitle => 'Couldn\'t load';

  @override
  String get adminLoadFailedBody => 'Check the connection.';

  @override
  String get adminModeJobs => 'Jobs';

  @override
  String get adminModeLogs => 'Logs';

  @override
  String get adminJobsEmptyTitle => 'No jobs';

  @override
  String get adminJobsEmptyBody => 'Jobs started on the server appear here.';

  @override
  String get adminJobsReadOnlyNote =>
      'Start and stop jobs in Stash\'s web interface.';

  @override
  String get adminJobStatusReady => 'Waiting';

  @override
  String get adminJobStatusRunning => 'Running';

  @override
  String get adminJobStatusFinished => 'Finished';

  @override
  String get adminJobStatusStopping => 'Stopping';

  @override
  String get adminJobStatusCancelled => 'Stopped';

  @override
  String get adminJobStatusFailed => 'Failed';

  @override
  String get adminJobStatusUnknown => 'Unknown';

  @override
  String adminJobPercent(int percent) {
    return '$percent%';
  }

  @override
  String get adminJobWorking => 'Working';

  @override
  String get adminJobWaiting => 'Waiting to start';

  @override
  String adminJobAddedAt(String time) {
    return 'Added $time';
  }

  @override
  String adminJobStartedAt(String time) {
    return 'Started $time';
  }

  @override
  String adminJobEndedAt(String time) {
    return 'Ended $time';
  }

  @override
  String get adminJobStatus => 'Status';

  @override
  String get adminJobProgress => 'Progress';

  @override
  String get adminJobAdded => 'Added';

  @override
  String get adminJobStarted => 'Started';

  @override
  String get adminJobEnded => 'Ended';

  @override
  String get adminJobDuration => 'Duration';

  @override
  String get adminJobSubTasks => 'Current steps';

  @override
  String get adminJobError => 'Error';

  @override
  String get adminJobRelatedLogs => 'Log lines during this job';

  @override
  String get adminJobNoRelatedLogs => 'No log lines from this time';

  @override
  String get adminJobSelectHint => 'Choose a job to see details.';

  @override
  String get adminBackToJobs => 'All jobs';

  @override
  String get adminLogLevelTrace => 'Trace';

  @override
  String get adminLogLevelDebug => 'Debug';

  @override
  String get adminLogLevelInfo => 'Info';

  @override
  String get adminLogLevelProgress => 'Progress';

  @override
  String get adminLogLevelWarning => 'Warning';

  @override
  String get adminLogLevelError => 'Error';

  @override
  String get adminLogLevelUnknown => 'Other';

  @override
  String get adminLogLevels => 'Levels';

  @override
  String get adminLogSearchHint => 'Filter messages';

  @override
  String get adminLogSearchClear => 'Clear filter text';

  @override
  String get adminLogFollow => 'Follow new lines';

  @override
  String get adminLogPause => 'Pause';

  @override
  String get adminLogResume => 'Resume';

  @override
  String adminLogResumeNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resume, $count new lines',
      one: 'Resume, 1 new line',
    );
    return '$_temp0';
  }

  @override
  String get adminLogPausedNote => 'Paused. New lines are kept.';

  @override
  String get adminLogCopy => 'Copy shown lines';

  @override
  String adminLogCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count lines',
      one: 'Copied 1 line',
    );
    return '$_temp0';
  }

  @override
  String get adminLogClear => 'Clear view';

  @override
  String get adminLogEmptyTitle => 'No log lines';

  @override
  String get adminLogEmptyBody => 'New lines appear here.';

  @override
  String get adminLogNoMatchTitle => 'No lines match';

  @override
  String get adminLogNoMatchBody => 'Change the levels or the filter text.';

  @override
  String get adminLogGap => 'Some lines may be missing here';

  @override
  String get adminLogCopyLine => 'Copy line';

  @override
  String get adminLogLineCopied => 'Line copied';

  @override
  String get adminLogTime => 'Time';

  @override
  String get adminLogLevel => 'Level';

  @override
  String get adminLogMessage => 'Message';

  @override
  String get adminLogSelectHint => 'Choose a line to see it in full.';

  @override
  String get adminBackToLogs => 'All lines';

  @override
  String get adminStatsLibrary => 'Library';

  @override
  String get adminStatsStorage => 'Storage';

  @override
  String get adminStatsWatching => 'Watching';

  @override
  String get adminStatScenes => 'Scenes';

  @override
  String get adminStatImages => 'Images';

  @override
  String get adminStatGalleries => 'Galleries';

  @override
  String get adminStatPerformers => 'Performers';

  @override
  String get adminStatStudios => 'Studios';

  @override
  String get adminStatGroups => 'Groups';

  @override
  String get adminStatTags => 'Tags';

  @override
  String get adminStatScenesSize => 'Scene files';

  @override
  String get adminStatImagesSize => 'Image files';

  @override
  String get adminStatTotalSize => 'Total size';

  @override
  String get adminStatScenesDuration => 'Total scene length';

  @override
  String get adminStatPlays => 'Plays';

  @override
  String get adminStatScenesPlayed => 'Scenes played';

  @override
  String get adminStatPlayTime => 'Time watched';

  @override
  String get adminStatOCount => 'O-count';

  @override
  String adminDurationDays(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String adminDurationHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String adminDurationMinutes(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String adminDurationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get adminAboutApp => 'This app';

  @override
  String get adminAboutServer => 'Server';

  @override
  String get adminAboutLicenses => 'Licenses';

  @override
  String get adminAboutName => 'Name';

  @override
  String get adminAboutVersion => 'Version';

  @override
  String get adminAboutBuild => 'Build';

  @override
  String get adminAboutCommit => 'Commit';

  @override
  String get adminAboutNotRecorded => 'Not recorded';

  @override
  String get adminAboutStashVersion => 'Stash version';

  @override
  String get adminAboutStashHash => 'Build hash';

  @override
  String get adminAboutStashBuildTime => 'Build time';

  @override
  String get adminAboutOs => 'Operating system';

  @override
  String get adminAboutDbSchema => 'Database schema';

  @override
  String get adminAboutSupported => 'Supported server version';

  @override
  String get adminAboutServerFailed => 'Couldn\'t load server details';

  @override
  String get adminAboutLatest => 'Latest Stash release';

  @override
  String get adminAboutLatestHint => 'Checked online by the server';

  @override
  String get adminAboutCheck => 'Check';

  @override
  String get adminAboutChecking => 'Checking';

  @override
  String adminAboutUpToDate(String version) {
    return 'Up to date ($version)';
  }

  @override
  String adminAboutNewer(String version, String date) {
    return 'Newer release: $version, $date';
  }

  @override
  String get adminAboutCheckFailed => 'Couldn\'t check. Try again later.';

  @override
  String get adminAboutOpenLicenses => 'Open-source licenses';

  @override
  String get adminAboutOpenLicensesDesc => 'Packages used by this app';

  @override
  String adminChangelogVersion(String version) {
    return 'Version $version';
  }

  @override
  String get adminChangelogInDevelopment => 'In development';

  @override
  String get adminChangelog110PlayAll =>
      'Play all: play any list of videos from the top, or start at one with “Play from here”';

  @override
  String get adminChangelog110Slideshow =>
      'Slideshow button on image lists and gallery pages';

  @override
  String get adminChangelog110ReelsControls =>
      'Reels controls hide while you watch. Tap to bring them back, or turn this off in Settings';

  @override
  String get adminChangelog110ReelsReload =>
      'Reels loads again after you sign in again or switch servers';

  @override
  String get adminChangelog110Background =>
      'Videos pause when you leave the app, and you come back to where you were';

  @override
  String get adminChangelog110HomeChips =>
      'Home loads its chips ahead, so they open faster';

  @override
  String get adminChangelog110Stash032 =>
      'If Stash blocks an address or proxy, the app names the setting';

  @override
  String get adminChangelog101Servers => 'Newer Stash servers are accepted';

  @override
  String get adminChangelog101OlderServers =>
      'A server older than v0.30.0 now connects, with a notice you can dismiss';

  @override
  String get adminChangelog100Connect =>
      'Connect to your Stash server: one-time setup, sign-in and a server chooser';

  @override
  String get adminChangelog100Home =>
      'Home rows from the server\'s front page and search across all eight kinds';

  @override
  String get adminChangelog100Browse =>
      'Browse scenes, galleries, images, performers, studios, tags, groups and markers with filters, sorting and saved filters';

  @override
  String get adminChangelog100Player =>
      'Scene player with marker chapters, zoom, speed, captions and continuous playback';

  @override
  String get adminChangelog100Gallery =>
      'Gallery and image viewer with swiping, zoom and slideshow';

  @override
  String get adminChangelog100Feed =>
      'Feed built from a local index per server, and Reels with vertical swiping';

  @override
  String get adminChangelog100Edit =>
      'Edit and delete for scenes, galleries, images, performers, studios, tags, groups and markers';

  @override
  String get adminChangelog100Create =>
      'Create for performers, studios, tags, groups, galleries and markers';

  @override
  String get adminChangelog100Settings =>
      'Server settings, running and stopping server tasks, a view-only server log, statistics and About';

  @override
  String get adminChangelog100Offline =>
      'When the server is unreachable, loaded content stays on screen and reloads quietly when it answers';

  @override
  String get browseMenuSelect => 'Select';

  @override
  String get browseSelectionClose => 'Leave selection';

  @override
  String browseSelectionCount(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown selected',
      one: '1 selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String get browseSelectionMore => 'Selection options';

  @override
  String get browseSelectionEdit => 'Edit selected';

  @override
  String get browseSelectionDelete => 'Delete selected';

  @override
  String browseSelectLoaded(String shown) {
    return 'Select all loaded ($shown)';
  }

  @override
  String browseSelectMatching(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Select all $shown matching',
      one: 'Select the 1 match',
    );
    return '$_temp0';
  }

  @override
  String get browseSelectMatchingUnknown => 'Select all matching';

  @override
  String get browseSelectInvert => 'Invert loaded';

  @override
  String get browseSelectNone => 'Select none';

  @override
  String get browseSelectingAll => 'Selecting all matching';

  @override
  String browseSelectTooMany(String shown, String max) {
    return '$shown items match. Narrow to $max or fewer to select all.';
  }

  @override
  String get browseSelectFailed => 'Couldn\'t select all';

  @override
  String editCountItems(int count, String shown, String one, String many) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown $many',
      one: '$shown $one',
    );
    return '$_temp0';
  }

  @override
  String editBulkTitle(String items) {
    return 'Edit $items';
  }

  @override
  String get editBulkModeLeave => 'Keep';

  @override
  String get editBulkModeSet => 'Set';

  @override
  String get editBulkModeClear => 'Clear';

  @override
  String get editBulkModeAdd => 'Add';

  @override
  String get editBulkModeRemove => 'Remove';

  @override
  String get editBulkNoChanges => 'Change at least one field';

  @override
  String editBulkChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields change',
      one: '1 field changes',
    );
    return '$_temp0';
  }

  @override
  String get editBulkUndoAvailable => 'Undo available';

  @override
  String editBulkNoUndo(String limit) {
    return 'No undo for more than $limit items';
  }

  @override
  String editBulkApply(String items) {
    return 'Apply to $items';
  }

  @override
  String get editBulkApplying => 'Applying changes';

  @override
  String get editBulkPickOne => 'Pick at least one';

  @override
  String editBulkUpdated(String items) {
    return 'Updated $items';
  }

  @override
  String editBulkUpdatedNoUndo(String items, String limit) {
    return 'Updated $items. No undo over $limit items.';
  }

  @override
  String editBulkUpdatedUndoUnread(String items) {
    return 'Updated $items. Undo unavailable.';
  }

  @override
  String editBulkUndone(String items) {
    return 'Restored $items';
  }

  @override
  String editBulkUndoPartial(String done, String total) {
    return 'Restored $done of $total';
  }

  @override
  String get editBulkPartialTitle => 'Some items failed';

  @override
  String editBulkPartialUpdated(String done, String total) {
    return '$done of $total updated.';
  }

  @override
  String editBulkPartialDeleted(String done, String total) {
    return '$done of $total deleted.';
  }

  @override
  String editBulkReasonLine(String items, String reason) {
    return '$items: $reason';
  }

  @override
  String get editBulkReasonMissing => 'no longer exists';

  @override
  String get failureReasonTimeout => 'the server took too long';

  @override
  String get failureReasonDenied => 'access denied';

  @override
  String get failureReasonChanged => 'changed on the server, reload and retry';

  @override
  String get failureReasonGeneric => 'something went wrong';

  @override
  String get editBulkRetryFailed => 'Retry failed';

  @override
  String editBulkDeleteTitle(String items) {
    return 'Delete $items?';
  }

  @override
  String editBulkDeleteBody(String items) {
    return '$items will be deleted. This can\'t be undone.';
  }

  @override
  String get editBulkDeleteTypeLabel => 'Type the number to confirm';

  @override
  String editBulkDeleteTypeHint(String count) {
    return 'Type $count to delete them all';
  }

  @override
  String editBulkDeleted(String items) {
    return 'Deleted $items';
  }

  @override
  String get galleryAddImages => 'Add images';

  @override
  String galleryImagesAdded(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown images added',
      one: '1 image added',
    );
    return '$_temp0';
  }

  @override
  String get galleryRemoveImage => 'Remove from gallery';

  @override
  String get galleryImageRemoved => 'Removed from gallery';

  @override
  String get galleryImageRestored => 'Added back';

  @override
  String get gallerySetCover => 'Set as cover';

  @override
  String get galleryCoverSet => 'Cover set';

  @override
  String get galleryResetCover => 'Reset cover';

  @override
  String get galleryCoverReset => 'Cover reset';

  @override
  String get galleryCoverRestored => 'Cover restored';

  @override
  String get galleryImagesAddUndone => 'Images removed';

  @override
  String get galleryAddChapter => 'Add chapter';

  @override
  String get galleryAddChapterHere => 'Add chapter here';

  @override
  String get galleryEditChapter => 'Edit chapter';

  @override
  String get galleryDeleteChapter => 'Delete chapter';

  @override
  String galleryChapterMenu(String title) {
    return 'Options for chapter $title';
  }

  @override
  String get galleryChapterTitleLabel => 'Title';

  @override
  String get galleryChapterImageLabel => 'Starts at image';

  @override
  String galleryChapterImageRange(String max) {
    return '1 to $max';
  }

  @override
  String get galleryChapterSaved => 'Chapter saved';

  @override
  String get galleryChapterDeleted => 'Chapter deleted';

  @override
  String get galleryChapterRestored => 'Chapter restored';

  @override
  String get galleryChapterDeleteTitle => 'Delete chapter?';

  @override
  String galleryChapterDeleteBody(String title) {
    return '\"$title\" will be deleted. Images stay in the gallery.';
  }

  @override
  String get groupReorderScenes => 'Reorder scenes';

  @override
  String get groupReorderSubGroups => 'Reorder sub-groups';

  @override
  String get groupOrderSaved => 'Order saved';

  @override
  String get groupOrderRestored => 'Order restored';

  @override
  String get groupOrderNothing => 'Nothing to reorder';

  @override
  String groupOrderTooMany(String max) {
    return 'Too many to reorder here (max $max).';
  }

  @override
  String get groupOrderDrag => 'Drag to reorder';

  @override
  String groupOrderMoveUp(String title) {
    return 'Move $title up';
  }

  @override
  String groupOrderMoveDown(String title) {
    return 'Move $title down';
  }

  @override
  String get entityImageMenu => 'Image';

  @override
  String get entityImagesMenu => 'Images';

  @override
  String get entityImageChoose => 'Choose image';

  @override
  String get entityImageRemove => 'Remove image';

  @override
  String get entityImageChooseFront => 'Choose front image';

  @override
  String get entityImageRemoveFront => 'Remove front image';

  @override
  String get entityImageChooseBack => 'Choose back image';

  @override
  String get entityImageRemoveBack => 'Remove back image';

  @override
  String get entityImageUploading => 'Uploading image';

  @override
  String get entityImageSaved => 'Image saved';

  @override
  String get entityImageRemoved => 'Image removed';

  @override
  String get entityImageTooLarge => 'Image too large';

  @override
  String get entityImageUnreadable => 'Couldn\'t read that image';

  @override
  String get entityImageUnavailable => 'Photo picker unavailable';

  @override
  String get entityImageRemoveTitle => 'Remove image?';

  @override
  String get entityImageRemoveBody => 'This can\'t be undone.';

  @override
  String get entityImageRemoveConfirm => 'Remove';

  @override
  String get serverSetupWelcomeTitle => 'Set up Stash';

  @override
  String get serverSetupWelcomeHelp =>
      'This server isn\'t set up yet. These are the same steps as Stash\'s own setup.';

  @override
  String get serverSetupConfigQuestion => 'Where to keep the settings file?';

  @override
  String get serverSetupConfigHome =>
      'In the Stash folder of the server\'s user';

  @override
  String get serverSetupConfigWorking => 'In the folder the server runs from';

  @override
  String get serverSetupConfigWorkingMac => 'Not available on macOS';

  @override
  String get serverSetupConfigFixed => 'The server uses this settings file:';

  @override
  String get serverSetupLibraryTitle => 'Where is your library?';

  @override
  String get serverSetupLibraryHelp =>
      'Add the server folders with your videos and images.';

  @override
  String get serverSetupNoFolders => 'No folders yet';

  @override
  String get serverSetupAddFolder => 'Add folder';

  @override
  String get serverSetupRemoveFolder => 'Remove folder';

  @override
  String get serverSetupFolderVideos => 'Videos';

  @override
  String get serverSetupFolderImages => 'Images';

  @override
  String serverSetupFolderDuplicate(String path) {
    return '$path is already in the list.';
  }

  @override
  String serverSetupFolderVideosOnly(String path) {
    return '$path (videos only)';
  }

  @override
  String serverSetupFolderImagesOnly(String path) {
    return '$path (images only)';
  }

  @override
  String serverSetupFolderNothing(String path) {
    return '$path (nothing scanned)';
  }

  @override
  String get serverSetupSfwLabel => 'Safe-for-work mode';

  @override
  String get serverSetupSfwHelp => 'Hide adult features';

  @override
  String get serverSetupEmptyLibraryTitle => 'Continue without a library?';

  @override
  String get serverSetupEmptyLibraryBody =>
      'Stash finds nothing until you add folders. You can add them later.';

  @override
  String get serverSetupContinue => 'Continue';

  @override
  String get serverSetupStorageTitle => 'Where to keep files?';

  @override
  String get serverSetupStorageHelp => 'Leave empty to use the default.';

  @override
  String get serverSetupDatabaseLabel => 'Database file';

  @override
  String get serverSetupGeneratedLabel =>
      'Generated files (previews, thumbnails)';

  @override
  String get serverSetupCacheLabel => 'Cache';

  @override
  String get serverSetupBlobsLabel => 'Images';

  @override
  String serverSetupDefaultHint(String path) {
    return 'Empty uses $path';
  }

  @override
  String get serverSetupFixedByServer => 'Set by the server';

  @override
  String get serverSetupBlobsInDatabase => 'Store images in the database';

  @override
  String get serverSetupBlobsInDatabaseHelp =>
      'Easier to back up, but makes the database larger.';

  @override
  String get serverSetupBrowse => 'Browse folders';

  @override
  String get serverSetupSummaryTitle => 'Ready to set up';

  @override
  String get serverSetupSummaryHelp => 'Stash creates these when you continue.';

  @override
  String get serverSetupSummaryConfig => 'Settings file';

  @override
  String get serverSetupSummaryLibrary => 'Library folders';

  @override
  String get serverSetupSummaryNoFolders => 'None';

  @override
  String get serverSetupSummaryBlobsInDatabase => 'In the database';

  @override
  String get serverSetupSummaryOn => 'On';

  @override
  String get serverSetupRun => 'Set up server';

  @override
  String get serverSetupConfirmTitle => 'Set up this server?';

  @override
  String get serverSetupConfirmBody =>
      'Stash creates its settings file and database. This can\'t be undone.';

  @override
  String get serverSetupRunningTitle => 'Setting up';

  @override
  String get serverSetupRunningHelp =>
      'Keep the app open. This can take a minute.';

  @override
  String get serverSetupReadyTitle => 'Server ready';

  @override
  String get serverSetupReadyHelp =>
      'Run a library scan in Stash to find your videos.';

  @override
  String get serverSetupFFmpegMissing =>
      'The server needs FFmpeg to play and preview videos.';

  @override
  String get serverSetupFFmpegDownload => 'Download FFmpeg to the server';

  @override
  String serverSetupFailed(String reason) {
    return 'Setup failed: $reason';
  }

  @override
  String get serverSetupOffline =>
      'Can\'t reach the server, so nothing changed. Check it\'s running and try again.';

  @override
  String get serverSetupFFmpegFailed =>
      'FFmpeg download failed. Try again, or continue without it.';

  @override
  String get serverSetupPickerTitle => 'Choose a folder';

  @override
  String get serverSetupPickerPathLabel => 'Folder';

  @override
  String get serverSetupPickerGo => 'Open this folder';

  @override
  String get serverSetupPickerUp => 'Up one level';

  @override
  String get serverSetupPickerEmpty => 'No folders here';

  @override
  String get serverSetupPickerUse => 'Use this folder';

  @override
  String serverSetupPickerFailed(String reason) {
    return 'Couldn\'t open this folder. $reason';
  }

  @override
  String get serverMigrateTitle => 'Database update needed';

  @override
  String serverMigrateHelp(String databaseSchema, String appSchema) {
    return 'Stash must update the database (version $databaseSchema to $appSchema) before use.';
  }

  @override
  String get serverMigrateIrreversible =>
      'This can\'t be undone. A backup lets you roll back.';

  @override
  String get serverMigrateBackupLabel => 'Back up the database first';

  @override
  String get serverMigrateBackupPath => 'Backup file';

  @override
  String get serverMigrateBackupHelp =>
      'Saved next to the database on the server.';

  @override
  String get serverMigrateRun => 'Update database';

  @override
  String get serverMigrateConfirmTitle => 'Update the database?';

  @override
  String get serverMigrateConfirmBody => 'Keep the app open until it finishes.';

  @override
  String get serverMigrateConfirmNoBackup =>
      'No backup. If it fails, the library can\'t be restored.';

  @override
  String get serverMigratingTitle => 'Updating database';

  @override
  String get serverMigratingHelp =>
      'Keep the app open. This can take a few minutes.';

  @override
  String serverMigrateProgress(int percent) {
    return '$percent% done';
  }

  @override
  String serverMigrateFailed(String reason) {
    return 'Update failed: $reason';
  }

  @override
  String get serverMigrateFailedUnknown =>
      'Update didn\'t finish. Check the server log and try again.';

  @override
  String get feedUnlike => 'Unlike';

  @override
  String get forYouLabel => 'For you';

  @override
  String get forYouSettingsTitle => 'For you settings';

  @override
  String get forYouSettingsShortcut => 'For you settings';

  @override
  String get forYouSettingsShortcutDesc => 'Shared with Home and Reels';

  @override
  String get forYouSettingsHidden => 'Hidden cards';

  @override
  String get forYouNoHidden => 'No hidden cards';

  @override
  String get forYouResetConfirm =>
      'Sliders, mixes and learned picks reset on this server. Likes, mehs and hidden cards stay.';

  @override
  String get forYouResetDone => 'For you preferences reset';

  @override
  String get homeChipsLabel => 'Home sections';

  @override
  String homeChipSelected(String chip) {
    return '$chip, selected';
  }

  @override
  String get homeForYouEmptyTitle => 'Nothing to suggest yet';

  @override
  String get homeForYouEmptyBody => 'Watch and like scenes to get suggestions.';

  @override
  String get homeForYouErrorTitle => 'Couldn\'t load For you';

  @override
  String homeFirstLoadVideos(int count, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$done of $total videos',
      one: '$done of $total video',
    );
    return '$_temp0';
  }

  @override
  String homeFirstLoadGalleries(int count, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$done of $total galleries',
      one: '$done of $total gallery',
    );
    return '$_temp0';
  }

  @override
  String get homeFirstLoadReady =>
      'Library ready. For you is now personalized.';

  @override
  String get homeForYouNotPersonalized => 'Not personalized yet';

  @override
  String homeRowEmptyTitle(String row) {
    return 'Nothing in $row';
  }

  @override
  String get homeRowEmptyBody => 'No matches right now.';

  @override
  String get homeLoadingMore => 'Loading more';

  @override
  String get homeMoreFailed => 'Couldn\'t load more';

  @override
  String get homeRefreshed => 'For you refreshed';

  @override
  String get browseSortServerDefault => 'Default order';

  @override
  String get browseMenuSortAscending => 'Sort ascending';

  @override
  String get browseMenuSortDescending => 'Sort descending';

  @override
  String get shellMigrationBanner => 'Server database needs an update';

  @override
  String get shellMigrationAction => 'Update';

  @override
  String get browseViewWall => 'Wall';

  @override
  String get browseWallPreviewHint => 'Long press to play a silent preview';

  @override
  String get browseMenuFolders => 'Browse by folder';

  @override
  String get browseFoldersTitle => 'Folders';

  @override
  String get browseFoldersClose => 'Close folders';

  @override
  String get browseFoldersAll => 'All folders';

  @override
  String get browseFoldersPath => 'Folder path';

  @override
  String get browseFoldersEmpty => 'No folders inside this one';

  @override
  String get browseFoldersError => 'Couldn\'t load folders';

  @override
  String get browseFoldersLoadMore => 'Load more folders';

  @override
  String browseFolderRowSemantic(String name, String count) {
    return '$name, $count';
  }

  @override
  String browseFolderChip(String name) {
    return 'Folder: $name';
  }

  @override
  String get scrapeAction => 'Scrape';

  @override
  String scrapeTitle(String kind) {
    return 'Scrape $kind';
  }

  @override
  String get scrapeWorking => 'Scraping…';

  @override
  String get scrapeSourcesFailed => 'Couldn\'t load the scrapers';

  @override
  String scrapeNoSources(String kinds) {
    return 'No scrapers for $kinds';
  }

  @override
  String get scrapeNoSourcesBody =>
      'Add scrapers or a stash-box in Stash\'s settings.';

  @override
  String get scrapeStashBoxSection => 'Stash-box';

  @override
  String scrapeStashBoxNote(String kind) {
    return 'Look this $kind up on a stash-box. Matches only fill the editor.';
  }

  @override
  String get scrapeScrapersSection => 'Scrapers';

  @override
  String get scrapeUrlSection => 'From a link';

  @override
  String get scrapeUrlLabel => 'Page link';

  @override
  String get scrapeUrlGo => 'Scrape link';

  @override
  String scrapeFingerprints(String source) {
    return 'Match fingerprints on $source';
  }

  @override
  String get scrapeFingerprintsNote => 'Uses the file fingerprints';

  @override
  String scrapeMatchWith(String source) {
    return 'Match with $source';
  }

  @override
  String scrapeMatchNote(String kind) {
    return 'Uses this $kind\'s details';
  }

  @override
  String scrapeSearchOn(String source) {
    return 'Search $source';
  }

  @override
  String get scrapeSearchNote => 'Search by title or name';

  @override
  String get scrapeQueryLabel => 'Search for';

  @override
  String get scrapeSearchButton => 'Search';

  @override
  String get scrapeFailed => 'Couldn\'t scrape';

  @override
  String get scrapeFullFailed =>
      'Couldn\'t get the full result. Showing search data.';

  @override
  String get scrapeNoResults => 'No matches';

  @override
  String get scrapeNoResultsBody =>
      'Try other words, another source or a link.';

  @override
  String scrapeResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String get scrapeUntitled => 'Untitled';

  @override
  String get scrapeCompareTitle => 'Choose what to use';

  @override
  String get scrapePickAll => 'Use everything';

  @override
  String get scrapeNow => 'Now';

  @override
  String get scrapeScraped => 'Scraped';

  @override
  String get scrapeEmptyValue => 'Empty';

  @override
  String scrapeNotInLibrary(String field, String names) {
    return '$field not in your library: $names';
  }

  @override
  String scrapeCreatedPicked(String name) {
    return '\"$name\" created and picked';
  }

  @override
  String get scrapeNothingNew => 'Nothing new';

  @override
  String get scrapeNothingNewBody => 'The editor already has all of this.';

  @override
  String scrapeApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count changes',
      one: 'Apply 1 change',
      zero: 'Apply',
    );
    return '$_temp0';
  }

  @override
  String get scrapeApplyNote =>
      'Changes go into the editor. Save to keep them.';

  @override
  String scrapeApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes added. Save to keep them.',
      one: '1 change added. Save to keep it.',
    );
    return '$_temp0';
  }

  @override
  String get scrapeImage => 'Image';

  @override
  String get scrapeImageCover => 'Cover image';

  @override
  String get scrapeImageFront => 'Front image';

  @override
  String get scrapeImageBack => 'Back image';

  @override
  String get scrapeImageKeep => 'Current image';

  @override
  String get scrapeImagePendingOther => 'Another scraped image';

  @override
  String get scrapeImagePending => 'New image, sent on save';

  @override
  String scrapeImageRemote(String host) {
    return 'From $host, downloaded on save';
  }

  @override
  String get mergeAction => 'Merge';

  @override
  String mergeTitle(String kinds) {
    return 'Merge $kinds';
  }

  @override
  String get mergeLoading => 'Loading';

  @override
  String get mergeLoadFailed => 'Couldn\'t load items';

  @override
  String get mergeInto => 'Keep';

  @override
  String mergeIntoNote(String kinds) {
    return 'Pick the one to keep. The other $kinds are merged into it and deleted.';
  }

  @override
  String get mergeKept => 'Kept';

  @override
  String get mergeMergedAway => 'Merged, then deleted';

  @override
  String mergeUntitled(String id) {
    return 'Item $id';
  }

  @override
  String mergeAdd(String kinds) {
    return 'Add $kinds';
  }

  @override
  String mergeTooMany(int max) {
    return 'Merge up to $max at a time.';
  }

  @override
  String mergeNeedTwo(String kinds) {
    return 'Pick at least two $kinds to merge.';
  }

  @override
  String get mergeValuesSection => 'Values to keep';

  @override
  String get mergeValuesLocked =>
      'Values come from the kept item. Stash v0.31 or newer lets you pick.';

  @override
  String get mergeValuesSame => 'No differences';

  @override
  String mergeFrom(String name) {
    return 'From $name';
  }

  @override
  String mergeFromKept(String name) {
    return 'From $name (kept)';
  }

  @override
  String get mergeHistorySection => 'History';

  @override
  String get mergePlayHistory => 'Add their play history';

  @override
  String get mergeOHistory => 'Add their O history';

  @override
  String mergeRelationsNote(String kinds) {
    return 'Links of the merged $kinds move to the kept one.';
  }

  @override
  String mergeCannotUndo(String kinds) {
    return 'Merging can\'t be undone. The other $kinds are deleted.';
  }

  @override
  String get mergeRun => 'Merge';

  @override
  String get mergeRunning => 'Merging';

  @override
  String mergeConfirmTitle(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Merge $count items into “$name”?',
      one: 'Merge 1 item into “$name”?',
    );
    return '$_temp0';
  }

  @override
  String mergeDone(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Merged $count items into $name',
      one: 'Merged 1 item into $name',
    );
    return '$_temp0';
  }

  @override
  String get mergeOpen => 'Open';

  @override
  String get mergePartialTitle => 'Only partly merged';

  @override
  String mergePartialBody(int merged, int left, String names) {
    return '$merged merged, $left not merged: $names. Check them, then try again.';
  }

  @override
  String get mergeFailedTitle => 'Nothing was merged';

  @override
  String mergeFailedBody(String reason) {
    return 'The server said: $reason';
  }

  @override
  String get mergeNothingBody => 'Nothing changed. Try again.';

  @override
  String get mergeUnknownTitle => 'Couldn\'t confirm the merge';

  @override
  String mergeUnknownBody(String kinds) {
    return 'The server timed out. Check the $kinds list before retrying.';
  }

  @override
  String get browseFiltersServerUnsupported =>
      'Some filters aren\'t supported by this server';

  @override
  String get imageActionSlideshow => 'Slideshow';

  @override
  String get imageActionRotate => 'Rotate';

  @override
  String get imageActionFilters => 'Filters';

  @override
  String get imageActionSort => 'Sort';

  @override
  String get imageMoreRotateSub => 'Left or right · 90°';

  @override
  String get imageSlideshowDelay => 'Slideshow delay';

  @override
  String get imageDelayLabel => 'Delay';

  @override
  String imageDelaySeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String imageDelaySemantic(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get imageDelayUnit => 'seconds';

  @override
  String get imageDelayNotSaved => 'Delay not saved';

  @override
  String get imageSlideshowHoldHint => 'Touch and hold for the delay';

  @override
  String get imageMoreEditSub => 'Performers, tags, and metadata';

  @override
  String get imageEditAddRemove => 'Add / Remove';

  @override
  String get imageEditMetadata => 'Title, date, studio, code, details';

  @override
  String get imagePerformersSaved => 'Performers saved';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeNaturalDark => 'Natural Dark';

  @override
  String get settingsThemeNaturalDim => 'Natural Dim';

  @override
  String get settingsThemeNaturalLight => 'Natural Light';

  @override
  String get settingsThemeClassic => 'Classic Stash';

  @override
  String get playerResumeTitle => 'Continue watching?';

  @override
  String playerResumeContinueFrom(String time) {
    return 'Continue from $time';
  }

  @override
  String get playerResumeStartOver => 'Start over';

  @override
  String get playerResumeDontAsk => 'Don\'t ask again';

  @override
  String get playerResumeSavedHint => 'Change this in Settings > Playback';

  @override
  String get playerResumeSettingsAction => 'Settings';

  @override
  String get setAppResumeBehaviorLabel => 'Partly watched videos';

  @override
  String get settingsValueResumeAsk => 'Ask';

  @override
  String get settingsValueResumeContinue => 'Always continue';

  @override
  String get settingsValueResumeStartOver => 'Always start over';

  @override
  String sceneResumeFrom(String time) {
    return 'Resume from $time';
  }

  @override
  String get sceneStartFromBeginning => 'Start over';

  @override
  String browseSavedSetDefault(String name) {
    return 'Make $name the default';
  }

  @override
  String browseSavedDefaultSet(String name) {
    return '$name set as default';
  }

  @override
  String get browseSavedDefaultFailed => 'Couldn\'t set the default filter';

  @override
  String get setGroupVideoStartCacheLabel => 'Video starts';

  @override
  String get setAppVideoStartCacheMbLabel => 'Video start cache size';

  @override
  String get setAppVideoStartCacheMbDesc =>
      'Stores video starts so they play at once. 0 turns it off';

  @override
  String get settingsClearVideoStartCache => 'Clear video start cache';

  @override
  String get settingsClearVideoStartCacheDesc => 'For all servers';

  @override
  String get settingsClearVideoStartCacheDone => 'Video start cache cleared';

  @override
  String get homePhotoSetsTitle => 'Photo sets';

  @override
  String get playerUpNextNone => 'No recommendations yet';

  @override
  String get playerUpNextFailed => 'Couldn\'t load Up next';

  @override
  String get playerUpNextLoading => 'Loading Up next';

  @override
  String get playerTimeToggleHint =>
      'Switches between elapsed and remaining time';

  @override
  String get playerPanelClose => 'Close';

  @override
  String get playerLoopChapter => 'Loop this chapter';

  @override
  String playerLoopingChapter(String title) {
    return 'Looping $title';
  }

  @override
  String get playerAbSetStart => 'Set loop start (A)';

  @override
  String get playerAbSetEnd => 'Set loop end (B)';

  @override
  String get playerAbClear => 'Stop A-B loop';

  @override
  String playerAbStartAt(String time) {
    return 'Loop start $time';
  }

  @override
  String playerAbRange(String start, String end) {
    return 'Looping $start to $end';
  }

  @override
  String get playerAbOff => 'Loop off';

  @override
  String get playerCoverFromFrame => 'Set cover from frame';

  @override
  String playerCoverGenerating(String time) {
    return 'Generating cover from $time';
  }

  @override
  String get playerCoverFailed => 'Couldn\'t set the cover';

  @override
  String sceneRatingDecimalValue(String value) {
    return '$value of 10';
  }

  @override
  String get ratingDecimalEditTitle => 'Rating';

  @override
  String get ratingDecimalClear => 'Clear';

  @override
  String get ratingDecimalSave => 'Save';

  @override
  String get ratingDecimalCancel => 'Cancel';

  @override
  String get ratingDecimalEditHint => 'Edit rating';

  @override
  String get dupesTitle => 'Duplicate scenes';

  @override
  String get dupesAccuracy => 'Search accuracy';

  @override
  String get dupesAccuracyExact => 'Exact';

  @override
  String get dupesAccuracyHigh => 'High';

  @override
  String get dupesAccuracyMedium => 'Medium';

  @override
  String get dupesAccuracyLow => 'Low';

  @override
  String get dupesAccuracyNote => 'Lower levels are slower and less precise.';

  @override
  String get dupesDuration => 'Largest length difference';

  @override
  String get dupesDurationAny => 'Any';

  @override
  String get dupesDurationEqual => 'Equal';

  @override
  String dupesDurationSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String dupesMissingPhash(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText scenes have',
      one: '1 scene has',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'they\'re',
      one: 'it\'s',
    );
    return '$_temp0 no perceptual hash, so $_temp1 skipped. Generate hashes on the server.';
  }

  @override
  String get dupesSearching => 'Searching for duplicates';

  @override
  String get dupesSearchingSlow => 'Searching. This can take several minutes.';

  @override
  String get dupesFailed => 'Couldn\'t search for duplicates';

  @override
  String get dupesNone => 'No duplicates';

  @override
  String dupesFound(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText sets of duplicates found',
      one: '1 set of duplicates found',
    );
    return '$_temp0';
  }

  @override
  String dupesGroup(int number, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
    );
    return 'Set $number · $_temp0';
  }

  @override
  String get dupesCodecsDiffer => 'encodings differ';

  @override
  String dupesBitrate(String mbps) {
    return '$mbps Mb/s';
  }

  @override
  String dupesFiles(int count) {
    return '$count files';
  }

  @override
  String get dupesOrganized => 'organized';

  @override
  String dupesSceneActions(String name) {
    return 'Actions for $name';
  }

  @override
  String get dupesPlay => 'Play';

  @override
  String get dupesMergeInto => 'Keep this, merge others';

  @override
  String get dupesDelete => 'Delete';

  @override
  String get dupesEdit => 'Edit';

  @override
  String get dupesSelect => 'Select';

  @override
  String get dupesPickNone => 'Select none';

  @override
  String get dupesPickResolution => 'Select all but the highest resolution';

  @override
  String get dupesPickLargest => 'Select all but the largest file';

  @override
  String get dupesPickOldest => 'Select all but the oldest file';

  @override
  String get dupesPickNewest => 'Select all but the newest file';

  @override
  String get dupesOnlyMatchingCodecs =>
      'Only in sets where all encodings match';

  @override
  String dupesTicked(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get taggerTitleScenes => 'Scene tagger';

  @override
  String get taggerTitleTags => 'Tag tagger';

  @override
  String get taggerAction => 'Tag with stash-box';

  @override
  String get taggerLoading => 'Loading';

  @override
  String get taggerLoadFailed => 'Couldn\'t load the tagger';

  @override
  String get taggerNoBoxTitle => 'No stash-box set up';

  @override
  String get taggerNoBoxBody => 'Add one in Settings > Metadata providers.';

  @override
  String get taggerStashBox => 'Stash-box';

  @override
  String taggerSummary(int count, String countText, int untagged) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText items',
      one: '1 item',
    );
    return '$_temp0, $untagged not tagged on this stash-box';
  }

  @override
  String get taggerFindMatches => 'Find matches';

  @override
  String get taggerMatching => 'Finding matches';

  @override
  String get taggerMatchFailed => 'Stash-box didn\'t answer for some scenes';

  @override
  String taggerTagged(String stashId) {
    return 'Tagged · $stashId';
  }

  @override
  String get taggerNotTagged => 'Not tagged on this stash-box';

  @override
  String get taggerNotSearched => 'Not searched yet';

  @override
  String get taggerNoMatch => 'No match found';

  @override
  String taggerOneMatch(String title) {
    return '1 match: $title';
  }

  @override
  String taggerMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String taggerTagSaved(String name) {
    return 'Updated $name';
  }

  @override
  String taggerMatchTitle(String name) {
    return 'Match $name';
  }

  @override
  String taggerSearchLabel(String box) {
    return 'Name or stash ID on $box';
  }

  @override
  String get taggerSearch => 'Search';

  @override
  String get taggerSearching => 'Searching';

  @override
  String get taggerSearchFailed => 'Couldn\'t search the stash-box';

  @override
  String get taggerNoResults => 'No tags found.';

  @override
  String taggerAliases(String aliases) {
    return 'Also: $aliases';
  }

  @override
  String get taggerInLibrary => 'in your library';

  @override
  String taggerChange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get taggerFieldName => 'Name';

  @override
  String get taggerFieldDescription => 'Description';

  @override
  String get taggerFieldAliases => 'Add aliases';

  @override
  String get taggerFieldParent => 'Add parent tag';

  @override
  String taggerStashIdRow(String box) {
    return 'Stash ID on $box';
  }

  @override
  String get taggerNoRemoteId => 'No stash ID, so this can\'t be saved.';

  @override
  String get taggerNothingElse =>
      'Nothing else differs. Saving links the tag to the stash-box.';

  @override
  String taggerParentMissing(String name) {
    return 'Parent tag $name isn\'t in your library. Create it first to link it.';
  }

  @override
  String taggerSaveNote(String box) {
    return 'Saves the chosen values and the stash ID from $box.';
  }

  @override
  String get taggerSaveFailed => 'Couldn\'t save the tag';

  @override
  String taggerNameTaken(String name) {
    return 'Another tag is already named $name';
  }

  @override
  String taggerTooMany(int max) {
    return 'Only the first $max are open.';
  }

  @override
  String get browseSelectionMoreActions => 'More actions';

  @override
  String get exportAction => 'Export';

  @override
  String get exportAllAction => 'Export all';

  @override
  String exportTitle(String items) {
    return 'Export $items';
  }

  @override
  String exportAllTitle(String kinds) {
    return 'Export all $kinds';
  }

  @override
  String get exportBody =>
      'Saves a zip of the items\' data, without media files.';

  @override
  String get exportRelated => 'Include related items';

  @override
  String get exportRun => 'Export';

  @override
  String get exportPreparing => 'Preparing export';

  @override
  String get exportDownloading => 'Downloading export';

  @override
  String exportSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get exportNotSaved => 'Export not saved';

  @override
  String get exportFailed => 'Couldn\'t export';

  @override
  String get setSectionGeneralLabel => 'General';

  @override
  String get setSectionGeneralDesc => 'Start screen, touch';

  @override
  String get setSectionFeedReelsLabel => 'Feed & Reels';

  @override
  String get setSectionFeedReelsDesc => 'Content, looping';

  @override
  String get setSectionAdvancedLabel => 'Advanced';

  @override
  String get setSectionAdvancedDesc => 'Expert options, server system settings';

  @override
  String get setGroupUpNextLabel => 'Up next';

  @override
  String get setGroupCaptionsLabel => 'Captions';

  @override
  String get setGroupScreenLabel => 'Screen';

  @override
  String get setAppStartTabLabel => 'Open app on';

  @override
  String get setAppAutoplayNextLabel => 'Autoplay next video';

  @override
  String get setAppAutoplayNextDesc =>
      'Plays the next video as soon as one ends';

  @override
  String get setAppCaptionsOnLabel => 'Show captions when available';

  @override
  String get setAppCaptionsOnDesc => 'In your device\'s language';

  @override
  String get setAppCaptionStyleLabel => 'Caption style';

  @override
  String get setAppIconStyleLabel => 'Icons';

  @override
  String get setAppIconStyleDesc => 'Toast or Classic navigation icons';

  @override
  String get setAppIconStyleToast => 'Toast';

  @override
  String get setAppIconStyleClassic => 'Classic';

  @override
  String get setAppBlockScreenshotsLabel => 'Block screenshots';

  @override
  String get setAppBlockScreenshotsDesc => 'Also blocks screen recording';

  @override
  String get settingsWebUiOnlyTitle => 'Web UI only';

  @override
  String get settingsWebUiOnlyDesc =>
      'Only the Stash web interface reads these';

  @override
  String get settingsFeedContentLabel => 'What the Feed shows';

  @override
  String get settingsFeedAll => 'Scenes and galleries';

  @override
  String get adminAboutWhatsNew => 'What\'s new';

  @override
  String get settingsDone => 'Done';

  @override
  String get browseSortResetDefault => 'Reset to default';

  @override
  String get gallerySortUseAsDefault => 'Use as default';

  @override
  String get gallerySortIsDefault => 'Default';

  @override
  String get gallerySortIsDefaultSemantics =>
      'This order is the default for all galleries';

  @override
  String get imageDetailsClose => 'Close details';

  @override
  String get reelsFilterSortTitle => 'Filter & sort';

  @override
  String get reelsFilterLabel => 'Filter';

  @override
  String reelsFilterSortA11y(String filter, String sort) {
    return 'Filter and sort: $filter, $sort';
  }

  @override
  String get reelsSortBy => 'Sort by';

  @override
  String get reelsSortOldestFirst => 'Oldest first';

  @override
  String get reelsSortNewestFirst => 'Newest first';

  @override
  String get reelsSortShortestFirst => 'Shortest first';

  @override
  String get reelsSortLongestFirst => 'Longest first';

  @override
  String get reelsSortSmallestFirst => 'Smallest first';

  @override
  String get reelsSortLargestFirst => 'Largest first';

  @override
  String get reelsSortLeastPlayedFirst => 'Least played first';

  @override
  String get reelsSortMostPlayedFirst => 'Most played first';

  @override
  String get reelsSortLowestFirst => 'Lowest first';

  @override
  String get reelsSortHighestFirst => 'Highest first';

  @override
  String reelsSortOrderFlip(String order) {
    return 'Order: $order. Flip';
  }

  @override
  String get reelsLoopSub => 'Repeat the current video';

  @override
  String get reelsAutoAdvanceSub => 'Go to the next video when one ends';

  @override
  String get reelsAutoAdvanceLoopOn => 'Only while Loop is off';

  @override
  String reelsInfoRowA11y(String title, String meta) {
    return '$title, $meta';
  }

  @override
  String get reelsDetailsHint => 'Shows scene details';

  @override
  String get reelsDetails => 'Scene details';

  @override
  String get reelsLiked => 'Liked';

  @override
  String get reelsMute => 'Mute';

  @override
  String get reelsUnmute => 'Unmute';

  @override
  String get reelsSpeedLabel => '2×';

  @override
  String get reelsSpeedTwoX => 'Playing at 2 times speed';

  @override
  String get imageCardOpenHint =>
      'Opens the image. Touch and hold for its details';

  @override
  String get landingTitle => 'Connect to your Stash';

  @override
  String get landingIntro =>
      'This app plays your own Stash library. It needs the address of the PC that runs Stash.';

  @override
  String get landingAddressLabel => 'Stash address';

  @override
  String get landingAddressExample => '192.168.1.20';

  @override
  String get landingAddressTalkBackHint =>
      'Like 192.168.1.20, port 9999 is added for you';

  @override
  String get landingPaste => 'Paste';

  @override
  String get landingPasteNothing =>
      'Nothing to paste that looks like an address';

  @override
  String get landingClear => 'Clear address';

  @override
  String get landingConnect => 'Connect';

  @override
  String get landingFindOnNetwork => 'Find Stash on my network';

  @override
  String get landingWhereToFind => 'Where do I find the address?';

  @override
  String get landingWhereTitle => 'Where to find it';

  @override
  String get landingWhereStep1 => '1. On the PC, open Stash in a browser.';

  @override
  String get landingWhereStep2 => '2. Copy the start of the address bar:';

  @override
  String get landingWhereStep3 =>
      '3. Type or paste it here. The rest is ignored.';

  @override
  String get landingWhereBarAddress => '192.168.1.20:9999';

  @override
  String get landingWhereBarPath => '/scenes';

  @override
  String get landingWhereClose => 'Got it';

  @override
  String get landingStatusHelpLine =>
      'Type the address you open Stash with in a browser';

  @override
  String get landingStatusHelpBody =>
      'Usually your PC\'s address, like 192.168.1.20. Port 9999 is added for you.';

  @override
  String landingStatusReadyLine(String host) {
    return 'We\'ll look for Stash at $host';
  }

  @override
  String get landingStatusReadyBoth =>
      'Port 9999, https or http: the app checks both.';

  @override
  String get landingStatusReadyPort => 'Port 9999 is added for you.';

  @override
  String get landingStatusReadyScheme => 'https or http: the app checks both.';

  @override
  String get landingStatusReadyExact => 'Tap Connect to check it.';

  @override
  String get landingStatusSearchingLine => 'Looking for Stash…';

  @override
  String landingStatusSearchingBody(String host, String port) {
    return 'Trying $host on port $port';
  }

  @override
  String landingStatusFoundLine(String version) {
    return 'Found Stash $version';
  }

  @override
  String get landingStatusFoundPlainLine => 'Found Stash';

  @override
  String landingStatusUsing(String address) {
    return 'Using $address';
  }

  @override
  String landingStatusUsingDropped(String address, String path) {
    return 'Using $address (the page part “$path” isn’t needed)';
  }

  @override
  String get landingStatusLockedLine => 'Stash found. Sign in to continue.';

  @override
  String get landingStatusOwnCertLine =>
      'Found Stash, using its own certificate';

  @override
  String get landingStatusOwnCertBody => 'Connect to see it and trust it.';

  @override
  String get landingStatusNotStashLine =>
      'Something answered, but it isn’t Stash';

  @override
  String landingStatusNotStashRouter(String host) {
    return '$host is usually your router. Stash runs on the PC where you installed it.';
  }

  @override
  String get landingStatusNotStashPort =>
      'Stash normally uses port 9999. Check the port in the address.';

  @override
  String landingStatusNothingLine(String host) {
    return 'Nothing answered at $host';
  }

  @override
  String get landingStatusNothingBody => 'Is the PC on with Stash running?';

  @override
  String landingStatusNothingSubnet(String prefix) {
    return 'This phone is on ${prefix}x, a different range, so that address can’t be reached from here.';
  }

  @override
  String get landingStatusOffWifiLine => 'This phone isn’t on Wi-Fi';

  @override
  String get landingStatusOffWifiBody =>
      'Addresses like 192.168.… only work on the same Wi-Fi as your PC.';

  @override
  String get landingStatusThisDevice =>
      'That address means “this phone”. Use the address of the PC that runs Stash instead.';

  @override
  String get landingStatusEmulatorOnly =>
      '10.0.2.2 only works inside the Android emulator.';

  @override
  String get landingStatusPartial =>
      'Looks like the start of an address. Add the rest, like 192.168.1.20.';

  @override
  String get landingStatusOver255 =>
      'One of the four numbers is over 255. Check the address.';

  @override
  String landingStatusNotWeb(String scheme) {
    return '“$scheme://” isn’t a web address. Stash uses http or https.';
  }

  @override
  String get landingStatusInvalid =>
      'That doesn’t look like an address. It should look like 192.168.1.20 or mypc.local.';

  @override
  String get landingStatusBadPort =>
      'The port must be between 1 and 65535. Stash normally uses 9999.';

  @override
  String landingFixTry(String address) {
    return 'Try $address';
  }

  @override
  String landingFixTrySemantic(String address) {
    return 'Try $address instead';
  }

  @override
  String get landingFixFind => 'Find on my network';

  @override
  String get landingFixFindSemantic => 'Find Stash on my network';

  @override
  String get landingFixWifi => 'Open Wi-Fi settings';

  @override
  String get landingKeyDotSemantic => 'Type dot';

  @override
  String get landingKeyColonSemantic => 'Type colon';

  @override
  String get landingKeyPortSemantic => 'Add port 9999';

  @override
  String landingKeyPrefixSemantic(String prefix) {
    return 'Type $prefix';
  }

  @override
  String landingSummaryFound(String version) {
    return 'Stash $version found';
  }

  @override
  String get landingSummaryFoundPlain => 'Stash found';

  @override
  String get landingSummaryLocked => 'Stash found. Sign in to continue.';

  @override
  String get landingSummaryOwnCert =>
      'Stash found. It has its own certificate.';

  @override
  String get landingChange => 'Change';

  @override
  String get landingChangeSemantic => 'Change the address';

  @override
  String get landingSignInTitle => 'Sign in to this Stash';

  @override
  String get landingSignInHelp =>
      'Use your Stash web page sign-in. The app swaps it for a key and doesn’t keep your password.';

  @override
  String get landingUseApiKey => 'Use an API key instead';

  @override
  String get landingApiKeyWhere =>
      'In Stash: Settings, then Security, then API key';

  @override
  String get landingUsePassword => 'Use username and password instead';

  @override
  String get landingSignIn => 'Sign in';

  @override
  String get landingTrustTitle => 'Found Stash, using its own certificate';

  @override
  String get landingTrustBody =>
      'Normal for a Stash set up at home with https. Trust it and the app warns you if it changes.';

  @override
  String get landingTrustDetails => 'Details';

  @override
  String get landingTrustAccept => 'Trust and connect';

  @override
  String get landingTrustNotNow => 'Not now';

  @override
  String get landingConnectedTitle => 'Connected';

  @override
  String landingConnectedBody(String version, String address) {
    return 'Stash $version at $address';
  }

  @override
  String get landingConnectedName => 'Name';

  @override
  String get landingRename => 'Rename';

  @override
  String landingRenameSemantic(String name) {
    return 'Rename $name';
  }

  @override
  String get landingOpening => 'Opening your library…';

  @override
  String get startUseAnother => 'Use another server';

  @override
  String startNotAnsweringTitle(String name) {
    return '$name isn’t answering';
  }

  @override
  String startNotAnsweringBody(String address) {
    return 'Saved address: $address';
  }

  @override
  String get startQuickChecks => 'Quick checks';

  @override
  String get startCheckPc =>
      'Is the PC on and Stash running? Open it in a browser there to check.';

  @override
  String get startCheckWifi => 'Is this phone on the same Wi-Fi as the PC?';

  @override
  String get startCheckOffWifi =>
      'This phone isn’t on Wi-Fi. Home addresses only work on the same Wi-Fi as the PC.';

  @override
  String get startLookOnNetwork => 'Look for it on my network';

  @override
  String startMovedTitle(String name) {
    return 'Found $name';
  }

  @override
  String get startMovedBody => 'Your PC got a new address on the Wi-Fi';

  @override
  String startMovedAt(String version, String address) {
    return 'Stash $version at $address';
  }

  @override
  String startMovedAtPlain(String address) {
    return 'Stash at $address';
  }

  @override
  String startMovedExplain(String old) {
    return 'It was at $old. Your saved sign-in works there, so it’s your Stash.';
  }

  @override
  String get startUseNewAddress => 'Use new address';

  @override
  String get startNotMine => 'Not my Stash';

  @override
  String get startUseNewFailed => 'Couldn’t save the new address. Try again.';

  @override
  String get scanTitle => 'Stash on your Wi-Fi';

  @override
  String get scanSearching => 'Looking on your Wi-Fi…';

  @override
  String scanProgress(int checked, int total) {
    return 'Checked $checked of $total addresses';
  }

  @override
  String scanFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stash servers on your Wi-Fi',
      one: '1 Stash server on your Wi-Fi',
      zero: 'No Stash on your Wi-Fi',
    );
    return '$_temp0';
  }

  @override
  String get scanNoneHelp =>
      'Only this Wi-Fi is checked. Stash on another port? Try another port or type the address.';

  @override
  String get scanNoWifi => 'Connect to your home Wi-Fi first';

  @override
  String get scanBlocked =>
      'Android blocked this app from your local network. Allow it in the app’s Android settings.';

  @override
  String scanOpen(String version) {
    return 'Stash $version · open';
  }

  @override
  String get scanOpenPlain => 'Stash · open';

  @override
  String get scanLocked => 'Stash · password-protected';

  @override
  String get scanOwnCert => 'Stash has its own certificate';

  @override
  String get scanSavedSignIn => 'Your saved sign-in works here';

  @override
  String get scanLookAgain => 'Look again';

  @override
  String scanRowSemantic(String address, String detail) {
    return '$address, $detail';
  }

  @override
  String get playerUpNextLoadingMore => 'Loading more recommendations';

  @override
  String get playerUpNextMoreFailed => 'Couldn\'t load more recommendations';

  @override
  String positionCounter(String position, String total) {
    return '$position / $total';
  }

  @override
  String get playerMinimize => 'Minimize player';

  @override
  String miniPlayerLabel(String title) {
    return 'Mini player, $title';
  }

  @override
  String get miniPlayerExpand => 'Expand player';

  @override
  String get entityChipVideos => 'Videos';

  @override
  String entityChipsSemantic(String name) {
    return '$name sections';
  }

  @override
  String get entityFavorited => 'Favorited';

  @override
  String get entityDescriptionMore => 'more';

  @override
  String entityDescriptionMoreSemantic(String name) {
    return 'More about $name';
  }

  @override
  String get entityAboutLess => 'less';

  @override
  String get entityAboutPartAliases => 'Aliases';

  @override
  String get entityNoContent => 'Nothing to show yet';

  @override
  String get setAppHomePreviewsLabel => 'Preview videos on Home';

  @override
  String get setAppHomePreviewsDesc =>
      'Hold a thumbnail to preview it. One-column lists play the video in the middle, muted';

  @override
  String get setValueHomePreviewsOn => 'On';

  @override
  String get setValueHomePreviewsOff => 'Off';

  @override
  String reelsSortA11y(String sort, String order) {
    return 'Sort by: $sort, $order';
  }

  @override
  String reelsFilterA11y(String filter) {
    return 'Filter: $filter';
  }

  @override
  String get reelsSortWindow => 'Sort by';

  @override
  String get reelsFilterWindow => 'Filter';

  @override
  String imageCounterSemantic(int position, int total) {
    return 'Image $position of $total';
  }

  @override
  String get playerSettingsQuality => 'Quality';

  @override
  String get playerSettingsMore => 'More';

  @override
  String playerSettingsBack(String title) {
    return 'Back from $title';
  }

  @override
  String get serversFind => 'Find my server';

  @override
  String get serversFindNotFound => 'Not found on this network';

  @override
  String get setAppPreloadNextLabel => 'Preload next videos';

  @override
  String get setAppPreloadNextDesc =>
      'Loads the next videos ahead so they start instantly. Turn off on slow networks.';

  @override
  String get setValuePreloadNextOff => 'Off';

  @override
  String get setValuePreloadNextNormal => 'Normal';

  @override
  String get setValuePreloadNextMore => 'More';

  @override
  String get entityViewImage => 'View image';

  @override
  String openPerformerSemantic(String name) {
    return 'Open $name';
  }

  @override
  String get playerSwipeBrightness => 'Swipe for brightness';

  @override
  String get playerSwipeVolume => 'Swipe for volume';

  @override
  String get playerSwipeBrightnessDesc =>
      'In full screen, swipe up or down on the left half';

  @override
  String get playerSwipeVolumeDesc =>
      'In full screen, swipe up or down on the right half';

  @override
  String get feedTapFullScreen => 'Plays full screen';

  @override
  String get gallerySortOldest => 'Oldest';

  @override
  String get gallerySortNewest => 'Newest';

  @override
  String get gallerySortFirstAdded => 'First added';

  @override
  String get gallerySortRecentlyAdded => 'Recently added';

  @override
  String get gallerySortAz => 'A–Z';

  @override
  String get gallerySortZa => 'Z–A';

  @override
  String get gallerySortSmallest => 'Smallest';

  @override
  String get gallerySortLargest => 'Largest';

  @override
  String get gallerySortLowest => 'Lowest';

  @override
  String get gallerySortHighest => 'Highest';

  @override
  String get gallerySortRandom => 'Random';

  @override
  String get gallerySortDirectionAsc => 'ascending';

  @override
  String get gallerySortDirectionDesc => 'descending';

  @override
  String gallerySortSemantics(String order, String direction) {
    return 'Sort: $order, $direction';
  }

  @override
  String get browseHubModulesHeading => 'Your hub';

  @override
  String get browseHubEdit => 'Edit';

  @override
  String get browseHubEditSemantic => 'Edit your Browse hub';

  @override
  String get browseHubEditTitle => 'Edit Browse';

  @override
  String get browseHubEditDone => 'Done';

  @override
  String get browseHubShown => 'Shown in your hub';

  @override
  String get browseHubAddHeading => 'Add a module';

  @override
  String get browseHubReset => 'Reset to default';

  @override
  String get browseHubRestored => 'Default modules restored';

  @override
  String get browseHubNoModules => 'No modules yet. Tap Edit to add some.';

  @override
  String get browseHubEditEmpty => 'Nothing shown yet. Add a module below.';

  @override
  String browseHubDragSemantic(String name) {
    return 'Reorder $name';
  }

  @override
  String browseHubRemoveSemantic(String name) {
    return 'Remove $name';
  }

  @override
  String browseHubAddSemantic(String name) {
    return 'Add $name';
  }

  @override
  String get browseHubModuleSaved => 'Saved filters';

  @override
  String get browseHubModuleRecent => 'Recently added scenes';

  @override
  String get browseHubModuleContinue => 'Continue watching';

  @override
  String get browseHubModuleRandom => 'Random picks';

  @override
  String get browseHubModuleTop => 'Top rated';

  @override
  String get browseHubModulePerformer => 'A performer’s latest';

  @override
  String get browseHubModuleShelf => 'Tag or studio shelf';

  @override
  String get browseHubModuleOnThisDay => 'On this day';

  @override
  String get browseHubModuleUnrated => 'Unrated queue';

  @override
  String get browseHubModuleStats => 'Library stats';

  @override
  String get browseHubModuleGalleries => 'Recently played galleries';

  @override
  String get browseHubModuleMarkers => 'Markers';

  @override
  String get browseHubLineSavedFilters =>
      'Your saved filters as cards; tap one to open that list.';

  @override
  String get browseHubLineRecent => 'The newest scenes first.';

  @override
  String get browseHubLineContinue =>
      'Scenes you stopped part-way, with their resume point.';

  @override
  String get browseHubLineRandom => 'A random set; Reshuffle gives a new one.';

  @override
  String get browseHubLineTop => 'Your highest-rated scenes, best first.';

  @override
  String get browseHubLinePerformer =>
      'Pick a performer; shows their newest scenes.';

  @override
  String get browseHubLineShelf =>
      'Pick a tag or studio; shows what is new in it.';

  @override
  String get browseHubLineOnThisDay =>
      'Scenes dated on today’s day and month in past years.';

  @override
  String get browseHubLineUnrated => 'Scenes you have not rated yet.';

  @override
  String get browseHubLineStats =>
      'Runtime, storage, this week and organized share.';

  @override
  String get browseHubLineGalleries =>
      'Galleries you opened lately on this device.';

  @override
  String get browseHubLineMarkers =>
      'Your newest markers; a tap plays from the marker.';

  @override
  String browseHubPerformerTitle(String name) {
    return 'Latest from $name';
  }

  @override
  String browseHubShelfTitle(String name) {
    return 'New in $name';
  }

  @override
  String get browseHubEmptySaved => 'No saved filters yet';

  @override
  String get browseHubEmptyScenes => 'No scenes yet';

  @override
  String get browseHubEmptyContinue => 'Nothing in progress';

  @override
  String get browseHubEmptyTop => 'No rated scenes yet';

  @override
  String get browseHubEmptyOnThisDay => 'Nothing from this day in past years';

  @override
  String get browseHubEmptyUnrated => 'Every scene is rated';

  @override
  String get browseHubEmptyGalleries => 'Galleries you open show up here';

  @override
  String get browseHubEmptyMarkers => 'No markers yet';

  @override
  String get browseHubEmptyPick => 'Nothing here yet';

  @override
  String get browseHubLoadFailed => 'Couldn’t load this';

  @override
  String get browseHubStatRuntime => 'Runtime';

  @override
  String get browseHubStatStorage => 'Storage';

  @override
  String get browseHubStatWeek => 'This week';

  @override
  String get browseHubStatOrganized => 'Organized';

  @override
  String browseHubHours(String hours) {
    return '$hours h';
  }

  @override
  String browseHubWeekValue(String count) {
    return '+$count';
  }

  @override
  String browseHubPercent(String percent) {
    return '$percent%';
  }

  @override
  String browseHubStatSemantic(String label, String value) {
    return '$label: $value';
  }

  @override
  String browseHubSavedCardSemantic(String name, String count) {
    return '$name, $count results';
  }

  @override
  String get browseHubPickPerformerTitle => 'Pick a performer';

  @override
  String get browseHubPickShelfTitle => 'Pick a tag or studio';

  @override
  String get settingsFeedGalleryOpenLabel => 'Gallery posts open in';

  @override
  String get settingsFeedGalleryOpenDesc =>
      'How a gallery post in the Feed opens';

  @override
  String get settingsFeedGalleryOpenTheater => 'Theater';

  @override
  String get settingsFeedGalleryOpenPage => 'Gallery page';

  @override
  String get settingsFeedGalleryOpenImages => 'Images';

  @override
  String get forYouStyleHeading => 'Style';

  @override
  String get forYouStyleSub => 'Used on Home, Reels and the Feed.';

  @override
  String get forYouStyleBalanced => 'Balanced';

  @override
  String get forYouStyleBalancedDesc => 'A bit of everything.';

  @override
  String get forYouStyleFresh => 'Fresh';

  @override
  String get forYouStyleFreshDesc => 'New and unwatched first.';

  @override
  String get forYouStyleFavorites => 'Favorites';

  @override
  String get forYouStyleFavoritesDesc =>
      'Favorite performers and tags, top rated, close matches.';

  @override
  String get forYouStyleDeepCuts => 'Deep cuts';

  @override
  String get forYouStyleDeepCutsDesc =>
      'Older, rarely played things you missed.';

  @override
  String get forYouStyleCustom => 'Custom';

  @override
  String forYouStyleCustomChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes from Balanced',
      one: '1 change from Balanced',
    );
    return '$_temp0';
  }

  @override
  String get forYouStyleCustomBack => 'Back to your own settings';

  @override
  String get forYouStyleCustomEmpty => 'Move any slider to make your own';

  @override
  String get forYouCustomize => 'Customize';

  @override
  String get forYouCustomizeAllAuto => 'all on Auto';

  @override
  String forYouCustomizeChanged(int count) {
    return '$count changed';
  }

  @override
  String get forYouDiscoverFamiliar => 'Discover';

  @override
  String get forYouSliderFavorites => 'Favorites';

  @override
  String get forYouSliderUnwatched => 'Unwatched';

  @override
  String get forYouSliderRecent => 'Recently added';

  @override
  String get forYouSliderRating => 'Rating';

  @override
  String get forYouSliderPopular => 'Popular (O-count)';

  @override
  String get forYouSliderSimilar => 'Similar to what I like';

  @override
  String get forYouStopOff => 'Off';

  @override
  String get forYouStopLess => 'Less';

  @override
  String get forYouStopNormal => 'Normal';

  @override
  String get forYouStopMore => 'More';

  @override
  String get forYouStopMost => 'Most';

  @override
  String get forYouAuto => 'Auto';

  @override
  String get forYouBackToAuto => 'Back to Auto';

  @override
  String forYouAutoHint(String stop, String reason) {
    return 'Auto is $stop: $reason';
  }

  @override
  String forYouOwnHint(String stop) {
    return 'Auto would be $stop.';
  }

  @override
  String forYouOnAuto(String reason) {
    return 'On Auto: $reason';
  }

  @override
  String forYouWhyFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorite performers, studios and tags',
      one: '1 favorite performer, studio or tag',
    );
    return '$_temp0';
  }

  @override
  String get forYouWhyNoFavorites => 'no favorites yet';

  @override
  String forYouWhyUnwatched(int percent) {
    return '$percent% of scenes never played';
  }

  @override
  String get forYouWhyRecent => 'newer items rank a little higher';

  @override
  String forYouWhyRatingFew(int percent) {
    return 'only $percent% of scenes are rated';
  }

  @override
  String forYouWhyRating(int percent) {
    return '$percent% of scenes are rated';
  }

  @override
  String get forYouWhyPopularFew => 'few played scenes have an O-count';

  @override
  String forYouWhyPopular(int percent) {
    return '$percent% of played scenes have an O-count';
  }

  @override
  String forYouWhySimilar(int count) {
    return 'based on $count likes and plays';
  }

  @override
  String get forYouResetSliders => 'Reset to auto';

  @override
  String get forYouHomeHeading => 'Home For you';

  @override
  String get forYouHomeVideos => 'Videos';

  @override
  String get forYouHomeGalleries => 'Galleries';

  @override
  String get forYouHomeGalleriesSub => 'A shelf of tall covers between videos';

  @override
  String get forYouHomeMix => 'Mix';

  @override
  String forYouHomeMixValue(int percent) {
    return '$percent% videos';
  }

  @override
  String get forYouHomeMoreGalleries => 'More galleries';

  @override
  String get forYouHomeMoreVideos => 'More videos';

  @override
  String get forYouHomeVideosOnly => 'Videos only. Keep at least one on.';

  @override
  String get forYouHomeGalleriesOnly =>
      'Galleries only: For you becomes rows of gallery covers. Keep at least one on.';

  @override
  String get forYouKeepOne => 'Keep at least one on';

  @override
  String get forYouLearningHeading => 'Learning';

  @override
  String get forYouLearningLabel => 'Speed';

  @override
  String get forYouLearnPaused => 'Paused';

  @override
  String get forYouLearnSlow => 'Slow';

  @override
  String get forYouLearnNormal => 'Normal';

  @override
  String get forYouLearnFast => 'Fast';

  @override
  String get forYouLearnVeryFast => 'Very fast';

  @override
  String get forYouLearningSub =>
      'How strongly likes, skips and watches change picks.';

  @override
  String get forYouPausedNote =>
      'Nothing is learned while paused. Likes, mehs, More / Less and watches count when you resume.';

  @override
  String get forYouNeverShow => 'Never show';

  @override
  String get forYouNeverNothing => 'Nothing yet';

  @override
  String forYouNeverPerformerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count performers',
      one: '1 performer',
    );
    return '$_temp0';
  }

  @override
  String forYouNeverStudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count studios',
      one: '1 studio',
    );
    return '$_temp0';
  }

  @override
  String forYouNeverTagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String get forYouNeverIntro =>
      'These never appear in For you, Reels, the Feed or Up next. Browse and search still show them.';

  @override
  String get forYouNeverPerformers => 'Performers';

  @override
  String get forYouNeverStudios => 'Studios';

  @override
  String get forYouNeverTags => 'Tags';

  @override
  String get forYouNeverNone => 'None';

  @override
  String forYouNeverRemove(String name) {
    return 'Show $name again';
  }

  @override
  String forYouNeverCanShow(String name) {
    return '$name can show again';
  }

  @override
  String get forYouNeverAddTitle => 'Add to Never show';

  @override
  String get forYouNeverSearchHint => 'Search performers, studios, tags';

  @override
  String get forYouNeverFilterAll => 'All';

  @override
  String get forYouNeverAddButton => 'Add';

  @override
  String get forYouNeverAdded => 'Added';

  @override
  String forYouNeverAddedToast(String name) {
    return '$name added to Never show';
  }

  @override
  String forYouNeverRemovedToast(String name) {
    return '$name removed';
  }

  @override
  String forYouNeverPerformerResult(int count) {
    return 'Performer · $count scenes';
  }

  @override
  String forYouNeverStudioResult(int count) {
    return 'Studio · $count scenes';
  }

  @override
  String forYouNeverTagResult(int count) {
    return 'Tag · $count scenes';
  }

  @override
  String get forYouNeverSearchEmpty => 'Nothing found';

  @override
  String get forYouNeverSearchStart => 'Type a name to search';

  @override
  String get forYouResetTitle => 'Reset all preferences?';

  @override
  String get forYouQuickTitle => 'For you style';

  @override
  String get homeForYouAlgorithmAction => 'Choose For you algorithm';

  @override
  String get forYouPauseLearning => 'Pause learning';

  @override
  String get forYouAllSettings => 'All For you settings';

  @override
  String forYouStyleToast(String name) {
    return 'Style: $name';
  }

  @override
  String get forYouLearningPaused => 'Learning paused';

  @override
  String get forYouResume => 'Resume';

  @override
  String forYouLearningResumed(String speed) {
    return 'Learning resumed ($speed)';
  }

  @override
  String get forYouFeedMixHeading => 'Feed mix';

  @override
  String get cardMenuGoPerformer => 'Go to performer';

  @override
  String get cardMenuGoStudio => 'Go to studio';

  @override
  String mediaCardStudioTap(String name) {
    return 'Studio: $name, opens studio';
  }

  @override
  String get cardMenuGoTag => 'Go to tag';

  @override
  String get cardMenuRate => 'Rate';

  @override
  String get cardMenuClearRating => 'Clear rating';

  @override
  String get cardMenuOPlus => 'O-counter +1';

  @override
  String get cardMenuPlayFromHere => 'Play from here';

  @override
  String get cardMenuOpenImages => 'Open images';

  @override
  String get forYouMoreLikeThis => 'More like this';

  @override
  String get forYouLessLikeThis => 'Less like this';

  @override
  String get forYouNeverShowMenu => 'Never show';

  @override
  String get forYouMoreDone => 'You\'ll see more like this';

  @override
  String get forYouLessDone => 'You\'ll see less like this';

  @override
  String forYouNeverShowing(String name) {
    return 'Never showing $name';
  }

  @override
  String forYouNeverShowingMore(String name, int count) {
    return 'Never showing $name +$count';
  }

  @override
  String get forYouSavedPaused => 'Saved. Learning is paused.';

  @override
  String get forYouNeverWindowTitle => 'Never show in For you';

  @override
  String get forYouNeverConfirm => 'Never show';

  @override
  String get forYouNeverKindPerformer => 'Performer';

  @override
  String get forYouNeverKindStudio => 'Studio';

  @override
  String get forYouNeverKindTag => 'Tag';

  @override
  String get forYouWhyIndexing => 'the library is still being read';

  @override
  String get cardMenuUnfavorite => 'Remove favorite';

  @override
  String get cardMenuGoGallery => 'Go to gallery';

  @override
  String get forYouShowAgainMenu => 'Show in For you again';

  @override
  String get setGroupHomePreviewsLabel => 'Previews';

  @override
  String get setAppPreloadImagesLabel => 'Preload nearby images';

  @override
  String get setAppPreloadImagesDesc =>
      'Loads the images next to the one on screen so swiping is instant. Off loads only the current image.';

  @override
  String get browseHubModuleSavedFilter => 'Saved filter shelf';

  @override
  String get browseHubLineSavedFilter =>
      'Pick a saved filter; shows its results as a shelf.';

  @override
  String get browseHubEmptySavedFilter => 'Nothing matches this saved filter';

  @override
  String get browseHubSavedFilterGone => 'This saved filter no longer exists';

  @override
  String get browseHubSavedFilterRemove => 'Remove';

  @override
  String get browseHubPickSavedFilterTitle => 'Pick a saved filter';

  @override
  String get galleryDetailsShowSemantic => 'Show details';

  @override
  String get galleryDetailsHideSemantic => 'Hide details';

  @override
  String get browseHubSetCards => 'Cards';

  @override
  String get browseHubSetSort => 'Sort';

  @override
  String get browseHubSetTimeRange => 'Time range';

  @override
  String get browseHubSortNewestFirst => 'Newest first';

  @override
  String get browseHubSortOldestFirst => 'Oldest first';

  @override
  String get browseHubSortHighestFirst => 'Highest first';

  @override
  String get browseHubSortLowestFirst => 'Lowest first';

  @override
  String get browseHubSortAToZ => 'A to Z';

  @override
  String get browseHubSortZToA => 'Z to A';

  @override
  String get browseHubRangeDays30 => '30 days';

  @override
  String get browseHubRangeYear => 'This year';

  @override
  String get browseHubRangeAll => 'All time';

  @override
  String get browseHubResetModule => 'Reset this module';

  @override
  String get browseHubStatsSettingsSub =>
      'Pick the numbers to show. Drag to reorder.';

  @override
  String browseHubStatsShownCount(String shown, String rows) {
    return '$shown shown · $rows per row';
  }

  @override
  String get browseHubStatsNoneShown => 'No numbers chosen yet';

  @override
  String get browseHubStatWeekLong => 'Scenes this week';

  @override
  String get browseHubStatOrganizedLong => 'Organized %';

  @override
  String get browseHubStatScenes => 'Total scenes';

  @override
  String get browseHubStatFavorites => 'Favorites';

  @override
  String get browseHubStatGalleries => 'Galleries';

  @override
  String get browseHubStatImages => 'Images';

  @override
  String get browseHubStatPerformers => 'Performers';

  @override
  String get browseHubStatUnrated => 'Unrated';

  @override
  String browseHubModuleSettingsSemantic(String name) {
    return 'Settings for $name';
  }

  @override
  String get forYouMyStyle => 'My style';

  @override
  String get forYouStyleEdited => 'Edited';

  @override
  String forYouStyleEditedLine(String changes) {
    return 'Edited: $changes';
  }

  @override
  String forYouStylePart(String name, String value) {
    return '$name $value';
  }

  @override
  String forYouStyleDiscoverValue(int value) {
    return 'Discover $value';
  }

  @override
  String get forYouStyleOwnAllAuto => 'All sliders on Auto';

  @override
  String get forYouYourStyles => 'Your styles';

  @override
  String get forYouNewStyle => 'New style';

  @override
  String get forYouStyleMenuEdit => 'Edit';

  @override
  String get forYouStyleMenuDuplicate => 'Duplicate';

  @override
  String get forYouStyleMenuReset => 'Reset to default';

  @override
  String get forYouStyleMenuRename => 'Rename';

  @override
  String get forYouStyleMenuDelete => 'Delete';

  @override
  String forYouStyleMore(String name) {
    return 'More for $name';
  }

  @override
  String forYouStyleCopyName(String name) {
    return '$name copy';
  }

  @override
  String forYouStyleAdded(String name) {
    return '$name added';
  }

  @override
  String forYouStyleDeleted(String name) {
    return '$name deleted';
  }

  @override
  String forYouStyleResetDone(String name) {
    return '$name is back to its default';
  }

  @override
  String forYouStyleNewSub(String name) {
    return 'Starts from $name. Give it a name.';
  }

  @override
  String get forYouStyleRenameTitle => 'Rename style';

  @override
  String get forYouStyleNameLabel => 'Name';

  @override
  String get forYouStyleCreate => 'Create';

  @override
  String get forYouEditStyleTitle => 'Edit style';

  @override
  String forYouStyleChangedHint(String value) {
    return 'Default: $value';
  }

  @override
  String forYouStyleChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
      zero: 'No changes',
    );
    return '$_temp0';
  }

  @override
  String forYouCustomizeStyle(String name, String state) {
    return '$name, $state';
  }

  @override
  String get reelsQuickClear => 'Clear';

  @override
  String reelsQuickShort(String seconds) {
    return 'Under $seconds s';
  }

  @override
  String get reelsQuickUnwatched => 'Unwatched';

  @override
  String get reelsQuickFavorites => 'Favorites';

  @override
  String get reelsQuickRecentName => 'Recently added';

  @override
  String get searchHintLibrary => 'Search your library';

  @override
  String get searchChipAll => 'All';

  @override
  String searchChipSemantic(String kind, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'no results',
    );
    return '$kind, $_temp0';
  }

  @override
  String searchFor(String query) {
    return 'Search “$query”';
  }

  @override
  String searchFillSemantic(String name) {
    return 'Put $name in the search field';
  }

  @override
  String searchRecentShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get searchRecentShowFewer => 'Show fewer';

  @override
  String get searchInTitle => 'Search in';

  @override
  String get searchYourPerformers => 'Your performers';

  @override
  String get searchTopTags => 'Top tags';

  @override
  String get searchTopOpen => 'Open';

  @override
  String searchTopResultSemantic(String name) {
    return 'Top result: $name';
  }

  @override
  String searchPlayAllSemantic(String name) {
    return 'Play all scenes with $name';
  }

  @override
  String searchScenesWith(String name) {
    return 'Scenes with $name';
  }

  @override
  String searchAllCount(String count) {
    return 'All $count';
  }

  @override
  String searchAllSemantic(String kind) {
    return 'Show all $kind';
  }

  @override
  String get searchStalled => 'Couldn\'t search.';

  @override
  String get searchNoExact => 'No exact matches';

  @override
  String get searchClosest => 'Closest names';

  @override
  String get searchBrowseAllScenes => 'Browse all scenes';

  @override
  String get searchFilterLabel => 'Filter';

  @override
  String searchSortSemantic(String sort) {
    return 'Sort: $sort';
  }

  @override
  String scanProgressPorts(int checked, int total, String ports) {
    return 'Checked $checked of $total addresses. Ports: $ports.';
  }

  @override
  String get scanCustomPort => 'Try another port';

  @override
  String scanCustomPortActive(String port) {
    return 'Trying port $port';
  }

  @override
  String get scanCustomPortLabel => 'Port';

  @override
  String get scanCustomPortGo => 'Scan';

  @override
  String get scanCustomPortInvalid => 'Enter a port from 1 to 65535';

  @override
  String get scanTailscaleHint =>
      'Tailscale is on. Stash on another network? Type its Tailscale name or 100.x address.';

  @override
  String movedRecoverOffer(String address) {
    return 'Your Stash moved to $address';
  }

  @override
  String get movedRecoverSwitch => 'Switch';

  @override
  String searchScenesTagged(String name) {
    return 'Scenes tagged $name';
  }

  @override
  String searchScenesFrom(String name) {
    return 'Scenes from $name';
  }

  @override
  String searchScenesIn(String name) {
    return 'Scenes in $name';
  }

  @override
  String get searchSortNewest => 'Newest';

  @override
  String get searchSortOldest => 'Oldest';

  @override
  String get movedRecoverMaybe => 'Your Stash may have moved';

  @override
  String movedRecoverMany(int count) {
    return '$count Stash servers answered';
  }

  @override
  String get movedRecoverCheck => 'Check';

  @override
  String movedRecoverChecking(String address) {
    return 'Checking $address with your saved sign-in…';
  }

  @override
  String get movedRecoverPick => 'Tap one to check it with your saved sign-in.';

  @override
  String get movedRecoverNotYours =>
      'That isn’t your Stash. Your saved sign-in didn’t prove it.';

  @override
  String get playerMoreSettings => 'More player settings';

  @override
  String get feedMoreSettings => 'More Feed settings';

  @override
  String get searchOpenedToday => 'opened today';

  @override
  String get searchOpenedYesterday => 'opened yesterday';

  @override
  String searchOpenedDaysAgo(int days) {
    return 'opened $days days ago';
  }

  @override
  String get searchOpenedLastWeek => 'opened last week';

  @override
  String searchOpenedWeeksAgo(int weeks) {
    return 'opened $weeks weeks ago';
  }

  @override
  String get searchOpenedEarlier => 'opened a while ago';

  @override
  String get reelsFillScreen => 'Reels fill the screen';

  @override
  String get reelsHideControls => 'Hide controls while watching';

  @override
  String get cardMenuAddTag => 'Add tag';

  @override
  String get browseSelectionTag => 'Tag';

  @override
  String get tagPickerAddTitle => 'Add tags';

  @override
  String tagPickerBulkTitle(String items) {
    return 'Tags of $items';
  }

  @override
  String get tagPickerRecent => 'Recent';

  @override
  String get tagPickerMostUsed => 'Most used';

  @override
  String get tagPickerAllTags => 'All tags';

  @override
  String get tagPickerTriLegend => 'Tap a box to add, remove or keep.';

  @override
  String tagPickerChanges(int count) {
    return '$count changes';
  }

  @override
  String get tagPickerNoChanges => 'No changes';

  @override
  String get tagPickerCreateTitle => 'Create a new tag?';

  @override
  String get tagPickerCreateBody =>
      'It’s added to your Stash and shows in every picker and filter.';

  @override
  String tagPickerAdded(String names) {
    return 'Added $names';
  }

  @override
  String tagPickerRemoved(String names) {
    return 'Removed $names';
  }

  @override
  String get tagPickerUpdated => 'Tags updated';

  @override
  String get tagPickerSaveFailed => 'Couldn’t save';

  @override
  String browseFilterShow(int count, String kind) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Show $countString $kind';
  }

  @override
  String browseFilterShowUnknown(String kind) {
    return 'Show $kind';
  }

  @override
  String get browseFilterAny => 'Any';

  @override
  String get browseFilterSavedChip => 'Saved';

  @override
  String browseFilterEditorOpen(String label) {
    return 'Close $label';
  }

  @override
  String get movedRecoverCheckSignIn => 'Check with your saved sign-in';

  @override
  String get movedRecoverOneNote =>
      'Your saved sign-in is sent to this address only when you tap the button below.';

  @override
  String get reelsPinchFilled => 'Filled';

  @override
  String get reelsPinchFitted => 'Fitted';

  @override
  String get adminAboutLinks => 'Links';

  @override
  String get adminAboutLinkSource => 'Source code';

  @override
  String get adminAboutLinkIssues => 'Report an issue';

  @override
  String get adminAboutPrivacy =>
      'Nothing leaves your phone except to your Stash server.';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportHero => 'Support Toasty Stash';

  @override
  String get supportThanks =>
      'Toasty Stash is free, has no ads and keeps your library to yourself.';

  @override
  String get supportThanksCta => 'If it is useful to you, you can chip in.';

  @override
  String get supportPatreonButton => 'Support on Patreon';

  @override
  String get supportBrowserNote =>
      'Opens in your browser. Nothing is unlocked in the app; it is the same for everyone.';

  @override
  String get supportPaysBody =>
      'Your support helps develop and maintain the app.';

  @override
  String get settingsFeedGalleryOpenGrid => 'Grid';

  @override
  String get settingsFeedGalleryOpenFirstImage => 'First image';

  @override
  String get imageShowGrid => 'Show grid';

  @override
  String get imageGridOptions => 'Grid options';

  @override
  String get imageGridClose => 'Close';

  @override
  String browseSearchFilterRow(String kind, String query) {
    return 'Filter $kind by “$query”';
  }

  @override
  String browseSearchEverythingRow(String query) {
    return 'Search everything for “$query”';
  }

  @override
  String get updateCheckTitle => 'Check for updates';

  @override
  String get updateCheckDesc =>
      'Only when you tap. Nothing is checked in the background.';

  @override
  String get updateChecking => 'Checking…';

  @override
  String get updateUpToDate => 'Up to date';

  @override
  String updateUpToDateDesc(String version) {
    return 'You have the latest version ($version). Tap to check again.';
  }

  @override
  String updateAvailable(String version) {
    return 'Update available: $version';
  }

  @override
  String get updateAvailableDesc => 'Tap to download and install';

  @override
  String updateDownloading(String version) {
    return 'Downloading $version…';
  }

  @override
  String updateProgressMb(String done, String total) {
    return '$done of $total MB';
  }

  @override
  String updateProgressMbOnly(String done) {
    return '$done MB';
  }

  @override
  String get updateCancel => 'Cancel download';

  @override
  String get updateInstalling => 'Installing…';

  @override
  String get updateInstallingDesc =>
      'Android is installing the update. Toasty Stash closes when it is done; open it again afterward.';

  @override
  String get updatePermissionTitle => 'Allow Toasty Stash to install updates';

  @override
  String get updatePermissionDesc =>
      'Android asks for your OK once. On the next screen, turn on “Allow from this source”, then come back here.';

  @override
  String get updatePermissionOpen => 'Open settings';

  @override
  String get updateTapRetry => 'Tap to try again';

  @override
  String get updateErrOffline => 'Couldn\'t check: no connection';

  @override
  String get updateErrService =>
      'Couldn\'t check: GitHub didn\'t answer properly. Try again later.';

  @override
  String get updateErrNoRelease => 'No release has been published yet';

  @override
  String get updateErrNoAsset => 'This release has no download for your phone';

  @override
  String get updateErrDownload => 'The download stopped';

  @override
  String get updateErrSignature =>
      'Not installed: the file isn\'t signed by the same key as this app';

  @override
  String get updateErrNotNewer =>
      'Not installed: the file isn\'t newer than this version';

  @override
  String get updateErrInstall => 'Android couldn\'t install the update';

  @override
  String get updateNewTag => 'New';

  @override
  String get adminAboutPrivacyUpdates =>
      'Nothing leaves your phone except to your Stash server, and to GitHub when you tap Check for updates.';

  @override
  String get settingsThemeModeDark => 'Dark';

  @override
  String get settingsThemeModeLight => 'Light';

  @override
  String get settingsThemeModeSystem => 'Follow phone setting';

  @override
  String get settingsLookDark => 'Dark look';

  @override
  String get settingsLookLight => 'Light look';

  @override
  String get settingsLookDarkPhone => 'Dark look (phone in dark mode)';

  @override
  String get settingsLookLightPhone => 'Light look (phone in light mode)';

  @override
  String get settingsLookNavy => 'Navy';

  @override
  String get settingsLookStashClassic => 'Stash classic';

  @override
  String get settingsLookGraphite => 'Graphite';

  @override
  String get settingsLookBlack => 'Black (OLED)';

  @override
  String get settingsLookSoft => 'Soft';

  @override
  String get settingsLookPaper => 'Paper';

  @override
  String get settingsLookToasty => 'Toasty';

  @override
  String get settingsLookToastyLight => 'Toasty Light';

  @override
  String get settingsThemeChipNaturalDark => 'Natural Dark';

  @override
  String get settingsThemeDepth => 'Background depth';

  @override
  String settingsThemeDepthStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get settingsThemeWarmth => 'Warmth';

  @override
  String get settingsThemeCool => 'Cool';

  @override
  String get settingsThemeWarm => 'Warm';

  @override
  String get settingsThemeWarmthNeutral => 'Neutral';

  @override
  String get settingsThemeWarmthPaper => 'Warm (Paper)';

  @override
  String settingsThemeWarmthWarm(String n) {
    return 'Warm $n';
  }

  @override
  String settingsThemeWarmthCool(String n) {
    return 'Cool $n';
  }

  @override
  String get settingsThemeNew => 'New theme';

  @override
  String settingsThemeNewName(int n) {
    return 'New theme $n';
  }

  @override
  String settingsThemeLimit(int max) {
    return 'Up to $max themes';
  }

  @override
  String get settingsThemeCustomTag => 'Custom';

  @override
  String settingsThemeCopyName(String name) {
    return '$name copy';
  }

  @override
  String get settingsThemeMenuSemantic => 'Theme options';

  @override
  String get settingsThemeEdit => 'Edit';

  @override
  String get settingsThemeDuplicate => 'Duplicate';

  @override
  String get settingsThemeRename => 'Rename';

  @override
  String get settingsThemeDelete => 'Delete';

  @override
  String settingsThemeDeleted(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String get settingsThemeEditTitle => 'Edit theme';

  @override
  String get settingsThemeSave => 'Save';

  @override
  String get settingsThemeName => 'Theme name';

  @override
  String get settingsThemeStartFrom => 'Start from';

  @override
  String get settingsThemeAccent => 'Accent';

  @override
  String get settingsThemeAccentDefault => 'The look\'s own accent';

  @override
  String get settingsThemeAccentCustom => 'Custom color';

  @override
  String get settingsThemeContrast => 'Text contrast';

  @override
  String get settingsThemeContrastStandard => 'Standard';

  @override
  String get settingsThemeContrastHigher => 'Higher';

  @override
  String get settingsThemeContrastHighest => 'Highest';

  @override
  String get settingsThemeContrastStandardDesc =>
      'Every text pair 4.5:1 or better';

  @override
  String get settingsThemeContrastHigherDesc => 'Muted text 6.5:1 or better';

  @override
  String get settingsThemeContrastHighestDesc => 'Muted text 8.5:1 or better';

  @override
  String get settingsThemeAdvanced => 'Advanced: full palette';

  @override
  String get settingsThemeAdvancedReset => 'Reset colors';

  @override
  String get settingsThemeRoleWall => 'Background';

  @override
  String get settingsThemeRoleSurface => 'Cards & groups';

  @override
  String get settingsThemeRoleRaised => 'Sheets & menus';

  @override
  String get settingsThemeRoleText => 'Text';

  @override
  String get settingsThemeRoleMuted => 'Muted text';

  @override
  String get settingsThemeRoleTertiary => 'Tertiary text';

  @override
  String get settingsThemeRoleLink => 'Links';

  @override
  String get settingsThemeRoleLike => 'Like';

  @override
  String get settingsThemeRoleStarEmpty => 'Unlit star';

  @override
  String get settingsThemeRoleDanger => 'Danger text';

  @override
  String get settingsThemeRoleState => 'Status colors';

  @override
  String get settingsThemeRoleOther => 'Color';

  @override
  String get settingsThemeBadgeDark => 'Dark';

  @override
  String get settingsThemeBadgeLight => 'Light';

  @override
  String get settingsThemeBadgeFixed => 'Fixed';

  @override
  String settingsThemeBadgeRatio(String ratio) {
    return '$ratio:1';
  }

  @override
  String settingsThemeBadgeGround(String ratio) {
    return '$ratio:1 from ground';
  }

  @override
  String settingsThemeAdvChosen(String hex) {
    return 'you chose $hex';
  }

  @override
  String settingsThemeReadableMin(String ratio) {
    return 'Lowest text contrast $ratio:1. Minimum is 4.5:1.';
  }

  @override
  String settingsThemeFixedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fixed for you',
      one: '1 fixed for you',
      zero: 'Nothing to fix',
    );
    return '$_temp0';
  }

  @override
  String get settingsThemeGuardNone => 'Nothing needed fixing';

  @override
  String get settingsThemeGuardFixed => 'Fixed automatically';

  @override
  String settingsThemeFixLine(
    String role,
    String from,
    String to,
    String need,
  ) {
    return '$role $from to $to (needs $need:1)';
  }

  @override
  String settingsThemeFixGround(String role, String from, String to) {
    return '$role $from to $to (cards must differ from the ground)';
  }

  @override
  String get settingsThemePreviewHome => 'Home';

  @override
  String get settingsThemePreviewChip => 'For you';

  @override
  String get settingsThemePreviewChipOther => 'Recent';

  @override
  String get settingsThemePreviewTitle => 'Chrome at Dawn';

  @override
  String get settingsThemePreviewMeta => 'Crumb & Co. · 1080P';

  @override
  String get settingsThemePreviewLink => 'Show all';

  @override
  String get settingsColorHue => 'Hue';

  @override
  String get settingsColorSaturation => 'Saturation';

  @override
  String get settingsColorLightness => 'Lightness';

  @override
  String get playlistSave => 'Save';

  @override
  String get playlistSaved => 'Saved';

  @override
  String get playlistSaveHint => 'Hold to choose a playlist';

  @override
  String playlistToastSaved(String name) {
    return 'Saved to $name';
  }

  @override
  String get playlistToastChange => 'Change';

  @override
  String get playlistSaveTo => 'Save to';

  @override
  String get playlistNewPlaylist => 'New playlist';

  @override
  String get playlistNameLabel => 'Playlist name';

  @override
  String get playlistCreate => 'Create';

  @override
  String get playlistWatchLater => 'Watch later';

  @override
  String get playlistSaveFailed => 'Couldn\'t save. Try again.';

  @override
  String get playlistChangeFailed =>
      'Couldn\'t change the playlist. Try again.';

  @override
  String playlistRemovedFrom(String name) {
    return 'Removed from $name';
  }

  @override
  String get playlistPutBack => 'Put back';

  @override
  String get playlistSavedTitle => 'Saved';

  @override
  String get playlistSavedSubtitle => 'Watch later and your playlists';

  @override
  String get playlistsHeading => 'Playlists';

  @override
  String playlistVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
      zero: 'No videos',
    );
    return '$_temp0';
  }

  @override
  String get playlistEmptyTitle => 'No videos yet';

  @override
  String get playlistEmptyBody =>
      'Save videos with the Save button and they show up here.';

  @override
  String get playlistsEmptyBody => 'Playlists you make show up here.';

  @override
  String get playlistNotFound => 'This playlist is gone';

  @override
  String get playlistLoadFailed => 'Couldn\'t load your playlists';

  @override
  String get playlistPlayAll => 'Play all';

  @override
  String get playlistShuffle => 'Shuffle';

  @override
  String get playlistMoveTop => 'Move to top';

  @override
  String get playlistMoveBottom => 'Move to bottom';

  @override
  String get playlistRemove => 'Remove from playlist';

  @override
  String get playlistDragHandle => 'Drag to reorder';

  @override
  String get playlistRowMenu => 'More actions';

  @override
  String get playlistMenu => 'Playlist options';

  @override
  String get playlistRemoveWatched => 'Remove watched videos';

  @override
  String get playlistRemoveWatchedTitle => 'Remove watched videos?';

  @override
  String playlistRemoveWatchedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Remove $count videos you have watched from Watch later? You can undo this.',
      one: 'Remove 1 video you have watched from Watch later? You can undo this.',
    );
    return '$_temp0';
  }

  @override
  String get playlistRemoveWatchedConfirm => 'Remove';

  @override
  String get playlistRemoveWatchedNone => 'No watched videos to remove';

  @override
  String playlistRemoveWatchedDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count videos',
      one: 'Removed 1 video',
    );
    return '$_temp0';
  }

  @override
  String playlistInList(String name) {
    return 'In $name';
  }

  @override
  String playlistInLists(int count) {
    return 'In $count playlists';
  }

  @override
  String playlistPosition(int position, int total) {
    return '$position / $total';
  }

  @override
  String get playlistShowList => 'Show the list';

  @override
  String get playlistHideList => 'Hide the list';

  @override
  String get playerSuggestions => 'Suggestions';

  @override
  String get playlistLoop => 'Loop playlist';

  @override
  String get playlistShuffleToggle => 'Shuffle playlist';

  @override
  String playlistPlayingFrom(String name) {
    return 'Playing from $name';
  }

  @override
  String editPickerCreateTitle(String kind) {
    return 'Create a new $kind?';
  }

  @override
  String get editPickerCreateBody =>
      'It’s added to your Stash and shows in every picker and filter.';

  @override
  String editPickerCreateSimilar(String kind, String name) {
    return 'A $kind called “$name” already exists.';
  }

  @override
  String get editPickerCreateUseIt => 'Use it';

  @override
  String get editPickerCreateAnyway => 'Create anyway';

  @override
  String get editPickerCreateDisambiguationHint =>
      'The server needs one for a second performer with the same name.';

  @override
  String get tasksRunTask => 'Run a task';

  @override
  String get tasksScanName => 'Scan';

  @override
  String get tasksGenerateName => 'Generate';

  @override
  String get tasksAutoTagName => 'Auto tag';

  @override
  String get tasksCleanName => 'Clean';

  @override
  String get tasksScanAbout =>
      'Scan for new content and add it to the database.';

  @override
  String get tasksGenerateAbout =>
      'Generate supporting image, sprite, video, vtt and other files.';

  @override
  String get tasksAutoTagAbout => 'Auto tag content based on file paths.';

  @override
  String get tasksCleanAbout =>
      'Check for missing files and remove them from the database. This is a destructive action.';

  @override
  String get tasksCleanFilesSafe =>
      'Your media files are never deleted. Clean removes library entries and generated files for missing or excluded files.';

  @override
  String get tasksWebOnlyNote =>
      'Identify, Clean generated files, Optimize, Backup, Import and export, Migrations, Anonymize and Plugin tasks stay in Stash’s web interface.';

  @override
  String get tasksNoneOffered => 'This server offers none of these tasks.';

  @override
  String get tasksWhereScan => 'Where to scan';

  @override
  String get tasksWhereGenerate => 'Where to generate';

  @override
  String get tasksWhereAutoTag => 'Where to auto tag';

  @override
  String get tasksWhereClean => 'Where to look';

  @override
  String get tasksChosenFolders => 'Chosen folders';

  @override
  String get tasksChosenFoldersHint => 'Pick one or more folders';

  @override
  String get tasksAddFolders => 'Add folders';

  @override
  String get tasksWholeLibrary => 'Whole library';

  @override
  String tasksWholeLibraryDetail(int count, String folders) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count library folders: $folders',
      one: 'The library folder: $folders',
    );
    return '$_temp0';
  }

  @override
  String get tasksWholeLibraryOnly =>
      'This server can only run it on the whole library.';

  @override
  String get tasksScanAutoTag => 'Also run Auto Tag on the same paths';

  @override
  String tasksFolderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String get tasksOptions => 'Options';

  @override
  String get tasksSavedShared =>
      'Changes are saved at once as the default here and in Stash’s web interface.';

  @override
  String get tasksCleanOptionsNote =>
      'Not saved, as in the web UI: Clean starts with these off every time.';

  @override
  String get tasksDefaultsFailed => 'Couldn’t save the default';

  @override
  String tasksPreviewNote(int segments, String duration, String preset) {
    return 'Preview settings come from the server, as in the web UI: $segments segments of $duration s, preset “$preset”, nothing excluded.';
  }

  @override
  String tasksPreviewNoteExcluding(
    int segments,
    String duration,
    String preset,
    String start,
    String end,
  ) {
    return 'Preview settings come from the server: $segments segments of $duration s, preset “$preset”, skipping $start and $end.';
  }

  @override
  String get tasksCleanCheckFirst =>
      'First a check (Stash’s dry run): nothing is removed, and you see what would be.';

  @override
  String get tasksCleanDriveWarning =>
      'If a drive or network folder isn’t connected, every file on it counts as gone.';

  @override
  String get tasksLoadFailed => 'Couldn’t load the task settings';

  @override
  String get tasksLoadFailedDetail => 'Check the connection to the server.';

  @override
  String get tasksRetry => 'Try again';

  @override
  String get tasksChooseScan => 'Choose where to scan';

  @override
  String get tasksChooseGenerate => 'Choose where to generate';

  @override
  String get tasksChooseAutoTag => 'Choose where to auto tag';

  @override
  String get tasksChooseClean => 'Choose where to look';

  @override
  String tasksStartScan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scan $count folders',
      one: 'Scan 1 folder',
    );
    return '$_temp0';
  }

  @override
  String get tasksStartScanAll => 'Scan whole library';

  @override
  String tasksStartGenerate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Generate $count folders',
      one: 'Generate 1 folder',
    );
    return '$_temp0';
  }

  @override
  String get tasksStartGenerateAll => 'Generate whole library';

  @override
  String tasksStartAutoTag(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auto tag $count folders',
      one: 'Auto tag 1 folder',
    );
    return '$_temp0';
  }

  @override
  String get tasksStartAutoTagAll => 'Auto tag whole library';

  @override
  String tasksStartCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Check $count folders',
      one: 'Check 1 folder',
    );
    return '$_temp0';
  }

  @override
  String get tasksStartCheckAll => 'Check whole library';

  @override
  String tasksStartsAfter(String task) {
    return 'Starts after the current task ($task)';
  }

  @override
  String tasksStartsAfterPercent(String task, int percent) {
    return 'Starts after the current task ($task, $percent %)';
  }

  @override
  String tasksQueued(String task) {
    return '$task added to the queue';
  }

  @override
  String tasksQueuedPair(String first, String second) {
    return '$first and $second added to the queue';
  }

  @override
  String get tasksStartFailedGeneric => 'Couldn’t reach the server';

  @override
  String tasksServerSaid(String message) {
    return 'The server said: $message';
  }

  @override
  String get tasksCheckHeading => 'Check';

  @override
  String get tasksCheckResultHeading => 'Check result';

  @override
  String get tasksCheckingButton => 'Checking…';

  @override
  String tasksCheckingPercent(int percent) {
    return 'Checking… $percent%';
  }

  @override
  String get tasksCheckDryRunNote => 'Stash’s dry run: nothing is removed.';

  @override
  String tasksCheckFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries would be removed',
      one: '1 entry would be removed',
    );
    return '$_temp0';
  }

  @override
  String get tasksCheckFoundDetail =>
      'Nothing was removed. Entries for files that are missing or excluded:';

  @override
  String tasksCheckFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries found by the check',
      one: '1 entry found by the check',
    );
    return '$_temp0';
  }

  @override
  String tasksCheckShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get tasksCheckNothing => 'Nothing to clean';

  @override
  String get tasksCheckNothingDetail =>
      'The check found no missing files here.';

  @override
  String get tasksCheckDryRunOnly => 'Only a dry run: nothing will be removed.';

  @override
  String tasksCheckMissing(String folder, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$folder looks emptied or disconnected, so the phone won’t clean it. Clean it from Stash’s web page.',
      one:
          '$folder looks emptied or disconnected, so the phone won’t clean it. Clean it from Stash’s web page.',
    );
    return '$_temp0';
  }

  @override
  String get tasksCheckFoldersUnknown =>
      'Couldn’t confirm the library folders are connected. Try again.';

  @override
  String get tasksCantCleanMissing =>
      'Can’t clean: a folder looks disconnected';

  @override
  String tasksCleanEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Clean $count entries',
      one: 'Clean 1 entry',
    );
    return '$_temp0';
  }

  @override
  String get tasksCheckUnavailable => 'Couldn’t check';

  @override
  String get tasksCheckLogLevel =>
      'The server logs only warnings and errors. Set its log level to Info to check.';

  @override
  String get tasksCheckNoLiveLog =>
      'The server’s live log isn’t available, so the check can’t be read.';

  @override
  String get tasksCheckLiveLogDropped =>
      'The live log stopped during the check. Try again.';

  @override
  String get tasksCheckJobLost => 'The check couldn’t be followed. Try again.';

  @override
  String get tasksCheckFailedHeadline => 'The check didn’t finish';

  @override
  String get tasksCheckStopped => 'Check stopped';

  @override
  String get tasksCheckMark => 'check';

  @override
  String get tasksLibraryFolderMark => '(library folder)';

  @override
  String get tasksConfirm => 'Confirm';

  @override
  String get tasksAutoTagConfirmMatch =>
      'This will attempt to match your content against existing metadata.';

  @override
  String get tasksAutoTagConfirmWarn =>
      'This process cannot be undone and may produce incorrect matches.';

  @override
  String get tasksCleanConfirmAsk => 'Are you sure you want to Clean?';

  @override
  String get tasksCleanConfirmBody1 =>
      'This will delete database information and generated content';

  @override
  String get tasksCleanConfirmBody2 =>
      'for all scenes and galleries that are no longer found in the filesystem.';

  @override
  String get tasksPickerTitle => 'Choose folders';

  @override
  String get tasksPickerChosen => 'Chosen';

  @override
  String get tasksPickerNothing => 'Nothing chosen yet';

  @override
  String get tasksPickerNothingDetail => 'Open a folder, then tap + to add it';

  @override
  String get tasksPickerLibrary => 'Library folders';

  @override
  String get tasksPickerBrowse => 'Browse';

  @override
  String get tasksPickerPath => 'File path';

  @override
  String get tasksPickerAddSemantic => 'Add this folder';

  @override
  String get tasksPickerUp => 'Up a directory';

  @override
  String get tasksPickerLibraryFolder => 'Library folder';

  @override
  String get tasksPickerEmpty => 'No folders here';

  @override
  String get tasksPickerFailed => 'Couldn’t open this folder';

  @override
  String get tasksPickerDone => 'Done';

  @override
  String tasksPickerDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done · $count folders',
      one: 'Done · 1 folder',
    );
    return '$_temp0';
  }

  @override
  String tasksRemoveFolderSemantic(String folder) {
    return 'Remove $folder';
  }

  @override
  String get tasksStop => 'Stop';

  @override
  String get tasksStopThis => 'Stop this task';

  @override
  String get tasksStopFailed => 'Couldn’t stop the task';

  @override
  String get tasksFromPhone => 'From this phone';

  @override
  String get tasksStartedFrom => 'Started from';

  @override
  String get tasksThisPhone => 'This phone';

  @override
  String get tasksTimeLeft => 'Time left';

  @override
  String tasksMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count min left',
      one: 'about 1 min left',
    );
    return '$_temp0';
  }

  @override
  String tasksAboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count min',
      one: 'about 1 min',
    );
    return '$_temp0';
  }

  @override
  String tasksEndedFinished(String task) {
    return '$task finished';
  }

  @override
  String tasksEndedFailed(String task) {
    return '$task failed';
  }

  @override
  String tasksEndedStopped(String task) {
    return '$task stopped';
  }

  @override
  String get tasksDetails => 'Details';

  @override
  String get tasksOptScanGenerateCovers => 'Generate scene covers';

  @override
  String get tasksOptScanGeneratePreviews => 'Generate previews';

  @override
  String get tasksOptScanGenerateImagePreviews =>
      'Generate animated image previews';

  @override
  String get tasksOptScanGenerateSprites => 'Generate scrubber sprites';

  @override
  String get tasksOptScanGeneratePhashes => 'Generate video perceptual hashes';

  @override
  String get tasksOptScanGenerateThumbnails => 'Generate thumbnails for images';

  @override
  String get tasksOptScanGenerateImagePhashes =>
      'Generate image perceptual hashes';

  @override
  String get tasksOptScanGenerateClipPreviews =>
      'Generate previews for image clips';

  @override
  String get tasksOptRescan => 'Rescan files';

  @override
  String get tasksOptCovers => 'Scene covers';

  @override
  String get tasksOptPreviews => 'Previews';

  @override
  String get tasksOptImagePreviews => 'Animated image previews';

  @override
  String get tasksOptSprites => 'Scene scrubber sprites';

  @override
  String get tasksOptMarkers => 'Marker previews';

  @override
  String get tasksOptMarkerImagePreviews => 'Marker animated image previews';

  @override
  String get tasksOptMarkerScreenshots => 'Marker screenshots';

  @override
  String get tasksOptTranscodes => 'Transcodes';

  @override
  String get tasksOptPhashes => 'Video perceptual hashes';

  @override
  String get tasksOptInteractiveHeatmapsSpeeds =>
      'Generate heatmaps and speeds for interactive scenes';

  @override
  String get tasksOptClipPreviews => 'Image clip previews';

  @override
  String get tasksOptImageThumbnails => 'Image thumbnails';

  @override
  String get tasksOptImagePhashes => 'Image perceptual hashes';

  @override
  String get tasksOptOverwrite => 'Overwrite existing files';

  @override
  String get tasksOptPerformers => 'Performers';

  @override
  String get tasksOptStudios => 'Studios';

  @override
  String get tasksOptTags => 'Tags';

  @override
  String get tasksOptIgnoreZipFileContents => 'Ignore zip file contents';

  @override
  String get tasksOptDryRun => 'Only perform a dry run. Don’t remove anything';

  @override
  String get tasksHelpPreviewsScan =>
      'Generate video previews which play when hovering over a scene';

  @override
  String get tasksHelpPreviews =>
      'Video previews which play when hovering over a scene';

  @override
  String get tasksHelpImagePreviews =>
      'Also generate animated (webp) previews. Only with previews.';

  @override
  String get tasksHelpSprites =>
      'The set of images displayed below the video player for easy navigation.';

  @override
  String get tasksHelpVideoPhashesScan =>
      'For deduplication and scene identification.';

  @override
  String get tasksHelpVideoPhashes =>
      'For deduplication and scene identification';

  @override
  String get tasksHelpImagePhashesScan =>
      'For deduplication and identification.';

  @override
  String get tasksHelpImagePhashes => 'For deduplication and identification';

  @override
  String get tasksHelpRescan =>
      'Rescan every file in the path. Used to force update file metadata and rescan zip files.';

  @override
  String get tasksHelpMarkers =>
      '20 second videos which begin at the given timecode.';

  @override
  String get tasksHelpMarkerImagePreviews =>
      'Also generate animated (webp) previews.';

  @override
  String get tasksHelpMarkerScreenshots => 'Marker static JPG images';

  @override
  String get tasksHelpTranscodes =>
      'Transcodes will be pre-generated for all content; useful for slow CPUs but requires much more disk space';

  @override
  String get tasksHelpIgnoreZip =>
      'Faster but will miss files removed inside zip files. Safe to enable if you don’t delete files within zips.';

  @override
  String get setAppGalleryLineLabel => 'Gallery line';

  @override
  String get setAppGalleryLineDesc =>
      'Where the line of photos sits in the image viewer';

  @override
  String get setValueGalleryLineBottom => 'Bottom';

  @override
  String get setValueGalleryLineTop => 'Top';

  @override
  String get tasksCheckLogIncomplete =>
      'The log didn’t show the whole check, so the count may be short. Try again.';

  @override
  String get tasksCheckServerTooOld =>
      'This Stash version is too old for the phone’s check. Clean from Stash’s web page.';

  @override
  String get tasksCheckStale =>
      'This check is out of date. Check again before cleaning.';

  @override
  String tasksCheckEmptyGalleries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Also $count galleries with no images',
      one: 'Also 1 gallery with no images',
    );
    return '$_temp0';
  }

  @override
  String get playlistRestore => 'Restore playlists';

  @override
  String get updateInstallTimedOut =>
      'Android didn’t report back. Tap to try again.';

  @override
  String get tasksOutsideLibrary => 'Pick folders inside the library.';

  @override
  String get settingsLibraryChangeInWebInterface =>
      'Change library folders in the Stash web interface.';

  @override
  String get tagChipHoldHint => 'Double-tap and hold for tag options';

  @override
  String editUndoKeptInUse(String name) {
    return '$name is in use, kept';
  }

  @override
  String get findCheckNoSavedKey =>
      'Your saved sign-in isn’t on this phone anymore.';

  @override
  String get findCheckWifiChanged =>
      'The Wi-Fi changed since the scan. Reconnect and try again.';

  @override
  String get findCheckNoDowngrade =>
      'This address is http, but your saved server uses https.';

  @override
  String get findCheckNoAnswer => 'The address didn’t answer.';

  @override
  String imageGridPageSemantic(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get settingsAccentCustomThemeNote =>
      'This custom theme sets its own accent and like.';

  @override
  String get settingsThemeDiscardTitle => 'Discard changes?';

  @override
  String get settingsThemeKeepEditing => 'Keep editing';

  @override
  String get settingsThemeDiscard => 'Discard';

  @override
  String get settingsThemeAdvancedResetTitle => 'Reset advanced colors?';

  @override
  String get settingsThemeDepthLocked =>
      'Fixed by the background color in Advanced';

  @override
  String get settingsColorBlue => 'Blue';

  @override
  String get settingsColorViolet => 'Violet';

  @override
  String get settingsColorLavender => 'Lavender';

  @override
  String get settingsColorPink => 'Pink';

  @override
  String get settingsColorOrange => 'Orange';

  @override
  String get settingsColorAmber => 'Amber';

  @override
  String get settingsColorYellow => 'Yellow';

  @override
  String get settingsColorGreen => 'Green';

  @override
  String get settingsColorTeal => 'Teal';

  @override
  String get settingsColorSlate => 'Slate';

  @override
  String get tasksCheckAgain => 'Check again';

  @override
  String tasksCheckOutsideScope(String folders) {
    return 'Stash would also clean folders you didn’t choose: $folders. To include them on purpose, choose their parent folder.';
  }

  @override
  String get tasksCantCleanOutside =>
      'Can’t clean: it reaches folders you didn’t choose';

  @override
  String get settingsHomeRows => 'Home rows';

  @override
  String get settingsHomeRowsDesc => 'Choose, order and hide the rows on Home';

  @override
  String get adminAboutTechnicalDetails => 'Technical details';

  @override
  String get setGroupPhotoViewerLabel => 'Photo viewer';

  @override
  String get tasksAutoTagAfterScanConfirm =>
      'Auto Tag runs right after the scan, on the same folders.';

  @override
  String tasksQueuedTagFailed(String first, String second, String reason) {
    return '$first queued, but $second failed: $reason';
  }

  @override
  String get tasksAfterScanMark => 'after the scan';

  @override
  String tasksWiderThanChosen(String folders) {
    return 'Stash would also reach look-alike folders of $folders that you didn’t choose. Choose their parent folder.';
  }

  @override
  String get tasksReachUnknown =>
      'Couldn’t check which folders Stash would reach. Try again.';

  @override
  String tasksGenerateWider(String folders) {
    return 'Stash would also generate for folders you didn’t choose (look-alike names): $folders.';
  }

  @override
  String get tasksGenerateReachUnknown =>
      'Couldn’t check whether Stash would also reach folders you didn’t choose.';

  @override
  String get tasksGenerateAnyway => 'Generate anyway';

  @override
  String tasksCheckNarrow(String folders) {
    return 'Stash can’t clean inside $folders from a chosen-folder task. Use Whole library or a subfolder.';
  }

  @override
  String get tasksCantCleanNarrow => 'Can’t clean inside this folder';

  @override
  String tasksCheckGoneNow(String folder) {
    return '$folder changed on the server since the check (a folder in it is gone). Is the drive connected?';
  }

  @override
  String tasksCheckNotSeen(String folder) {
    return '$folder can’t be seen on the server. Is the drive connected?';
  }

  @override
  String get tasksCleanHow => 'How Clean works';

  @override
  String get tasksQueueBusy =>
      'Other jobs are running. Try again when they’re done.';

  @override
  String get tasksQueueUnknown =>
      'Couldn’t read the server’s job list. Try again.';

  @override
  String get proxyAdvancedTitle => 'Advanced';

  @override
  String get proxyAdvancedSubtitle => 'For servers behind a reverse proxy';

  @override
  String get proxySignInHeader => 'Proxy sign-in (optional)';

  @override
  String get proxyUsernameLabel => 'Username';

  @override
  String get proxyPasswordLabel => 'Password';

  @override
  String get proxySignInHelp =>
      'For proxies that ask for a username and password (basic auth).';

  @override
  String get proxyHeadersHeader => 'Custom headers';

  @override
  String get proxyHeaderNameLabel => 'Header name';

  @override
  String get proxyHeaderValueLabel => 'Value';

  @override
  String get proxyAddHeader => 'Add header';

  @override
  String proxyRemoveHeaderSemantic(String name) {
    return 'Remove header $name';
  }

  @override
  String get proxyShowValueSemantic => 'Show value';

  @override
  String get proxyHideValueSemantic => 'Hide value';

  @override
  String proxyScopeHelp(String host) {
    return 'Sent only to $host, never to other sites or after a redirect. Stored like the API key.';
  }

  @override
  String get proxyThisServer => 'this server';

  @override
  String get proxyCleartextWarning =>
      'This address isn\'t encrypted: anyone on the way can read these values.';

  @override
  String get proxyHowLink => 'How?';

  @override
  String get proxyHowTitle => 'Let the app through';

  @override
  String get proxyHowIntro =>
      'Apps can\'t fill in login pages. Whoever runs the proxy can let the app through in one of two ways.';

  @override
  String proxyHowPaths(String paths) {
    return 'Skip the login page for the app\'s paths: $paths.';
  }

  @override
  String get proxyHowToken =>
      'Or give the app a token (header login in Authentik or Authelia) and add its headers above.';

  @override
  String get proxyHowCloudflare =>
      'Cloudflare Access: create a service token, allow it with a Service Auth rule, then add its two headers.';

  @override
  String get proxyHowKeepPassword =>
      'Keep Stash\'s own password on: with the login page skipped, it is what protects those paths.';

  @override
  String get proxyProblemEmptyName => 'Enter a name for each header.';

  @override
  String get proxyProblemBadName =>
      'Header names use letters, digits and dashes only.';

  @override
  String proxyProblemReserved(String name) {
    return 'The app sets $name itself. Use another header.';
  }

  @override
  String proxyProblemDuplicate(String name) {
    return '$name is listed twice.';
  }

  @override
  String get proxyProblemAuthorization =>
      'Proxy sign-in already sends Authorization. Remove one of them.';

  @override
  String proxyProblemEmptyValue(String name) {
    return 'Enter a value for $name.';
  }

  @override
  String get proxyProblemBadValue =>
      'Values can\'t contain line breaks or special characters.';

  @override
  String get proxyProblemColon => 'The proxy username can\'t contain a colon.';

  @override
  String get proxyProblemNoUser => 'Enter the proxy username too.';

  @override
  String get proxyErrorSignIn =>
      'The proxy asks for its own username and password. Enter them under Advanced.';

  @override
  String proxyErrorRefused(int status) {
    return 'The proxy refused the request ($status). Check the headers or proxy sign-in under Advanced.';
  }

  @override
  String proxyErrorBlocked(int status) {
    return 'The proxy blocked the request ($status). Check the header values under Advanced.';
  }

  @override
  String proxyErrorLoginPage(String host) {
    return 'The proxy wants a login page ($host). Add a service token, or let the app\'s paths through.';
  }

  @override
  String get landingStatusProxyLine => 'A proxy answered for the server.';

  @override
  String proxyReachMediaBlocked(int status) {
    return 'Connected, but the proxy blocks thumbnails ($status). It may let only some paths through.';
  }

  @override
  String get proxyReachLiveBlocked =>
      'Connected. The proxy doesn\'t pass live updates, so Jobs and Logs refresh every few seconds.';

  @override
  String get shellProxyBanner =>
      'The proxy in front of the server refused the app.';

  @override
  String get authRecoveryProxyTitle => 'The proxy refused the app';

  @override
  String get authRecoveryProxyBody =>
      'A reverse proxy in front of Stash said no. Check the proxy settings under Advanced.';

  @override
  String proxyProblemReenter(String host) {
    return 'Enter the values again for $host. Saved ones stay with the old address.';
  }

  @override
  String get failureReasonProxy => 'the proxy in front of the server refused';

  @override
  String get settingsFailureProxy =>
      'The proxy in front of the server refused. Check its settings under Servers.';

  @override
  String get landingProxyHint =>
      'Behind a reverse proxy? Open More options, then Advanced.';

  @override
  String get setupRedirectsHttpsTitle => 'This address redirects to HTTPS.';

  @override
  String setupRedirectsHttpsBody(String target) {
    return 'The address redirects to $target.';
  }

  @override
  String get setupStashNotFoundFolder =>
      'Stash was not found here. If Stash runs in a folder, add it to the address, like /stash.';

  @override
  String get proxyErrorSignInRejected =>
      'The proxy did not accept the username or password. Check them under Advanced.';

  @override
  String get proxySignInMovedFromAddress =>
      'The user name and password from the address are now under Advanced as the proxy sign-in.';

  @override
  String get certificateChangedTitle => 'The server\'s certificate changed.';

  @override
  String get certificateChangedBody =>
      'It is not the certificate you trusted before. Check the new one before you trust it.';

  @override
  String get certificateChangedAction => 'Review certificate';

  @override
  String get landingMoreOptions => 'More options';

  @override
  String get landingMoreScanHelp =>
      'See every server on your Wi-Fi, look again, try another port';

  @override
  String get landingMoreWhereHelp => 'Three steps, with a picture';

  @override
  String get landingAdvanced => 'Advanced';

  @override
  String get landingAdvancedHelp => 'For servers behind a reverse proxy';

  @override
  String get landingMinimalHelp =>
      'Usually your PC’s address, like 192.168.1.20';

  @override
  String landingMinimalSubnet(String prefix) {
    return 'This phone is on ${prefix}x, so that address can’t be reached from here.';
  }

  @override
  String get landingConnecting => 'Connecting…';

  @override
  String tasksPairName(String first, String second) {
    return '$first + $second';
  }

  @override
  String tasksNotSentPair(String first, String second) {
    return '$first and $second not sent.';
  }

  @override
  String tasksNotSentOne(String task) {
    return '$task not sent.';
  }

  @override
  String tasksSentPair(String first, String second) {
    return '$first and $second sent to Stash.';
  }

  @override
  String tasksSentOne(String task) {
    return '$task sent to Stash.';
  }

  @override
  String tasksAppClosedPair(String first, String second) {
    return '$first and $second weren’t sent. The app closed before they could be.';
  }

  @override
  String tasksAppClosedOne(String task) {
    return '$task wasn’t sent. The app closed before it could be.';
  }

  @override
  String get tasksSending => 'Sending…';

  @override
  String get tasksSendingChecking => 'Sending… checking the chosen folders';

  @override
  String get tasksWaitingCurrent => 'Waiting for the current task to finish';

  @override
  String get tasksNotSentMark => 'Not sent';

  @override
  String get tasksNothingChanged => 'Nothing was changed.';

  @override
  String get tasksDismiss => 'Dismiss';

  @override
  String get tasksCancelSend => 'Cancel';

  @override
  String tasksCancelSendLabel(String task) {
    return 'Cancel $task';
  }

  @override
  String tasksCancelConfirmTitle(String task) {
    return 'Cancel this $task?';
  }

  @override
  String tasksStopConfirmTitle(String task) {
    return 'Stop this $task on the server?';
  }

  @override
  String get tasksStopConfirmAny => 'Stop this task on the server?';

  @override
  String tasksStopLabel(String task) {
    return 'Stop $task';
  }

  @override
  String get tasksKeep => 'Keep';

  @override
  String get tasksNotSentCancelledMark => 'Not sent: cancelled';

  @override
  String get credentialsUnreadTitle => 'Couldn\'t read the saved sign-in';

  @override
  String get credentialsUnreadBody =>
      'The saved sign-in couldn\'t be read on this device.';

  @override
  String get credentialsUnreadBanner => 'Couldn\'t read the saved sign-in.';

  @override
  String get credentialsUnreadRetry => 'Try again';

  @override
  String get reelsFilterBy => 'Filter by';

  @override
  String get reelsFilterByClearA11y => 'Clear the picks and the saved filter';

  @override
  String reelsFilterByMore(int count) {
    return '+$count more';
  }

  @override
  String reelsFilterByMoreA11y(int count) {
    return '$count more picked. Show all.';
  }

  @override
  String get reelsKindSaved => 'Saved';

  @override
  String get reelsSavedNote => 'One saved filter at a time';

  @override
  String get reelsSavedActive => 'Active';

  @override
  String reelsSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved filters',
      one: '1 saved filter',
    );
    return '$_temp0';
  }

  @override
  String reelsPickerMatches(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String reelsPickerPerformers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString performers',
      one: '1 performer',
    );
    return '$_temp0';
  }

  @override
  String reelsPickerStudios(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString studios',
      one: '1 studio',
    );
    return '$_temp0';
  }

  @override
  String reelsPickerGroups(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String reelsPickerTags(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tags',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String get reelsSavedNone => 'No saved scene filters on this server yet.';

  @override
  String spokenDimensions(String width, String height) {
    return '$width by $height';
  }

  @override
  String spokenTimes(String value) {
    return '$value times';
  }

  @override
  String spokenRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String spokenRangeOngoing(String start) {
    return '$start to present';
  }

  @override
  String get gallerySortAzSpoken => 'A to Z';

  @override
  String get gallerySortZaSpoken => 'Z to A';

  @override
  String get reelsFilterClearAll => 'Clear all';

  @override
  String get reelsFilterSearchHint => 'Search';

  @override
  String reelsFilterTitleContains(String text) {
    return 'Title contains “$text”';
  }

  @override
  String get reelsFilterLength => 'Length';

  @override
  String get reelsFilterFavoritesSub => 'Liked in this app';

  @override
  String get reelsFilterMore => 'More filters';

  @override
  String reelsFilterMoreSub(int count) {
    return 'Rating, resolution and $count more';
  }

  @override
  String get reelsFilterSavedTitle => 'Saved filters';

  @override
  String reelsFilterBlock(String name) {
    return '“$name” applies as one block. Edit its own conditions in Browse.';
  }

  @override
  String get reelsFilterChanged => 'Changed since saved';

  @override
  String get reelsFilterAnyLength => 'Any length';

  @override
  String reelsFilterUnderMinutes(String minutes) {
    return 'Under $minutes min';
  }

  @override
  String get reelsFilterCustomRange => 'Custom range';

  @override
  String get reelsFilterCustomRangeSub => 'From and To, in seconds';

  @override
  String reelsFilterLengthRange(String from, String to) {
    return 'Length: $from to $to s';
  }

  @override
  String reelsFilterLengthFrom(String from) {
    return 'Length: $from s or more';
  }

  @override
  String reelsFilterLengthTo(String to) {
    return 'Length: up to $to s';
  }

  @override
  String get reelsFilterAnyOrientation => 'Any orientation';

  @override
  String get reelsFilterAnyTime => 'Any time';

  @override
  String reelsFilterLastDays(String days) {
    return 'Last $days days';
  }

  @override
  String get reelsFilterClearRating => 'Clear rating';

  @override
  String get reelsFilterAtLeast => 'at least';

  @override
  String get reelsFilterAnyResolution => 'Any resolution';

  @override
  String get reelsFilterMoreSizes => 'More sizes';

  @override
  String get reelsFilterMoreSizesSub =>
      '144p, 240p, 540p, 1920p, 5K to 8K, Huge';

  @override
  String get reelsFilterPartOf4k => 'Part of 4K';

  @override
  String get reelsFilterResolutionNote =>
      'Stash compares the shorter side of the video.';

  @override
  String reelsFilterResAtLeast(String size, String min) {
    return 'At least $size: the shorter side is $min or more.';
  }

  @override
  String reelsFilterResIs(String size, String min, String max) {
    return 'Is $size: the shorter side is $min to $max.';
  }

  @override
  String reelsFilterResIsNot(String size, String min, String max) {
    return 'Is not $size: the shorter side is under $min or over $max.';
  }

  @override
  String reelsFilterResLess(String size, String min) {
    return 'Less than $size: the shorter side is under $min.';
  }

  @override
  String get reelsFilterTitleHint => 'Title contains';

  @override
  String reelsFilterTitleAdd(String text) {
    return 'Add “$text”';
  }

  @override
  String reelsFilterTitleAdded(String text) {
    return 'Added “$text”';
  }

  @override
  String get reelsFilterTitleAny => 'Scenes whose title has any of these';

  @override
  String get reelsFilterTitleAll => 'Scenes whose title has all of these';

  @override
  String get reelsFilterTitleNone => 'Scenes whose title has none of these';

  @override
  String get reelsFilterTitleHelp =>
      'Each one matches anywhere in the title, upper or lower case.';

  @override
  String reelsFilterChipTitle(String text) {
    return '“$text”';
  }

  @override
  String reelsFilterChipNot(String name) {
    return 'Not $name';
  }

  @override
  String reelsFilterChipValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get reelsFilterShowLess => 'Show less';

  @override
  String get reelsFilterBack => 'Back';

  @override
  String reelsFilterChipA11y(String kind, String name) {
    return '$kind: $name. Tap to edit.';
  }

  @override
  String reelsFilterRowInUse(String row) {
    return '$row, in use';
  }

  @override
  String reelsFilterPickedA11y(String label) {
    return '$label, picked';
  }

  @override
  String get addrSectionTitle => 'Addresses';

  @override
  String get addrKindHome => 'Home network';

  @override
  String get addrKindTailscale => 'Tailscale';

  @override
  String get addrKindInternet => 'Internet';

  @override
  String get addrInUse => 'In use';

  @override
  String get addrMarked => 'Not used: another server answered here';

  @override
  String get addrRemove => 'Remove';

  @override
  String get addrAdd => 'Add address';

  @override
  String get addrAddTitle => 'Add an address';

  @override
  String get addrAddHelp =>
      'Another way to reach this same server, such as its Tailscale or home network address.';

  @override
  String get addrAddAction => 'Add';

  @override
  String addrChecking(String address) {
    return 'Checking $address…';
  }

  @override
  String addrNoAnswer(String address) {
    return 'Nothing answered at $address.';
  }

  @override
  String get addrNotSame => 'That is a different server, so it was not added.';

  @override
  String get addrAlready => 'This server already has that address.';

  @override
  String addrSavedAs(String name) {
    return 'That address is saved as $name.';
  }

  @override
  String get addrKeyNeeded => 'Enter this server\'s key to use that address.';

  @override
  String get addrNotProven => 'Couldn\'t prove this address is this server.';

  @override
  String get addrSaveFailed => 'The address could not be saved. Try again.';

  @override
  String get addrTrustCert => 'Trust this certificate';

  @override
  String get sameServerTitle => 'Is this the same server?';

  @override
  String sameServerBody(String address, int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes',
      one: '1 scene',
      zero: 'no scenes',
    );
    return '$address has $_temp0, so the app can’t tell if it is $name. If it is, its data is shared.';
  }

  @override
  String sameServerBodyUnread(String address, String name) {
    return 'The app could not read $address, so it can’t tell if it is $name. If it is, data is shared.';
  }

  @override
  String sameServerBodyPartly(String address, String name) {
    return '$address looks like $name, but only part of it could be checked. If it is the same, data is shared.';
  }

  @override
  String get sameServerYes => 'Yes, same server';

  @override
  String get sameServerNo => 'No, a different server';

  @override
  String sameServerFoundTitle(String name) {
    return 'Same server as $name?';
  }

  @override
  String sameServerFoundBody(String address, String name) {
    return '$address is $name, which is already saved. Add it as another address, so it is one server?';
  }

  @override
  String get sameServerAddAddress => 'Add as address';

  @override
  String get sameServerKeepSeparate => 'Keep as new server';

  @override
  String get startAddAsAddress => 'Add as another address';

  @override
  String srvMergeFoundBody(String address, String name, String into) {
    return '$address is $name, which is already saved separately. Merge $name into $into, so it is one server?';
  }

  @override
  String get srvMergeAction => 'Merge servers';

  @override
  String get srvMergeKeepBoth => 'Keep both servers';

  @override
  String get srvMergeRunningTitle => 'Merging servers';

  @override
  String srvMergeRunningBody(String from, String into) {
    return 'Moving $from into $into. Keep the app open until this finishes.';
  }

  @override
  String get srvMergeDoneTitle => 'Servers merged';

  @override
  String srvMergeDoneBody(String into) {
    return '$into now has both addresses and the data of both.';
  }

  @override
  String get srvMergeFailedTitle => 'The merge did not finish';

  @override
  String get srvMergeFailedBody =>
      'Nothing was lost. Try again. If part was done, the app finishes it at the next start.';

  @override
  String get srvMergeClose => 'Close';
}
