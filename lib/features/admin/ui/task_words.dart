import '../../../data/models/admin/server_tasks.dart';
import '../../../l10n/app_localizations.dart';

/// The web UI's own words for the tasks and their switches (D105.6):
/// `ScanOptions.tsx`, `GenerateOptions.tsx`, `LibraryTasks.tsx`,
/// `DataManagementTasks.tsx` at v0.31.1, as on the approved page.
abstract final class TaskWords {
  static String name(AppLocalizations l, ServerTaskKind k) => switch (k) {
    ServerTaskKind.scan => l.tasksScanName,
    ServerTaskKind.generate => l.tasksGenerateName,
    ServerTaskKind.autoTag => l.tasksAutoTagName,
    ServerTaskKind.clean => l.tasksCleanName,
  };

  /// The web UI's one-line description of the task.
  static String about(AppLocalizations l, ServerTaskKind k) => switch (k) {
    ServerTaskKind.scan => l.tasksScanAbout,
    ServerTaskKind.generate => l.tasksGenerateAbout,
    ServerTaskKind.autoTag => l.tasksAutoTagAbout,
    ServerTaskKind.clean => l.tasksCleanAbout,
  };

  /// "Where to scan" and so on.
  static String where(AppLocalizations l, ServerTaskKind k) => switch (k) {
    ServerTaskKind.scan => l.tasksWhereScan,
    ServerTaskKind.generate => l.tasksWhereGenerate,
    ServerTaskKind.autoTag => l.tasksWhereAutoTag,
    ServerTaskKind.clean => l.tasksWhereClean,
  };

  /// The Start button before a scope is complete ("Choose where to scan").
  static String choose(AppLocalizations l, ServerTaskKind k) => switch (k) {
    ServerTaskKind.scan => l.tasksChooseScan,
    ServerTaskKind.generate => l.tasksChooseGenerate,
    ServerTaskKind.autoTag => l.tasksChooseAutoTag,
    ServerTaskKind.clean => l.tasksChooseClean,
  };

  /// The Start button naming its scope: [folders] null = whole library.
  static String start(
    AppLocalizations l,
    ServerTaskKind k,
    int? folders,
  ) => switch (k) {
    ServerTaskKind.scan =>
      folders == null ? l.tasksStartScanAll : l.tasksStartScan(folders),
    ServerTaskKind.generate =>
      folders == null ? l.tasksStartGenerateAll : l.tasksStartGenerate(folders),
    ServerTaskKind.autoTag =>
      folders == null ? l.tasksStartAutoTagAll : l.tasksStartAutoTag(folders),
    ServerTaskKind.clean =>
      folders == null ? l.tasksStartCheckAll : l.tasksStartCheck(folders),
  };

  /// A switch's label, as the web UI shows it.
  static String option(AppLocalizations l, String key) => switch (key) {
    'scanGenerateCovers' => l.tasksOptScanGenerateCovers,
    'scanGeneratePreviews' => l.tasksOptScanGeneratePreviews,
    'scanGenerateImagePreviews' => l.tasksOptScanGenerateImagePreviews,
    'scanGenerateSprites' => l.tasksOptScanGenerateSprites,
    'scanGeneratePhashes' => l.tasksOptScanGeneratePhashes,
    'scanGenerateThumbnails' => l.tasksOptScanGenerateThumbnails,
    'scanGenerateImagePhashes' => l.tasksOptScanGenerateImagePhashes,
    'scanGenerateClipPreviews' => l.tasksOptScanGenerateClipPreviews,
    'rescan' => l.tasksOptRescan,
    'covers' => l.tasksOptCovers,
    'previews' => l.tasksOptPreviews,
    'imagePreviews' => l.tasksOptImagePreviews,
    'sprites' => l.tasksOptSprites,
    'markers' => l.tasksOptMarkers,
    'markerImagePreviews' => l.tasksOptMarkerImagePreviews,
    'markerScreenshots' => l.tasksOptMarkerScreenshots,
    'transcodes' => l.tasksOptTranscodes,
    'phashes' => l.tasksOptPhashes,
    'interactiveHeatmapsSpeeds' => l.tasksOptInteractiveHeatmapsSpeeds,
    'clipPreviews' => l.tasksOptClipPreviews,
    'imageThumbnails' => l.tasksOptImageThumbnails,
    'imagePhashes' => l.tasksOptImagePhashes,
    'overwrite' => l.tasksOptOverwrite,
    'performers' => l.tasksOptPerformers,
    'studios' => l.tasksOptStudios,
    'tags' => l.tasksOptTags,
    'ignoreZipFileContents' => l.tasksOptIgnoreZipFileContents,
    'dryRun' => l.tasksOptDryRun,
    _ => key,
  };

  /// A switch's help text (the web UI's tooltip), or null when it has none.
  static String? help(AppLocalizations l, String key) => switch (key) {
    'scanGeneratePreviews' => l.tasksHelpPreviewsScan,
    'scanGenerateImagePreviews' || 'imagePreviews' => l.tasksHelpImagePreviews,
    'scanGenerateSprites' || 'sprites' => l.tasksHelpSprites,
    'scanGeneratePhashes' => l.tasksHelpVideoPhashesScan,
    'scanGenerateImagePhashes' => l.tasksHelpImagePhashesScan,
    'rescan' => l.tasksHelpRescan,
    'previews' => l.tasksHelpPreviews,
    'markers' => l.tasksHelpMarkers,
    'markerImagePreviews' => l.tasksHelpMarkerImagePreviews,
    'markerScreenshots' => l.tasksHelpMarkerScreenshots,
    'transcodes' => l.tasksHelpTranscodes,
    'phashes' => l.tasksHelpVideoPhashes,
    'imagePhashes' => l.tasksHelpImagePhashes,
    'ignoreZipFileContents' => l.tasksHelpIgnoreZip,
    _ => null,
  };
}
