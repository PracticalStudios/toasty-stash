import 'package:intl/intl.dart';

import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../catalog/setting_definitions.dart';
import '../domain/field_values.dart';

/// Localized text for settings values, errors and failures.
abstract final class SettingsText {
  static String fieldError(AppLocalizations l, FieldError e) => switch (e) {
    RequiredError() => l.settingsErrorRequired,
    NumberError(decimal: true) => l.settingsErrorDecimal,
    NumberError() => l.settingsErrorNumber,
    OutOfRangeError(:final num min, :final num max) => l.settingsErrorRange(
      _num(l, min),
      _num(l, max),
    ),
    FormatError() => l.settingsErrorFormat,
    RegexError() => l.settingsErrorRegex,
    RegexLineError(:final int line) => l.settingsErrorRegexLine('$line'),
    ItemLineError(:final int line) => l.settingsErrorItemLine('$line'),
    JsonError() => l.settingsErrorJson,
    DuplicateError() => l.settingsErrorDuplicate,
    SpritesOrderError() => l.settingsErrorSpritesOrder,
    BlobsPathError() => l.settingsErrorBlobsPath,
    Md5NamingError() => l.settingsErrorMd5Naming,
    MenuEmptyError() => l.settingsErrorMenuEmpty,
  };

  static String failure(AppLocalizations l, Failure f) => switch (f) {
    OfflineFailure() || DnsFailure() => l.settingsFailureOffline,
    AuthFailure() => l.settingsFailureAuth,
    StashBlockedFailure(block: StashBlock.publicAccess) =>
      l.stashPublicBlockedBody,
    StashBlockedFailure() => l.stashUntrustedProxyBody,
    ForbiddenFailure() => l.settingsFailureForbidden,
    // Review L2: the proxy in front of the server said no, not Stash.
    ProxyFailure() => l.settingsFailureProxy,
    TimeoutFailure() => l.settingsFailureTimeout,
    GraphQLValidationFailure(:final String message) ||
    PartialDataFailure(
      :final String message,
    ) => l.settingsFailureServer(message),
    StaleEditFailure() => l.settingsFailureStale,
    CancelledFailure() => l.settingsFailureCancelled,
    _ => l.settingsFailureGeneric,
  };

  /// [appValue] as a screen reader says it: a speed "1.5×" is "1.5 times"
  /// (D240 Q3 B); every other unit reads as shown.
  static String appValueSpoken(AppLocalizations l, ValueUnit unit, num value) =>
      unit == ValueUnit.speed
      ? l.spokenTimes(_num(l, value))
      : appValue(l, unit, value);

  /// App preference number with its unit.
  static String appValue(AppLocalizations l, ValueUnit unit, num value) {
    final String v = _num(l, value);
    return switch (unit) {
      ValueUnit.count => v,
      ValueUnit.speed => l.settingsValueSpeed(v),
      ValueUnit.seconds => l.settingsValueSeconds(v),
      ValueUnit.mb => l.settingsValueMb(v),
      ValueUnit.percent => l.settingsValuePercent(v),
      ValueUnit.resumeBehavior => switch (value.toInt()) {
        1 => l.settingsValueResumeContinue,
        2 => l.settingsValueResumeStartOver,
        _ => l.settingsValueResumeAsk,
      },
      ValueUnit.startTab => switch (value.toInt()) {
        1 => l.navReels,
        2 => l.navFeed,
        3 => l.navBrowse,
        _ => l.navHome,
      },
      ValueUnit.captionSize => l.playerCaptionSizeOption(value.toInt()),
      ValueUnit.captionBackground => switch (value.toInt()) {
        1 => l.playerCaptionBgOpaque,
        2 => l.playerCaptionBgNone,
        _ => l.playerCaptionBgBox,
      },
      ValueUnit.homePreviews => switch (value.toInt()) {
        2 => l.setValueHomePreviewsOff,
        _ => l.setValueHomePreviewsOn,
      },
      ValueUnit.preloadNext => switch (value.toInt()) {
        0 => l.setValuePreloadNextOff,
        1 => l.setValuePreloadNextNormal,
        _ => l.setValuePreloadNextMore,
      },
      // D99.5: Grid / First image / Gallery page (stored 0 / 2 / 1).
      ValueUnit.feedGalleryOpen => switch (value.toInt()) {
        1 => l.settingsFeedGalleryOpenPage,
        2 => l.settingsFeedGalleryOpenFirstImage,
        _ => l.settingsFeedGalleryOpenGrid,
      },
      // D106.2: Bottom (0) is today's behaviour; Top mirrors the line.
      ValueUnit.galleryLine =>
        value.toInt() == 1
            ? l.setValueGalleryLineTop
            : l.setValueGalleryLineBottom,
    };
  }

  static String _num(AppLocalizations l, num n) =>
      NumberFormat.decimalPattern(l.localeName).format(n);
}
