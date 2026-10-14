import '../../schema/types/config.graphql.dart';
import '../../schema/types/stash-box.graphql.dart';

import 'dart:async';

import 'package:champ/data/graphql/scalars.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;
import 'package:graphql_flutter/graphql_flutter.dart' as graphql_flutter;

class Query$SettingsConfiguration {
  Query$SettingsConfiguration({
    required this.configuration,
    this.$__typename = 'Query',
  });

  factory Query$SettingsConfiguration.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration(
      configuration: Query$SettingsConfiguration$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsConfiguration$configuration configuration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configuration = configuration;
    _resultData['configuration'] = l$configuration.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configuration = configuration;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configuration, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configuration = configuration;
    final lOther$configuration = other.configuration;
    if (l$configuration != lOther$configuration) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration
    on Query$SettingsConfiguration {
  CopyWith$Query$SettingsConfiguration<Query$SettingsConfiguration>
  get copyWith => CopyWith$Query$SettingsConfiguration(this, (i) => i);
}

abstract class CopyWith$Query$SettingsConfiguration<TRes> {
  factory CopyWith$Query$SettingsConfiguration(
    Query$SettingsConfiguration instance,
    TRes Function(Query$SettingsConfiguration) then,
  ) = _CopyWithImpl$Query$SettingsConfiguration;

  factory CopyWith$Query$SettingsConfiguration.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsConfiguration;

  TRes call({
    Query$SettingsConfiguration$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$SettingsConfiguration$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$SettingsConfiguration<TRes>
    implements CopyWith$Query$SettingsConfiguration<TRes> {
  _CopyWithImpl$Query$SettingsConfiguration(this._instance, this._then);

  final Query$SettingsConfiguration _instance;

  final TRes Function(Query$SettingsConfiguration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$SettingsConfiguration$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsConfiguration$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$SettingsConfiguration$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsConfiguration<TRes>
    implements CopyWith$Query$SettingsConfiguration<TRes> {
  _CopyWithStubImpl$Query$SettingsConfiguration(this._res);

  TRes _res;

  call({
    Query$SettingsConfiguration$configuration? configuration,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsConfiguration$configuration<TRes> get configuration =>
      CopyWith$Query$SettingsConfiguration$configuration.stub(_res);
}

const documentNodeQuerySettingsConfiguration = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SettingsConfiguration'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configuration'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'general'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'stashes'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'path'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'excludeVideo'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'excludeImage'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: '__typename'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                          ],
                        ),
                      ),
                      FieldNode(
                        name: NameNode(value: 'databasePath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'backupDirectoryPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'deleteTrashPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'generatedPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'metadataPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'configFilePath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'scrapersPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'pluginsPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'cachePath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'blobsPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'blobsStorage'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'ffmpegPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'ffprobePath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'calculateMD5'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'videoFileNamingAlgorithm'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'parallelTasks'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewAudio'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewSegments'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewSegmentDuration'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewExcludeStart'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewExcludeEnd'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'previewPreset'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'transcodeHardwareAcceleration'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'maxTranscodeSize'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'maxStreamingTranscodeSize'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'transcodeInputArgs'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'transcodeOutputArgs'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'liveTranscodeInputArgs'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'liveTranscodeOutputArgs'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'drawFunscriptHeatmapRange'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'writeImageThumbnails'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'createImageClipsFromVideos'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'maxSessionAge'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'logFile'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'logOut'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'logLevel'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'logAccess'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'logFileMaxSize'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'useCustomSpriteInterval'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'spriteInterval'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'minimumSprites'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'maximumSprites'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'spriteScreenshotSize'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'videoExtensions'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'imageExtensions'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'galleryExtensions'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'createGalleriesFromFolders'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'galleryCoverRegex'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'excludes'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'imageExcludes'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'customPerformerImageLocation'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'stashBoxes'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'endpoint'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'name'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'max_requests_per_minute'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: '__typename'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                          ],
                        ),
                      ),
                      FieldNode(
                        name: NameNode(value: 'pythonPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: 'interface'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'sfwContentMode'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'menuItems'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'soundOnPreview'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'wallShowTitle'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'wallPlayback'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'showScrubber'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'maximumLoopDuration'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'autostartVideo'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'autostartVideoOnPlaySelected'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'continuePlaylistDefault'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'showStudioAsText'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'css'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'cssEnabled'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'javascript'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'javascriptEnabled'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'customLocales'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'customLocalesEnabled'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'language'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'imageLightbox'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'slideshowDelay'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'displayMode'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scaleUp'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'resetZoomOnNav'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'scrollMode'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(
                                value: 'scrollAttemptsBeforeChange',
                              ),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'disableAnimation'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: '__typename'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                          ],
                        ),
                      ),
                      FieldNode(
                        name: NameNode(value: 'disableDropdownCreate'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'performer'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'tag'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'studio'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'movie'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'gallery'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: '__typename'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                          ],
                        ),
                      ),
                      FieldNode(
                        name: NameNode(value: 'funscriptOffset'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'useStashHostedFunscript'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: 'dlna'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'serverName'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'enabled'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'port'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'whitelistedIPs'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'interfaces'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'videoSortOrder'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: 'scraping'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'scraperUserAgent'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'scraperCDPPath'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'scraperCertCheck'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'excludeTagPatterns'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: 'defaults'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'deleteFile'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'deleteGenerated'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: 'ui'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$SettingsConfiguration _parserFn$Query$SettingsConfiguration(
  Map<String, dynamic> data,
) => Query$SettingsConfiguration.fromJson(data);
typedef OnQueryComplete$Query$SettingsConfiguration = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SettingsConfiguration?,
);

class Options$Query$SettingsConfiguration
    extends graphql.QueryOptions<Query$SettingsConfiguration> {
  Options$Query$SettingsConfiguration({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsConfiguration? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SettingsConfiguration? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null
                     ? null
                     : _parserFn$Query$SettingsConfiguration(data),
               ),
         onError: onError,
         document: documentNodeQuerySettingsConfiguration,
         parserFn: _parserFn$Query$SettingsConfiguration,
       );

  final OnQueryComplete$Query$SettingsConfiguration? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SettingsConfiguration
    extends graphql.WatchQueryOptions<Query$SettingsConfiguration> {
  WatchOptions$Query$SettingsConfiguration({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsConfiguration? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySettingsConfiguration,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SettingsConfiguration,
       );
}

class FetchMoreOptions$Query$SettingsConfiguration
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SettingsConfiguration({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQuerySettingsConfiguration,
       );
}

extension ClientExtension$Query$SettingsConfiguration on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SettingsConfiguration>>
  query$SettingsConfiguration([
    Options$Query$SettingsConfiguration? options,
  ]) async =>
      await this.query(options ?? Options$Query$SettingsConfiguration());

  graphql.ObservableQuery<Query$SettingsConfiguration>
  watchQuery$SettingsConfiguration([
    WatchOptions$Query$SettingsConfiguration? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SettingsConfiguration());

  void writeQuery$SettingsConfiguration({
    required Query$SettingsConfiguration data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQuerySettingsConfiguration,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SettingsConfiguration? readQuery$SettingsConfiguration({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQuerySettingsConfiguration,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SettingsConfiguration.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SettingsConfiguration>
useQuery$SettingsConfiguration([
  Options$Query$SettingsConfiguration? options,
]) =>
    graphql_flutter.useQuery(options ?? Options$Query$SettingsConfiguration());
graphql.ObservableQuery<Query$SettingsConfiguration>
useWatchQuery$SettingsConfiguration([
  WatchOptions$Query$SettingsConfiguration? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$SettingsConfiguration(),
);

class Query$SettingsConfiguration$Widget
    extends graphql_flutter.Query<Query$SettingsConfiguration> {
  Query$SettingsConfiguration$Widget({
    widgets.Key? key,
    Options$Query$SettingsConfiguration? options,
    required graphql_flutter.QueryBuilder<Query$SettingsConfiguration> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$SettingsConfiguration(),
         builder: builder,
       );
}

class Query$SettingsConfiguration$configuration {
  Query$SettingsConfiguration$configuration({
    required this.general,
    required this.$interface,
    required this.dlna,
    required this.scraping,
    required this.defaults,
    required this.ui,
    this.$__typename = 'ConfigResult',
  });

  factory Query$SettingsConfiguration$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$$interface = json['interface'];
    final l$dlna = json['dlna'];
    final l$scraping = json['scraping'];
    final l$defaults = json['defaults'];
    final l$ui = json['ui'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration(
      general: Query$SettingsConfiguration$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      $interface: Query$SettingsConfiguration$configuration$interface.fromJson(
        (l$$interface as Map<String, dynamic>),
      ),
      dlna: Query$SettingsConfiguration$configuration$dlna.fromJson(
        (l$dlna as Map<String, dynamic>),
      ),
      scraping: Query$SettingsConfiguration$configuration$scraping.fromJson(
        (l$scraping as Map<String, dynamic>),
      ),
      defaults: Query$SettingsConfiguration$configuration$defaults.fromJson(
        (l$defaults as Map<String, dynamic>),
      ),
      ui: mapFromJson(l$ui),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsConfiguration$configuration$general general;

  final Query$SettingsConfiguration$configuration$interface $interface;

  final Query$SettingsConfiguration$configuration$dlna dlna;

  final Query$SettingsConfiguration$configuration$scraping scraping;

  final Query$SettingsConfiguration$configuration$defaults defaults;

  final Map<String, dynamic> ui;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
    final l$$interface = $interface;
    _resultData['interface'] = l$$interface.toJson();
    final l$dlna = dlna;
    _resultData['dlna'] = l$dlna.toJson();
    final l$scraping = scraping;
    _resultData['scraping'] = l$scraping.toJson();
    final l$defaults = defaults;
    _resultData['defaults'] = l$defaults.toJson();
    final l$ui = ui;
    _resultData['ui'] = mapToJson(l$ui);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$general = general;
    final l$$interface = $interface;
    final l$dlna = dlna;
    final l$scraping = scraping;
    final l$defaults = defaults;
    final l$ui = ui;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$general,
      l$$interface,
      l$dlna,
      l$scraping,
      l$defaults,
      l$ui,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
      return false;
    }
    final l$$interface = $interface;
    final lOther$$interface = other.$interface;
    if (l$$interface != lOther$$interface) {
      return false;
    }
    final l$dlna = dlna;
    final lOther$dlna = other.dlna;
    if (l$dlna != lOther$dlna) {
      return false;
    }
    final l$scraping = scraping;
    final lOther$scraping = other.scraping;
    if (l$scraping != lOther$scraping) {
      return false;
    }
    final l$defaults = defaults;
    final lOther$defaults = other.defaults;
    if (l$defaults != lOther$defaults) {
      return false;
    }
    final l$ui = ui;
    final lOther$ui = other.ui;
    if (l$ui != lOther$ui) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration
    on Query$SettingsConfiguration$configuration {
  CopyWith$Query$SettingsConfiguration$configuration<
    Query$SettingsConfiguration$configuration
  >
  get copyWith =>
      CopyWith$Query$SettingsConfiguration$configuration(this, (i) => i);
}

abstract class CopyWith$Query$SettingsConfiguration$configuration<TRes> {
  factory CopyWith$Query$SettingsConfiguration$configuration(
    Query$SettingsConfiguration$configuration instance,
    TRes Function(Query$SettingsConfiguration$configuration) then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration;

  factory CopyWith$Query$SettingsConfiguration$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsConfiguration$configuration;

  TRes call({
    Query$SettingsConfiguration$configuration$general? general,
    Query$SettingsConfiguration$configuration$interface? $interface,
    Query$SettingsConfiguration$configuration$dlna? dlna,
    Query$SettingsConfiguration$configuration$scraping? scraping,
    Query$SettingsConfiguration$configuration$defaults? defaults,
    Map<String, dynamic>? ui,
    String? $__typename,
  });
  CopyWith$Query$SettingsConfiguration$configuration$general<TRes> get general;
  CopyWith$Query$SettingsConfiguration$configuration$interface<TRes>
  get $interface;
  CopyWith$Query$SettingsConfiguration$configuration$dlna<TRes> get dlna;
  CopyWith$Query$SettingsConfiguration$configuration$scraping<TRes>
  get scraping;
  CopyWith$Query$SettingsConfiguration$configuration$defaults<TRes>
  get defaults;
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration<TRes>
    implements CopyWith$Query$SettingsConfiguration$configuration<TRes> {
  _CopyWithImpl$Query$SettingsConfiguration$configuration(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration _instance;

  final TRes Function(Query$SettingsConfiguration$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? general = _undefined,
    Object? $interface = _undefined,
    Object? dlna = _undefined,
    Object? scraping = _undefined,
    Object? defaults = _undefined,
    Object? ui = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration(
      general: general == _undefined || general == null
          ? _instance.general
          : (general as Query$SettingsConfiguration$configuration$general),
      $interface: $interface == _undefined || $interface == null
          ? _instance.$interface
          : ($interface as Query$SettingsConfiguration$configuration$interface),
      dlna: dlna == _undefined || dlna == null
          ? _instance.dlna
          : (dlna as Query$SettingsConfiguration$configuration$dlna),
      scraping: scraping == _undefined || scraping == null
          ? _instance.scraping
          : (scraping as Query$SettingsConfiguration$configuration$scraping),
      defaults: defaults == _undefined || defaults == null
          ? _instance.defaults
          : (defaults as Query$SettingsConfiguration$configuration$defaults),
      ui: ui == _undefined || ui == null
          ? _instance.ui
          : (ui as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsConfiguration$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$SettingsConfiguration$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }

  CopyWith$Query$SettingsConfiguration$configuration$interface<TRes>
  get $interface {
    final local$$interface = _instance.$interface;
    return CopyWith$Query$SettingsConfiguration$configuration$interface(
      local$$interface,
      (e) => call($interface: e),
    );
  }

  CopyWith$Query$SettingsConfiguration$configuration$dlna<TRes> get dlna {
    final local$dlna = _instance.dlna;
    return CopyWith$Query$SettingsConfiguration$configuration$dlna(
      local$dlna,
      (e) => call(dlna: e),
    );
  }

  CopyWith$Query$SettingsConfiguration$configuration$scraping<TRes>
  get scraping {
    final local$scraping = _instance.scraping;
    return CopyWith$Query$SettingsConfiguration$configuration$scraping(
      local$scraping,
      (e) => call(scraping: e),
    );
  }

  CopyWith$Query$SettingsConfiguration$configuration$defaults<TRes>
  get defaults {
    final local$defaults = _instance.defaults;
    return CopyWith$Query$SettingsConfiguration$configuration$defaults(
      local$defaults,
      (e) => call(defaults: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration<TRes>
    implements CopyWith$Query$SettingsConfiguration$configuration<TRes> {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration(this._res);

  TRes _res;

  call({
    Query$SettingsConfiguration$configuration$general? general,
    Query$SettingsConfiguration$configuration$interface? $interface,
    Query$SettingsConfiguration$configuration$dlna? dlna,
    Query$SettingsConfiguration$configuration$scraping? scraping,
    Query$SettingsConfiguration$configuration$defaults? defaults,
    Map<String, dynamic>? ui,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsConfiguration$configuration$general<TRes>
  get general =>
      CopyWith$Query$SettingsConfiguration$configuration$general.stub(_res);

  CopyWith$Query$SettingsConfiguration$configuration$interface<TRes>
  get $interface =>
      CopyWith$Query$SettingsConfiguration$configuration$interface.stub(_res);

  CopyWith$Query$SettingsConfiguration$configuration$dlna<TRes> get dlna =>
      CopyWith$Query$SettingsConfiguration$configuration$dlna.stub(_res);

  CopyWith$Query$SettingsConfiguration$configuration$scraping<TRes>
  get scraping =>
      CopyWith$Query$SettingsConfiguration$configuration$scraping.stub(_res);

  CopyWith$Query$SettingsConfiguration$configuration$defaults<TRes>
  get defaults =>
      CopyWith$Query$SettingsConfiguration$configuration$defaults.stub(_res);
}

class Query$SettingsConfiguration$configuration$general {
  Query$SettingsConfiguration$configuration$general({
    required this.stashes,
    required this.databasePath,
    required this.backupDirectoryPath,
    required this.deleteTrashPath,
    required this.generatedPath,
    required this.metadataPath,
    required this.configFilePath,
    required this.scrapersPath,
    required this.pluginsPath,
    required this.cachePath,
    required this.blobsPath,
    required this.blobsStorage,
    required this.ffmpegPath,
    required this.ffprobePath,
    required this.calculateMD5,
    required this.videoFileNamingAlgorithm,
    required this.parallelTasks,
    required this.previewAudio,
    required this.previewSegments,
    required this.previewSegmentDuration,
    required this.previewExcludeStart,
    required this.previewExcludeEnd,
    required this.previewPreset,
    required this.transcodeHardwareAcceleration,
    this.maxTranscodeSize,
    this.maxStreamingTranscodeSize,
    required this.transcodeInputArgs,
    required this.transcodeOutputArgs,
    required this.liveTranscodeInputArgs,
    required this.liveTranscodeOutputArgs,
    required this.drawFunscriptHeatmapRange,
    required this.writeImageThumbnails,
    required this.createImageClipsFromVideos,
    required this.maxSessionAge,
    this.logFile,
    required this.logOut,
    required this.logLevel,
    required this.logAccess,
    required this.logFileMaxSize,
    required this.useCustomSpriteInterval,
    required this.spriteInterval,
    required this.minimumSprites,
    required this.maximumSprites,
    required this.spriteScreenshotSize,
    required this.videoExtensions,
    required this.imageExtensions,
    required this.galleryExtensions,
    required this.createGalleriesFromFolders,
    required this.galleryCoverRegex,
    required this.excludes,
    required this.imageExcludes,
    this.customPerformerImageLocation,
    required this.stashBoxes,
    required this.pythonPath,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$SettingsConfiguration$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$stashes = json['stashes'];
    final l$databasePath = json['databasePath'];
    final l$backupDirectoryPath = json['backupDirectoryPath'];
    final l$deleteTrashPath = json['deleteTrashPath'];
    final l$generatedPath = json['generatedPath'];
    final l$metadataPath = json['metadataPath'];
    final l$configFilePath = json['configFilePath'];
    final l$scrapersPath = json['scrapersPath'];
    final l$pluginsPath = json['pluginsPath'];
    final l$cachePath = json['cachePath'];
    final l$blobsPath = json['blobsPath'];
    final l$blobsStorage = json['blobsStorage'];
    final l$ffmpegPath = json['ffmpegPath'];
    final l$ffprobePath = json['ffprobePath'];
    final l$calculateMD5 = json['calculateMD5'];
    final l$videoFileNamingAlgorithm = json['videoFileNamingAlgorithm'];
    final l$parallelTasks = json['parallelTasks'];
    final l$previewAudio = json['previewAudio'];
    final l$previewSegments = json['previewSegments'];
    final l$previewSegmentDuration = json['previewSegmentDuration'];
    final l$previewExcludeStart = json['previewExcludeStart'];
    final l$previewExcludeEnd = json['previewExcludeEnd'];
    final l$previewPreset = json['previewPreset'];
    final l$transcodeHardwareAcceleration =
        json['transcodeHardwareAcceleration'];
    final l$maxTranscodeSize = json['maxTranscodeSize'];
    final l$maxStreamingTranscodeSize = json['maxStreamingTranscodeSize'];
    final l$transcodeInputArgs = json['transcodeInputArgs'];
    final l$transcodeOutputArgs = json['transcodeOutputArgs'];
    final l$liveTranscodeInputArgs = json['liveTranscodeInputArgs'];
    final l$liveTranscodeOutputArgs = json['liveTranscodeOutputArgs'];
    final l$drawFunscriptHeatmapRange = json['drawFunscriptHeatmapRange'];
    final l$writeImageThumbnails = json['writeImageThumbnails'];
    final l$createImageClipsFromVideos = json['createImageClipsFromVideos'];
    final l$maxSessionAge = json['maxSessionAge'];
    final l$logFile = json['logFile'];
    final l$logOut = json['logOut'];
    final l$logLevel = json['logLevel'];
    final l$logAccess = json['logAccess'];
    final l$logFileMaxSize = json['logFileMaxSize'];
    final l$useCustomSpriteInterval = json['useCustomSpriteInterval'];
    final l$spriteInterval = json['spriteInterval'];
    final l$minimumSprites = json['minimumSprites'];
    final l$maximumSprites = json['maximumSprites'];
    final l$spriteScreenshotSize = json['spriteScreenshotSize'];
    final l$videoExtensions = json['videoExtensions'];
    final l$imageExtensions = json['imageExtensions'];
    final l$galleryExtensions = json['galleryExtensions'];
    final l$createGalleriesFromFolders = json['createGalleriesFromFolders'];
    final l$galleryCoverRegex = json['galleryCoverRegex'];
    final l$excludes = json['excludes'];
    final l$imageExcludes = json['imageExcludes'];
    final l$customPerformerImageLocation = json['customPerformerImageLocation'];
    final l$stashBoxes = json['stashBoxes'];
    final l$pythonPath = json['pythonPath'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$general(
      stashes: (l$stashes as List<dynamic>)
          .map(
            (e) =>
                Query$SettingsConfiguration$configuration$general$stashes.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      databasePath: (l$databasePath as String),
      backupDirectoryPath: (l$backupDirectoryPath as String),
      deleteTrashPath: (l$deleteTrashPath as String),
      generatedPath: (l$generatedPath as String),
      metadataPath: (l$metadataPath as String),
      configFilePath: (l$configFilePath as String),
      scrapersPath: (l$scrapersPath as String),
      pluginsPath: (l$pluginsPath as String),
      cachePath: (l$cachePath as String),
      blobsPath: (l$blobsPath as String),
      blobsStorage: fromJson$Enum$BlobsStorageType((l$blobsStorage as String)),
      ffmpegPath: (l$ffmpegPath as String),
      ffprobePath: (l$ffprobePath as String),
      calculateMD5: (l$calculateMD5 as bool),
      videoFileNamingAlgorithm: fromJson$Enum$HashAlgorithm(
        (l$videoFileNamingAlgorithm as String),
      ),
      parallelTasks: (l$parallelTasks as int),
      previewAudio: (l$previewAudio as bool),
      previewSegments: (l$previewSegments as int),
      previewSegmentDuration: (l$previewSegmentDuration as num).toDouble(),
      previewExcludeStart: (l$previewExcludeStart as String),
      previewExcludeEnd: (l$previewExcludeEnd as String),
      previewPreset: fromJson$Enum$PreviewPreset((l$previewPreset as String)),
      transcodeHardwareAcceleration: (l$transcodeHardwareAcceleration as bool),
      maxTranscodeSize: l$maxTranscodeSize == null
          ? null
          : fromJson$Enum$StreamingResolutionEnum(
              (l$maxTranscodeSize as String),
            ),
      maxStreamingTranscodeSize: l$maxStreamingTranscodeSize == null
          ? null
          : fromJson$Enum$StreamingResolutionEnum(
              (l$maxStreamingTranscodeSize as String),
            ),
      transcodeInputArgs: (l$transcodeInputArgs as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      transcodeOutputArgs: (l$transcodeOutputArgs as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      liveTranscodeInputArgs: (l$liveTranscodeInputArgs as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      liveTranscodeOutputArgs: (l$liveTranscodeOutputArgs as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      drawFunscriptHeatmapRange: (l$drawFunscriptHeatmapRange as bool),
      writeImageThumbnails: (l$writeImageThumbnails as bool),
      createImageClipsFromVideos: (l$createImageClipsFromVideos as bool),
      maxSessionAge: (l$maxSessionAge as int),
      logFile: (l$logFile as String?),
      logOut: (l$logOut as bool),
      logLevel: (l$logLevel as String),
      logAccess: (l$logAccess as bool),
      logFileMaxSize: (l$logFileMaxSize as int),
      useCustomSpriteInterval: (l$useCustomSpriteInterval as bool),
      spriteInterval: (l$spriteInterval as num).toDouble(),
      minimumSprites: (l$minimumSprites as int),
      maximumSprites: (l$maximumSprites as int),
      spriteScreenshotSize: (l$spriteScreenshotSize as int),
      videoExtensions: (l$videoExtensions as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      imageExtensions: (l$imageExtensions as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      galleryExtensions: (l$galleryExtensions as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      createGalleriesFromFolders: (l$createGalleriesFromFolders as bool),
      galleryCoverRegex: (l$galleryCoverRegex as String),
      excludes: (l$excludes as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      imageExcludes: (l$imageExcludes as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      customPerformerImageLocation: (l$customPerformerImageLocation as String?),
      stashBoxes: (l$stashBoxes as List<dynamic>)
          .map(
            (e) =>
                Query$SettingsConfiguration$configuration$general$stashBoxes.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      pythonPath: (l$pythonPath as String),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$SettingsConfiguration$configuration$general$stashes> stashes;

  final String databasePath;

  final String backupDirectoryPath;

  final String deleteTrashPath;

  final String generatedPath;

  final String metadataPath;

  final String configFilePath;

  final String scrapersPath;

  final String pluginsPath;

  final String cachePath;

  final String blobsPath;

  final Enum$BlobsStorageType blobsStorage;

  final String ffmpegPath;

  final String ffprobePath;

  final bool calculateMD5;

  final Enum$HashAlgorithm videoFileNamingAlgorithm;

  final int parallelTasks;

  final bool previewAudio;

  final int previewSegments;

  final double previewSegmentDuration;

  final String previewExcludeStart;

  final String previewExcludeEnd;

  final Enum$PreviewPreset previewPreset;

  final bool transcodeHardwareAcceleration;

  final Enum$StreamingResolutionEnum? maxTranscodeSize;

  final Enum$StreamingResolutionEnum? maxStreamingTranscodeSize;

  final List<String> transcodeInputArgs;

  final List<String> transcodeOutputArgs;

  final List<String> liveTranscodeInputArgs;

  final List<String> liveTranscodeOutputArgs;

  final bool drawFunscriptHeatmapRange;

  final bool writeImageThumbnails;

  final bool createImageClipsFromVideos;

  final int maxSessionAge;

  final String? logFile;

  final bool logOut;

  final String logLevel;

  final bool logAccess;

  final int logFileMaxSize;

  final bool useCustomSpriteInterval;

  final double spriteInterval;

  final int minimumSprites;

  final int maximumSprites;

  final int spriteScreenshotSize;

  final List<String> videoExtensions;

  final List<String> imageExtensions;

  final List<String> galleryExtensions;

  final bool createGalleriesFromFolders;

  final String galleryCoverRegex;

  final List<String> excludes;

  final List<String> imageExcludes;

  final String? customPerformerImageLocation;

  final List<Query$SettingsConfiguration$configuration$general$stashBoxes>
  stashBoxes;

  final String pythonPath;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stashes = stashes;
    _resultData['stashes'] = l$stashes.map((e) => e.toJson()).toList();
    final l$databasePath = databasePath;
    _resultData['databasePath'] = l$databasePath;
    final l$backupDirectoryPath = backupDirectoryPath;
    _resultData['backupDirectoryPath'] = l$backupDirectoryPath;
    final l$deleteTrashPath = deleteTrashPath;
    _resultData['deleteTrashPath'] = l$deleteTrashPath;
    final l$generatedPath = generatedPath;
    _resultData['generatedPath'] = l$generatedPath;
    final l$metadataPath = metadataPath;
    _resultData['metadataPath'] = l$metadataPath;
    final l$configFilePath = configFilePath;
    _resultData['configFilePath'] = l$configFilePath;
    final l$scrapersPath = scrapersPath;
    _resultData['scrapersPath'] = l$scrapersPath;
    final l$pluginsPath = pluginsPath;
    _resultData['pluginsPath'] = l$pluginsPath;
    final l$cachePath = cachePath;
    _resultData['cachePath'] = l$cachePath;
    final l$blobsPath = blobsPath;
    _resultData['blobsPath'] = l$blobsPath;
    final l$blobsStorage = blobsStorage;
    _resultData['blobsStorage'] = toJson$Enum$BlobsStorageType(l$blobsStorage);
    final l$ffmpegPath = ffmpegPath;
    _resultData['ffmpegPath'] = l$ffmpegPath;
    final l$ffprobePath = ffprobePath;
    _resultData['ffprobePath'] = l$ffprobePath;
    final l$calculateMD5 = calculateMD5;
    _resultData['calculateMD5'] = l$calculateMD5;
    final l$videoFileNamingAlgorithm = videoFileNamingAlgorithm;
    _resultData['videoFileNamingAlgorithm'] = toJson$Enum$HashAlgorithm(
      l$videoFileNamingAlgorithm,
    );
    final l$parallelTasks = parallelTasks;
    _resultData['parallelTasks'] = l$parallelTasks;
    final l$previewAudio = previewAudio;
    _resultData['previewAudio'] = l$previewAudio;
    final l$previewSegments = previewSegments;
    _resultData['previewSegments'] = l$previewSegments;
    final l$previewSegmentDuration = previewSegmentDuration;
    _resultData['previewSegmentDuration'] = l$previewSegmentDuration;
    final l$previewExcludeStart = previewExcludeStart;
    _resultData['previewExcludeStart'] = l$previewExcludeStart;
    final l$previewExcludeEnd = previewExcludeEnd;
    _resultData['previewExcludeEnd'] = l$previewExcludeEnd;
    final l$previewPreset = previewPreset;
    _resultData['previewPreset'] = toJson$Enum$PreviewPreset(l$previewPreset);
    final l$transcodeHardwareAcceleration = transcodeHardwareAcceleration;
    _resultData['transcodeHardwareAcceleration'] =
        l$transcodeHardwareAcceleration;
    final l$maxTranscodeSize = maxTranscodeSize;
    _resultData['maxTranscodeSize'] = l$maxTranscodeSize == null
        ? null
        : toJson$Enum$StreamingResolutionEnum(l$maxTranscodeSize);
    final l$maxStreamingTranscodeSize = maxStreamingTranscodeSize;
    _resultData['maxStreamingTranscodeSize'] =
        l$maxStreamingTranscodeSize == null
        ? null
        : toJson$Enum$StreamingResolutionEnum(l$maxStreamingTranscodeSize);
    final l$transcodeInputArgs = transcodeInputArgs;
    _resultData['transcodeInputArgs'] = l$transcodeInputArgs
        .map((e) => e)
        .toList();
    final l$transcodeOutputArgs = transcodeOutputArgs;
    _resultData['transcodeOutputArgs'] = l$transcodeOutputArgs
        .map((e) => e)
        .toList();
    final l$liveTranscodeInputArgs = liveTranscodeInputArgs;
    _resultData['liveTranscodeInputArgs'] = l$liveTranscodeInputArgs
        .map((e) => e)
        .toList();
    final l$liveTranscodeOutputArgs = liveTranscodeOutputArgs;
    _resultData['liveTranscodeOutputArgs'] = l$liveTranscodeOutputArgs
        .map((e) => e)
        .toList();
    final l$drawFunscriptHeatmapRange = drawFunscriptHeatmapRange;
    _resultData['drawFunscriptHeatmapRange'] = l$drawFunscriptHeatmapRange;
    final l$writeImageThumbnails = writeImageThumbnails;
    _resultData['writeImageThumbnails'] = l$writeImageThumbnails;
    final l$createImageClipsFromVideos = createImageClipsFromVideos;
    _resultData['createImageClipsFromVideos'] = l$createImageClipsFromVideos;
    final l$maxSessionAge = maxSessionAge;
    _resultData['maxSessionAge'] = l$maxSessionAge;
    final l$logFile = logFile;
    _resultData['logFile'] = l$logFile;
    final l$logOut = logOut;
    _resultData['logOut'] = l$logOut;
    final l$logLevel = logLevel;
    _resultData['logLevel'] = l$logLevel;
    final l$logAccess = logAccess;
    _resultData['logAccess'] = l$logAccess;
    final l$logFileMaxSize = logFileMaxSize;
    _resultData['logFileMaxSize'] = l$logFileMaxSize;
    final l$useCustomSpriteInterval = useCustomSpriteInterval;
    _resultData['useCustomSpriteInterval'] = l$useCustomSpriteInterval;
    final l$spriteInterval = spriteInterval;
    _resultData['spriteInterval'] = l$spriteInterval;
    final l$minimumSprites = minimumSprites;
    _resultData['minimumSprites'] = l$minimumSprites;
    final l$maximumSprites = maximumSprites;
    _resultData['maximumSprites'] = l$maximumSprites;
    final l$spriteScreenshotSize = spriteScreenshotSize;
    _resultData['spriteScreenshotSize'] = l$spriteScreenshotSize;
    final l$videoExtensions = videoExtensions;
    _resultData['videoExtensions'] = l$videoExtensions.map((e) => e).toList();
    final l$imageExtensions = imageExtensions;
    _resultData['imageExtensions'] = l$imageExtensions.map((e) => e).toList();
    final l$galleryExtensions = galleryExtensions;
    _resultData['galleryExtensions'] = l$galleryExtensions
        .map((e) => e)
        .toList();
    final l$createGalleriesFromFolders = createGalleriesFromFolders;
    _resultData['createGalleriesFromFolders'] = l$createGalleriesFromFolders;
    final l$galleryCoverRegex = galleryCoverRegex;
    _resultData['galleryCoverRegex'] = l$galleryCoverRegex;
    final l$excludes = excludes;
    _resultData['excludes'] = l$excludes.map((e) => e).toList();
    final l$imageExcludes = imageExcludes;
    _resultData['imageExcludes'] = l$imageExcludes.map((e) => e).toList();
    final l$customPerformerImageLocation = customPerformerImageLocation;
    _resultData['customPerformerImageLocation'] =
        l$customPerformerImageLocation;
    final l$stashBoxes = stashBoxes;
    _resultData['stashBoxes'] = l$stashBoxes.map((e) => e.toJson()).toList();
    final l$pythonPath = pythonPath;
    _resultData['pythonPath'] = l$pythonPath;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stashes = stashes;
    final l$databasePath = databasePath;
    final l$backupDirectoryPath = backupDirectoryPath;
    final l$deleteTrashPath = deleteTrashPath;
    final l$generatedPath = generatedPath;
    final l$metadataPath = metadataPath;
    final l$configFilePath = configFilePath;
    final l$scrapersPath = scrapersPath;
    final l$pluginsPath = pluginsPath;
    final l$cachePath = cachePath;
    final l$blobsPath = blobsPath;
    final l$blobsStorage = blobsStorage;
    final l$ffmpegPath = ffmpegPath;
    final l$ffprobePath = ffprobePath;
    final l$calculateMD5 = calculateMD5;
    final l$videoFileNamingAlgorithm = videoFileNamingAlgorithm;
    final l$parallelTasks = parallelTasks;
    final l$previewAudio = previewAudio;
    final l$previewSegments = previewSegments;
    final l$previewSegmentDuration = previewSegmentDuration;
    final l$previewExcludeStart = previewExcludeStart;
    final l$previewExcludeEnd = previewExcludeEnd;
    final l$previewPreset = previewPreset;
    final l$transcodeHardwareAcceleration = transcodeHardwareAcceleration;
    final l$maxTranscodeSize = maxTranscodeSize;
    final l$maxStreamingTranscodeSize = maxStreamingTranscodeSize;
    final l$transcodeInputArgs = transcodeInputArgs;
    final l$transcodeOutputArgs = transcodeOutputArgs;
    final l$liveTranscodeInputArgs = liveTranscodeInputArgs;
    final l$liveTranscodeOutputArgs = liveTranscodeOutputArgs;
    final l$drawFunscriptHeatmapRange = drawFunscriptHeatmapRange;
    final l$writeImageThumbnails = writeImageThumbnails;
    final l$createImageClipsFromVideos = createImageClipsFromVideos;
    final l$maxSessionAge = maxSessionAge;
    final l$logFile = logFile;
    final l$logOut = logOut;
    final l$logLevel = logLevel;
    final l$logAccess = logAccess;
    final l$logFileMaxSize = logFileMaxSize;
    final l$useCustomSpriteInterval = useCustomSpriteInterval;
    final l$spriteInterval = spriteInterval;
    final l$minimumSprites = minimumSprites;
    final l$maximumSprites = maximumSprites;
    final l$spriteScreenshotSize = spriteScreenshotSize;
    final l$videoExtensions = videoExtensions;
    final l$imageExtensions = imageExtensions;
    final l$galleryExtensions = galleryExtensions;
    final l$createGalleriesFromFolders = createGalleriesFromFolders;
    final l$galleryCoverRegex = galleryCoverRegex;
    final l$excludes = excludes;
    final l$imageExcludes = imageExcludes;
    final l$customPerformerImageLocation = customPerformerImageLocation;
    final l$stashBoxes = stashBoxes;
    final l$pythonPath = pythonPath;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$stashes.map((v) => v)),
      l$databasePath,
      l$backupDirectoryPath,
      l$deleteTrashPath,
      l$generatedPath,
      l$metadataPath,
      l$configFilePath,
      l$scrapersPath,
      l$pluginsPath,
      l$cachePath,
      l$blobsPath,
      l$blobsStorage,
      l$ffmpegPath,
      l$ffprobePath,
      l$calculateMD5,
      l$videoFileNamingAlgorithm,
      l$parallelTasks,
      l$previewAudio,
      l$previewSegments,
      l$previewSegmentDuration,
      l$previewExcludeStart,
      l$previewExcludeEnd,
      l$previewPreset,
      l$transcodeHardwareAcceleration,
      l$maxTranscodeSize,
      l$maxStreamingTranscodeSize,
      Object.hashAll(l$transcodeInputArgs.map((v) => v)),
      Object.hashAll(l$transcodeOutputArgs.map((v) => v)),
      Object.hashAll(l$liveTranscodeInputArgs.map((v) => v)),
      Object.hashAll(l$liveTranscodeOutputArgs.map((v) => v)),
      l$drawFunscriptHeatmapRange,
      l$writeImageThumbnails,
      l$createImageClipsFromVideos,
      l$maxSessionAge,
      l$logFile,
      l$logOut,
      l$logLevel,
      l$logAccess,
      l$logFileMaxSize,
      l$useCustomSpriteInterval,
      l$spriteInterval,
      l$minimumSprites,
      l$maximumSprites,
      l$spriteScreenshotSize,
      Object.hashAll(l$videoExtensions.map((v) => v)),
      Object.hashAll(l$imageExtensions.map((v) => v)),
      Object.hashAll(l$galleryExtensions.map((v) => v)),
      l$createGalleriesFromFolders,
      l$galleryCoverRegex,
      Object.hashAll(l$excludes.map((v) => v)),
      Object.hashAll(l$imageExcludes.map((v) => v)),
      l$customPerformerImageLocation,
      Object.hashAll(l$stashBoxes.map((v) => v)),
      l$pythonPath,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$stashes = stashes;
    final lOther$stashes = other.stashes;
    if (l$stashes.length != lOther$stashes.length) {
      return false;
    }
    for (int i = 0; i < l$stashes.length; i++) {
      final l$stashes$entry = l$stashes[i];
      final lOther$stashes$entry = lOther$stashes[i];
      if (l$stashes$entry != lOther$stashes$entry) {
        return false;
      }
    }
    final l$databasePath = databasePath;
    final lOther$databasePath = other.databasePath;
    if (l$databasePath != lOther$databasePath) {
      return false;
    }
    final l$backupDirectoryPath = backupDirectoryPath;
    final lOther$backupDirectoryPath = other.backupDirectoryPath;
    if (l$backupDirectoryPath != lOther$backupDirectoryPath) {
      return false;
    }
    final l$deleteTrashPath = deleteTrashPath;
    final lOther$deleteTrashPath = other.deleteTrashPath;
    if (l$deleteTrashPath != lOther$deleteTrashPath) {
      return false;
    }
    final l$generatedPath = generatedPath;
    final lOther$generatedPath = other.generatedPath;
    if (l$generatedPath != lOther$generatedPath) {
      return false;
    }
    final l$metadataPath = metadataPath;
    final lOther$metadataPath = other.metadataPath;
    if (l$metadataPath != lOther$metadataPath) {
      return false;
    }
    final l$configFilePath = configFilePath;
    final lOther$configFilePath = other.configFilePath;
    if (l$configFilePath != lOther$configFilePath) {
      return false;
    }
    final l$scrapersPath = scrapersPath;
    final lOther$scrapersPath = other.scrapersPath;
    if (l$scrapersPath != lOther$scrapersPath) {
      return false;
    }
    final l$pluginsPath = pluginsPath;
    final lOther$pluginsPath = other.pluginsPath;
    if (l$pluginsPath != lOther$pluginsPath) {
      return false;
    }
    final l$cachePath = cachePath;
    final lOther$cachePath = other.cachePath;
    if (l$cachePath != lOther$cachePath) {
      return false;
    }
    final l$blobsPath = blobsPath;
    final lOther$blobsPath = other.blobsPath;
    if (l$blobsPath != lOther$blobsPath) {
      return false;
    }
    final l$blobsStorage = blobsStorage;
    final lOther$blobsStorage = other.blobsStorage;
    if (l$blobsStorage != lOther$blobsStorage) {
      return false;
    }
    final l$ffmpegPath = ffmpegPath;
    final lOther$ffmpegPath = other.ffmpegPath;
    if (l$ffmpegPath != lOther$ffmpegPath) {
      return false;
    }
    final l$ffprobePath = ffprobePath;
    final lOther$ffprobePath = other.ffprobePath;
    if (l$ffprobePath != lOther$ffprobePath) {
      return false;
    }
    final l$calculateMD5 = calculateMD5;
    final lOther$calculateMD5 = other.calculateMD5;
    if (l$calculateMD5 != lOther$calculateMD5) {
      return false;
    }
    final l$videoFileNamingAlgorithm = videoFileNamingAlgorithm;
    final lOther$videoFileNamingAlgorithm = other.videoFileNamingAlgorithm;
    if (l$videoFileNamingAlgorithm != lOther$videoFileNamingAlgorithm) {
      return false;
    }
    final l$parallelTasks = parallelTasks;
    final lOther$parallelTasks = other.parallelTasks;
    if (l$parallelTasks != lOther$parallelTasks) {
      return false;
    }
    final l$previewAudio = previewAudio;
    final lOther$previewAudio = other.previewAudio;
    if (l$previewAudio != lOther$previewAudio) {
      return false;
    }
    final l$previewSegments = previewSegments;
    final lOther$previewSegments = other.previewSegments;
    if (l$previewSegments != lOther$previewSegments) {
      return false;
    }
    final l$previewSegmentDuration = previewSegmentDuration;
    final lOther$previewSegmentDuration = other.previewSegmentDuration;
    if (l$previewSegmentDuration != lOther$previewSegmentDuration) {
      return false;
    }
    final l$previewExcludeStart = previewExcludeStart;
    final lOther$previewExcludeStart = other.previewExcludeStart;
    if (l$previewExcludeStart != lOther$previewExcludeStart) {
      return false;
    }
    final l$previewExcludeEnd = previewExcludeEnd;
    final lOther$previewExcludeEnd = other.previewExcludeEnd;
    if (l$previewExcludeEnd != lOther$previewExcludeEnd) {
      return false;
    }
    final l$previewPreset = previewPreset;
    final lOther$previewPreset = other.previewPreset;
    if (l$previewPreset != lOther$previewPreset) {
      return false;
    }
    final l$transcodeHardwareAcceleration = transcodeHardwareAcceleration;
    final lOther$transcodeHardwareAcceleration =
        other.transcodeHardwareAcceleration;
    if (l$transcodeHardwareAcceleration !=
        lOther$transcodeHardwareAcceleration) {
      return false;
    }
    final l$maxTranscodeSize = maxTranscodeSize;
    final lOther$maxTranscodeSize = other.maxTranscodeSize;
    if (l$maxTranscodeSize != lOther$maxTranscodeSize) {
      return false;
    }
    final l$maxStreamingTranscodeSize = maxStreamingTranscodeSize;
    final lOther$maxStreamingTranscodeSize = other.maxStreamingTranscodeSize;
    if (l$maxStreamingTranscodeSize != lOther$maxStreamingTranscodeSize) {
      return false;
    }
    final l$transcodeInputArgs = transcodeInputArgs;
    final lOther$transcodeInputArgs = other.transcodeInputArgs;
    if (l$transcodeInputArgs.length != lOther$transcodeInputArgs.length) {
      return false;
    }
    for (int i = 0; i < l$transcodeInputArgs.length; i++) {
      final l$transcodeInputArgs$entry = l$transcodeInputArgs[i];
      final lOther$transcodeInputArgs$entry = lOther$transcodeInputArgs[i];
      if (l$transcodeInputArgs$entry != lOther$transcodeInputArgs$entry) {
        return false;
      }
    }
    final l$transcodeOutputArgs = transcodeOutputArgs;
    final lOther$transcodeOutputArgs = other.transcodeOutputArgs;
    if (l$transcodeOutputArgs.length != lOther$transcodeOutputArgs.length) {
      return false;
    }
    for (int i = 0; i < l$transcodeOutputArgs.length; i++) {
      final l$transcodeOutputArgs$entry = l$transcodeOutputArgs[i];
      final lOther$transcodeOutputArgs$entry = lOther$transcodeOutputArgs[i];
      if (l$transcodeOutputArgs$entry != lOther$transcodeOutputArgs$entry) {
        return false;
      }
    }
    final l$liveTranscodeInputArgs = liveTranscodeInputArgs;
    final lOther$liveTranscodeInputArgs = other.liveTranscodeInputArgs;
    if (l$liveTranscodeInputArgs.length !=
        lOther$liveTranscodeInputArgs.length) {
      return false;
    }
    for (int i = 0; i < l$liveTranscodeInputArgs.length; i++) {
      final l$liveTranscodeInputArgs$entry = l$liveTranscodeInputArgs[i];
      final lOther$liveTranscodeInputArgs$entry =
          lOther$liveTranscodeInputArgs[i];
      if (l$liveTranscodeInputArgs$entry !=
          lOther$liveTranscodeInputArgs$entry) {
        return false;
      }
    }
    final l$liveTranscodeOutputArgs = liveTranscodeOutputArgs;
    final lOther$liveTranscodeOutputArgs = other.liveTranscodeOutputArgs;
    if (l$liveTranscodeOutputArgs.length !=
        lOther$liveTranscodeOutputArgs.length) {
      return false;
    }
    for (int i = 0; i < l$liveTranscodeOutputArgs.length; i++) {
      final l$liveTranscodeOutputArgs$entry = l$liveTranscodeOutputArgs[i];
      final lOther$liveTranscodeOutputArgs$entry =
          lOther$liveTranscodeOutputArgs[i];
      if (l$liveTranscodeOutputArgs$entry !=
          lOther$liveTranscodeOutputArgs$entry) {
        return false;
      }
    }
    final l$drawFunscriptHeatmapRange = drawFunscriptHeatmapRange;
    final lOther$drawFunscriptHeatmapRange = other.drawFunscriptHeatmapRange;
    if (l$drawFunscriptHeatmapRange != lOther$drawFunscriptHeatmapRange) {
      return false;
    }
    final l$writeImageThumbnails = writeImageThumbnails;
    final lOther$writeImageThumbnails = other.writeImageThumbnails;
    if (l$writeImageThumbnails != lOther$writeImageThumbnails) {
      return false;
    }
    final l$createImageClipsFromVideos = createImageClipsFromVideos;
    final lOther$createImageClipsFromVideos = other.createImageClipsFromVideos;
    if (l$createImageClipsFromVideos != lOther$createImageClipsFromVideos) {
      return false;
    }
    final l$maxSessionAge = maxSessionAge;
    final lOther$maxSessionAge = other.maxSessionAge;
    if (l$maxSessionAge != lOther$maxSessionAge) {
      return false;
    }
    final l$logFile = logFile;
    final lOther$logFile = other.logFile;
    if (l$logFile != lOther$logFile) {
      return false;
    }
    final l$logOut = logOut;
    final lOther$logOut = other.logOut;
    if (l$logOut != lOther$logOut) {
      return false;
    }
    final l$logLevel = logLevel;
    final lOther$logLevel = other.logLevel;
    if (l$logLevel != lOther$logLevel) {
      return false;
    }
    final l$logAccess = logAccess;
    final lOther$logAccess = other.logAccess;
    if (l$logAccess != lOther$logAccess) {
      return false;
    }
    final l$logFileMaxSize = logFileMaxSize;
    final lOther$logFileMaxSize = other.logFileMaxSize;
    if (l$logFileMaxSize != lOther$logFileMaxSize) {
      return false;
    }
    final l$useCustomSpriteInterval = useCustomSpriteInterval;
    final lOther$useCustomSpriteInterval = other.useCustomSpriteInterval;
    if (l$useCustomSpriteInterval != lOther$useCustomSpriteInterval) {
      return false;
    }
    final l$spriteInterval = spriteInterval;
    final lOther$spriteInterval = other.spriteInterval;
    if (l$spriteInterval != lOther$spriteInterval) {
      return false;
    }
    final l$minimumSprites = minimumSprites;
    final lOther$minimumSprites = other.minimumSprites;
    if (l$minimumSprites != lOther$minimumSprites) {
      return false;
    }
    final l$maximumSprites = maximumSprites;
    final lOther$maximumSprites = other.maximumSprites;
    if (l$maximumSprites != lOther$maximumSprites) {
      return false;
    }
    final l$spriteScreenshotSize = spriteScreenshotSize;
    final lOther$spriteScreenshotSize = other.spriteScreenshotSize;
    if (l$spriteScreenshotSize != lOther$spriteScreenshotSize) {
      return false;
    }
    final l$videoExtensions = videoExtensions;
    final lOther$videoExtensions = other.videoExtensions;
    if (l$videoExtensions.length != lOther$videoExtensions.length) {
      return false;
    }
    for (int i = 0; i < l$videoExtensions.length; i++) {
      final l$videoExtensions$entry = l$videoExtensions[i];
      final lOther$videoExtensions$entry = lOther$videoExtensions[i];
      if (l$videoExtensions$entry != lOther$videoExtensions$entry) {
        return false;
      }
    }
    final l$imageExtensions = imageExtensions;
    final lOther$imageExtensions = other.imageExtensions;
    if (l$imageExtensions.length != lOther$imageExtensions.length) {
      return false;
    }
    for (int i = 0; i < l$imageExtensions.length; i++) {
      final l$imageExtensions$entry = l$imageExtensions[i];
      final lOther$imageExtensions$entry = lOther$imageExtensions[i];
      if (l$imageExtensions$entry != lOther$imageExtensions$entry) {
        return false;
      }
    }
    final l$galleryExtensions = galleryExtensions;
    final lOther$galleryExtensions = other.galleryExtensions;
    if (l$galleryExtensions.length != lOther$galleryExtensions.length) {
      return false;
    }
    for (int i = 0; i < l$galleryExtensions.length; i++) {
      final l$galleryExtensions$entry = l$galleryExtensions[i];
      final lOther$galleryExtensions$entry = lOther$galleryExtensions[i];
      if (l$galleryExtensions$entry != lOther$galleryExtensions$entry) {
        return false;
      }
    }
    final l$createGalleriesFromFolders = createGalleriesFromFolders;
    final lOther$createGalleriesFromFolders = other.createGalleriesFromFolders;
    if (l$createGalleriesFromFolders != lOther$createGalleriesFromFolders) {
      return false;
    }
    final l$galleryCoverRegex = galleryCoverRegex;
    final lOther$galleryCoverRegex = other.galleryCoverRegex;
    if (l$galleryCoverRegex != lOther$galleryCoverRegex) {
      return false;
    }
    final l$excludes = excludes;
    final lOther$excludes = other.excludes;
    if (l$excludes.length != lOther$excludes.length) {
      return false;
    }
    for (int i = 0; i < l$excludes.length; i++) {
      final l$excludes$entry = l$excludes[i];
      final lOther$excludes$entry = lOther$excludes[i];
      if (l$excludes$entry != lOther$excludes$entry) {
        return false;
      }
    }
    final l$imageExcludes = imageExcludes;
    final lOther$imageExcludes = other.imageExcludes;
    if (l$imageExcludes.length != lOther$imageExcludes.length) {
      return false;
    }
    for (int i = 0; i < l$imageExcludes.length; i++) {
      final l$imageExcludes$entry = l$imageExcludes[i];
      final lOther$imageExcludes$entry = lOther$imageExcludes[i];
      if (l$imageExcludes$entry != lOther$imageExcludes$entry) {
        return false;
      }
    }
    final l$customPerformerImageLocation = customPerformerImageLocation;
    final lOther$customPerformerImageLocation =
        other.customPerformerImageLocation;
    if (l$customPerformerImageLocation != lOther$customPerformerImageLocation) {
      return false;
    }
    final l$stashBoxes = stashBoxes;
    final lOther$stashBoxes = other.stashBoxes;
    if (l$stashBoxes.length != lOther$stashBoxes.length) {
      return false;
    }
    for (int i = 0; i < l$stashBoxes.length; i++) {
      final l$stashBoxes$entry = l$stashBoxes[i];
      final lOther$stashBoxes$entry = lOther$stashBoxes[i];
      if (l$stashBoxes$entry != lOther$stashBoxes$entry) {
        return false;
      }
    }
    final l$pythonPath = pythonPath;
    final lOther$pythonPath = other.pythonPath;
    if (l$pythonPath != lOther$pythonPath) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$general
    on Query$SettingsConfiguration$configuration$general {
  CopyWith$Query$SettingsConfiguration$configuration$general<
    Query$SettingsConfiguration$configuration$general
  >
  get copyWith => CopyWith$Query$SettingsConfiguration$configuration$general(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$general<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$general(
    Query$SettingsConfiguration$configuration$general instance,
    TRes Function(Query$SettingsConfiguration$configuration$general) then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$general;

  factory CopyWith$Query$SettingsConfiguration$configuration$general.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general;

  TRes call({
    List<Query$SettingsConfiguration$configuration$general$stashes>? stashes,
    String? databasePath,
    String? backupDirectoryPath,
    String? deleteTrashPath,
    String? generatedPath,
    String? metadataPath,
    String? configFilePath,
    String? scrapersPath,
    String? pluginsPath,
    String? cachePath,
    String? blobsPath,
    Enum$BlobsStorageType? blobsStorage,
    String? ffmpegPath,
    String? ffprobePath,
    bool? calculateMD5,
    Enum$HashAlgorithm? videoFileNamingAlgorithm,
    int? parallelTasks,
    bool? previewAudio,
    int? previewSegments,
    double? previewSegmentDuration,
    String? previewExcludeStart,
    String? previewExcludeEnd,
    Enum$PreviewPreset? previewPreset,
    bool? transcodeHardwareAcceleration,
    Enum$StreamingResolutionEnum? maxTranscodeSize,
    Enum$StreamingResolutionEnum? maxStreamingTranscodeSize,
    List<String>? transcodeInputArgs,
    List<String>? transcodeOutputArgs,
    List<String>? liveTranscodeInputArgs,
    List<String>? liveTranscodeOutputArgs,
    bool? drawFunscriptHeatmapRange,
    bool? writeImageThumbnails,
    bool? createImageClipsFromVideos,
    int? maxSessionAge,
    String? logFile,
    bool? logOut,
    String? logLevel,
    bool? logAccess,
    int? logFileMaxSize,
    bool? useCustomSpriteInterval,
    double? spriteInterval,
    int? minimumSprites,
    int? maximumSprites,
    int? spriteScreenshotSize,
    List<String>? videoExtensions,
    List<String>? imageExtensions,
    List<String>? galleryExtensions,
    bool? createGalleriesFromFolders,
    String? galleryCoverRegex,
    List<String>? excludes,
    List<String>? imageExcludes,
    String? customPerformerImageLocation,
    List<Query$SettingsConfiguration$configuration$general$stashBoxes>?
    stashBoxes,
    String? pythonPath,
    String? $__typename,
  });
  TRes stashes(
    Iterable<Query$SettingsConfiguration$configuration$general$stashes>
    Function(
      Iterable<
        CopyWith$Query$SettingsConfiguration$configuration$general$stashes<
          Query$SettingsConfiguration$configuration$general$stashes
        >
      >,
    )
    _fn,
  );
  TRes stashBoxes(
    Iterable<Query$SettingsConfiguration$configuration$general$stashBoxes>
    Function(
      Iterable<
        CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes<
          Query$SettingsConfiguration$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$general<TRes>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$general<TRes> {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$general(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$general _instance;

  final TRes Function(Query$SettingsConfiguration$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stashes = _undefined,
    Object? databasePath = _undefined,
    Object? backupDirectoryPath = _undefined,
    Object? deleteTrashPath = _undefined,
    Object? generatedPath = _undefined,
    Object? metadataPath = _undefined,
    Object? configFilePath = _undefined,
    Object? scrapersPath = _undefined,
    Object? pluginsPath = _undefined,
    Object? cachePath = _undefined,
    Object? blobsPath = _undefined,
    Object? blobsStorage = _undefined,
    Object? ffmpegPath = _undefined,
    Object? ffprobePath = _undefined,
    Object? calculateMD5 = _undefined,
    Object? videoFileNamingAlgorithm = _undefined,
    Object? parallelTasks = _undefined,
    Object? previewAudio = _undefined,
    Object? previewSegments = _undefined,
    Object? previewSegmentDuration = _undefined,
    Object? previewExcludeStart = _undefined,
    Object? previewExcludeEnd = _undefined,
    Object? previewPreset = _undefined,
    Object? transcodeHardwareAcceleration = _undefined,
    Object? maxTranscodeSize = _undefined,
    Object? maxStreamingTranscodeSize = _undefined,
    Object? transcodeInputArgs = _undefined,
    Object? transcodeOutputArgs = _undefined,
    Object? liveTranscodeInputArgs = _undefined,
    Object? liveTranscodeOutputArgs = _undefined,
    Object? drawFunscriptHeatmapRange = _undefined,
    Object? writeImageThumbnails = _undefined,
    Object? createImageClipsFromVideos = _undefined,
    Object? maxSessionAge = _undefined,
    Object? logFile = _undefined,
    Object? logOut = _undefined,
    Object? logLevel = _undefined,
    Object? logAccess = _undefined,
    Object? logFileMaxSize = _undefined,
    Object? useCustomSpriteInterval = _undefined,
    Object? spriteInterval = _undefined,
    Object? minimumSprites = _undefined,
    Object? maximumSprites = _undefined,
    Object? spriteScreenshotSize = _undefined,
    Object? videoExtensions = _undefined,
    Object? imageExtensions = _undefined,
    Object? galleryExtensions = _undefined,
    Object? createGalleriesFromFolders = _undefined,
    Object? galleryCoverRegex = _undefined,
    Object? excludes = _undefined,
    Object? imageExcludes = _undefined,
    Object? customPerformerImageLocation = _undefined,
    Object? stashBoxes = _undefined,
    Object? pythonPath = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$general(
      stashes: stashes == _undefined || stashes == null
          ? _instance.stashes
          : (stashes
                as List<
                  Query$SettingsConfiguration$configuration$general$stashes
                >),
      databasePath: databasePath == _undefined || databasePath == null
          ? _instance.databasePath
          : (databasePath as String),
      backupDirectoryPath:
          backupDirectoryPath == _undefined || backupDirectoryPath == null
          ? _instance.backupDirectoryPath
          : (backupDirectoryPath as String),
      deleteTrashPath: deleteTrashPath == _undefined || deleteTrashPath == null
          ? _instance.deleteTrashPath
          : (deleteTrashPath as String),
      generatedPath: generatedPath == _undefined || generatedPath == null
          ? _instance.generatedPath
          : (generatedPath as String),
      metadataPath: metadataPath == _undefined || metadataPath == null
          ? _instance.metadataPath
          : (metadataPath as String),
      configFilePath: configFilePath == _undefined || configFilePath == null
          ? _instance.configFilePath
          : (configFilePath as String),
      scrapersPath: scrapersPath == _undefined || scrapersPath == null
          ? _instance.scrapersPath
          : (scrapersPath as String),
      pluginsPath: pluginsPath == _undefined || pluginsPath == null
          ? _instance.pluginsPath
          : (pluginsPath as String),
      cachePath: cachePath == _undefined || cachePath == null
          ? _instance.cachePath
          : (cachePath as String),
      blobsPath: blobsPath == _undefined || blobsPath == null
          ? _instance.blobsPath
          : (blobsPath as String),
      blobsStorage: blobsStorage == _undefined || blobsStorage == null
          ? _instance.blobsStorage
          : (blobsStorage as Enum$BlobsStorageType),
      ffmpegPath: ffmpegPath == _undefined || ffmpegPath == null
          ? _instance.ffmpegPath
          : (ffmpegPath as String),
      ffprobePath: ffprobePath == _undefined || ffprobePath == null
          ? _instance.ffprobePath
          : (ffprobePath as String),
      calculateMD5: calculateMD5 == _undefined || calculateMD5 == null
          ? _instance.calculateMD5
          : (calculateMD5 as bool),
      videoFileNamingAlgorithm:
          videoFileNamingAlgorithm == _undefined ||
              videoFileNamingAlgorithm == null
          ? _instance.videoFileNamingAlgorithm
          : (videoFileNamingAlgorithm as Enum$HashAlgorithm),
      parallelTasks: parallelTasks == _undefined || parallelTasks == null
          ? _instance.parallelTasks
          : (parallelTasks as int),
      previewAudio: previewAudio == _undefined || previewAudio == null
          ? _instance.previewAudio
          : (previewAudio as bool),
      previewSegments: previewSegments == _undefined || previewSegments == null
          ? _instance.previewSegments
          : (previewSegments as int),
      previewSegmentDuration:
          previewSegmentDuration == _undefined || previewSegmentDuration == null
          ? _instance.previewSegmentDuration
          : (previewSegmentDuration as double),
      previewExcludeStart:
          previewExcludeStart == _undefined || previewExcludeStart == null
          ? _instance.previewExcludeStart
          : (previewExcludeStart as String),
      previewExcludeEnd:
          previewExcludeEnd == _undefined || previewExcludeEnd == null
          ? _instance.previewExcludeEnd
          : (previewExcludeEnd as String),
      previewPreset: previewPreset == _undefined || previewPreset == null
          ? _instance.previewPreset
          : (previewPreset as Enum$PreviewPreset),
      transcodeHardwareAcceleration:
          transcodeHardwareAcceleration == _undefined ||
              transcodeHardwareAcceleration == null
          ? _instance.transcodeHardwareAcceleration
          : (transcodeHardwareAcceleration as bool),
      maxTranscodeSize: maxTranscodeSize == _undefined
          ? _instance.maxTranscodeSize
          : (maxTranscodeSize as Enum$StreamingResolutionEnum?),
      maxStreamingTranscodeSize: maxStreamingTranscodeSize == _undefined
          ? _instance.maxStreamingTranscodeSize
          : (maxStreamingTranscodeSize as Enum$StreamingResolutionEnum?),
      transcodeInputArgs:
          transcodeInputArgs == _undefined || transcodeInputArgs == null
          ? _instance.transcodeInputArgs
          : (transcodeInputArgs as List<String>),
      transcodeOutputArgs:
          transcodeOutputArgs == _undefined || transcodeOutputArgs == null
          ? _instance.transcodeOutputArgs
          : (transcodeOutputArgs as List<String>),
      liveTranscodeInputArgs:
          liveTranscodeInputArgs == _undefined || liveTranscodeInputArgs == null
          ? _instance.liveTranscodeInputArgs
          : (liveTranscodeInputArgs as List<String>),
      liveTranscodeOutputArgs:
          liveTranscodeOutputArgs == _undefined ||
              liveTranscodeOutputArgs == null
          ? _instance.liveTranscodeOutputArgs
          : (liveTranscodeOutputArgs as List<String>),
      drawFunscriptHeatmapRange:
          drawFunscriptHeatmapRange == _undefined ||
              drawFunscriptHeatmapRange == null
          ? _instance.drawFunscriptHeatmapRange
          : (drawFunscriptHeatmapRange as bool),
      writeImageThumbnails:
          writeImageThumbnails == _undefined || writeImageThumbnails == null
          ? _instance.writeImageThumbnails
          : (writeImageThumbnails as bool),
      createImageClipsFromVideos:
          createImageClipsFromVideos == _undefined ||
              createImageClipsFromVideos == null
          ? _instance.createImageClipsFromVideos
          : (createImageClipsFromVideos as bool),
      maxSessionAge: maxSessionAge == _undefined || maxSessionAge == null
          ? _instance.maxSessionAge
          : (maxSessionAge as int),
      logFile: logFile == _undefined ? _instance.logFile : (logFile as String?),
      logOut: logOut == _undefined || logOut == null
          ? _instance.logOut
          : (logOut as bool),
      logLevel: logLevel == _undefined || logLevel == null
          ? _instance.logLevel
          : (logLevel as String),
      logAccess: logAccess == _undefined || logAccess == null
          ? _instance.logAccess
          : (logAccess as bool),
      logFileMaxSize: logFileMaxSize == _undefined || logFileMaxSize == null
          ? _instance.logFileMaxSize
          : (logFileMaxSize as int),
      useCustomSpriteInterval:
          useCustomSpriteInterval == _undefined ||
              useCustomSpriteInterval == null
          ? _instance.useCustomSpriteInterval
          : (useCustomSpriteInterval as bool),
      spriteInterval: spriteInterval == _undefined || spriteInterval == null
          ? _instance.spriteInterval
          : (spriteInterval as double),
      minimumSprites: minimumSprites == _undefined || minimumSprites == null
          ? _instance.minimumSprites
          : (minimumSprites as int),
      maximumSprites: maximumSprites == _undefined || maximumSprites == null
          ? _instance.maximumSprites
          : (maximumSprites as int),
      spriteScreenshotSize:
          spriteScreenshotSize == _undefined || spriteScreenshotSize == null
          ? _instance.spriteScreenshotSize
          : (spriteScreenshotSize as int),
      videoExtensions: videoExtensions == _undefined || videoExtensions == null
          ? _instance.videoExtensions
          : (videoExtensions as List<String>),
      imageExtensions: imageExtensions == _undefined || imageExtensions == null
          ? _instance.imageExtensions
          : (imageExtensions as List<String>),
      galleryExtensions:
          galleryExtensions == _undefined || galleryExtensions == null
          ? _instance.galleryExtensions
          : (galleryExtensions as List<String>),
      createGalleriesFromFolders:
          createGalleriesFromFolders == _undefined ||
              createGalleriesFromFolders == null
          ? _instance.createGalleriesFromFolders
          : (createGalleriesFromFolders as bool),
      galleryCoverRegex:
          galleryCoverRegex == _undefined || galleryCoverRegex == null
          ? _instance.galleryCoverRegex
          : (galleryCoverRegex as String),
      excludes: excludes == _undefined || excludes == null
          ? _instance.excludes
          : (excludes as List<String>),
      imageExcludes: imageExcludes == _undefined || imageExcludes == null
          ? _instance.imageExcludes
          : (imageExcludes as List<String>),
      customPerformerImageLocation: customPerformerImageLocation == _undefined
          ? _instance.customPerformerImageLocation
          : (customPerformerImageLocation as String?),
      stashBoxes: stashBoxes == _undefined || stashBoxes == null
          ? _instance.stashBoxes
          : (stashBoxes
                as List<
                  Query$SettingsConfiguration$configuration$general$stashBoxes
                >),
      pythonPath: pythonPath == _undefined || pythonPath == null
          ? _instance.pythonPath
          : (pythonPath as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes stashes(
    Iterable<Query$SettingsConfiguration$configuration$general$stashes>
    Function(
      Iterable<
        CopyWith$Query$SettingsConfiguration$configuration$general$stashes<
          Query$SettingsConfiguration$configuration$general$stashes
        >
      >,
    )
    _fn,
  ) => call(
    stashes: _fn(
      _instance.stashes.map(
        (e) =>
            CopyWith$Query$SettingsConfiguration$configuration$general$stashes(
              e,
              (i) => i,
            ),
      ),
    ).toList(),
  );

  TRes stashBoxes(
    Iterable<Query$SettingsConfiguration$configuration$general$stashBoxes>
    Function(
      Iterable<
        CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes<
          Query$SettingsConfiguration$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  ) => call(
    stashBoxes: _fn(
      _instance.stashBoxes.map(
        (e) =>
            CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes(
              e,
              (i) => i,
            ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general<TRes>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$general<TRes> {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general(
    this._res,
  );

  TRes _res;

  call({
    List<Query$SettingsConfiguration$configuration$general$stashes>? stashes,
    String? databasePath,
    String? backupDirectoryPath,
    String? deleteTrashPath,
    String? generatedPath,
    String? metadataPath,
    String? configFilePath,
    String? scrapersPath,
    String? pluginsPath,
    String? cachePath,
    String? blobsPath,
    Enum$BlobsStorageType? blobsStorage,
    String? ffmpegPath,
    String? ffprobePath,
    bool? calculateMD5,
    Enum$HashAlgorithm? videoFileNamingAlgorithm,
    int? parallelTasks,
    bool? previewAudio,
    int? previewSegments,
    double? previewSegmentDuration,
    String? previewExcludeStart,
    String? previewExcludeEnd,
    Enum$PreviewPreset? previewPreset,
    bool? transcodeHardwareAcceleration,
    Enum$StreamingResolutionEnum? maxTranscodeSize,
    Enum$StreamingResolutionEnum? maxStreamingTranscodeSize,
    List<String>? transcodeInputArgs,
    List<String>? transcodeOutputArgs,
    List<String>? liveTranscodeInputArgs,
    List<String>? liveTranscodeOutputArgs,
    bool? drawFunscriptHeatmapRange,
    bool? writeImageThumbnails,
    bool? createImageClipsFromVideos,
    int? maxSessionAge,
    String? logFile,
    bool? logOut,
    String? logLevel,
    bool? logAccess,
    int? logFileMaxSize,
    bool? useCustomSpriteInterval,
    double? spriteInterval,
    int? minimumSprites,
    int? maximumSprites,
    int? spriteScreenshotSize,
    List<String>? videoExtensions,
    List<String>? imageExtensions,
    List<String>? galleryExtensions,
    bool? createGalleriesFromFolders,
    String? galleryCoverRegex,
    List<String>? excludes,
    List<String>? imageExcludes,
    String? customPerformerImageLocation,
    List<Query$SettingsConfiguration$configuration$general$stashBoxes>?
    stashBoxes,
    String? pythonPath,
    String? $__typename,
  }) => _res;

  stashes(_fn) => _res;

  stashBoxes(_fn) => _res;
}

class Query$SettingsConfiguration$configuration$general$stashes {
  Query$SettingsConfiguration$configuration$general$stashes({
    required this.path,
    required this.excludeVideo,
    required this.excludeImage,
    this.$__typename = 'StashConfig',
  });

  factory Query$SettingsConfiguration$configuration$general$stashes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$excludeVideo = json['excludeVideo'];
    final l$excludeImage = json['excludeImage'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$general$stashes(
      path: (l$path as String),
      excludeVideo: (l$excludeVideo as bool),
      excludeImage: (l$excludeImage as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final bool excludeVideo;

  final bool excludeImage;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$excludeVideo = excludeVideo;
    _resultData['excludeVideo'] = l$excludeVideo;
    final l$excludeImage = excludeImage;
    _resultData['excludeImage'] = l$excludeImage;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$excludeVideo = excludeVideo;
    final l$excludeImage = excludeImage;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$path,
      l$excludeVideo,
      l$excludeImage,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration$configuration$general$stashes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
      return false;
    }
    final l$excludeVideo = excludeVideo;
    final lOther$excludeVideo = other.excludeVideo;
    if (l$excludeVideo != lOther$excludeVideo) {
      return false;
    }
    final l$excludeImage = excludeImage;
    final lOther$excludeImage = other.excludeImage;
    if (l$excludeImage != lOther$excludeImage) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$general$stashes
    on Query$SettingsConfiguration$configuration$general$stashes {
  CopyWith$Query$SettingsConfiguration$configuration$general$stashes<
    Query$SettingsConfiguration$configuration$general$stashes
  >
  get copyWith =>
      CopyWith$Query$SettingsConfiguration$configuration$general$stashes(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$general$stashes<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$general$stashes(
    Query$SettingsConfiguration$configuration$general$stashes instance,
    TRes Function(Query$SettingsConfiguration$configuration$general$stashes)
    then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$general$stashes;

  factory CopyWith$Query$SettingsConfiguration$configuration$general$stashes.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general$stashes;

  TRes call({
    String? path,
    bool? excludeVideo,
    bool? excludeImage,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$general$stashes<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$general$stashes<
          TRes
        > {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$general$stashes(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$general$stashes _instance;

  final TRes Function(Query$SettingsConfiguration$configuration$general$stashes)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? path = _undefined,
    Object? excludeVideo = _undefined,
    Object? excludeImage = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$general$stashes(
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      excludeVideo: excludeVideo == _undefined || excludeVideo == null
          ? _instance.excludeVideo
          : (excludeVideo as bool),
      excludeImage: excludeImage == _undefined || excludeImage == null
          ? _instance.excludeImage
          : (excludeImage as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general$stashes<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$general$stashes<
          TRes
        > {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general$stashes(
    this._res,
  );

  TRes _res;

  call({
    String? path,
    bool? excludeVideo,
    bool? excludeImage,
    String? $__typename,
  }) => _res;
}

class Query$SettingsConfiguration$configuration$general$stashBoxes {
  Query$SettingsConfiguration$configuration$general$stashBoxes({
    required this.endpoint,
    required this.name,
    required this.max_requests_per_minute,
    this.$__typename = 'StashBox',
  });

  factory Query$SettingsConfiguration$configuration$general$stashBoxes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$endpoint = json['endpoint'];
    final l$name = json['name'];
    final l$max_requests_per_minute = json['max_requests_per_minute'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$general$stashBoxes(
      endpoint: (l$endpoint as String),
      name: (l$name as String),
      max_requests_per_minute: (l$max_requests_per_minute as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String endpoint;

  final String name;

  final int max_requests_per_minute;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$endpoint = endpoint;
    _resultData['endpoint'] = l$endpoint;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$max_requests_per_minute = max_requests_per_minute;
    _resultData['max_requests_per_minute'] = l$max_requests_per_minute;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$endpoint = endpoint;
    final l$name = name;
    final l$max_requests_per_minute = max_requests_per_minute;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$endpoint,
      l$name,
      l$max_requests_per_minute,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Query$SettingsConfiguration$configuration$general$stashBoxes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$endpoint = endpoint;
    final lOther$endpoint = other.endpoint;
    if (l$endpoint != lOther$endpoint) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$max_requests_per_minute = max_requests_per_minute;
    final lOther$max_requests_per_minute = other.max_requests_per_minute;
    if (l$max_requests_per_minute != lOther$max_requests_per_minute) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$general$stashBoxes
    on Query$SettingsConfiguration$configuration$general$stashBoxes {
  CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes<
    Query$SettingsConfiguration$configuration$general$stashBoxes
  >
  get copyWith =>
      CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes(
    Query$SettingsConfiguration$configuration$general$stashBoxes instance,
    TRes Function(Query$SettingsConfiguration$configuration$general$stashBoxes)
    then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$general$stashBoxes;

  factory CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general$stashBoxes;

  TRes call({
    String? endpoint,
    String? name,
    int? max_requests_per_minute,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$general$stashBoxes<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes<
          TRes
        > {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$general$stashBoxes(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$general$stashBoxes _instance;

  final TRes Function(
    Query$SettingsConfiguration$configuration$general$stashBoxes,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? endpoint = _undefined,
    Object? name = _undefined,
    Object? max_requests_per_minute = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$general$stashBoxes(
      endpoint: endpoint == _undefined || endpoint == null
          ? _instance.endpoint
          : (endpoint as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      max_requests_per_minute:
          max_requests_per_minute == _undefined ||
              max_requests_per_minute == null
          ? _instance.max_requests_per_minute
          : (max_requests_per_minute as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general$stashBoxes<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$general$stashBoxes<
          TRes
        > {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$general$stashBoxes(
    this._res,
  );

  TRes _res;

  call({
    String? endpoint,
    String? name,
    int? max_requests_per_minute,
    String? $__typename,
  }) => _res;
}

class Query$SettingsConfiguration$configuration$interface {
  Query$SettingsConfiguration$configuration$interface({
    required this.sfwContentMode,
    this.menuItems,
    this.soundOnPreview,
    this.wallShowTitle,
    this.wallPlayback,
    this.showScrubber,
    this.maximumLoopDuration,
    this.autostartVideo,
    this.autostartVideoOnPlaySelected,
    this.continuePlaylistDefault,
    this.showStudioAsText,
    this.css,
    this.cssEnabled,
    this.javascript,
    this.javascriptEnabled,
    this.customLocales,
    this.customLocalesEnabled,
    this.language,
    required this.imageLightbox,
    required this.disableDropdownCreate,
    this.funscriptOffset,
    this.useStashHostedFunscript,
    this.$__typename = 'ConfigInterfaceResult',
  });

  factory Query$SettingsConfiguration$configuration$interface.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$sfwContentMode = json['sfwContentMode'];
    final l$menuItems = json['menuItems'];
    final l$soundOnPreview = json['soundOnPreview'];
    final l$wallShowTitle = json['wallShowTitle'];
    final l$wallPlayback = json['wallPlayback'];
    final l$showScrubber = json['showScrubber'];
    final l$maximumLoopDuration = json['maximumLoopDuration'];
    final l$autostartVideo = json['autostartVideo'];
    final l$autostartVideoOnPlaySelected = json['autostartVideoOnPlaySelected'];
    final l$continuePlaylistDefault = json['continuePlaylistDefault'];
    final l$showStudioAsText = json['showStudioAsText'];
    final l$css = json['css'];
    final l$cssEnabled = json['cssEnabled'];
    final l$javascript = json['javascript'];
    final l$javascriptEnabled = json['javascriptEnabled'];
    final l$customLocales = json['customLocales'];
    final l$customLocalesEnabled = json['customLocalesEnabled'];
    final l$language = json['language'];
    final l$imageLightbox = json['imageLightbox'];
    final l$disableDropdownCreate = json['disableDropdownCreate'];
    final l$funscriptOffset = json['funscriptOffset'];
    final l$useStashHostedFunscript = json['useStashHostedFunscript'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$interface(
      sfwContentMode: (l$sfwContentMode as bool),
      menuItems: (l$menuItems as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList(),
      soundOnPreview: (l$soundOnPreview as bool?),
      wallShowTitle: (l$wallShowTitle as bool?),
      wallPlayback: (l$wallPlayback as String?),
      showScrubber: (l$showScrubber as bool?),
      maximumLoopDuration: (l$maximumLoopDuration as int?),
      autostartVideo: (l$autostartVideo as bool?),
      autostartVideoOnPlaySelected: (l$autostartVideoOnPlaySelected as bool?),
      continuePlaylistDefault: (l$continuePlaylistDefault as bool?),
      showStudioAsText: (l$showStudioAsText as bool?),
      css: (l$css as String?),
      cssEnabled: (l$cssEnabled as bool?),
      javascript: (l$javascript as String?),
      javascriptEnabled: (l$javascriptEnabled as bool?),
      customLocales: (l$customLocales as String?),
      customLocalesEnabled: (l$customLocalesEnabled as bool?),
      language: (l$language as String?),
      imageLightbox:
          Query$SettingsConfiguration$configuration$interface$imageLightbox.fromJson(
            (l$imageLightbox as Map<String, dynamic>),
          ),
      disableDropdownCreate:
          Query$SettingsConfiguration$configuration$interface$disableDropdownCreate.fromJson(
            (l$disableDropdownCreate as Map<String, dynamic>),
          ),
      funscriptOffset: (l$funscriptOffset as int?),
      useStashHostedFunscript: (l$useStashHostedFunscript as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool sfwContentMode;

  final List<String>? menuItems;

  final bool? soundOnPreview;

  final bool? wallShowTitle;

  final String? wallPlayback;

  final bool? showScrubber;

  final int? maximumLoopDuration;

  final bool? autostartVideo;

  final bool? autostartVideoOnPlaySelected;

  final bool? continuePlaylistDefault;

  final bool? showStudioAsText;

  final String? css;

  final bool? cssEnabled;

  final String? javascript;

  final bool? javascriptEnabled;

  final String? customLocales;

  final bool? customLocalesEnabled;

  final String? language;

  final Query$SettingsConfiguration$configuration$interface$imageLightbox
  imageLightbox;

  final Query$SettingsConfiguration$configuration$interface$disableDropdownCreate
  disableDropdownCreate;

  final int? funscriptOffset;

  final bool? useStashHostedFunscript;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sfwContentMode = sfwContentMode;
    _resultData['sfwContentMode'] = l$sfwContentMode;
    final l$menuItems = menuItems;
    _resultData['menuItems'] = l$menuItems?.map((e) => e).toList();
    final l$soundOnPreview = soundOnPreview;
    _resultData['soundOnPreview'] = l$soundOnPreview;
    final l$wallShowTitle = wallShowTitle;
    _resultData['wallShowTitle'] = l$wallShowTitle;
    final l$wallPlayback = wallPlayback;
    _resultData['wallPlayback'] = l$wallPlayback;
    final l$showScrubber = showScrubber;
    _resultData['showScrubber'] = l$showScrubber;
    final l$maximumLoopDuration = maximumLoopDuration;
    _resultData['maximumLoopDuration'] = l$maximumLoopDuration;
    final l$autostartVideo = autostartVideo;
    _resultData['autostartVideo'] = l$autostartVideo;
    final l$autostartVideoOnPlaySelected = autostartVideoOnPlaySelected;
    _resultData['autostartVideoOnPlaySelected'] =
        l$autostartVideoOnPlaySelected;
    final l$continuePlaylistDefault = continuePlaylistDefault;
    _resultData['continuePlaylistDefault'] = l$continuePlaylistDefault;
    final l$showStudioAsText = showStudioAsText;
    _resultData['showStudioAsText'] = l$showStudioAsText;
    final l$css = css;
    _resultData['css'] = l$css;
    final l$cssEnabled = cssEnabled;
    _resultData['cssEnabled'] = l$cssEnabled;
    final l$javascript = javascript;
    _resultData['javascript'] = l$javascript;
    final l$javascriptEnabled = javascriptEnabled;
    _resultData['javascriptEnabled'] = l$javascriptEnabled;
    final l$customLocales = customLocales;
    _resultData['customLocales'] = l$customLocales;
    final l$customLocalesEnabled = customLocalesEnabled;
    _resultData['customLocalesEnabled'] = l$customLocalesEnabled;
    final l$language = language;
    _resultData['language'] = l$language;
    final l$imageLightbox = imageLightbox;
    _resultData['imageLightbox'] = l$imageLightbox.toJson();
    final l$disableDropdownCreate = disableDropdownCreate;
    _resultData['disableDropdownCreate'] = l$disableDropdownCreate.toJson();
    final l$funscriptOffset = funscriptOffset;
    _resultData['funscriptOffset'] = l$funscriptOffset;
    final l$useStashHostedFunscript = useStashHostedFunscript;
    _resultData['useStashHostedFunscript'] = l$useStashHostedFunscript;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sfwContentMode = sfwContentMode;
    final l$menuItems = menuItems;
    final l$soundOnPreview = soundOnPreview;
    final l$wallShowTitle = wallShowTitle;
    final l$wallPlayback = wallPlayback;
    final l$showScrubber = showScrubber;
    final l$maximumLoopDuration = maximumLoopDuration;
    final l$autostartVideo = autostartVideo;
    final l$autostartVideoOnPlaySelected = autostartVideoOnPlaySelected;
    final l$continuePlaylistDefault = continuePlaylistDefault;
    final l$showStudioAsText = showStudioAsText;
    final l$css = css;
    final l$cssEnabled = cssEnabled;
    final l$javascript = javascript;
    final l$javascriptEnabled = javascriptEnabled;
    final l$customLocales = customLocales;
    final l$customLocalesEnabled = customLocalesEnabled;
    final l$language = language;
    final l$imageLightbox = imageLightbox;
    final l$disableDropdownCreate = disableDropdownCreate;
    final l$funscriptOffset = funscriptOffset;
    final l$useStashHostedFunscript = useStashHostedFunscript;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$sfwContentMode,
      l$menuItems == null ? null : Object.hashAll(l$menuItems.map((v) => v)),
      l$soundOnPreview,
      l$wallShowTitle,
      l$wallPlayback,
      l$showScrubber,
      l$maximumLoopDuration,
      l$autostartVideo,
      l$autostartVideoOnPlaySelected,
      l$continuePlaylistDefault,
      l$showStudioAsText,
      l$css,
      l$cssEnabled,
      l$javascript,
      l$javascriptEnabled,
      l$customLocales,
      l$customLocalesEnabled,
      l$language,
      l$imageLightbox,
      l$disableDropdownCreate,
      l$funscriptOffset,
      l$useStashHostedFunscript,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration$configuration$interface ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sfwContentMode = sfwContentMode;
    final lOther$sfwContentMode = other.sfwContentMode;
    if (l$sfwContentMode != lOther$sfwContentMode) {
      return false;
    }
    final l$menuItems = menuItems;
    final lOther$menuItems = other.menuItems;
    if (l$menuItems != null && lOther$menuItems != null) {
      if (l$menuItems.length != lOther$menuItems.length) {
        return false;
      }
      for (int i = 0; i < l$menuItems.length; i++) {
        final l$menuItems$entry = l$menuItems[i];
        final lOther$menuItems$entry = lOther$menuItems[i];
        if (l$menuItems$entry != lOther$menuItems$entry) {
          return false;
        }
      }
    } else if (l$menuItems != lOther$menuItems) {
      return false;
    }
    final l$soundOnPreview = soundOnPreview;
    final lOther$soundOnPreview = other.soundOnPreview;
    if (l$soundOnPreview != lOther$soundOnPreview) {
      return false;
    }
    final l$wallShowTitle = wallShowTitle;
    final lOther$wallShowTitle = other.wallShowTitle;
    if (l$wallShowTitle != lOther$wallShowTitle) {
      return false;
    }
    final l$wallPlayback = wallPlayback;
    final lOther$wallPlayback = other.wallPlayback;
    if (l$wallPlayback != lOther$wallPlayback) {
      return false;
    }
    final l$showScrubber = showScrubber;
    final lOther$showScrubber = other.showScrubber;
    if (l$showScrubber != lOther$showScrubber) {
      return false;
    }
    final l$maximumLoopDuration = maximumLoopDuration;
    final lOther$maximumLoopDuration = other.maximumLoopDuration;
    if (l$maximumLoopDuration != lOther$maximumLoopDuration) {
      return false;
    }
    final l$autostartVideo = autostartVideo;
    final lOther$autostartVideo = other.autostartVideo;
    if (l$autostartVideo != lOther$autostartVideo) {
      return false;
    }
    final l$autostartVideoOnPlaySelected = autostartVideoOnPlaySelected;
    final lOther$autostartVideoOnPlaySelected =
        other.autostartVideoOnPlaySelected;
    if (l$autostartVideoOnPlaySelected != lOther$autostartVideoOnPlaySelected) {
      return false;
    }
    final l$continuePlaylistDefault = continuePlaylistDefault;
    final lOther$continuePlaylistDefault = other.continuePlaylistDefault;
    if (l$continuePlaylistDefault != lOther$continuePlaylistDefault) {
      return false;
    }
    final l$showStudioAsText = showStudioAsText;
    final lOther$showStudioAsText = other.showStudioAsText;
    if (l$showStudioAsText != lOther$showStudioAsText) {
      return false;
    }
    final l$css = css;
    final lOther$css = other.css;
    if (l$css != lOther$css) {
      return false;
    }
    final l$cssEnabled = cssEnabled;
    final lOther$cssEnabled = other.cssEnabled;
    if (l$cssEnabled != lOther$cssEnabled) {
      return false;
    }
    final l$javascript = javascript;
    final lOther$javascript = other.javascript;
    if (l$javascript != lOther$javascript) {
      return false;
    }
    final l$javascriptEnabled = javascriptEnabled;
    final lOther$javascriptEnabled = other.javascriptEnabled;
    if (l$javascriptEnabled != lOther$javascriptEnabled) {
      return false;
    }
    final l$customLocales = customLocales;
    final lOther$customLocales = other.customLocales;
    if (l$customLocales != lOther$customLocales) {
      return false;
    }
    final l$customLocalesEnabled = customLocalesEnabled;
    final lOther$customLocalesEnabled = other.customLocalesEnabled;
    if (l$customLocalesEnabled != lOther$customLocalesEnabled) {
      return false;
    }
    final l$language = language;
    final lOther$language = other.language;
    if (l$language != lOther$language) {
      return false;
    }
    final l$imageLightbox = imageLightbox;
    final lOther$imageLightbox = other.imageLightbox;
    if (l$imageLightbox != lOther$imageLightbox) {
      return false;
    }
    final l$disableDropdownCreate = disableDropdownCreate;
    final lOther$disableDropdownCreate = other.disableDropdownCreate;
    if (l$disableDropdownCreate != lOther$disableDropdownCreate) {
      return false;
    }
    final l$funscriptOffset = funscriptOffset;
    final lOther$funscriptOffset = other.funscriptOffset;
    if (l$funscriptOffset != lOther$funscriptOffset) {
      return false;
    }
    final l$useStashHostedFunscript = useStashHostedFunscript;
    final lOther$useStashHostedFunscript = other.useStashHostedFunscript;
    if (l$useStashHostedFunscript != lOther$useStashHostedFunscript) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$interface
    on Query$SettingsConfiguration$configuration$interface {
  CopyWith$Query$SettingsConfiguration$configuration$interface<
    Query$SettingsConfiguration$configuration$interface
  >
  get copyWith => CopyWith$Query$SettingsConfiguration$configuration$interface(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$interface<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$interface(
    Query$SettingsConfiguration$configuration$interface instance,
    TRes Function(Query$SettingsConfiguration$configuration$interface) then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$interface;

  factory CopyWith$Query$SettingsConfiguration$configuration$interface.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface;

  TRes call({
    bool? sfwContentMode,
    List<String>? menuItems,
    bool? soundOnPreview,
    bool? wallShowTitle,
    String? wallPlayback,
    bool? showScrubber,
    int? maximumLoopDuration,
    bool? autostartVideo,
    bool? autostartVideoOnPlaySelected,
    bool? continuePlaylistDefault,
    bool? showStudioAsText,
    String? css,
    bool? cssEnabled,
    String? javascript,
    bool? javascriptEnabled,
    String? customLocales,
    bool? customLocalesEnabled,
    String? language,
    Query$SettingsConfiguration$configuration$interface$imageLightbox?
    imageLightbox,
    Query$SettingsConfiguration$configuration$interface$disableDropdownCreate?
    disableDropdownCreate,
    int? funscriptOffset,
    bool? useStashHostedFunscript,
    String? $__typename,
  });
  CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox<
    TRes
  >
  get imageLightbox;
  CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
    TRes
  >
  get disableDropdownCreate;
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$interface<TRes>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$interface<TRes> {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$interface(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$interface _instance;

  final TRes Function(Query$SettingsConfiguration$configuration$interface)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sfwContentMode = _undefined,
    Object? menuItems = _undefined,
    Object? soundOnPreview = _undefined,
    Object? wallShowTitle = _undefined,
    Object? wallPlayback = _undefined,
    Object? showScrubber = _undefined,
    Object? maximumLoopDuration = _undefined,
    Object? autostartVideo = _undefined,
    Object? autostartVideoOnPlaySelected = _undefined,
    Object? continuePlaylistDefault = _undefined,
    Object? showStudioAsText = _undefined,
    Object? css = _undefined,
    Object? cssEnabled = _undefined,
    Object? javascript = _undefined,
    Object? javascriptEnabled = _undefined,
    Object? customLocales = _undefined,
    Object? customLocalesEnabled = _undefined,
    Object? language = _undefined,
    Object? imageLightbox = _undefined,
    Object? disableDropdownCreate = _undefined,
    Object? funscriptOffset = _undefined,
    Object? useStashHostedFunscript = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$interface(
      sfwContentMode: sfwContentMode == _undefined || sfwContentMode == null
          ? _instance.sfwContentMode
          : (sfwContentMode as bool),
      menuItems: menuItems == _undefined
          ? _instance.menuItems
          : (menuItems as List<String>?),
      soundOnPreview: soundOnPreview == _undefined
          ? _instance.soundOnPreview
          : (soundOnPreview as bool?),
      wallShowTitle: wallShowTitle == _undefined
          ? _instance.wallShowTitle
          : (wallShowTitle as bool?),
      wallPlayback: wallPlayback == _undefined
          ? _instance.wallPlayback
          : (wallPlayback as String?),
      showScrubber: showScrubber == _undefined
          ? _instance.showScrubber
          : (showScrubber as bool?),
      maximumLoopDuration: maximumLoopDuration == _undefined
          ? _instance.maximumLoopDuration
          : (maximumLoopDuration as int?),
      autostartVideo: autostartVideo == _undefined
          ? _instance.autostartVideo
          : (autostartVideo as bool?),
      autostartVideoOnPlaySelected: autostartVideoOnPlaySelected == _undefined
          ? _instance.autostartVideoOnPlaySelected
          : (autostartVideoOnPlaySelected as bool?),
      continuePlaylistDefault: continuePlaylistDefault == _undefined
          ? _instance.continuePlaylistDefault
          : (continuePlaylistDefault as bool?),
      showStudioAsText: showStudioAsText == _undefined
          ? _instance.showStudioAsText
          : (showStudioAsText as bool?),
      css: css == _undefined ? _instance.css : (css as String?),
      cssEnabled: cssEnabled == _undefined
          ? _instance.cssEnabled
          : (cssEnabled as bool?),
      javascript: javascript == _undefined
          ? _instance.javascript
          : (javascript as String?),
      javascriptEnabled: javascriptEnabled == _undefined
          ? _instance.javascriptEnabled
          : (javascriptEnabled as bool?),
      customLocales: customLocales == _undefined
          ? _instance.customLocales
          : (customLocales as String?),
      customLocalesEnabled: customLocalesEnabled == _undefined
          ? _instance.customLocalesEnabled
          : (customLocalesEnabled as bool?),
      language: language == _undefined
          ? _instance.language
          : (language as String?),
      imageLightbox: imageLightbox == _undefined || imageLightbox == null
          ? _instance.imageLightbox
          : (imageLightbox
                as Query$SettingsConfiguration$configuration$interface$imageLightbox),
      disableDropdownCreate:
          disableDropdownCreate == _undefined || disableDropdownCreate == null
          ? _instance.disableDropdownCreate
          : (disableDropdownCreate
                as Query$SettingsConfiguration$configuration$interface$disableDropdownCreate),
      funscriptOffset: funscriptOffset == _undefined
          ? _instance.funscriptOffset
          : (funscriptOffset as int?),
      useStashHostedFunscript: useStashHostedFunscript == _undefined
          ? _instance.useStashHostedFunscript
          : (useStashHostedFunscript as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox<
    TRes
  >
  get imageLightbox {
    final local$imageLightbox = _instance.imageLightbox;
    return CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox(
      local$imageLightbox,
      (e) => call(imageLightbox: e),
    );
  }

  CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
    TRes
  >
  get disableDropdownCreate {
    final local$disableDropdownCreate = _instance.disableDropdownCreate;
    return CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate(
      local$disableDropdownCreate,
      (e) => call(disableDropdownCreate: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$interface<TRes> {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface(
    this._res,
  );

  TRes _res;

  call({
    bool? sfwContentMode,
    List<String>? menuItems,
    bool? soundOnPreview,
    bool? wallShowTitle,
    String? wallPlayback,
    bool? showScrubber,
    int? maximumLoopDuration,
    bool? autostartVideo,
    bool? autostartVideoOnPlaySelected,
    bool? continuePlaylistDefault,
    bool? showStudioAsText,
    String? css,
    bool? cssEnabled,
    String? javascript,
    bool? javascriptEnabled,
    String? customLocales,
    bool? customLocalesEnabled,
    String? language,
    Query$SettingsConfiguration$configuration$interface$imageLightbox?
    imageLightbox,
    Query$SettingsConfiguration$configuration$interface$disableDropdownCreate?
    disableDropdownCreate,
    int? funscriptOffset,
    bool? useStashHostedFunscript,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox<
    TRes
  >
  get imageLightbox =>
      CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox.stub(
        _res,
      );

  CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
    TRes
  >
  get disableDropdownCreate =>
      CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate.stub(
        _res,
      );
}

class Query$SettingsConfiguration$configuration$interface$imageLightbox {
  Query$SettingsConfiguration$configuration$interface$imageLightbox({
    this.slideshowDelay,
    this.displayMode,
    this.scaleUp,
    this.resetZoomOnNav,
    this.scrollMode,
    required this.scrollAttemptsBeforeChange,
    this.disableAnimation,
    this.$__typename = 'ConfigImageLightboxResult',
  });

  factory Query$SettingsConfiguration$configuration$interface$imageLightbox.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$slideshowDelay = json['slideshowDelay'];
    final l$displayMode = json['displayMode'];
    final l$scaleUp = json['scaleUp'];
    final l$resetZoomOnNav = json['resetZoomOnNav'];
    final l$scrollMode = json['scrollMode'];
    final l$scrollAttemptsBeforeChange = json['scrollAttemptsBeforeChange'];
    final l$disableAnimation = json['disableAnimation'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$interface$imageLightbox(
      slideshowDelay: (l$slideshowDelay as int?),
      displayMode: l$displayMode == null
          ? null
          : fromJson$Enum$ImageLightboxDisplayMode((l$displayMode as String)),
      scaleUp: (l$scaleUp as bool?),
      resetZoomOnNav: (l$resetZoomOnNav as bool?),
      scrollMode: l$scrollMode == null
          ? null
          : fromJson$Enum$ImageLightboxScrollMode((l$scrollMode as String)),
      scrollAttemptsBeforeChange: (l$scrollAttemptsBeforeChange as int),
      disableAnimation: (l$disableAnimation as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final int? slideshowDelay;

  final Enum$ImageLightboxDisplayMode? displayMode;

  final bool? scaleUp;

  final bool? resetZoomOnNav;

  final Enum$ImageLightboxScrollMode? scrollMode;

  final int scrollAttemptsBeforeChange;

  final bool? disableAnimation;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$slideshowDelay = slideshowDelay;
    _resultData['slideshowDelay'] = l$slideshowDelay;
    final l$displayMode = displayMode;
    _resultData['displayMode'] = l$displayMode == null
        ? null
        : toJson$Enum$ImageLightboxDisplayMode(l$displayMode);
    final l$scaleUp = scaleUp;
    _resultData['scaleUp'] = l$scaleUp;
    final l$resetZoomOnNav = resetZoomOnNav;
    _resultData['resetZoomOnNav'] = l$resetZoomOnNav;
    final l$scrollMode = scrollMode;
    _resultData['scrollMode'] = l$scrollMode == null
        ? null
        : toJson$Enum$ImageLightboxScrollMode(l$scrollMode);
    final l$scrollAttemptsBeforeChange = scrollAttemptsBeforeChange;
    _resultData['scrollAttemptsBeforeChange'] = l$scrollAttemptsBeforeChange;
    final l$disableAnimation = disableAnimation;
    _resultData['disableAnimation'] = l$disableAnimation;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$slideshowDelay = slideshowDelay;
    final l$displayMode = displayMode;
    final l$scaleUp = scaleUp;
    final l$resetZoomOnNav = resetZoomOnNav;
    final l$scrollMode = scrollMode;
    final l$scrollAttemptsBeforeChange = scrollAttemptsBeforeChange;
    final l$disableAnimation = disableAnimation;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$slideshowDelay,
      l$displayMode,
      l$scaleUp,
      l$resetZoomOnNav,
      l$scrollMode,
      l$scrollAttemptsBeforeChange,
      l$disableAnimation,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Query$SettingsConfiguration$configuration$interface$imageLightbox ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$slideshowDelay = slideshowDelay;
    final lOther$slideshowDelay = other.slideshowDelay;
    if (l$slideshowDelay != lOther$slideshowDelay) {
      return false;
    }
    final l$displayMode = displayMode;
    final lOther$displayMode = other.displayMode;
    if (l$displayMode != lOther$displayMode) {
      return false;
    }
    final l$scaleUp = scaleUp;
    final lOther$scaleUp = other.scaleUp;
    if (l$scaleUp != lOther$scaleUp) {
      return false;
    }
    final l$resetZoomOnNav = resetZoomOnNav;
    final lOther$resetZoomOnNav = other.resetZoomOnNav;
    if (l$resetZoomOnNav != lOther$resetZoomOnNav) {
      return false;
    }
    final l$scrollMode = scrollMode;
    final lOther$scrollMode = other.scrollMode;
    if (l$scrollMode != lOther$scrollMode) {
      return false;
    }
    final l$scrollAttemptsBeforeChange = scrollAttemptsBeforeChange;
    final lOther$scrollAttemptsBeforeChange = other.scrollAttemptsBeforeChange;
    if (l$scrollAttemptsBeforeChange != lOther$scrollAttemptsBeforeChange) {
      return false;
    }
    final l$disableAnimation = disableAnimation;
    final lOther$disableAnimation = other.disableAnimation;
    if (l$disableAnimation != lOther$disableAnimation) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$interface$imageLightbox
    on Query$SettingsConfiguration$configuration$interface$imageLightbox {
  CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox<
    Query$SettingsConfiguration$configuration$interface$imageLightbox
  >
  get copyWith =>
      CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox(
    Query$SettingsConfiguration$configuration$interface$imageLightbox instance,
    TRes Function(
      Query$SettingsConfiguration$configuration$interface$imageLightbox,
    )
    then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$interface$imageLightbox;

  factory CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface$imageLightbox;

  TRes call({
    int? slideshowDelay,
    Enum$ImageLightboxDisplayMode? displayMode,
    bool? scaleUp,
    bool? resetZoomOnNav,
    Enum$ImageLightboxScrollMode? scrollMode,
    int? scrollAttemptsBeforeChange,
    bool? disableAnimation,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$interface$imageLightbox<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox<
          TRes
        > {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$interface$imageLightbox(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$interface$imageLightbox
  _instance;

  final TRes Function(
    Query$SettingsConfiguration$configuration$interface$imageLightbox,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? slideshowDelay = _undefined,
    Object? displayMode = _undefined,
    Object? scaleUp = _undefined,
    Object? resetZoomOnNav = _undefined,
    Object? scrollMode = _undefined,
    Object? scrollAttemptsBeforeChange = _undefined,
    Object? disableAnimation = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$interface$imageLightbox(
      slideshowDelay: slideshowDelay == _undefined
          ? _instance.slideshowDelay
          : (slideshowDelay as int?),
      displayMode: displayMode == _undefined
          ? _instance.displayMode
          : (displayMode as Enum$ImageLightboxDisplayMode?),
      scaleUp: scaleUp == _undefined ? _instance.scaleUp : (scaleUp as bool?),
      resetZoomOnNav: resetZoomOnNav == _undefined
          ? _instance.resetZoomOnNav
          : (resetZoomOnNav as bool?),
      scrollMode: scrollMode == _undefined
          ? _instance.scrollMode
          : (scrollMode as Enum$ImageLightboxScrollMode?),
      scrollAttemptsBeforeChange:
          scrollAttemptsBeforeChange == _undefined ||
              scrollAttemptsBeforeChange == null
          ? _instance.scrollAttemptsBeforeChange
          : (scrollAttemptsBeforeChange as int),
      disableAnimation: disableAnimation == _undefined
          ? _instance.disableAnimation
          : (disableAnimation as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface$imageLightbox<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$interface$imageLightbox<
          TRes
        > {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface$imageLightbox(
    this._res,
  );

  TRes _res;

  call({
    int? slideshowDelay,
    Enum$ImageLightboxDisplayMode? displayMode,
    bool? scaleUp,
    bool? resetZoomOnNav,
    Enum$ImageLightboxScrollMode? scrollMode,
    int? scrollAttemptsBeforeChange,
    bool? disableAnimation,
    String? $__typename,
  }) => _res;
}

class Query$SettingsConfiguration$configuration$interface$disableDropdownCreate {
  Query$SettingsConfiguration$configuration$interface$disableDropdownCreate({
    required this.performer,
    required this.tag,
    required this.studio,
    required this.movie,
    required this.gallery,
    this.$__typename = 'ConfigDisableDropdownCreate',
  });

  factory Query$SettingsConfiguration$configuration$interface$disableDropdownCreate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$performer = json['performer'];
    final l$tag = json['tag'];
    final l$studio = json['studio'];
    final l$movie = json['movie'];
    final l$gallery = json['gallery'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$interface$disableDropdownCreate(
      performer: (l$performer as bool),
      tag: (l$tag as bool),
      studio: (l$studio as bool),
      movie: (l$movie as bool),
      gallery: (l$gallery as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool performer;

  final bool tag;

  final bool studio;

  final bool movie;

  final bool gallery;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performer = performer;
    _resultData['performer'] = l$performer;
    final l$tag = tag;
    _resultData['tag'] = l$tag;
    final l$studio = studio;
    _resultData['studio'] = l$studio;
    final l$movie = movie;
    _resultData['movie'] = l$movie;
    final l$gallery = gallery;
    _resultData['gallery'] = l$gallery;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performer = performer;
    final l$tag = tag;
    final l$studio = studio;
    final l$movie = movie;
    final l$gallery = gallery;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$performer,
      l$tag,
      l$studio,
      l$movie,
      l$gallery,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Query$SettingsConfiguration$configuration$interface$disableDropdownCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performer = performer;
    final lOther$performer = other.performer;
    if (l$performer != lOther$performer) {
      return false;
    }
    final l$tag = tag;
    final lOther$tag = other.tag;
    if (l$tag != lOther$tag) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
      return false;
    }
    final l$movie = movie;
    final lOther$movie = other.movie;
    if (l$movie != lOther$movie) {
      return false;
    }
    final l$gallery = gallery;
    final lOther$gallery = other.gallery;
    if (l$gallery != lOther$gallery) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate
    on Query$SettingsConfiguration$configuration$interface$disableDropdownCreate {
  CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
    Query$SettingsConfiguration$configuration$interface$disableDropdownCreate
  >
  get copyWith =>
      CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate(
    Query$SettingsConfiguration$configuration$interface$disableDropdownCreate
    instance,
    TRes Function(
      Query$SettingsConfiguration$configuration$interface$disableDropdownCreate,
    )
    then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate;

  factory CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate;

  TRes call({
    bool? performer,
    bool? tag,
    bool? studio,
    bool? movie,
    bool? gallery,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
          TRes
        > {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$interface$disableDropdownCreate
  _instance;

  final TRes Function(
    Query$SettingsConfiguration$configuration$interface$disableDropdownCreate,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? performer = _undefined,
    Object? tag = _undefined,
    Object? studio = _undefined,
    Object? movie = _undefined,
    Object? gallery = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$interface$disableDropdownCreate(
      performer: performer == _undefined || performer == null
          ? _instance.performer
          : (performer as bool),
      tag: tag == _undefined || tag == null ? _instance.tag : (tag as bool),
      studio: studio == _undefined || studio == null
          ? _instance.studio
          : (studio as bool),
      movie: movie == _undefined || movie == null
          ? _instance.movie
          : (movie as bool),
      gallery: gallery == _undefined || gallery == null
          ? _instance.gallery
          : (gallery as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
  TRes
>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate<
          TRes
        > {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$interface$disableDropdownCreate(
    this._res,
  );

  TRes _res;

  call({
    bool? performer,
    bool? tag,
    bool? studio,
    bool? movie,
    bool? gallery,
    String? $__typename,
  }) => _res;
}

class Query$SettingsConfiguration$configuration$dlna {
  Query$SettingsConfiguration$configuration$dlna({
    required this.serverName,
    required this.enabled,
    required this.port,
    required this.whitelistedIPs,
    required this.interfaces,
    required this.videoSortOrder,
    this.$__typename = 'ConfigDLNAResult',
  });

  factory Query$SettingsConfiguration$configuration$dlna.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$serverName = json['serverName'];
    final l$enabled = json['enabled'];
    final l$port = json['port'];
    final l$whitelistedIPs = json['whitelistedIPs'];
    final l$interfaces = json['interfaces'];
    final l$videoSortOrder = json['videoSortOrder'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$dlna(
      serverName: (l$serverName as String),
      enabled: (l$enabled as bool),
      port: (l$port as int),
      whitelistedIPs: (l$whitelistedIPs as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      interfaces: (l$interfaces as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      videoSortOrder: (l$videoSortOrder as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String serverName;

  final bool enabled;

  final int port;

  final List<String> whitelistedIPs;

  final List<String> interfaces;

  final String videoSortOrder;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$serverName = serverName;
    _resultData['serverName'] = l$serverName;
    final l$enabled = enabled;
    _resultData['enabled'] = l$enabled;
    final l$port = port;
    _resultData['port'] = l$port;
    final l$whitelistedIPs = whitelistedIPs;
    _resultData['whitelistedIPs'] = l$whitelistedIPs.map((e) => e).toList();
    final l$interfaces = interfaces;
    _resultData['interfaces'] = l$interfaces.map((e) => e).toList();
    final l$videoSortOrder = videoSortOrder;
    _resultData['videoSortOrder'] = l$videoSortOrder;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$serverName = serverName;
    final l$enabled = enabled;
    final l$port = port;
    final l$whitelistedIPs = whitelistedIPs;
    final l$interfaces = interfaces;
    final l$videoSortOrder = videoSortOrder;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$serverName,
      l$enabled,
      l$port,
      Object.hashAll(l$whitelistedIPs.map((v) => v)),
      Object.hashAll(l$interfaces.map((v) => v)),
      l$videoSortOrder,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration$configuration$dlna ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$serverName = serverName;
    final lOther$serverName = other.serverName;
    if (l$serverName != lOther$serverName) {
      return false;
    }
    final l$enabled = enabled;
    final lOther$enabled = other.enabled;
    if (l$enabled != lOther$enabled) {
      return false;
    }
    final l$port = port;
    final lOther$port = other.port;
    if (l$port != lOther$port) {
      return false;
    }
    final l$whitelistedIPs = whitelistedIPs;
    final lOther$whitelistedIPs = other.whitelistedIPs;
    if (l$whitelistedIPs.length != lOther$whitelistedIPs.length) {
      return false;
    }
    for (int i = 0; i < l$whitelistedIPs.length; i++) {
      final l$whitelistedIPs$entry = l$whitelistedIPs[i];
      final lOther$whitelistedIPs$entry = lOther$whitelistedIPs[i];
      if (l$whitelistedIPs$entry != lOther$whitelistedIPs$entry) {
        return false;
      }
    }
    final l$interfaces = interfaces;
    final lOther$interfaces = other.interfaces;
    if (l$interfaces.length != lOther$interfaces.length) {
      return false;
    }
    for (int i = 0; i < l$interfaces.length; i++) {
      final l$interfaces$entry = l$interfaces[i];
      final lOther$interfaces$entry = lOther$interfaces[i];
      if (l$interfaces$entry != lOther$interfaces$entry) {
        return false;
      }
    }
    final l$videoSortOrder = videoSortOrder;
    final lOther$videoSortOrder = other.videoSortOrder;
    if (l$videoSortOrder != lOther$videoSortOrder) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$dlna
    on Query$SettingsConfiguration$configuration$dlna {
  CopyWith$Query$SettingsConfiguration$configuration$dlna<
    Query$SettingsConfiguration$configuration$dlna
  >
  get copyWith =>
      CopyWith$Query$SettingsConfiguration$configuration$dlna(this, (i) => i);
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$dlna<TRes> {
  factory CopyWith$Query$SettingsConfiguration$configuration$dlna(
    Query$SettingsConfiguration$configuration$dlna instance,
    TRes Function(Query$SettingsConfiguration$configuration$dlna) then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$dlna;

  factory CopyWith$Query$SettingsConfiguration$configuration$dlna.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$dlna;

  TRes call({
    String? serverName,
    bool? enabled,
    int? port,
    List<String>? whitelistedIPs,
    List<String>? interfaces,
    String? videoSortOrder,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$dlna<TRes>
    implements CopyWith$Query$SettingsConfiguration$configuration$dlna<TRes> {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$dlna(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$dlna _instance;

  final TRes Function(Query$SettingsConfiguration$configuration$dlna) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? serverName = _undefined,
    Object? enabled = _undefined,
    Object? port = _undefined,
    Object? whitelistedIPs = _undefined,
    Object? interfaces = _undefined,
    Object? videoSortOrder = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$dlna(
      serverName: serverName == _undefined || serverName == null
          ? _instance.serverName
          : (serverName as String),
      enabled: enabled == _undefined || enabled == null
          ? _instance.enabled
          : (enabled as bool),
      port: port == _undefined || port == null ? _instance.port : (port as int),
      whitelistedIPs: whitelistedIPs == _undefined || whitelistedIPs == null
          ? _instance.whitelistedIPs
          : (whitelistedIPs as List<String>),
      interfaces: interfaces == _undefined || interfaces == null
          ? _instance.interfaces
          : (interfaces as List<String>),
      videoSortOrder: videoSortOrder == _undefined || videoSortOrder == null
          ? _instance.videoSortOrder
          : (videoSortOrder as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$dlna<TRes>
    implements CopyWith$Query$SettingsConfiguration$configuration$dlna<TRes> {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$dlna(this._res);

  TRes _res;

  call({
    String? serverName,
    bool? enabled,
    int? port,
    List<String>? whitelistedIPs,
    List<String>? interfaces,
    String? videoSortOrder,
    String? $__typename,
  }) => _res;
}

class Query$SettingsConfiguration$configuration$scraping {
  Query$SettingsConfiguration$configuration$scraping({
    this.scraperUserAgent,
    this.scraperCDPPath,
    required this.scraperCertCheck,
    required this.excludeTagPatterns,
    this.$__typename = 'ConfigScrapingResult',
  });

  factory Query$SettingsConfiguration$configuration$scraping.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scraperUserAgent = json['scraperUserAgent'];
    final l$scraperCDPPath = json['scraperCDPPath'];
    final l$scraperCertCheck = json['scraperCertCheck'];
    final l$excludeTagPatterns = json['excludeTagPatterns'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$scraping(
      scraperUserAgent: (l$scraperUserAgent as String?),
      scraperCDPPath: (l$scraperCDPPath as String?),
      scraperCertCheck: (l$scraperCertCheck as bool),
      excludeTagPatterns: (l$excludeTagPatterns as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String? scraperUserAgent;

  final String? scraperCDPPath;

  final bool scraperCertCheck;

  final List<String> excludeTagPatterns;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scraperUserAgent = scraperUserAgent;
    _resultData['scraperUserAgent'] = l$scraperUserAgent;
    final l$scraperCDPPath = scraperCDPPath;
    _resultData['scraperCDPPath'] = l$scraperCDPPath;
    final l$scraperCertCheck = scraperCertCheck;
    _resultData['scraperCertCheck'] = l$scraperCertCheck;
    final l$excludeTagPatterns = excludeTagPatterns;
    _resultData['excludeTagPatterns'] = l$excludeTagPatterns
        .map((e) => e)
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scraperUserAgent = scraperUserAgent;
    final l$scraperCDPPath = scraperCDPPath;
    final l$scraperCertCheck = scraperCertCheck;
    final l$excludeTagPatterns = excludeTagPatterns;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$scraperUserAgent,
      l$scraperCDPPath,
      l$scraperCertCheck,
      Object.hashAll(l$excludeTagPatterns.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration$configuration$scraping ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scraperUserAgent = scraperUserAgent;
    final lOther$scraperUserAgent = other.scraperUserAgent;
    if (l$scraperUserAgent != lOther$scraperUserAgent) {
      return false;
    }
    final l$scraperCDPPath = scraperCDPPath;
    final lOther$scraperCDPPath = other.scraperCDPPath;
    if (l$scraperCDPPath != lOther$scraperCDPPath) {
      return false;
    }
    final l$scraperCertCheck = scraperCertCheck;
    final lOther$scraperCertCheck = other.scraperCertCheck;
    if (l$scraperCertCheck != lOther$scraperCertCheck) {
      return false;
    }
    final l$excludeTagPatterns = excludeTagPatterns;
    final lOther$excludeTagPatterns = other.excludeTagPatterns;
    if (l$excludeTagPatterns.length != lOther$excludeTagPatterns.length) {
      return false;
    }
    for (int i = 0; i < l$excludeTagPatterns.length; i++) {
      final l$excludeTagPatterns$entry = l$excludeTagPatterns[i];
      final lOther$excludeTagPatterns$entry = lOther$excludeTagPatterns[i];
      if (l$excludeTagPatterns$entry != lOther$excludeTagPatterns$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$scraping
    on Query$SettingsConfiguration$configuration$scraping {
  CopyWith$Query$SettingsConfiguration$configuration$scraping<
    Query$SettingsConfiguration$configuration$scraping
  >
  get copyWith => CopyWith$Query$SettingsConfiguration$configuration$scraping(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$scraping<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$scraping(
    Query$SettingsConfiguration$configuration$scraping instance,
    TRes Function(Query$SettingsConfiguration$configuration$scraping) then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$scraping;

  factory CopyWith$Query$SettingsConfiguration$configuration$scraping.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$scraping;

  TRes call({
    String? scraperUserAgent,
    String? scraperCDPPath,
    bool? scraperCertCheck,
    List<String>? excludeTagPatterns,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$scraping<TRes>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$scraping<TRes> {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$scraping(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$scraping _instance;

  final TRes Function(Query$SettingsConfiguration$configuration$scraping) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scraperUserAgent = _undefined,
    Object? scraperCDPPath = _undefined,
    Object? scraperCertCheck = _undefined,
    Object? excludeTagPatterns = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$scraping(
      scraperUserAgent: scraperUserAgent == _undefined
          ? _instance.scraperUserAgent
          : (scraperUserAgent as String?),
      scraperCDPPath: scraperCDPPath == _undefined
          ? _instance.scraperCDPPath
          : (scraperCDPPath as String?),
      scraperCertCheck:
          scraperCertCheck == _undefined || scraperCertCheck == null
          ? _instance.scraperCertCheck
          : (scraperCertCheck as bool),
      excludeTagPatterns:
          excludeTagPatterns == _undefined || excludeTagPatterns == null
          ? _instance.excludeTagPatterns
          : (excludeTagPatterns as List<String>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$scraping<TRes>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$scraping<TRes> {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$scraping(
    this._res,
  );

  TRes _res;

  call({
    String? scraperUserAgent,
    String? scraperCDPPath,
    bool? scraperCertCheck,
    List<String>? excludeTagPatterns,
    String? $__typename,
  }) => _res;
}

class Query$SettingsConfiguration$configuration$defaults {
  Query$SettingsConfiguration$configuration$defaults({
    this.deleteFile,
    this.deleteGenerated,
    this.$__typename = 'ConfigDefaultSettingsResult',
  });

  factory Query$SettingsConfiguration$configuration$defaults.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$deleteFile = json['deleteFile'];
    final l$deleteGenerated = json['deleteGenerated'];
    final l$$__typename = json['__typename'];
    return Query$SettingsConfiguration$configuration$defaults(
      deleteFile: (l$deleteFile as bool?),
      deleteGenerated: (l$deleteGenerated as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool? deleteFile;

  final bool? deleteGenerated;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$deleteFile = deleteFile;
    _resultData['deleteFile'] = l$deleteFile;
    final l$deleteGenerated = deleteGenerated;
    _resultData['deleteGenerated'] = l$deleteGenerated;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$deleteFile = deleteFile;
    final l$deleteGenerated = deleteGenerated;
    final l$$__typename = $__typename;
    return Object.hashAll([l$deleteFile, l$deleteGenerated, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsConfiguration$configuration$defaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$deleteFile = deleteFile;
    final lOther$deleteFile = other.deleteFile;
    if (l$deleteFile != lOther$deleteFile) {
      return false;
    }
    final l$deleteGenerated = deleteGenerated;
    final lOther$deleteGenerated = other.deleteGenerated;
    if (l$deleteGenerated != lOther$deleteGenerated) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsConfiguration$configuration$defaults
    on Query$SettingsConfiguration$configuration$defaults {
  CopyWith$Query$SettingsConfiguration$configuration$defaults<
    Query$SettingsConfiguration$configuration$defaults
  >
  get copyWith => CopyWith$Query$SettingsConfiguration$configuration$defaults(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Query$SettingsConfiguration$configuration$defaults<
  TRes
> {
  factory CopyWith$Query$SettingsConfiguration$configuration$defaults(
    Query$SettingsConfiguration$configuration$defaults instance,
    TRes Function(Query$SettingsConfiguration$configuration$defaults) then,
  ) = _CopyWithImpl$Query$SettingsConfiguration$configuration$defaults;

  factory CopyWith$Query$SettingsConfiguration$configuration$defaults.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsConfiguration$configuration$defaults;

  TRes call({bool? deleteFile, bool? deleteGenerated, String? $__typename});
}

class _CopyWithImpl$Query$SettingsConfiguration$configuration$defaults<TRes>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$defaults<TRes> {
  _CopyWithImpl$Query$SettingsConfiguration$configuration$defaults(
    this._instance,
    this._then,
  );

  final Query$SettingsConfiguration$configuration$defaults _instance;

  final TRes Function(Query$SettingsConfiguration$configuration$defaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? deleteFile = _undefined,
    Object? deleteGenerated = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsConfiguration$configuration$defaults(
      deleteFile: deleteFile == _undefined
          ? _instance.deleteFile
          : (deleteFile as bool?),
      deleteGenerated: deleteGenerated == _undefined
          ? _instance.deleteGenerated
          : (deleteGenerated as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsConfiguration$configuration$defaults<TRes>
    implements
        CopyWith$Query$SettingsConfiguration$configuration$defaults<TRes> {
  _CopyWithStubImpl$Query$SettingsConfiguration$configuration$defaults(
    this._res,
  );

  TRes _res;

  call({bool? deleteFile, bool? deleteGenerated, String? $__typename}) => _res;
}

class Query$SettingsSecurity {
  Query$SettingsSecurity({
    required this.configuration,
    this.$__typename = 'Query',
  });

  factory Query$SettingsSecurity.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$SettingsSecurity(
      configuration: Query$SettingsSecurity$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsSecurity$configuration configuration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configuration = configuration;
    _resultData['configuration'] = l$configuration.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configuration = configuration;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configuration, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsSecurity || runtimeType != other.runtimeType) {
      return false;
    }
    final l$configuration = configuration;
    final lOther$configuration = other.configuration;
    if (l$configuration != lOther$configuration) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsSecurity on Query$SettingsSecurity {
  CopyWith$Query$SettingsSecurity<Query$SettingsSecurity> get copyWith =>
      CopyWith$Query$SettingsSecurity(this, (i) => i);
}

abstract class CopyWith$Query$SettingsSecurity<TRes> {
  factory CopyWith$Query$SettingsSecurity(
    Query$SettingsSecurity instance,
    TRes Function(Query$SettingsSecurity) then,
  ) = _CopyWithImpl$Query$SettingsSecurity;

  factory CopyWith$Query$SettingsSecurity.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsSecurity;

  TRes call({
    Query$SettingsSecurity$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$SettingsSecurity$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$SettingsSecurity<TRes>
    implements CopyWith$Query$SettingsSecurity<TRes> {
  _CopyWithImpl$Query$SettingsSecurity(this._instance, this._then);

  final Query$SettingsSecurity _instance;

  final TRes Function(Query$SettingsSecurity) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsSecurity(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$SettingsSecurity$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsSecurity$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$SettingsSecurity$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsSecurity<TRes>
    implements CopyWith$Query$SettingsSecurity<TRes> {
  _CopyWithStubImpl$Query$SettingsSecurity(this._res);

  TRes _res;

  call({
    Query$SettingsSecurity$configuration? configuration,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsSecurity$configuration<TRes> get configuration =>
      CopyWith$Query$SettingsSecurity$configuration.stub(_res);
}

const documentNodeQuerySettingsSecurity = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SettingsSecurity'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configuration'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'general'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'username'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$SettingsSecurity _parserFn$Query$SettingsSecurity(
  Map<String, dynamic> data,
) => Query$SettingsSecurity.fromJson(data);
typedef OnQueryComplete$Query$SettingsSecurity = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SettingsSecurity?,
);

class Options$Query$SettingsSecurity
    extends graphql.QueryOptions<Query$SettingsSecurity> {
  Options$Query$SettingsSecurity({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsSecurity? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SettingsSecurity? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$SettingsSecurity(data),
               ),
         onError: onError,
         document: documentNodeQuerySettingsSecurity,
         parserFn: _parserFn$Query$SettingsSecurity,
       );

  final OnQueryComplete$Query$SettingsSecurity? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SettingsSecurity
    extends graphql.WatchQueryOptions<Query$SettingsSecurity> {
  WatchOptions$Query$SettingsSecurity({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsSecurity? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySettingsSecurity,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SettingsSecurity,
       );
}

class FetchMoreOptions$Query$SettingsSecurity extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SettingsSecurity({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQuerySettingsSecurity,
       );
}

extension ClientExtension$Query$SettingsSecurity on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SettingsSecurity>> query$SettingsSecurity([
    Options$Query$SettingsSecurity? options,
  ]) async => await this.query(options ?? Options$Query$SettingsSecurity());

  graphql.ObservableQuery<Query$SettingsSecurity> watchQuery$SettingsSecurity([
    WatchOptions$Query$SettingsSecurity? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SettingsSecurity());

  void writeQuery$SettingsSecurity({
    required Query$SettingsSecurity data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQuerySettingsSecurity),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SettingsSecurity? readQuery$SettingsSecurity({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQuerySettingsSecurity,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SettingsSecurity.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SettingsSecurity>
useQuery$SettingsSecurity([Options$Query$SettingsSecurity? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$SettingsSecurity());
graphql.ObservableQuery<Query$SettingsSecurity> useWatchQuery$SettingsSecurity([
  WatchOptions$Query$SettingsSecurity? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$SettingsSecurity(),
);

class Query$SettingsSecurity$Widget
    extends graphql_flutter.Query<Query$SettingsSecurity> {
  Query$SettingsSecurity$Widget({
    widgets.Key? key,
    Options$Query$SettingsSecurity? options,
    required graphql_flutter.QueryBuilder<Query$SettingsSecurity> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$SettingsSecurity(),
         builder: builder,
       );
}

class Query$SettingsSecurity$configuration {
  Query$SettingsSecurity$configuration({
    required this.general,
    this.$__typename = 'ConfigResult',
  });

  factory Query$SettingsSecurity$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$$__typename = json['__typename'];
    return Query$SettingsSecurity$configuration(
      general: Query$SettingsSecurity$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsSecurity$configuration$general general;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$general = general;
    final l$$__typename = $__typename;
    return Object.hashAll([l$general, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsSecurity$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsSecurity$configuration
    on Query$SettingsSecurity$configuration {
  CopyWith$Query$SettingsSecurity$configuration<
    Query$SettingsSecurity$configuration
  >
  get copyWith => CopyWith$Query$SettingsSecurity$configuration(this, (i) => i);
}

abstract class CopyWith$Query$SettingsSecurity$configuration<TRes> {
  factory CopyWith$Query$SettingsSecurity$configuration(
    Query$SettingsSecurity$configuration instance,
    TRes Function(Query$SettingsSecurity$configuration) then,
  ) = _CopyWithImpl$Query$SettingsSecurity$configuration;

  factory CopyWith$Query$SettingsSecurity$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsSecurity$configuration;

  TRes call({
    Query$SettingsSecurity$configuration$general? general,
    String? $__typename,
  });
  CopyWith$Query$SettingsSecurity$configuration$general<TRes> get general;
}

class _CopyWithImpl$Query$SettingsSecurity$configuration<TRes>
    implements CopyWith$Query$SettingsSecurity$configuration<TRes> {
  _CopyWithImpl$Query$SettingsSecurity$configuration(
    this._instance,
    this._then,
  );

  final Query$SettingsSecurity$configuration _instance;

  final TRes Function(Query$SettingsSecurity$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? general = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$SettingsSecurity$configuration(
          general: general == _undefined || general == null
              ? _instance.general
              : (general as Query$SettingsSecurity$configuration$general),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$SettingsSecurity$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$SettingsSecurity$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsSecurity$configuration<TRes>
    implements CopyWith$Query$SettingsSecurity$configuration<TRes> {
  _CopyWithStubImpl$Query$SettingsSecurity$configuration(this._res);

  TRes _res;

  call({
    Query$SettingsSecurity$configuration$general? general,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsSecurity$configuration$general<TRes> get general =>
      CopyWith$Query$SettingsSecurity$configuration$general.stub(_res);
}

class Query$SettingsSecurity$configuration$general {
  Query$SettingsSecurity$configuration$general({
    required this.username,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$SettingsSecurity$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$username = json['username'];
    final l$$__typename = json['__typename'];
    return Query$SettingsSecurity$configuration$general(
      username: (l$username as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String username;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$username = username;
    _resultData['username'] = l$username;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$username = username;
    final l$$__typename = $__typename;
    return Object.hashAll([l$username, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsSecurity$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$username = username;
    final lOther$username = other.username;
    if (l$username != lOther$username) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsSecurity$configuration$general
    on Query$SettingsSecurity$configuration$general {
  CopyWith$Query$SettingsSecurity$configuration$general<
    Query$SettingsSecurity$configuration$general
  >
  get copyWith =>
      CopyWith$Query$SettingsSecurity$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$SettingsSecurity$configuration$general<TRes> {
  factory CopyWith$Query$SettingsSecurity$configuration$general(
    Query$SettingsSecurity$configuration$general instance,
    TRes Function(Query$SettingsSecurity$configuration$general) then,
  ) = _CopyWithImpl$Query$SettingsSecurity$configuration$general;

  factory CopyWith$Query$SettingsSecurity$configuration$general.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsSecurity$configuration$general;

  TRes call({String? username, String? $__typename});
}

class _CopyWithImpl$Query$SettingsSecurity$configuration$general<TRes>
    implements CopyWith$Query$SettingsSecurity$configuration$general<TRes> {
  _CopyWithImpl$Query$SettingsSecurity$configuration$general(
    this._instance,
    this._then,
  );

  final Query$SettingsSecurity$configuration$general _instance;

  final TRes Function(Query$SettingsSecurity$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? username = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsSecurity$configuration$general(
      username: username == _undefined || username == null
          ? _instance.username
          : (username as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsSecurity$configuration$general<TRes>
    implements CopyWith$Query$SettingsSecurity$configuration$general<TRes> {
  _CopyWithStubImpl$Query$SettingsSecurity$configuration$general(this._res);

  TRes _res;

  call({String? username, String? $__typename}) => _res;
}

class Query$SettingsStashBoxKeys {
  Query$SettingsStashBoxKeys({
    required this.configuration,
    this.$__typename = 'Query',
  });

  factory Query$SettingsStashBoxKeys.fromJson(Map<String, dynamic> json) {
    final l$configuration = json['configuration'];
    final l$$__typename = json['__typename'];
    return Query$SettingsStashBoxKeys(
      configuration: Query$SettingsStashBoxKeys$configuration.fromJson(
        (l$configuration as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsStashBoxKeys$configuration configuration;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configuration = configuration;
    _resultData['configuration'] = l$configuration.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configuration = configuration;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configuration, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsStashBoxKeys ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configuration = configuration;
    final lOther$configuration = other.configuration;
    if (l$configuration != lOther$configuration) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsStashBoxKeys
    on Query$SettingsStashBoxKeys {
  CopyWith$Query$SettingsStashBoxKeys<Query$SettingsStashBoxKeys>
  get copyWith => CopyWith$Query$SettingsStashBoxKeys(this, (i) => i);
}

abstract class CopyWith$Query$SettingsStashBoxKeys<TRes> {
  factory CopyWith$Query$SettingsStashBoxKeys(
    Query$SettingsStashBoxKeys instance,
    TRes Function(Query$SettingsStashBoxKeys) then,
  ) = _CopyWithImpl$Query$SettingsStashBoxKeys;

  factory CopyWith$Query$SettingsStashBoxKeys.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsStashBoxKeys;

  TRes call({
    Query$SettingsStashBoxKeys$configuration? configuration,
    String? $__typename,
  });
  CopyWith$Query$SettingsStashBoxKeys$configuration<TRes> get configuration;
}

class _CopyWithImpl$Query$SettingsStashBoxKeys<TRes>
    implements CopyWith$Query$SettingsStashBoxKeys<TRes> {
  _CopyWithImpl$Query$SettingsStashBoxKeys(this._instance, this._then);

  final Query$SettingsStashBoxKeys _instance;

  final TRes Function(Query$SettingsStashBoxKeys) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configuration = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsStashBoxKeys(
      configuration: configuration == _undefined || configuration == null
          ? _instance.configuration
          : (configuration as Query$SettingsStashBoxKeys$configuration),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsStashBoxKeys$configuration<TRes> get configuration {
    final local$configuration = _instance.configuration;
    return CopyWith$Query$SettingsStashBoxKeys$configuration(
      local$configuration,
      (e) => call(configuration: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsStashBoxKeys<TRes>
    implements CopyWith$Query$SettingsStashBoxKeys<TRes> {
  _CopyWithStubImpl$Query$SettingsStashBoxKeys(this._res);

  TRes _res;

  call({
    Query$SettingsStashBoxKeys$configuration? configuration,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsStashBoxKeys$configuration<TRes> get configuration =>
      CopyWith$Query$SettingsStashBoxKeys$configuration.stub(_res);
}

const documentNodeQuerySettingsStashBoxKeys = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SettingsStashBoxKeys'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configuration'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'general'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'stashBoxes'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: SelectionSetNode(
                          selections: [
                            FieldNode(
                              name: NameNode(value: 'endpoint'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'api_key'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'name'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: 'max_requests_per_minute'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                            FieldNode(
                              name: NameNode(value: '__typename'),
                              alias: null,
                              arguments: [],
                              directives: [],
                              selectionSet: null,
                            ),
                          ],
                        ),
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$SettingsStashBoxKeys _parserFn$Query$SettingsStashBoxKeys(
  Map<String, dynamic> data,
) => Query$SettingsStashBoxKeys.fromJson(data);
typedef OnQueryComplete$Query$SettingsStashBoxKeys = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SettingsStashBoxKeys?,
);

class Options$Query$SettingsStashBoxKeys
    extends graphql.QueryOptions<Query$SettingsStashBoxKeys> {
  Options$Query$SettingsStashBoxKeys({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsStashBoxKeys? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SettingsStashBoxKeys? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null
                     ? null
                     : _parserFn$Query$SettingsStashBoxKeys(data),
               ),
         onError: onError,
         document: documentNodeQuerySettingsStashBoxKeys,
         parserFn: _parserFn$Query$SettingsStashBoxKeys,
       );

  final OnQueryComplete$Query$SettingsStashBoxKeys? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SettingsStashBoxKeys
    extends graphql.WatchQueryOptions<Query$SettingsStashBoxKeys> {
  WatchOptions$Query$SettingsStashBoxKeys({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsStashBoxKeys? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySettingsStashBoxKeys,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SettingsStashBoxKeys,
       );
}

class FetchMoreOptions$Query$SettingsStashBoxKeys
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SettingsStashBoxKeys({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQuerySettingsStashBoxKeys,
       );
}

extension ClientExtension$Query$SettingsStashBoxKeys on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SettingsStashBoxKeys>>
  query$SettingsStashBoxKeys([
    Options$Query$SettingsStashBoxKeys? options,
  ]) async => await this.query(options ?? Options$Query$SettingsStashBoxKeys());

  graphql.ObservableQuery<Query$SettingsStashBoxKeys>
  watchQuery$SettingsStashBoxKeys([
    WatchOptions$Query$SettingsStashBoxKeys? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SettingsStashBoxKeys());

  void writeQuery$SettingsStashBoxKeys({
    required Query$SettingsStashBoxKeys data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQuerySettingsStashBoxKeys,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SettingsStashBoxKeys? readQuery$SettingsStashBoxKeys({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQuerySettingsStashBoxKeys,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SettingsStashBoxKeys.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SettingsStashBoxKeys>
useQuery$SettingsStashBoxKeys([Options$Query$SettingsStashBoxKeys? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$SettingsStashBoxKeys());
graphql.ObservableQuery<Query$SettingsStashBoxKeys>
useWatchQuery$SettingsStashBoxKeys([
  WatchOptions$Query$SettingsStashBoxKeys? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$SettingsStashBoxKeys(),
);

class Query$SettingsStashBoxKeys$Widget
    extends graphql_flutter.Query<Query$SettingsStashBoxKeys> {
  Query$SettingsStashBoxKeys$Widget({
    widgets.Key? key,
    Options$Query$SettingsStashBoxKeys? options,
    required graphql_flutter.QueryBuilder<Query$SettingsStashBoxKeys> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$SettingsStashBoxKeys(),
         builder: builder,
       );
}

class Query$SettingsStashBoxKeys$configuration {
  Query$SettingsStashBoxKeys$configuration({
    required this.general,
    this.$__typename = 'ConfigResult',
  });

  factory Query$SettingsStashBoxKeys$configuration.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$general = json['general'];
    final l$$__typename = json['__typename'];
    return Query$SettingsStashBoxKeys$configuration(
      general: Query$SettingsStashBoxKeys$configuration$general.fromJson(
        (l$general as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsStashBoxKeys$configuration$general general;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$general = general;
    _resultData['general'] = l$general.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$general = general;
    final l$$__typename = $__typename;
    return Object.hashAll([l$general, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsStashBoxKeys$configuration ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$general = general;
    final lOther$general = other.general;
    if (l$general != lOther$general) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsStashBoxKeys$configuration
    on Query$SettingsStashBoxKeys$configuration {
  CopyWith$Query$SettingsStashBoxKeys$configuration<
    Query$SettingsStashBoxKeys$configuration
  >
  get copyWith =>
      CopyWith$Query$SettingsStashBoxKeys$configuration(this, (i) => i);
}

abstract class CopyWith$Query$SettingsStashBoxKeys$configuration<TRes> {
  factory CopyWith$Query$SettingsStashBoxKeys$configuration(
    Query$SettingsStashBoxKeys$configuration instance,
    TRes Function(Query$SettingsStashBoxKeys$configuration) then,
  ) = _CopyWithImpl$Query$SettingsStashBoxKeys$configuration;

  factory CopyWith$Query$SettingsStashBoxKeys$configuration.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration;

  TRes call({
    Query$SettingsStashBoxKeys$configuration$general? general,
    String? $__typename,
  });
  CopyWith$Query$SettingsStashBoxKeys$configuration$general<TRes> get general;
}

class _CopyWithImpl$Query$SettingsStashBoxKeys$configuration<TRes>
    implements CopyWith$Query$SettingsStashBoxKeys$configuration<TRes> {
  _CopyWithImpl$Query$SettingsStashBoxKeys$configuration(
    this._instance,
    this._then,
  );

  final Query$SettingsStashBoxKeys$configuration _instance;

  final TRes Function(Query$SettingsStashBoxKeys$configuration) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? general = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$SettingsStashBoxKeys$configuration(
          general: general == _undefined || general == null
              ? _instance.general
              : (general as Query$SettingsStashBoxKeys$configuration$general),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$SettingsStashBoxKeys$configuration$general<TRes> get general {
    final local$general = _instance.general;
    return CopyWith$Query$SettingsStashBoxKeys$configuration$general(
      local$general,
      (e) => call(general: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration<TRes>
    implements CopyWith$Query$SettingsStashBoxKeys$configuration<TRes> {
  _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration(this._res);

  TRes _res;

  call({
    Query$SettingsStashBoxKeys$configuration$general? general,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsStashBoxKeys$configuration$general<TRes> get general =>
      CopyWith$Query$SettingsStashBoxKeys$configuration$general.stub(_res);
}

class Query$SettingsStashBoxKeys$configuration$general {
  Query$SettingsStashBoxKeys$configuration$general({
    required this.stashBoxes,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Query$SettingsStashBoxKeys$configuration$general.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$stashBoxes = json['stashBoxes'];
    final l$$__typename = json['__typename'];
    return Query$SettingsStashBoxKeys$configuration$general(
      stashBoxes: (l$stashBoxes as List<dynamic>)
          .map(
            (e) =>
                Query$SettingsStashBoxKeys$configuration$general$stashBoxes.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$SettingsStashBoxKeys$configuration$general$stashBoxes>
  stashBoxes;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stashBoxes = stashBoxes;
    _resultData['stashBoxes'] = l$stashBoxes.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stashBoxes = stashBoxes;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$stashBoxes.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsStashBoxKeys$configuration$general ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$stashBoxes = stashBoxes;
    final lOther$stashBoxes = other.stashBoxes;
    if (l$stashBoxes.length != lOther$stashBoxes.length) {
      return false;
    }
    for (int i = 0; i < l$stashBoxes.length; i++) {
      final l$stashBoxes$entry = l$stashBoxes[i];
      final lOther$stashBoxes$entry = lOther$stashBoxes[i];
      if (l$stashBoxes$entry != lOther$stashBoxes$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsStashBoxKeys$configuration$general
    on Query$SettingsStashBoxKeys$configuration$general {
  CopyWith$Query$SettingsStashBoxKeys$configuration$general<
    Query$SettingsStashBoxKeys$configuration$general
  >
  get copyWith =>
      CopyWith$Query$SettingsStashBoxKeys$configuration$general(this, (i) => i);
}

abstract class CopyWith$Query$SettingsStashBoxKeys$configuration$general<TRes> {
  factory CopyWith$Query$SettingsStashBoxKeys$configuration$general(
    Query$SettingsStashBoxKeys$configuration$general instance,
    TRes Function(Query$SettingsStashBoxKeys$configuration$general) then,
  ) = _CopyWithImpl$Query$SettingsStashBoxKeys$configuration$general;

  factory CopyWith$Query$SettingsStashBoxKeys$configuration$general.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration$general;

  TRes call({
    List<Query$SettingsStashBoxKeys$configuration$general$stashBoxes>?
    stashBoxes,
    String? $__typename,
  });
  TRes stashBoxes(
    Iterable<Query$SettingsStashBoxKeys$configuration$general$stashBoxes>
    Function(
      Iterable<
        CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
          Query$SettingsStashBoxKeys$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$SettingsStashBoxKeys$configuration$general<TRes>
    implements CopyWith$Query$SettingsStashBoxKeys$configuration$general<TRes> {
  _CopyWithImpl$Query$SettingsStashBoxKeys$configuration$general(
    this._instance,
    this._then,
  );

  final Query$SettingsStashBoxKeys$configuration$general _instance;

  final TRes Function(Query$SettingsStashBoxKeys$configuration$general) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? stashBoxes = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsStashBoxKeys$configuration$general(
      stashBoxes: stashBoxes == _undefined || stashBoxes == null
          ? _instance.stashBoxes
          : (stashBoxes
                as List<
                  Query$SettingsStashBoxKeys$configuration$general$stashBoxes
                >),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes stashBoxes(
    Iterable<Query$SettingsStashBoxKeys$configuration$general$stashBoxes>
    Function(
      Iterable<
        CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
          Query$SettingsStashBoxKeys$configuration$general$stashBoxes
        >
      >,
    )
    _fn,
  ) => call(
    stashBoxes: _fn(
      _instance.stashBoxes.map(
        (e) =>
            CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes(
              e,
              (i) => i,
            ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration$general<TRes>
    implements CopyWith$Query$SettingsStashBoxKeys$configuration$general<TRes> {
  _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration$general(this._res);

  TRes _res;

  call({
    List<Query$SettingsStashBoxKeys$configuration$general$stashBoxes>?
    stashBoxes,
    String? $__typename,
  }) => _res;

  stashBoxes(_fn) => _res;
}

class Query$SettingsStashBoxKeys$configuration$general$stashBoxes {
  Query$SettingsStashBoxKeys$configuration$general$stashBoxes({
    required this.endpoint,
    required this.api_key,
    required this.name,
    required this.max_requests_per_minute,
    this.$__typename = 'StashBox',
  });

  factory Query$SettingsStashBoxKeys$configuration$general$stashBoxes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$endpoint = json['endpoint'];
    final l$api_key = json['api_key'];
    final l$name = json['name'];
    final l$max_requests_per_minute = json['max_requests_per_minute'];
    final l$$__typename = json['__typename'];
    return Query$SettingsStashBoxKeys$configuration$general$stashBoxes(
      endpoint: (l$endpoint as String),
      api_key: (l$api_key as String),
      name: (l$name as String),
      max_requests_per_minute: (l$max_requests_per_minute as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String endpoint;

  final String api_key;

  final String name;

  final int max_requests_per_minute;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$endpoint = endpoint;
    _resultData['endpoint'] = l$endpoint;
    final l$api_key = api_key;
    _resultData['api_key'] = l$api_key;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$max_requests_per_minute = max_requests_per_minute;
    _resultData['max_requests_per_minute'] = l$max_requests_per_minute;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$endpoint = endpoint;
    final l$api_key = api_key;
    final l$name = name;
    final l$max_requests_per_minute = max_requests_per_minute;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$endpoint,
      l$api_key,
      l$name,
      l$max_requests_per_minute,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsStashBoxKeys$configuration$general$stashBoxes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$endpoint = endpoint;
    final lOther$endpoint = other.endpoint;
    if (l$endpoint != lOther$endpoint) {
      return false;
    }
    final l$api_key = api_key;
    final lOther$api_key = other.api_key;
    if (l$api_key != lOther$api_key) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$max_requests_per_minute = max_requests_per_minute;
    final lOther$max_requests_per_minute = other.max_requests_per_minute;
    if (l$max_requests_per_minute != lOther$max_requests_per_minute) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsStashBoxKeys$configuration$general$stashBoxes
    on Query$SettingsStashBoxKeys$configuration$general$stashBoxes {
  CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
    Query$SettingsStashBoxKeys$configuration$general$stashBoxes
  >
  get copyWith =>
      CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
  TRes
> {
  factory CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes(
    Query$SettingsStashBoxKeys$configuration$general$stashBoxes instance,
    TRes Function(Query$SettingsStashBoxKeys$configuration$general$stashBoxes)
    then,
  ) = _CopyWithImpl$Query$SettingsStashBoxKeys$configuration$general$stashBoxes;

  factory CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration$general$stashBoxes;

  TRes call({
    String? endpoint,
    String? api_key,
    String? name,
    int? max_requests_per_minute,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
  TRes
>
    implements
        CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
          TRes
        > {
  _CopyWithImpl$Query$SettingsStashBoxKeys$configuration$general$stashBoxes(
    this._instance,
    this._then,
  );

  final Query$SettingsStashBoxKeys$configuration$general$stashBoxes _instance;

  final TRes Function(
    Query$SettingsStashBoxKeys$configuration$general$stashBoxes,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? endpoint = _undefined,
    Object? api_key = _undefined,
    Object? name = _undefined,
    Object? max_requests_per_minute = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsStashBoxKeys$configuration$general$stashBoxes(
      endpoint: endpoint == _undefined || endpoint == null
          ? _instance.endpoint
          : (endpoint as String),
      api_key: api_key == _undefined || api_key == null
          ? _instance.api_key
          : (api_key as String),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      max_requests_per_minute:
          max_requests_per_minute == _undefined ||
              max_requests_per_minute == null
          ? _instance.max_requests_per_minute
          : (max_requests_per_minute as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
  TRes
>
    implements
        CopyWith$Query$SettingsStashBoxKeys$configuration$general$stashBoxes<
          TRes
        > {
  _CopyWithStubImpl$Query$SettingsStashBoxKeys$configuration$general$stashBoxes(
    this._res,
  );

  TRes _res;

  call({
    String? endpoint,
    String? api_key,
    String? name,
    int? max_requests_per_minute,
    String? $__typename,
  }) => _res;
}

class Query$SettingsDlnaStatus {
  Query$SettingsDlnaStatus({
    required this.dlnaStatus,
    this.$__typename = 'Query',
  });

  factory Query$SettingsDlnaStatus.fromJson(Map<String, dynamic> json) {
    final l$dlnaStatus = json['dlnaStatus'];
    final l$$__typename = json['__typename'];
    return Query$SettingsDlnaStatus(
      dlnaStatus: Query$SettingsDlnaStatus$dlnaStatus.fromJson(
        (l$dlnaStatus as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsDlnaStatus$dlnaStatus dlnaStatus;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$dlnaStatus = dlnaStatus;
    _resultData['dlnaStatus'] = l$dlnaStatus.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$dlnaStatus = dlnaStatus;
    final l$$__typename = $__typename;
    return Object.hashAll([l$dlnaStatus, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsDlnaStatus ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$dlnaStatus = dlnaStatus;
    final lOther$dlnaStatus = other.dlnaStatus;
    if (l$dlnaStatus != lOther$dlnaStatus) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsDlnaStatus
    on Query$SettingsDlnaStatus {
  CopyWith$Query$SettingsDlnaStatus<Query$SettingsDlnaStatus> get copyWith =>
      CopyWith$Query$SettingsDlnaStatus(this, (i) => i);
}

abstract class CopyWith$Query$SettingsDlnaStatus<TRes> {
  factory CopyWith$Query$SettingsDlnaStatus(
    Query$SettingsDlnaStatus instance,
    TRes Function(Query$SettingsDlnaStatus) then,
  ) = _CopyWithImpl$Query$SettingsDlnaStatus;

  factory CopyWith$Query$SettingsDlnaStatus.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsDlnaStatus;

  TRes call({
    Query$SettingsDlnaStatus$dlnaStatus? dlnaStatus,
    String? $__typename,
  });
  CopyWith$Query$SettingsDlnaStatus$dlnaStatus<TRes> get dlnaStatus;
}

class _CopyWithImpl$Query$SettingsDlnaStatus<TRes>
    implements CopyWith$Query$SettingsDlnaStatus<TRes> {
  _CopyWithImpl$Query$SettingsDlnaStatus(this._instance, this._then);

  final Query$SettingsDlnaStatus _instance;

  final TRes Function(Query$SettingsDlnaStatus) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? dlnaStatus = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsDlnaStatus(
      dlnaStatus: dlnaStatus == _undefined || dlnaStatus == null
          ? _instance.dlnaStatus
          : (dlnaStatus as Query$SettingsDlnaStatus$dlnaStatus),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsDlnaStatus$dlnaStatus<TRes> get dlnaStatus {
    final local$dlnaStatus = _instance.dlnaStatus;
    return CopyWith$Query$SettingsDlnaStatus$dlnaStatus(
      local$dlnaStatus,
      (e) => call(dlnaStatus: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsDlnaStatus<TRes>
    implements CopyWith$Query$SettingsDlnaStatus<TRes> {
  _CopyWithStubImpl$Query$SettingsDlnaStatus(this._res);

  TRes _res;

  call({
    Query$SettingsDlnaStatus$dlnaStatus? dlnaStatus,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsDlnaStatus$dlnaStatus<TRes> get dlnaStatus =>
      CopyWith$Query$SettingsDlnaStatus$dlnaStatus.stub(_res);
}

const documentNodeQuerySettingsDlnaStatus = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SettingsDlnaStatus'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'dlnaStatus'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'running'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'until'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'recentIPAddresses'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'allowedIPAddresses'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'ipAddress'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'until'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$SettingsDlnaStatus _parserFn$Query$SettingsDlnaStatus(
  Map<String, dynamic> data,
) => Query$SettingsDlnaStatus.fromJson(data);
typedef OnQueryComplete$Query$SettingsDlnaStatus = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SettingsDlnaStatus?,
);

class Options$Query$SettingsDlnaStatus
    extends graphql.QueryOptions<Query$SettingsDlnaStatus> {
  Options$Query$SettingsDlnaStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsDlnaStatus? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SettingsDlnaStatus? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$SettingsDlnaStatus(data),
               ),
         onError: onError,
         document: documentNodeQuerySettingsDlnaStatus,
         parserFn: _parserFn$Query$SettingsDlnaStatus,
       );

  final OnQueryComplete$Query$SettingsDlnaStatus? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SettingsDlnaStatus
    extends graphql.WatchQueryOptions<Query$SettingsDlnaStatus> {
  WatchOptions$Query$SettingsDlnaStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsDlnaStatus? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySettingsDlnaStatus,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SettingsDlnaStatus,
       );
}

class FetchMoreOptions$Query$SettingsDlnaStatus
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SettingsDlnaStatus({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQuerySettingsDlnaStatus,
       );
}

extension ClientExtension$Query$SettingsDlnaStatus on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SettingsDlnaStatus>>
  query$SettingsDlnaStatus([Options$Query$SettingsDlnaStatus? options]) async =>
      await this.query(options ?? Options$Query$SettingsDlnaStatus());

  graphql.ObservableQuery<Query$SettingsDlnaStatus>
  watchQuery$SettingsDlnaStatus([
    WatchOptions$Query$SettingsDlnaStatus? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SettingsDlnaStatus());

  void writeQuery$SettingsDlnaStatus({
    required Query$SettingsDlnaStatus data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQuerySettingsDlnaStatus,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SettingsDlnaStatus? readQuery$SettingsDlnaStatus({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQuerySettingsDlnaStatus,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SettingsDlnaStatus.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SettingsDlnaStatus>
useQuery$SettingsDlnaStatus([Options$Query$SettingsDlnaStatus? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$SettingsDlnaStatus());
graphql.ObservableQuery<Query$SettingsDlnaStatus>
useWatchQuery$SettingsDlnaStatus([
  WatchOptions$Query$SettingsDlnaStatus? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$SettingsDlnaStatus(),
);

class Query$SettingsDlnaStatus$Widget
    extends graphql_flutter.Query<Query$SettingsDlnaStatus> {
  Query$SettingsDlnaStatus$Widget({
    widgets.Key? key,
    Options$Query$SettingsDlnaStatus? options,
    required graphql_flutter.QueryBuilder<Query$SettingsDlnaStatus> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$SettingsDlnaStatus(),
         builder: builder,
       );
}

class Query$SettingsDlnaStatus$dlnaStatus {
  Query$SettingsDlnaStatus$dlnaStatus({
    required this.running,
    this.until,
    required this.recentIPAddresses,
    required this.allowedIPAddresses,
    this.$__typename = 'DLNAStatus',
  });

  factory Query$SettingsDlnaStatus$dlnaStatus.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$running = json['running'];
    final l$until = json['until'];
    final l$recentIPAddresses = json['recentIPAddresses'];
    final l$allowedIPAddresses = json['allowedIPAddresses'];
    final l$$__typename = json['__typename'];
    return Query$SettingsDlnaStatus$dlnaStatus(
      running: (l$running as bool),
      until: l$until == null ? null : timeFromJson(l$until),
      recentIPAddresses: (l$recentIPAddresses as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      allowedIPAddresses: (l$allowedIPAddresses as List<dynamic>)
          .map(
            (e) =>
                Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final bool running;

  final DateTime? until;

  final List<String> recentIPAddresses;

  final List<Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses>
  allowedIPAddresses;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$running = running;
    _resultData['running'] = l$running;
    final l$until = until;
    _resultData['until'] = l$until == null ? null : timeToJson(l$until);
    final l$recentIPAddresses = recentIPAddresses;
    _resultData['recentIPAddresses'] = l$recentIPAddresses
        .map((e) => e)
        .toList();
    final l$allowedIPAddresses = allowedIPAddresses;
    _resultData['allowedIPAddresses'] = l$allowedIPAddresses
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$running = running;
    final l$until = until;
    final l$recentIPAddresses = recentIPAddresses;
    final l$allowedIPAddresses = allowedIPAddresses;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$running,
      l$until,
      Object.hashAll(l$recentIPAddresses.map((v) => v)),
      Object.hashAll(l$allowedIPAddresses.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsDlnaStatus$dlnaStatus ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$running = running;
    final lOther$running = other.running;
    if (l$running != lOther$running) {
      return false;
    }
    final l$until = until;
    final lOther$until = other.until;
    if (l$until != lOther$until) {
      return false;
    }
    final l$recentIPAddresses = recentIPAddresses;
    final lOther$recentIPAddresses = other.recentIPAddresses;
    if (l$recentIPAddresses.length != lOther$recentIPAddresses.length) {
      return false;
    }
    for (int i = 0; i < l$recentIPAddresses.length; i++) {
      final l$recentIPAddresses$entry = l$recentIPAddresses[i];
      final lOther$recentIPAddresses$entry = lOther$recentIPAddresses[i];
      if (l$recentIPAddresses$entry != lOther$recentIPAddresses$entry) {
        return false;
      }
    }
    final l$allowedIPAddresses = allowedIPAddresses;
    final lOther$allowedIPAddresses = other.allowedIPAddresses;
    if (l$allowedIPAddresses.length != lOther$allowedIPAddresses.length) {
      return false;
    }
    for (int i = 0; i < l$allowedIPAddresses.length; i++) {
      final l$allowedIPAddresses$entry = l$allowedIPAddresses[i];
      final lOther$allowedIPAddresses$entry = lOther$allowedIPAddresses[i];
      if (l$allowedIPAddresses$entry != lOther$allowedIPAddresses$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsDlnaStatus$dlnaStatus
    on Query$SettingsDlnaStatus$dlnaStatus {
  CopyWith$Query$SettingsDlnaStatus$dlnaStatus<
    Query$SettingsDlnaStatus$dlnaStatus
  >
  get copyWith => CopyWith$Query$SettingsDlnaStatus$dlnaStatus(this, (i) => i);
}

abstract class CopyWith$Query$SettingsDlnaStatus$dlnaStatus<TRes> {
  factory CopyWith$Query$SettingsDlnaStatus$dlnaStatus(
    Query$SettingsDlnaStatus$dlnaStatus instance,
    TRes Function(Query$SettingsDlnaStatus$dlnaStatus) then,
  ) = _CopyWithImpl$Query$SettingsDlnaStatus$dlnaStatus;

  factory CopyWith$Query$SettingsDlnaStatus$dlnaStatus.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsDlnaStatus$dlnaStatus;

  TRes call({
    bool? running,
    DateTime? until,
    List<String>? recentIPAddresses,
    List<Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses>?
    allowedIPAddresses,
    String? $__typename,
  });
  TRes allowedIPAddresses(
    Iterable<Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses> Function(
      Iterable<
        CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<
          Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$SettingsDlnaStatus$dlnaStatus<TRes>
    implements CopyWith$Query$SettingsDlnaStatus$dlnaStatus<TRes> {
  _CopyWithImpl$Query$SettingsDlnaStatus$dlnaStatus(this._instance, this._then);

  final Query$SettingsDlnaStatus$dlnaStatus _instance;

  final TRes Function(Query$SettingsDlnaStatus$dlnaStatus) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? running = _undefined,
    Object? until = _undefined,
    Object? recentIPAddresses = _undefined,
    Object? allowedIPAddresses = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsDlnaStatus$dlnaStatus(
      running: running == _undefined || running == null
          ? _instance.running
          : (running as bool),
      until: until == _undefined ? _instance.until : (until as DateTime?),
      recentIPAddresses:
          recentIPAddresses == _undefined || recentIPAddresses == null
          ? _instance.recentIPAddresses
          : (recentIPAddresses as List<String>),
      allowedIPAddresses:
          allowedIPAddresses == _undefined || allowedIPAddresses == null
          ? _instance.allowedIPAddresses
          : (allowedIPAddresses
                as List<
                  Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses
                >),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes allowedIPAddresses(
    Iterable<Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses> Function(
      Iterable<
        CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<
          Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses
        >
      >,
    )
    _fn,
  ) => call(
    allowedIPAddresses: _fn(
      _instance.allowedIPAddresses.map(
        (e) => CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$SettingsDlnaStatus$dlnaStatus<TRes>
    implements CopyWith$Query$SettingsDlnaStatus$dlnaStatus<TRes> {
  _CopyWithStubImpl$Query$SettingsDlnaStatus$dlnaStatus(this._res);

  TRes _res;

  call({
    bool? running,
    DateTime? until,
    List<String>? recentIPAddresses,
    List<Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses>?
    allowedIPAddresses,
    String? $__typename,
  }) => _res;

  allowedIPAddresses(_fn) => _res;
}

class Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses {
  Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses({
    required this.ipAddress,
    this.until,
    this.$__typename = 'DLNAIP',
  });

  factory Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$ipAddress = json['ipAddress'];
    final l$until = json['until'];
    final l$$__typename = json['__typename'];
    return Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses(
      ipAddress: (l$ipAddress as String),
      until: l$until == null ? null : timeFromJson(l$until),
      $__typename: (l$$__typename as String),
    );
  }

  final String ipAddress;

  final DateTime? until;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$ipAddress = ipAddress;
    _resultData['ipAddress'] = l$ipAddress;
    final l$until = until;
    _resultData['until'] = l$until == null ? null : timeToJson(l$until);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$ipAddress = ipAddress;
    final l$until = until;
    final l$$__typename = $__typename;
    return Object.hashAll([l$ipAddress, l$until, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$ipAddress = ipAddress;
    final lOther$ipAddress = other.ipAddress;
    if (l$ipAddress != lOther$ipAddress) {
      return false;
    }
    final l$until = until;
    final lOther$until = other.until;
    if (l$until != lOther$until) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses
    on Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses {
  CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<
    Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses
  >
  get copyWith =>
      CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<
  TRes
> {
  factory CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses(
    Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses instance,
    TRes Function(Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses) then,
  ) = _CopyWithImpl$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses;

  factory CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses;

  TRes call({String? ipAddress, DateTime? until, String? $__typename});
}

class _CopyWithImpl$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<TRes>
    implements
        CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<TRes> {
  _CopyWithImpl$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses(
    this._instance,
    this._then,
  );

  final Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses _instance;

  final TRes Function(Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? ipAddress = _undefined,
    Object? until = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses(
      ipAddress: ipAddress == _undefined || ipAddress == null
          ? _instance.ipAddress
          : (ipAddress as String),
      until: until == _undefined ? _instance.until : (until as DateTime?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<
  TRes
>
    implements
        CopyWith$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses<TRes> {
  _CopyWithStubImpl$Query$SettingsDlnaStatus$dlnaStatus$allowedIPAddresses(
    this._res,
  );

  TRes _res;

  call({String? ipAddress, DateTime? until, String? $__typename}) => _res;
}

class Variables$Query$SettingsDirectory {
  factory Variables$Query$SettingsDirectory({String? path}) =>
      Variables$Query$SettingsDirectory._({if (path != null) r'path': path});

  Variables$Query$SettingsDirectory._(this._$data);

  factory Variables$Query$SettingsDirectory.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('path')) {
      final l$path = data['path'];
      result$data['path'] = (l$path as String?);
    }
    return Variables$Query$SettingsDirectory._(result$data);
  }

  Map<String, dynamic> _$data;

  String? get path => (_$data['path'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('path')) {
      final l$path = path;
      result$data['path'] = l$path;
    }
    return result$data;
  }

  CopyWith$Variables$Query$SettingsDirectory<Variables$Query$SettingsDirectory>
  get copyWith => CopyWith$Variables$Query$SettingsDirectory(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$SettingsDirectory ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (_$data.containsKey('path') != other._$data.containsKey('path')) {
      return false;
    }
    if (l$path != lOther$path) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$path = path;
    return Object.hashAll([_$data.containsKey('path') ? l$path : const {}]);
  }
}

abstract class CopyWith$Variables$Query$SettingsDirectory<TRes> {
  factory CopyWith$Variables$Query$SettingsDirectory(
    Variables$Query$SettingsDirectory instance,
    TRes Function(Variables$Query$SettingsDirectory) then,
  ) = _CopyWithImpl$Variables$Query$SettingsDirectory;

  factory CopyWith$Variables$Query$SettingsDirectory.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$SettingsDirectory;

  TRes call({String? path});
}

class _CopyWithImpl$Variables$Query$SettingsDirectory<TRes>
    implements CopyWith$Variables$Query$SettingsDirectory<TRes> {
  _CopyWithImpl$Variables$Query$SettingsDirectory(this._instance, this._then);

  final Variables$Query$SettingsDirectory _instance;

  final TRes Function(Variables$Query$SettingsDirectory) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? path = _undefined}) => _then(
    Variables$Query$SettingsDirectory._({
      ..._instance._$data,
      if (path != _undefined) 'path': (path as String?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$SettingsDirectory<TRes>
    implements CopyWith$Variables$Query$SettingsDirectory<TRes> {
  _CopyWithStubImpl$Variables$Query$SettingsDirectory(this._res);

  TRes _res;

  call({String? path}) => _res;
}

class Query$SettingsDirectory {
  Query$SettingsDirectory({
    required this.directory,
    this.$__typename = 'Query',
  });

  factory Query$SettingsDirectory.fromJson(Map<String, dynamic> json) {
    final l$directory = json['directory'];
    final l$$__typename = json['__typename'];
    return Query$SettingsDirectory(
      directory: Query$SettingsDirectory$directory.fromJson(
        (l$directory as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsDirectory$directory directory;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$directory = directory;
    _resultData['directory'] = l$directory.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$directory = directory;
    final l$$__typename = $__typename;
    return Object.hashAll([l$directory, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsDirectory || runtimeType != other.runtimeType) {
      return false;
    }
    final l$directory = directory;
    final lOther$directory = other.directory;
    if (l$directory != lOther$directory) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsDirectory on Query$SettingsDirectory {
  CopyWith$Query$SettingsDirectory<Query$SettingsDirectory> get copyWith =>
      CopyWith$Query$SettingsDirectory(this, (i) => i);
}

abstract class CopyWith$Query$SettingsDirectory<TRes> {
  factory CopyWith$Query$SettingsDirectory(
    Query$SettingsDirectory instance,
    TRes Function(Query$SettingsDirectory) then,
  ) = _CopyWithImpl$Query$SettingsDirectory;

  factory CopyWith$Query$SettingsDirectory.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsDirectory;

  TRes call({
    Query$SettingsDirectory$directory? directory,
    String? $__typename,
  });
  CopyWith$Query$SettingsDirectory$directory<TRes> get directory;
}

class _CopyWithImpl$Query$SettingsDirectory<TRes>
    implements CopyWith$Query$SettingsDirectory<TRes> {
  _CopyWithImpl$Query$SettingsDirectory(this._instance, this._then);

  final Query$SettingsDirectory _instance;

  final TRes Function(Query$SettingsDirectory) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? directory = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsDirectory(
      directory: directory == _undefined || directory == null
          ? _instance.directory
          : (directory as Query$SettingsDirectory$directory),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsDirectory$directory<TRes> get directory {
    final local$directory = _instance.directory;
    return CopyWith$Query$SettingsDirectory$directory(
      local$directory,
      (e) => call(directory: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsDirectory<TRes>
    implements CopyWith$Query$SettingsDirectory<TRes> {
  _CopyWithStubImpl$Query$SettingsDirectory(this._res);

  TRes _res;

  call({Query$SettingsDirectory$directory? directory, String? $__typename}) =>
      _res;

  CopyWith$Query$SettingsDirectory$directory<TRes> get directory =>
      CopyWith$Query$SettingsDirectory$directory.stub(_res);
}

const documentNodeQuerySettingsDirectory = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SettingsDirectory'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'path')),
          type: NamedTypeNode(
            name: NameNode(value: 'String'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'directory'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'path'),
                value: VariableNode(name: NameNode(value: 'path')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'path'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'parent'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'directories'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$SettingsDirectory _parserFn$Query$SettingsDirectory(
  Map<String, dynamic> data,
) => Query$SettingsDirectory.fromJson(data);
typedef OnQueryComplete$Query$SettingsDirectory = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SettingsDirectory?,
);

class Options$Query$SettingsDirectory
    extends graphql.QueryOptions<Query$SettingsDirectory> {
  Options$Query$SettingsDirectory({
    String? operationName,
    Variables$Query$SettingsDirectory? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsDirectory? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SettingsDirectory? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$SettingsDirectory(data),
               ),
         onError: onError,
         document: documentNodeQuerySettingsDirectory,
         parserFn: _parserFn$Query$SettingsDirectory,
       );

  final OnQueryComplete$Query$SettingsDirectory? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SettingsDirectory
    extends graphql.WatchQueryOptions<Query$SettingsDirectory> {
  WatchOptions$Query$SettingsDirectory({
    String? operationName,
    Variables$Query$SettingsDirectory? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsDirectory? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySettingsDirectory,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SettingsDirectory,
       );
}

class FetchMoreOptions$Query$SettingsDirectory
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SettingsDirectory({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$SettingsDirectory? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQuerySettingsDirectory,
       );
}

extension ClientExtension$Query$SettingsDirectory on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SettingsDirectory>> query$SettingsDirectory([
    Options$Query$SettingsDirectory? options,
  ]) async => await this.query(options ?? Options$Query$SettingsDirectory());

  graphql.ObservableQuery<Query$SettingsDirectory>
  watchQuery$SettingsDirectory([
    WatchOptions$Query$SettingsDirectory? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SettingsDirectory());

  void writeQuery$SettingsDirectory({
    required Query$SettingsDirectory data,
    Variables$Query$SettingsDirectory? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQuerySettingsDirectory,
      ),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SettingsDirectory? readQuery$SettingsDirectory({
    Variables$Query$SettingsDirectory? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQuerySettingsDirectory,
        ),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SettingsDirectory.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SettingsDirectory>
useQuery$SettingsDirectory([Options$Query$SettingsDirectory? options]) =>
    graphql_flutter.useQuery(options ?? Options$Query$SettingsDirectory());
graphql.ObservableQuery<Query$SettingsDirectory>
useWatchQuery$SettingsDirectory([
  WatchOptions$Query$SettingsDirectory? options,
]) => graphql_flutter.useWatchQuery(
  options ?? WatchOptions$Query$SettingsDirectory(),
);

class Query$SettingsDirectory$Widget
    extends graphql_flutter.Query<Query$SettingsDirectory> {
  Query$SettingsDirectory$Widget({
    widgets.Key? key,
    Options$Query$SettingsDirectory? options,
    required graphql_flutter.QueryBuilder<Query$SettingsDirectory> builder,
  }) : super(
         key: key,
         options: options ?? Options$Query$SettingsDirectory(),
         builder: builder,
       );
}

class Query$SettingsDirectory$directory {
  Query$SettingsDirectory$directory({
    required this.path,
    this.parent,
    required this.directories,
    this.$__typename = 'Directory',
  });

  factory Query$SettingsDirectory$directory.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$path = json['path'];
    final l$parent = json['parent'];
    final l$directories = json['directories'];
    final l$$__typename = json['__typename'];
    return Query$SettingsDirectory$directory(
      path: (l$path as String),
      parent: (l$parent as String?),
      directories: (l$directories as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String? parent;

  final List<String> directories;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$parent = parent;
    _resultData['parent'] = l$parent;
    final l$directories = directories;
    _resultData['directories'] = l$directories.map((e) => e).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$parent = parent;
    final l$directories = directories;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$path,
      l$parent,
      Object.hashAll(l$directories.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsDirectory$directory ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
      return false;
    }
    final l$parent = parent;
    final lOther$parent = other.parent;
    if (l$parent != lOther$parent) {
      return false;
    }
    final l$directories = directories;
    final lOther$directories = other.directories;
    if (l$directories.length != lOther$directories.length) {
      return false;
    }
    for (int i = 0; i < l$directories.length; i++) {
      final l$directories$entry = l$directories[i];
      final lOther$directories$entry = lOther$directories[i];
      if (l$directories$entry != lOther$directories$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsDirectory$directory
    on Query$SettingsDirectory$directory {
  CopyWith$Query$SettingsDirectory$directory<Query$SettingsDirectory$directory>
  get copyWith => CopyWith$Query$SettingsDirectory$directory(this, (i) => i);
}

abstract class CopyWith$Query$SettingsDirectory$directory<TRes> {
  factory CopyWith$Query$SettingsDirectory$directory(
    Query$SettingsDirectory$directory instance,
    TRes Function(Query$SettingsDirectory$directory) then,
  ) = _CopyWithImpl$Query$SettingsDirectory$directory;

  factory CopyWith$Query$SettingsDirectory$directory.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsDirectory$directory;

  TRes call({
    String? path,
    String? parent,
    List<String>? directories,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$SettingsDirectory$directory<TRes>
    implements CopyWith$Query$SettingsDirectory$directory<TRes> {
  _CopyWithImpl$Query$SettingsDirectory$directory(this._instance, this._then);

  final Query$SettingsDirectory$directory _instance;

  final TRes Function(Query$SettingsDirectory$directory) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? path = _undefined,
    Object? parent = _undefined,
    Object? directories = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsDirectory$directory(
      path: path == _undefined || path == null
          ? _instance.path
          : (path as String),
      parent: parent == _undefined ? _instance.parent : (parent as String?),
      directories: directories == _undefined || directories == null
          ? _instance.directories
          : (directories as List<String>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsDirectory$directory<TRes>
    implements CopyWith$Query$SettingsDirectory$directory<TRes> {
  _CopyWithStubImpl$Query$SettingsDirectory$directory(this._res);

  TRes _res;

  call({
    String? path,
    String? parent,
    List<String>? directories,
    String? $__typename,
  }) => _res;
}

class Variables$Query$SettingsValidateStashBox {
  factory Variables$Query$SettingsValidateStashBox({
    required Input$StashBoxInput input,
  }) => Variables$Query$SettingsValidateStashBox._({r'input': input});

  Variables$Query$SettingsValidateStashBox._(this._$data);

  factory Variables$Query$SettingsValidateStashBox.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$StashBoxInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Query$SettingsValidateStashBox._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$StashBoxInput get input => (_$data['input'] as Input$StashBoxInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Query$SettingsValidateStashBox<
    Variables$Query$SettingsValidateStashBox
  >
  get copyWith =>
      CopyWith$Variables$Query$SettingsValidateStashBox(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$SettingsValidateStashBox ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Query$SettingsValidateStashBox<TRes> {
  factory CopyWith$Variables$Query$SettingsValidateStashBox(
    Variables$Query$SettingsValidateStashBox instance,
    TRes Function(Variables$Query$SettingsValidateStashBox) then,
  ) = _CopyWithImpl$Variables$Query$SettingsValidateStashBox;

  factory CopyWith$Variables$Query$SettingsValidateStashBox.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$SettingsValidateStashBox;

  TRes call({Input$StashBoxInput? input});
}

class _CopyWithImpl$Variables$Query$SettingsValidateStashBox<TRes>
    implements CopyWith$Variables$Query$SettingsValidateStashBox<TRes> {
  _CopyWithImpl$Variables$Query$SettingsValidateStashBox(
    this._instance,
    this._then,
  );

  final Variables$Query$SettingsValidateStashBox _instance;

  final TRes Function(Variables$Query$SettingsValidateStashBox) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Query$SettingsValidateStashBox._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$StashBoxInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$SettingsValidateStashBox<TRes>
    implements CopyWith$Variables$Query$SettingsValidateStashBox<TRes> {
  _CopyWithStubImpl$Variables$Query$SettingsValidateStashBox(this._res);

  TRes _res;

  call({Input$StashBoxInput? input}) => _res;
}

class Query$SettingsValidateStashBox {
  Query$SettingsValidateStashBox({
    required this.validateStashBoxCredentials,
    this.$__typename = 'Query',
  });

  factory Query$SettingsValidateStashBox.fromJson(Map<String, dynamic> json) {
    final l$validateStashBoxCredentials = json['validateStashBoxCredentials'];
    final l$$__typename = json['__typename'];
    return Query$SettingsValidateStashBox(
      validateStashBoxCredentials:
          Query$SettingsValidateStashBox$validateStashBoxCredentials.fromJson(
            (l$validateStashBoxCredentials as Map<String, dynamic>),
          ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SettingsValidateStashBox$validateStashBoxCredentials
  validateStashBoxCredentials;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$validateStashBoxCredentials = validateStashBoxCredentials;
    _resultData['validateStashBoxCredentials'] = l$validateStashBoxCredentials
        .toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$validateStashBoxCredentials = validateStashBoxCredentials;
    final l$$__typename = $__typename;
    return Object.hashAll([l$validateStashBoxCredentials, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsValidateStashBox ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$validateStashBoxCredentials = validateStashBoxCredentials;
    final lOther$validateStashBoxCredentials =
        other.validateStashBoxCredentials;
    if (l$validateStashBoxCredentials != lOther$validateStashBoxCredentials) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsValidateStashBox
    on Query$SettingsValidateStashBox {
  CopyWith$Query$SettingsValidateStashBox<Query$SettingsValidateStashBox>
  get copyWith => CopyWith$Query$SettingsValidateStashBox(this, (i) => i);
}

abstract class CopyWith$Query$SettingsValidateStashBox<TRes> {
  factory CopyWith$Query$SettingsValidateStashBox(
    Query$SettingsValidateStashBox instance,
    TRes Function(Query$SettingsValidateStashBox) then,
  ) = _CopyWithImpl$Query$SettingsValidateStashBox;

  factory CopyWith$Query$SettingsValidateStashBox.stub(TRes res) =
      _CopyWithStubImpl$Query$SettingsValidateStashBox;

  TRes call({
    Query$SettingsValidateStashBox$validateStashBoxCredentials?
    validateStashBoxCredentials,
    String? $__typename,
  });
  CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials<TRes>
  get validateStashBoxCredentials;
}

class _CopyWithImpl$Query$SettingsValidateStashBox<TRes>
    implements CopyWith$Query$SettingsValidateStashBox<TRes> {
  _CopyWithImpl$Query$SettingsValidateStashBox(this._instance, this._then);

  final Query$SettingsValidateStashBox _instance;

  final TRes Function(Query$SettingsValidateStashBox) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? validateStashBoxCredentials = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsValidateStashBox(
      validateStashBoxCredentials:
          validateStashBoxCredentials == _undefined ||
              validateStashBoxCredentials == null
          ? _instance.validateStashBoxCredentials
          : (validateStashBoxCredentials
                as Query$SettingsValidateStashBox$validateStashBoxCredentials),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials<TRes>
  get validateStashBoxCredentials {
    final local$validateStashBoxCredentials =
        _instance.validateStashBoxCredentials;
    return CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials(
      local$validateStashBoxCredentials,
      (e) => call(validateStashBoxCredentials: e),
    );
  }
}

class _CopyWithStubImpl$Query$SettingsValidateStashBox<TRes>
    implements CopyWith$Query$SettingsValidateStashBox<TRes> {
  _CopyWithStubImpl$Query$SettingsValidateStashBox(this._res);

  TRes _res;

  call({
    Query$SettingsValidateStashBox$validateStashBoxCredentials?
    validateStashBoxCredentials,
    String? $__typename,
  }) => _res;

  CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials<TRes>
  get validateStashBoxCredentials =>
      CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials.stub(
        _res,
      );
}

const documentNodeQuerySettingsValidateStashBox = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SettingsValidateStashBox'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'StashBoxInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'validateStashBoxCredentials'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'valid'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'status'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$SettingsValidateStashBox _parserFn$Query$SettingsValidateStashBox(
  Map<String, dynamic> data,
) => Query$SettingsValidateStashBox.fromJson(data);
typedef OnQueryComplete$Query$SettingsValidateStashBox =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Query$SettingsValidateStashBox?,
    );

class Options$Query$SettingsValidateStashBox
    extends graphql.QueryOptions<Query$SettingsValidateStashBox> {
  Options$Query$SettingsValidateStashBox({
    String? operationName,
    required Variables$Query$SettingsValidateStashBox variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsValidateStashBox? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SettingsValidateStashBox? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null
                     ? null
                     : _parserFn$Query$SettingsValidateStashBox(data),
               ),
         onError: onError,
         document: documentNodeQuerySettingsValidateStashBox,
         parserFn: _parserFn$Query$SettingsValidateStashBox,
       );

  final OnQueryComplete$Query$SettingsValidateStashBox? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SettingsValidateStashBox
    extends graphql.WatchQueryOptions<Query$SettingsValidateStashBox> {
  WatchOptions$Query$SettingsValidateStashBox({
    String? operationName,
    required Variables$Query$SettingsValidateStashBox variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SettingsValidateStashBox? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySettingsValidateStashBox,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SettingsValidateStashBox,
       );
}

class FetchMoreOptions$Query$SettingsValidateStashBox
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SettingsValidateStashBox({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$SettingsValidateStashBox variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQuerySettingsValidateStashBox,
       );
}

extension ClientExtension$Query$SettingsValidateStashBox
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SettingsValidateStashBox>>
  query$SettingsValidateStashBox(
    Options$Query$SettingsValidateStashBox options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$SettingsValidateStashBox>
  watchQuery$SettingsValidateStashBox(
    WatchOptions$Query$SettingsValidateStashBox options,
  ) => this.watchQuery(options);

  void writeQuery$SettingsValidateStashBox({
    required Query$SettingsValidateStashBox data,
    required Variables$Query$SettingsValidateStashBox variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQuerySettingsValidateStashBox,
      ),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SettingsValidateStashBox? readQuery$SettingsValidateStashBox({
    required Variables$Query$SettingsValidateStashBox variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQuerySettingsValidateStashBox,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null
        ? null
        : Query$SettingsValidateStashBox.fromJson(result);
  }
}

graphql_flutter.QueryHookResult<Query$SettingsValidateStashBox>
useQuery$SettingsValidateStashBox(
  Options$Query$SettingsValidateStashBox options,
) => graphql_flutter.useQuery(options);
graphql.ObservableQuery<Query$SettingsValidateStashBox>
useWatchQuery$SettingsValidateStashBox(
  WatchOptions$Query$SettingsValidateStashBox options,
) => graphql_flutter.useWatchQuery(options);

class Query$SettingsValidateStashBox$Widget
    extends graphql_flutter.Query<Query$SettingsValidateStashBox> {
  Query$SettingsValidateStashBox$Widget({
    widgets.Key? key,
    required Options$Query$SettingsValidateStashBox options,
    required graphql_flutter.QueryBuilder<Query$SettingsValidateStashBox>
    builder,
  }) : super(key: key, options: options, builder: builder);
}

class Query$SettingsValidateStashBox$validateStashBoxCredentials {
  Query$SettingsValidateStashBox$validateStashBoxCredentials({
    required this.valid,
    required this.status,
    this.$__typename = 'StashBoxValidationResult',
  });

  factory Query$SettingsValidateStashBox$validateStashBoxCredentials.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$valid = json['valid'];
    final l$status = json['status'];
    final l$$__typename = json['__typename'];
    return Query$SettingsValidateStashBox$validateStashBoxCredentials(
      valid: (l$valid as bool),
      status: (l$status as String),
      $__typename: (l$$__typename as String),
    );
  }

  final bool valid;

  final String status;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$valid = valid;
    _resultData['valid'] = l$valid;
    final l$status = status;
    _resultData['status'] = l$status;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$valid = valid;
    final l$status = status;
    final l$$__typename = $__typename;
    return Object.hashAll([l$valid, l$status, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SettingsValidateStashBox$validateStashBoxCredentials ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$valid = valid;
    final lOther$valid = other.valid;
    if (l$valid != lOther$valid) {
      return false;
    }
    final l$status = status;
    final lOther$status = other.status;
    if (l$status != lOther$status) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$SettingsValidateStashBox$validateStashBoxCredentials
    on Query$SettingsValidateStashBox$validateStashBoxCredentials {
  CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials<
    Query$SettingsValidateStashBox$validateStashBoxCredentials
  >
  get copyWith =>
      CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials<
  TRes
> {
  factory CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials(
    Query$SettingsValidateStashBox$validateStashBoxCredentials instance,
    TRes Function(Query$SettingsValidateStashBox$validateStashBoxCredentials)
    then,
  ) = _CopyWithImpl$Query$SettingsValidateStashBox$validateStashBoxCredentials;

  factory CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials.stub(
    TRes res,
  ) = _CopyWithStubImpl$Query$SettingsValidateStashBox$validateStashBoxCredentials;

  TRes call({bool? valid, String? status, String? $__typename});
}

class _CopyWithImpl$Query$SettingsValidateStashBox$validateStashBoxCredentials<
  TRes
>
    implements
        CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials<
          TRes
        > {
  _CopyWithImpl$Query$SettingsValidateStashBox$validateStashBoxCredentials(
    this._instance,
    this._then,
  );

  final Query$SettingsValidateStashBox$validateStashBoxCredentials _instance;

  final TRes Function(
    Query$SettingsValidateStashBox$validateStashBoxCredentials,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? valid = _undefined,
    Object? status = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$SettingsValidateStashBox$validateStashBoxCredentials(
      valid: valid == _undefined || valid == null
          ? _instance.valid
          : (valid as bool),
      status: status == _undefined || status == null
          ? _instance.status
          : (status as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$SettingsValidateStashBox$validateStashBoxCredentials<
  TRes
>
    implements
        CopyWith$Query$SettingsValidateStashBox$validateStashBoxCredentials<
          TRes
        > {
  _CopyWithStubImpl$Query$SettingsValidateStashBox$validateStashBoxCredentials(
    this._res,
  );

  TRes _res;

  call({bool? valid, String? status, String? $__typename}) => _res;
}

class Variables$Mutation$SettingsConfigureGeneral {
  factory Variables$Mutation$SettingsConfigureGeneral({
    required Input$ConfigGeneralInput input,
  }) => Variables$Mutation$SettingsConfigureGeneral._({r'input': input});

  Variables$Mutation$SettingsConfigureGeneral._(this._$data);

  factory Variables$Mutation$SettingsConfigureGeneral.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ConfigGeneralInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SettingsConfigureGeneral._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ConfigGeneralInput get input =>
      (_$data['input'] as Input$ConfigGeneralInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$SettingsConfigureGeneral<
    Variables$Mutation$SettingsConfigureGeneral
  >
  get copyWith =>
      CopyWith$Variables$Mutation$SettingsConfigureGeneral(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SettingsConfigureGeneral ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$SettingsConfigureGeneral<TRes> {
  factory CopyWith$Variables$Mutation$SettingsConfigureGeneral(
    Variables$Mutation$SettingsConfigureGeneral instance,
    TRes Function(Variables$Mutation$SettingsConfigureGeneral) then,
  ) = _CopyWithImpl$Variables$Mutation$SettingsConfigureGeneral;

  factory CopyWith$Variables$Mutation$SettingsConfigureGeneral.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SettingsConfigureGeneral;

  TRes call({Input$ConfigGeneralInput? input});
}

class _CopyWithImpl$Variables$Mutation$SettingsConfigureGeneral<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureGeneral<TRes> {
  _CopyWithImpl$Variables$Mutation$SettingsConfigureGeneral(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SettingsConfigureGeneral _instance;

  final TRes Function(Variables$Mutation$SettingsConfigureGeneral) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$SettingsConfigureGeneral._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ConfigGeneralInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SettingsConfigureGeneral<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureGeneral<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SettingsConfigureGeneral(this._res);

  TRes _res;

  call({Input$ConfigGeneralInput? input}) => _res;
}

class Mutation$SettingsConfigureGeneral {
  Mutation$SettingsConfigureGeneral({
    required this.configureGeneral,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SettingsConfigureGeneral.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$configureGeneral = json['configureGeneral'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureGeneral(
      configureGeneral:
          Mutation$SettingsConfigureGeneral$configureGeneral.fromJson(
            (l$configureGeneral as Map<String, dynamic>),
          ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SettingsConfigureGeneral$configureGeneral configureGeneral;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configureGeneral = configureGeneral;
    _resultData['configureGeneral'] = l$configureGeneral.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configureGeneral = configureGeneral;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configureGeneral, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureGeneral ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configureGeneral = configureGeneral;
    final lOther$configureGeneral = other.configureGeneral;
    if (l$configureGeneral != lOther$configureGeneral) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureGeneral
    on Mutation$SettingsConfigureGeneral {
  CopyWith$Mutation$SettingsConfigureGeneral<Mutation$SettingsConfigureGeneral>
  get copyWith => CopyWith$Mutation$SettingsConfigureGeneral(this, (i) => i);
}

abstract class CopyWith$Mutation$SettingsConfigureGeneral<TRes> {
  factory CopyWith$Mutation$SettingsConfigureGeneral(
    Mutation$SettingsConfigureGeneral instance,
    TRes Function(Mutation$SettingsConfigureGeneral) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureGeneral;

  factory CopyWith$Mutation$SettingsConfigureGeneral.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SettingsConfigureGeneral;

  TRes call({
    Mutation$SettingsConfigureGeneral$configureGeneral? configureGeneral,
    String? $__typename,
  });
  CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral<TRes>
  get configureGeneral;
}

class _CopyWithImpl$Mutation$SettingsConfigureGeneral<TRes>
    implements CopyWith$Mutation$SettingsConfigureGeneral<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureGeneral(this._instance, this._then);

  final Mutation$SettingsConfigureGeneral _instance;

  final TRes Function(Mutation$SettingsConfigureGeneral) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureGeneral = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureGeneral(
      configureGeneral:
          configureGeneral == _undefined || configureGeneral == null
          ? _instance.configureGeneral
          : (configureGeneral
                as Mutation$SettingsConfigureGeneral$configureGeneral),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral<TRes>
  get configureGeneral {
    final local$configureGeneral = _instance.configureGeneral;
    return CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral(
      local$configureGeneral,
      (e) => call(configureGeneral: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SettingsConfigureGeneral<TRes>
    implements CopyWith$Mutation$SettingsConfigureGeneral<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureGeneral(this._res);

  TRes _res;

  call({
    Mutation$SettingsConfigureGeneral$configureGeneral? configureGeneral,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral<TRes>
  get configureGeneral =>
      CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral.stub(_res);
}

const documentNodeMutationSettingsConfigureGeneral = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SettingsConfigureGeneral'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ConfigGeneralInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configureGeneral'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'parallelTasks'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$SettingsConfigureGeneral _parserFn$Mutation$SettingsConfigureGeneral(
  Map<String, dynamic> data,
) => Mutation$SettingsConfigureGeneral.fromJson(data);
typedef OnMutationCompleted$Mutation$SettingsConfigureGeneral =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$SettingsConfigureGeneral?,
    );

class Options$Mutation$SettingsConfigureGeneral
    extends graphql.MutationOptions<Mutation$SettingsConfigureGeneral> {
  Options$Mutation$SettingsConfigureGeneral({
    String? operationName,
    required Variables$Mutation$SettingsConfigureGeneral variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureGeneral? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureGeneral? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureGeneral>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureGeneral(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureGeneral,
         parserFn: _parserFn$Mutation$SettingsConfigureGeneral,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureGeneral?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SettingsConfigureGeneral
    extends graphql.WatchQueryOptions<Mutation$SettingsConfigureGeneral> {
  WatchOptions$Mutation$SettingsConfigureGeneral({
    String? operationName,
    required Variables$Mutation$SettingsConfigureGeneral variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureGeneral? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSettingsConfigureGeneral,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SettingsConfigureGeneral,
       );
}

extension ClientExtension$Mutation$SettingsConfigureGeneral
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SettingsConfigureGeneral>>
  mutate$SettingsConfigureGeneral(
    Options$Mutation$SettingsConfigureGeneral options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SettingsConfigureGeneral>
  watchMutation$SettingsConfigureGeneral(
    WatchOptions$Mutation$SettingsConfigureGeneral options,
  ) => this.watchMutation(options);
}

class Mutation$SettingsConfigureGeneral$HookResult {
  Mutation$SettingsConfigureGeneral$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SettingsConfigureGeneral runMutation;

  final graphql.QueryResult<Mutation$SettingsConfigureGeneral> result;
}

Mutation$SettingsConfigureGeneral$HookResult
useMutation$SettingsConfigureGeneral([
  WidgetOptions$Mutation$SettingsConfigureGeneral? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SettingsConfigureGeneral(),
  );
  return Mutation$SettingsConfigureGeneral$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SettingsConfigureGeneral>
useWatchMutation$SettingsConfigureGeneral(
  WatchOptions$Mutation$SettingsConfigureGeneral options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SettingsConfigureGeneral
    extends graphql.MutationOptions<Mutation$SettingsConfigureGeneral> {
  WidgetOptions$Mutation$SettingsConfigureGeneral({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureGeneral? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureGeneral? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureGeneral>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureGeneral(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureGeneral,
         parserFn: _parserFn$Mutation$SettingsConfigureGeneral,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureGeneral?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SettingsConfigureGeneral =
    graphql.MultiSourceResult<Mutation$SettingsConfigureGeneral> Function(
      Variables$Mutation$SettingsConfigureGeneral, {
      Object? optimisticResult,
      Mutation$SettingsConfigureGeneral? typedOptimisticResult,
    });
typedef Builder$Mutation$SettingsConfigureGeneral = widgets.Widget Function(
  RunMutation$Mutation$SettingsConfigureGeneral,
  graphql.QueryResult<Mutation$SettingsConfigureGeneral>?,
);

class Mutation$SettingsConfigureGeneral$Widget
    extends graphql_flutter.Mutation<Mutation$SettingsConfigureGeneral> {
  Mutation$SettingsConfigureGeneral$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SettingsConfigureGeneral? options,
    required Builder$Mutation$SettingsConfigureGeneral builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SettingsConfigureGeneral(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$SettingsConfigureGeneral$configureGeneral {
  Mutation$SettingsConfigureGeneral$configureGeneral({
    required this.parallelTasks,
    this.$__typename = 'ConfigGeneralResult',
  });

  factory Mutation$SettingsConfigureGeneral$configureGeneral.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$parallelTasks = json['parallelTasks'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureGeneral$configureGeneral(
      parallelTasks: (l$parallelTasks as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int parallelTasks;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$parallelTasks = parallelTasks;
    _resultData['parallelTasks'] = l$parallelTasks;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$parallelTasks = parallelTasks;
    final l$$__typename = $__typename;
    return Object.hashAll([l$parallelTasks, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureGeneral$configureGeneral ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$parallelTasks = parallelTasks;
    final lOther$parallelTasks = other.parallelTasks;
    if (l$parallelTasks != lOther$parallelTasks) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureGeneral$configureGeneral
    on Mutation$SettingsConfigureGeneral$configureGeneral {
  CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral<
    Mutation$SettingsConfigureGeneral$configureGeneral
  >
  get copyWith => CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral<
  TRes
> {
  factory CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral(
    Mutation$SettingsConfigureGeneral$configureGeneral instance,
    TRes Function(Mutation$SettingsConfigureGeneral$configureGeneral) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureGeneral$configureGeneral;

  factory CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$SettingsConfigureGeneral$configureGeneral;

  TRes call({int? parallelTasks, String? $__typename});
}

class _CopyWithImpl$Mutation$SettingsConfigureGeneral$configureGeneral<TRes>
    implements
        CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureGeneral$configureGeneral(
    this._instance,
    this._then,
  );

  final Mutation$SettingsConfigureGeneral$configureGeneral _instance;

  final TRes Function(Mutation$SettingsConfigureGeneral$configureGeneral) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? parallelTasks = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureGeneral$configureGeneral(
      parallelTasks: parallelTasks == _undefined || parallelTasks == null
          ? _instance.parallelTasks
          : (parallelTasks as int),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SettingsConfigureGeneral$configureGeneral<TRes>
    implements
        CopyWith$Mutation$SettingsConfigureGeneral$configureGeneral<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureGeneral$configureGeneral(
    this._res,
  );

  TRes _res;

  call({int? parallelTasks, String? $__typename}) => _res;
}

class Variables$Mutation$SettingsConfigureInterface {
  factory Variables$Mutation$SettingsConfigureInterface({
    required Input$ConfigInterfaceInput input,
  }) => Variables$Mutation$SettingsConfigureInterface._({r'input': input});

  Variables$Mutation$SettingsConfigureInterface._(this._$data);

  factory Variables$Mutation$SettingsConfigureInterface.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ConfigInterfaceInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SettingsConfigureInterface._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ConfigInterfaceInput get input =>
      (_$data['input'] as Input$ConfigInterfaceInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$SettingsConfigureInterface<
    Variables$Mutation$SettingsConfigureInterface
  >
  get copyWith =>
      CopyWith$Variables$Mutation$SettingsConfigureInterface(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SettingsConfigureInterface ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$SettingsConfigureInterface<TRes> {
  factory CopyWith$Variables$Mutation$SettingsConfigureInterface(
    Variables$Mutation$SettingsConfigureInterface instance,
    TRes Function(Variables$Mutation$SettingsConfigureInterface) then,
  ) = _CopyWithImpl$Variables$Mutation$SettingsConfigureInterface;

  factory CopyWith$Variables$Mutation$SettingsConfigureInterface.stub(
    TRes res,
  ) = _CopyWithStubImpl$Variables$Mutation$SettingsConfigureInterface;

  TRes call({Input$ConfigInterfaceInput? input});
}

class _CopyWithImpl$Variables$Mutation$SettingsConfigureInterface<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureInterface<TRes> {
  _CopyWithImpl$Variables$Mutation$SettingsConfigureInterface(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SettingsConfigureInterface _instance;

  final TRes Function(Variables$Mutation$SettingsConfigureInterface) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$SettingsConfigureInterface._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ConfigInterfaceInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SettingsConfigureInterface<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureInterface<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SettingsConfigureInterface(this._res);

  TRes _res;

  call({Input$ConfigInterfaceInput? input}) => _res;
}

class Mutation$SettingsConfigureInterface {
  Mutation$SettingsConfigureInterface({
    required this.configureInterface,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SettingsConfigureInterface.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$configureInterface = json['configureInterface'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureInterface(
      configureInterface:
          Mutation$SettingsConfigureInterface$configureInterface.fromJson(
            (l$configureInterface as Map<String, dynamic>),
          ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SettingsConfigureInterface$configureInterface
  configureInterface;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configureInterface = configureInterface;
    _resultData['configureInterface'] = l$configureInterface.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configureInterface = configureInterface;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configureInterface, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureInterface ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configureInterface = configureInterface;
    final lOther$configureInterface = other.configureInterface;
    if (l$configureInterface != lOther$configureInterface) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureInterface
    on Mutation$SettingsConfigureInterface {
  CopyWith$Mutation$SettingsConfigureInterface<
    Mutation$SettingsConfigureInterface
  >
  get copyWith => CopyWith$Mutation$SettingsConfigureInterface(this, (i) => i);
}

abstract class CopyWith$Mutation$SettingsConfigureInterface<TRes> {
  factory CopyWith$Mutation$SettingsConfigureInterface(
    Mutation$SettingsConfigureInterface instance,
    TRes Function(Mutation$SettingsConfigureInterface) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureInterface;

  factory CopyWith$Mutation$SettingsConfigureInterface.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SettingsConfigureInterface;

  TRes call({
    Mutation$SettingsConfigureInterface$configureInterface? configureInterface,
    String? $__typename,
  });
  CopyWith$Mutation$SettingsConfigureInterface$configureInterface<TRes>
  get configureInterface;
}

class _CopyWithImpl$Mutation$SettingsConfigureInterface<TRes>
    implements CopyWith$Mutation$SettingsConfigureInterface<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureInterface(this._instance, this._then);

  final Mutation$SettingsConfigureInterface _instance;

  final TRes Function(Mutation$SettingsConfigureInterface) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureInterface = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureInterface(
      configureInterface:
          configureInterface == _undefined || configureInterface == null
          ? _instance.configureInterface
          : (configureInterface
                as Mutation$SettingsConfigureInterface$configureInterface),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SettingsConfigureInterface$configureInterface<TRes>
  get configureInterface {
    final local$configureInterface = _instance.configureInterface;
    return CopyWith$Mutation$SettingsConfigureInterface$configureInterface(
      local$configureInterface,
      (e) => call(configureInterface: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SettingsConfigureInterface<TRes>
    implements CopyWith$Mutation$SettingsConfigureInterface<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureInterface(this._res);

  TRes _res;

  call({
    Mutation$SettingsConfigureInterface$configureInterface? configureInterface,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SettingsConfigureInterface$configureInterface<TRes>
  get configureInterface =>
      CopyWith$Mutation$SettingsConfigureInterface$configureInterface.stub(
        _res,
      );
}

const documentNodeMutationSettingsConfigureInterface = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SettingsConfigureInterface'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ConfigInterfaceInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configureInterface'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'sfwContentMode'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$SettingsConfigureInterface
_parserFn$Mutation$SettingsConfigureInterface(Map<String, dynamic> data) =>
    Mutation$SettingsConfigureInterface.fromJson(data);
typedef OnMutationCompleted$Mutation$SettingsConfigureInterface =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$SettingsConfigureInterface?,
    );

class Options$Mutation$SettingsConfigureInterface
    extends graphql.MutationOptions<Mutation$SettingsConfigureInterface> {
  Options$Mutation$SettingsConfigureInterface({
    String? operationName,
    required Variables$Mutation$SettingsConfigureInterface variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureInterface? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureInterface? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureInterface>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureInterface(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureInterface,
         parserFn: _parserFn$Mutation$SettingsConfigureInterface,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureInterface?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SettingsConfigureInterface
    extends graphql.WatchQueryOptions<Mutation$SettingsConfigureInterface> {
  WatchOptions$Mutation$SettingsConfigureInterface({
    String? operationName,
    required Variables$Mutation$SettingsConfigureInterface variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureInterface? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSettingsConfigureInterface,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SettingsConfigureInterface,
       );
}

extension ClientExtension$Mutation$SettingsConfigureInterface
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SettingsConfigureInterface>>
  mutate$SettingsConfigureInterface(
    Options$Mutation$SettingsConfigureInterface options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SettingsConfigureInterface>
  watchMutation$SettingsConfigureInterface(
    WatchOptions$Mutation$SettingsConfigureInterface options,
  ) => this.watchMutation(options);
}

class Mutation$SettingsConfigureInterface$HookResult {
  Mutation$SettingsConfigureInterface$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SettingsConfigureInterface runMutation;

  final graphql.QueryResult<Mutation$SettingsConfigureInterface> result;
}

Mutation$SettingsConfigureInterface$HookResult
useMutation$SettingsConfigureInterface([
  WidgetOptions$Mutation$SettingsConfigureInterface? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SettingsConfigureInterface(),
  );
  return Mutation$SettingsConfigureInterface$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SettingsConfigureInterface>
useWatchMutation$SettingsConfigureInterface(
  WatchOptions$Mutation$SettingsConfigureInterface options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SettingsConfigureInterface
    extends graphql.MutationOptions<Mutation$SettingsConfigureInterface> {
  WidgetOptions$Mutation$SettingsConfigureInterface({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureInterface? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureInterface? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureInterface>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureInterface(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureInterface,
         parserFn: _parserFn$Mutation$SettingsConfigureInterface,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureInterface?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SettingsConfigureInterface =
    graphql.MultiSourceResult<Mutation$SettingsConfigureInterface> Function(
      Variables$Mutation$SettingsConfigureInterface, {
      Object? optimisticResult,
      Mutation$SettingsConfigureInterface? typedOptimisticResult,
    });
typedef Builder$Mutation$SettingsConfigureInterface = widgets.Widget Function(
  RunMutation$Mutation$SettingsConfigureInterface,
  graphql.QueryResult<Mutation$SettingsConfigureInterface>?,
);

class Mutation$SettingsConfigureInterface$Widget
    extends graphql_flutter.Mutation<Mutation$SettingsConfigureInterface> {
  Mutation$SettingsConfigureInterface$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SettingsConfigureInterface? options,
    required Builder$Mutation$SettingsConfigureInterface builder,
  }) : super(
         key: key,
         options:
             options ?? WidgetOptions$Mutation$SettingsConfigureInterface(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$SettingsConfigureInterface$configureInterface {
  Mutation$SettingsConfigureInterface$configureInterface({
    required this.sfwContentMode,
    this.$__typename = 'ConfigInterfaceResult',
  });

  factory Mutation$SettingsConfigureInterface$configureInterface.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$sfwContentMode = json['sfwContentMode'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureInterface$configureInterface(
      sfwContentMode: (l$sfwContentMode as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool sfwContentMode;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$sfwContentMode = sfwContentMode;
    _resultData['sfwContentMode'] = l$sfwContentMode;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$sfwContentMode = sfwContentMode;
    final l$$__typename = $__typename;
    return Object.hashAll([l$sfwContentMode, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureInterface$configureInterface ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$sfwContentMode = sfwContentMode;
    final lOther$sfwContentMode = other.sfwContentMode;
    if (l$sfwContentMode != lOther$sfwContentMode) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureInterface$configureInterface
    on Mutation$SettingsConfigureInterface$configureInterface {
  CopyWith$Mutation$SettingsConfigureInterface$configureInterface<
    Mutation$SettingsConfigureInterface$configureInterface
  >
  get copyWith =>
      CopyWith$Mutation$SettingsConfigureInterface$configureInterface(
        this,
        (i) => i,
      );
}

abstract class CopyWith$Mutation$SettingsConfigureInterface$configureInterface<
  TRes
> {
  factory CopyWith$Mutation$SettingsConfigureInterface$configureInterface(
    Mutation$SettingsConfigureInterface$configureInterface instance,
    TRes Function(Mutation$SettingsConfigureInterface$configureInterface) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureInterface$configureInterface;

  factory CopyWith$Mutation$SettingsConfigureInterface$configureInterface.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$SettingsConfigureInterface$configureInterface;

  TRes call({bool? sfwContentMode, String? $__typename});
}

class _CopyWithImpl$Mutation$SettingsConfigureInterface$configureInterface<TRes>
    implements
        CopyWith$Mutation$SettingsConfigureInterface$configureInterface<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureInterface$configureInterface(
    this._instance,
    this._then,
  );

  final Mutation$SettingsConfigureInterface$configureInterface _instance;

  final TRes Function(Mutation$SettingsConfigureInterface$configureInterface)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? sfwContentMode = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureInterface$configureInterface(
      sfwContentMode: sfwContentMode == _undefined || sfwContentMode == null
          ? _instance.sfwContentMode
          : (sfwContentMode as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SettingsConfigureInterface$configureInterface<
  TRes
>
    implements
        CopyWith$Mutation$SettingsConfigureInterface$configureInterface<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureInterface$configureInterface(
    this._res,
  );

  TRes _res;

  call({bool? sfwContentMode, String? $__typename}) => _res;
}

class Variables$Mutation$SettingsConfigureDlna {
  factory Variables$Mutation$SettingsConfigureDlna({
    required Input$ConfigDLNAInput input,
  }) => Variables$Mutation$SettingsConfigureDlna._({r'input': input});

  Variables$Mutation$SettingsConfigureDlna._(this._$data);

  factory Variables$Mutation$SettingsConfigureDlna.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ConfigDLNAInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SettingsConfigureDlna._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ConfigDLNAInput get input => (_$data['input'] as Input$ConfigDLNAInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$SettingsConfigureDlna<
    Variables$Mutation$SettingsConfigureDlna
  >
  get copyWith =>
      CopyWith$Variables$Mutation$SettingsConfigureDlna(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SettingsConfigureDlna ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$SettingsConfigureDlna<TRes> {
  factory CopyWith$Variables$Mutation$SettingsConfigureDlna(
    Variables$Mutation$SettingsConfigureDlna instance,
    TRes Function(Variables$Mutation$SettingsConfigureDlna) then,
  ) = _CopyWithImpl$Variables$Mutation$SettingsConfigureDlna;

  factory CopyWith$Variables$Mutation$SettingsConfigureDlna.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SettingsConfigureDlna;

  TRes call({Input$ConfigDLNAInput? input});
}

class _CopyWithImpl$Variables$Mutation$SettingsConfigureDlna<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureDlna<TRes> {
  _CopyWithImpl$Variables$Mutation$SettingsConfigureDlna(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SettingsConfigureDlna _instance;

  final TRes Function(Variables$Mutation$SettingsConfigureDlna) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$SettingsConfigureDlna._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ConfigDLNAInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SettingsConfigureDlna<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureDlna<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SettingsConfigureDlna(this._res);

  TRes _res;

  call({Input$ConfigDLNAInput? input}) => _res;
}

class Mutation$SettingsConfigureDlna {
  Mutation$SettingsConfigureDlna({
    required this.configureDLNA,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SettingsConfigureDlna.fromJson(Map<String, dynamic> json) {
    final l$configureDLNA = json['configureDLNA'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureDlna(
      configureDLNA: Mutation$SettingsConfigureDlna$configureDLNA.fromJson(
        (l$configureDLNA as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SettingsConfigureDlna$configureDLNA configureDLNA;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configureDLNA = configureDLNA;
    _resultData['configureDLNA'] = l$configureDLNA.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configureDLNA = configureDLNA;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configureDLNA, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureDlna ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configureDLNA = configureDLNA;
    final lOther$configureDLNA = other.configureDLNA;
    if (l$configureDLNA != lOther$configureDLNA) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureDlna
    on Mutation$SettingsConfigureDlna {
  CopyWith$Mutation$SettingsConfigureDlna<Mutation$SettingsConfigureDlna>
  get copyWith => CopyWith$Mutation$SettingsConfigureDlna(this, (i) => i);
}

abstract class CopyWith$Mutation$SettingsConfigureDlna<TRes> {
  factory CopyWith$Mutation$SettingsConfigureDlna(
    Mutation$SettingsConfigureDlna instance,
    TRes Function(Mutation$SettingsConfigureDlna) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureDlna;

  factory CopyWith$Mutation$SettingsConfigureDlna.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SettingsConfigureDlna;

  TRes call({
    Mutation$SettingsConfigureDlna$configureDLNA? configureDLNA,
    String? $__typename,
  });
  CopyWith$Mutation$SettingsConfigureDlna$configureDLNA<TRes> get configureDLNA;
}

class _CopyWithImpl$Mutation$SettingsConfigureDlna<TRes>
    implements CopyWith$Mutation$SettingsConfigureDlna<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureDlna(this._instance, this._then);

  final Mutation$SettingsConfigureDlna _instance;

  final TRes Function(Mutation$SettingsConfigureDlna) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureDLNA = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureDlna(
      configureDLNA: configureDLNA == _undefined || configureDLNA == null
          ? _instance.configureDLNA
          : (configureDLNA as Mutation$SettingsConfigureDlna$configureDLNA),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SettingsConfigureDlna$configureDLNA<TRes>
  get configureDLNA {
    final local$configureDLNA = _instance.configureDLNA;
    return CopyWith$Mutation$SettingsConfigureDlna$configureDLNA(
      local$configureDLNA,
      (e) => call(configureDLNA: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SettingsConfigureDlna<TRes>
    implements CopyWith$Mutation$SettingsConfigureDlna<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureDlna(this._res);

  TRes _res;

  call({
    Mutation$SettingsConfigureDlna$configureDLNA? configureDLNA,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SettingsConfigureDlna$configureDLNA<TRes>
  get configureDLNA =>
      CopyWith$Mutation$SettingsConfigureDlna$configureDLNA.stub(_res);
}

const documentNodeMutationSettingsConfigureDlna = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SettingsConfigureDlna'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ConfigDLNAInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configureDLNA'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'port'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$SettingsConfigureDlna _parserFn$Mutation$SettingsConfigureDlna(
  Map<String, dynamic> data,
) => Mutation$SettingsConfigureDlna.fromJson(data);
typedef OnMutationCompleted$Mutation$SettingsConfigureDlna =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$SettingsConfigureDlna?,
    );

class Options$Mutation$SettingsConfigureDlna
    extends graphql.MutationOptions<Mutation$SettingsConfigureDlna> {
  Options$Mutation$SettingsConfigureDlna({
    String? operationName,
    required Variables$Mutation$SettingsConfigureDlna variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureDlna? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureDlna? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureDlna>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureDlna(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureDlna,
         parserFn: _parserFn$Mutation$SettingsConfigureDlna,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureDlna?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SettingsConfigureDlna
    extends graphql.WatchQueryOptions<Mutation$SettingsConfigureDlna> {
  WatchOptions$Mutation$SettingsConfigureDlna({
    String? operationName,
    required Variables$Mutation$SettingsConfigureDlna variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureDlna? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSettingsConfigureDlna,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SettingsConfigureDlna,
       );
}

extension ClientExtension$Mutation$SettingsConfigureDlna
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SettingsConfigureDlna>>
  mutate$SettingsConfigureDlna(
    Options$Mutation$SettingsConfigureDlna options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SettingsConfigureDlna>
  watchMutation$SettingsConfigureDlna(
    WatchOptions$Mutation$SettingsConfigureDlna options,
  ) => this.watchMutation(options);
}

class Mutation$SettingsConfigureDlna$HookResult {
  Mutation$SettingsConfigureDlna$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SettingsConfigureDlna runMutation;

  final graphql.QueryResult<Mutation$SettingsConfigureDlna> result;
}

Mutation$SettingsConfigureDlna$HookResult useMutation$SettingsConfigureDlna([
  WidgetOptions$Mutation$SettingsConfigureDlna? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SettingsConfigureDlna(),
  );
  return Mutation$SettingsConfigureDlna$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SettingsConfigureDlna>
useWatchMutation$SettingsConfigureDlna(
  WatchOptions$Mutation$SettingsConfigureDlna options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SettingsConfigureDlna
    extends graphql.MutationOptions<Mutation$SettingsConfigureDlna> {
  WidgetOptions$Mutation$SettingsConfigureDlna({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureDlna? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureDlna? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureDlna>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureDlna(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureDlna,
         parserFn: _parserFn$Mutation$SettingsConfigureDlna,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureDlna?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SettingsConfigureDlna =
    graphql.MultiSourceResult<Mutation$SettingsConfigureDlna> Function(
      Variables$Mutation$SettingsConfigureDlna, {
      Object? optimisticResult,
      Mutation$SettingsConfigureDlna? typedOptimisticResult,
    });
typedef Builder$Mutation$SettingsConfigureDlna = widgets.Widget Function(
  RunMutation$Mutation$SettingsConfigureDlna,
  graphql.QueryResult<Mutation$SettingsConfigureDlna>?,
);

class Mutation$SettingsConfigureDlna$Widget
    extends graphql_flutter.Mutation<Mutation$SettingsConfigureDlna> {
  Mutation$SettingsConfigureDlna$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SettingsConfigureDlna? options,
    required Builder$Mutation$SettingsConfigureDlna builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SettingsConfigureDlna(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$SettingsConfigureDlna$configureDLNA {
  Mutation$SettingsConfigureDlna$configureDLNA({
    required this.port,
    this.$__typename = 'ConfigDLNAResult',
  });

  factory Mutation$SettingsConfigureDlna$configureDLNA.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$port = json['port'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureDlna$configureDLNA(
      port: (l$port as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int port;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$port = port;
    _resultData['port'] = l$port;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$port = port;
    final l$$__typename = $__typename;
    return Object.hashAll([l$port, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureDlna$configureDLNA ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$port = port;
    final lOther$port = other.port;
    if (l$port != lOther$port) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureDlna$configureDLNA
    on Mutation$SettingsConfigureDlna$configureDLNA {
  CopyWith$Mutation$SettingsConfigureDlna$configureDLNA<
    Mutation$SettingsConfigureDlna$configureDLNA
  >
  get copyWith =>
      CopyWith$Mutation$SettingsConfigureDlna$configureDLNA(this, (i) => i);
}

abstract class CopyWith$Mutation$SettingsConfigureDlna$configureDLNA<TRes> {
  factory CopyWith$Mutation$SettingsConfigureDlna$configureDLNA(
    Mutation$SettingsConfigureDlna$configureDLNA instance,
    TRes Function(Mutation$SettingsConfigureDlna$configureDLNA) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureDlna$configureDLNA;

  factory CopyWith$Mutation$SettingsConfigureDlna$configureDLNA.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SettingsConfigureDlna$configureDLNA;

  TRes call({int? port, String? $__typename});
}

class _CopyWithImpl$Mutation$SettingsConfigureDlna$configureDLNA<TRes>
    implements CopyWith$Mutation$SettingsConfigureDlna$configureDLNA<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureDlna$configureDLNA(
    this._instance,
    this._then,
  );

  final Mutation$SettingsConfigureDlna$configureDLNA _instance;

  final TRes Function(Mutation$SettingsConfigureDlna$configureDLNA) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? port = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$SettingsConfigureDlna$configureDLNA(
          port: port == _undefined || port == null
              ? _instance.port
              : (port as int),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl$Mutation$SettingsConfigureDlna$configureDLNA<TRes>
    implements CopyWith$Mutation$SettingsConfigureDlna$configureDLNA<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureDlna$configureDLNA(this._res);

  TRes _res;

  call({int? port, String? $__typename}) => _res;
}

class Variables$Mutation$SettingsConfigureScraping {
  factory Variables$Mutation$SettingsConfigureScraping({
    required Input$ConfigScrapingInput input,
  }) => Variables$Mutation$SettingsConfigureScraping._({r'input': input});

  Variables$Mutation$SettingsConfigureScraping._(this._$data);

  factory Variables$Mutation$SettingsConfigureScraping.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ConfigScrapingInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SettingsConfigureScraping._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ConfigScrapingInput get input =>
      (_$data['input'] as Input$ConfigScrapingInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$SettingsConfigureScraping<
    Variables$Mutation$SettingsConfigureScraping
  >
  get copyWith =>
      CopyWith$Variables$Mutation$SettingsConfigureScraping(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SettingsConfigureScraping ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$SettingsConfigureScraping<TRes> {
  factory CopyWith$Variables$Mutation$SettingsConfigureScraping(
    Variables$Mutation$SettingsConfigureScraping instance,
    TRes Function(Variables$Mutation$SettingsConfigureScraping) then,
  ) = _CopyWithImpl$Variables$Mutation$SettingsConfigureScraping;

  factory CopyWith$Variables$Mutation$SettingsConfigureScraping.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SettingsConfigureScraping;

  TRes call({Input$ConfigScrapingInput? input});
}

class _CopyWithImpl$Variables$Mutation$SettingsConfigureScraping<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureScraping<TRes> {
  _CopyWithImpl$Variables$Mutation$SettingsConfigureScraping(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SettingsConfigureScraping _instance;

  final TRes Function(Variables$Mutation$SettingsConfigureScraping) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$SettingsConfigureScraping._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ConfigScrapingInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SettingsConfigureScraping<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureScraping<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SettingsConfigureScraping(this._res);

  TRes _res;

  call({Input$ConfigScrapingInput? input}) => _res;
}

class Mutation$SettingsConfigureScraping {
  Mutation$SettingsConfigureScraping({
    required this.configureScraping,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SettingsConfigureScraping.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$configureScraping = json['configureScraping'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureScraping(
      configureScraping:
          Mutation$SettingsConfigureScraping$configureScraping.fromJson(
            (l$configureScraping as Map<String, dynamic>),
          ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SettingsConfigureScraping$configureScraping configureScraping;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configureScraping = configureScraping;
    _resultData['configureScraping'] = l$configureScraping.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configureScraping = configureScraping;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configureScraping, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureScraping ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configureScraping = configureScraping;
    final lOther$configureScraping = other.configureScraping;
    if (l$configureScraping != lOther$configureScraping) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureScraping
    on Mutation$SettingsConfigureScraping {
  CopyWith$Mutation$SettingsConfigureScraping<
    Mutation$SettingsConfigureScraping
  >
  get copyWith => CopyWith$Mutation$SettingsConfigureScraping(this, (i) => i);
}

abstract class CopyWith$Mutation$SettingsConfigureScraping<TRes> {
  factory CopyWith$Mutation$SettingsConfigureScraping(
    Mutation$SettingsConfigureScraping instance,
    TRes Function(Mutation$SettingsConfigureScraping) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureScraping;

  factory CopyWith$Mutation$SettingsConfigureScraping.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SettingsConfigureScraping;

  TRes call({
    Mutation$SettingsConfigureScraping$configureScraping? configureScraping,
    String? $__typename,
  });
  CopyWith$Mutation$SettingsConfigureScraping$configureScraping<TRes>
  get configureScraping;
}

class _CopyWithImpl$Mutation$SettingsConfigureScraping<TRes>
    implements CopyWith$Mutation$SettingsConfigureScraping<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureScraping(this._instance, this._then);

  final Mutation$SettingsConfigureScraping _instance;

  final TRes Function(Mutation$SettingsConfigureScraping) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureScraping = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureScraping(
      configureScraping:
          configureScraping == _undefined || configureScraping == null
          ? _instance.configureScraping
          : (configureScraping
                as Mutation$SettingsConfigureScraping$configureScraping),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SettingsConfigureScraping$configureScraping<TRes>
  get configureScraping {
    final local$configureScraping = _instance.configureScraping;
    return CopyWith$Mutation$SettingsConfigureScraping$configureScraping(
      local$configureScraping,
      (e) => call(configureScraping: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SettingsConfigureScraping<TRes>
    implements CopyWith$Mutation$SettingsConfigureScraping<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureScraping(this._res);

  TRes _res;

  call({
    Mutation$SettingsConfigureScraping$configureScraping? configureScraping,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SettingsConfigureScraping$configureScraping<TRes>
  get configureScraping =>
      CopyWith$Mutation$SettingsConfigureScraping$configureScraping.stub(_res);
}

const documentNodeMutationSettingsConfigureScraping = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SettingsConfigureScraping'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ConfigScrapingInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configureScraping'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scraperCertCheck'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$SettingsConfigureScraping _parserFn$Mutation$SettingsConfigureScraping(
  Map<String, dynamic> data,
) => Mutation$SettingsConfigureScraping.fromJson(data);
typedef OnMutationCompleted$Mutation$SettingsConfigureScraping =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$SettingsConfigureScraping?,
    );

class Options$Mutation$SettingsConfigureScraping
    extends graphql.MutationOptions<Mutation$SettingsConfigureScraping> {
  Options$Mutation$SettingsConfigureScraping({
    String? operationName,
    required Variables$Mutation$SettingsConfigureScraping variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureScraping? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureScraping? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureScraping>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureScraping(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureScraping,
         parserFn: _parserFn$Mutation$SettingsConfigureScraping,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureScraping?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SettingsConfigureScraping
    extends graphql.WatchQueryOptions<Mutation$SettingsConfigureScraping> {
  WatchOptions$Mutation$SettingsConfigureScraping({
    String? operationName,
    required Variables$Mutation$SettingsConfigureScraping variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureScraping? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSettingsConfigureScraping,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SettingsConfigureScraping,
       );
}

extension ClientExtension$Mutation$SettingsConfigureScraping
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SettingsConfigureScraping>>
  mutate$SettingsConfigureScraping(
    Options$Mutation$SettingsConfigureScraping options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SettingsConfigureScraping>
  watchMutation$SettingsConfigureScraping(
    WatchOptions$Mutation$SettingsConfigureScraping options,
  ) => this.watchMutation(options);
}

class Mutation$SettingsConfigureScraping$HookResult {
  Mutation$SettingsConfigureScraping$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SettingsConfigureScraping runMutation;

  final graphql.QueryResult<Mutation$SettingsConfigureScraping> result;
}

Mutation$SettingsConfigureScraping$HookResult
useMutation$SettingsConfigureScraping([
  WidgetOptions$Mutation$SettingsConfigureScraping? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SettingsConfigureScraping(),
  );
  return Mutation$SettingsConfigureScraping$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SettingsConfigureScraping>
useWatchMutation$SettingsConfigureScraping(
  WatchOptions$Mutation$SettingsConfigureScraping options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SettingsConfigureScraping
    extends graphql.MutationOptions<Mutation$SettingsConfigureScraping> {
  WidgetOptions$Mutation$SettingsConfigureScraping({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureScraping? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureScraping? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureScraping>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureScraping(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureScraping,
         parserFn: _parserFn$Mutation$SettingsConfigureScraping,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureScraping?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SettingsConfigureScraping =
    graphql.MultiSourceResult<Mutation$SettingsConfigureScraping> Function(
      Variables$Mutation$SettingsConfigureScraping, {
      Object? optimisticResult,
      Mutation$SettingsConfigureScraping? typedOptimisticResult,
    });
typedef Builder$Mutation$SettingsConfigureScraping = widgets.Widget Function(
  RunMutation$Mutation$SettingsConfigureScraping,
  graphql.QueryResult<Mutation$SettingsConfigureScraping>?,
);

class Mutation$SettingsConfigureScraping$Widget
    extends graphql_flutter.Mutation<Mutation$SettingsConfigureScraping> {
  Mutation$SettingsConfigureScraping$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SettingsConfigureScraping? options,
    required Builder$Mutation$SettingsConfigureScraping builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SettingsConfigureScraping(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$SettingsConfigureScraping$configureScraping {
  Mutation$SettingsConfigureScraping$configureScraping({
    required this.scraperCertCheck,
    this.$__typename = 'ConfigScrapingResult',
  });

  factory Mutation$SettingsConfigureScraping$configureScraping.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$scraperCertCheck = json['scraperCertCheck'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureScraping$configureScraping(
      scraperCertCheck: (l$scraperCertCheck as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool scraperCertCheck;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scraperCertCheck = scraperCertCheck;
    _resultData['scraperCertCheck'] = l$scraperCertCheck;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scraperCertCheck = scraperCertCheck;
    final l$$__typename = $__typename;
    return Object.hashAll([l$scraperCertCheck, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureScraping$configureScraping ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$scraperCertCheck = scraperCertCheck;
    final lOther$scraperCertCheck = other.scraperCertCheck;
    if (l$scraperCertCheck != lOther$scraperCertCheck) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureScraping$configureScraping
    on Mutation$SettingsConfigureScraping$configureScraping {
  CopyWith$Mutation$SettingsConfigureScraping$configureScraping<
    Mutation$SettingsConfigureScraping$configureScraping
  >
  get copyWith => CopyWith$Mutation$SettingsConfigureScraping$configureScraping(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Mutation$SettingsConfigureScraping$configureScraping<
  TRes
> {
  factory CopyWith$Mutation$SettingsConfigureScraping$configureScraping(
    Mutation$SettingsConfigureScraping$configureScraping instance,
    TRes Function(Mutation$SettingsConfigureScraping$configureScraping) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureScraping$configureScraping;

  factory CopyWith$Mutation$SettingsConfigureScraping$configureScraping.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$SettingsConfigureScraping$configureScraping;

  TRes call({bool? scraperCertCheck, String? $__typename});
}

class _CopyWithImpl$Mutation$SettingsConfigureScraping$configureScraping<TRes>
    implements
        CopyWith$Mutation$SettingsConfigureScraping$configureScraping<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureScraping$configureScraping(
    this._instance,
    this._then,
  );

  final Mutation$SettingsConfigureScraping$configureScraping _instance;

  final TRes Function(Mutation$SettingsConfigureScraping$configureScraping)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? scraperCertCheck = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureScraping$configureScraping(
      scraperCertCheck:
          scraperCertCheck == _undefined || scraperCertCheck == null
          ? _instance.scraperCertCheck
          : (scraperCertCheck as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SettingsConfigureScraping$configureScraping<
  TRes
>
    implements
        CopyWith$Mutation$SettingsConfigureScraping$configureScraping<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureScraping$configureScraping(
    this._res,
  );

  TRes _res;

  call({bool? scraperCertCheck, String? $__typename}) => _res;
}

class Variables$Mutation$SettingsConfigureDefaults {
  factory Variables$Mutation$SettingsConfigureDefaults({
    required Input$ConfigDefaultSettingsInput input,
  }) => Variables$Mutation$SettingsConfigureDefaults._({r'input': input});

  Variables$Mutation$SettingsConfigureDefaults._(this._$data);

  factory Variables$Mutation$SettingsConfigureDefaults.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$ConfigDefaultSettingsInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SettingsConfigureDefaults._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$ConfigDefaultSettingsInput get input =>
      (_$data['input'] as Input$ConfigDefaultSettingsInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith$Variables$Mutation$SettingsConfigureDefaults<
    Variables$Mutation$SettingsConfigureDefaults
  >
  get copyWith =>
      CopyWith$Variables$Mutation$SettingsConfigureDefaults(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SettingsConfigureDefaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith$Variables$Mutation$SettingsConfigureDefaults<TRes> {
  factory CopyWith$Variables$Mutation$SettingsConfigureDefaults(
    Variables$Mutation$SettingsConfigureDefaults instance,
    TRes Function(Variables$Mutation$SettingsConfigureDefaults) then,
  ) = _CopyWithImpl$Variables$Mutation$SettingsConfigureDefaults;

  factory CopyWith$Variables$Mutation$SettingsConfigureDefaults.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$SettingsConfigureDefaults;

  TRes call({Input$ConfigDefaultSettingsInput? input});
}

class _CopyWithImpl$Variables$Mutation$SettingsConfigureDefaults<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureDefaults<TRes> {
  _CopyWithImpl$Variables$Mutation$SettingsConfigureDefaults(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SettingsConfigureDefaults _instance;

  final TRes Function(Variables$Mutation$SettingsConfigureDefaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables$Mutation$SettingsConfigureDefaults._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input$ConfigDefaultSettingsInput),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SettingsConfigureDefaults<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureDefaults<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SettingsConfigureDefaults(this._res);

  TRes _res;

  call({Input$ConfigDefaultSettingsInput? input}) => _res;
}

class Mutation$SettingsConfigureDefaults {
  Mutation$SettingsConfigureDefaults({
    required this.configureDefaults,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SettingsConfigureDefaults.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$configureDefaults = json['configureDefaults'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureDefaults(
      configureDefaults:
          Mutation$SettingsConfigureDefaults$configureDefaults.fromJson(
            (l$configureDefaults as Map<String, dynamic>),
          ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SettingsConfigureDefaults$configureDefaults configureDefaults;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configureDefaults = configureDefaults;
    _resultData['configureDefaults'] = l$configureDefaults.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configureDefaults = configureDefaults;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configureDefaults, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureDefaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configureDefaults = configureDefaults;
    final lOther$configureDefaults = other.configureDefaults;
    if (l$configureDefaults != lOther$configureDefaults) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureDefaults
    on Mutation$SettingsConfigureDefaults {
  CopyWith$Mutation$SettingsConfigureDefaults<
    Mutation$SettingsConfigureDefaults
  >
  get copyWith => CopyWith$Mutation$SettingsConfigureDefaults(this, (i) => i);
}

abstract class CopyWith$Mutation$SettingsConfigureDefaults<TRes> {
  factory CopyWith$Mutation$SettingsConfigureDefaults(
    Mutation$SettingsConfigureDefaults instance,
    TRes Function(Mutation$SettingsConfigureDefaults) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureDefaults;

  factory CopyWith$Mutation$SettingsConfigureDefaults.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SettingsConfigureDefaults;

  TRes call({
    Mutation$SettingsConfigureDefaults$configureDefaults? configureDefaults,
    String? $__typename,
  });
  CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults<TRes>
  get configureDefaults;
}

class _CopyWithImpl$Mutation$SettingsConfigureDefaults<TRes>
    implements CopyWith$Mutation$SettingsConfigureDefaults<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureDefaults(this._instance, this._then);

  final Mutation$SettingsConfigureDefaults _instance;

  final TRes Function(Mutation$SettingsConfigureDefaults) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureDefaults = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureDefaults(
      configureDefaults:
          configureDefaults == _undefined || configureDefaults == null
          ? _instance.configureDefaults
          : (configureDefaults
                as Mutation$SettingsConfigureDefaults$configureDefaults),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults<TRes>
  get configureDefaults {
    final local$configureDefaults = _instance.configureDefaults;
    return CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults(
      local$configureDefaults,
      (e) => call(configureDefaults: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$SettingsConfigureDefaults<TRes>
    implements CopyWith$Mutation$SettingsConfigureDefaults<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureDefaults(this._res);

  TRes _res;

  call({
    Mutation$SettingsConfigureDefaults$configureDefaults? configureDefaults,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults<TRes>
  get configureDefaults =>
      CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults.stub(_res);
}

const documentNodeMutationSettingsConfigureDefaults = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SettingsConfigureDefaults'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'ConfigDefaultSettingsInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configureDefaults'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'deleteFile'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'deleteGenerated'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$SettingsConfigureDefaults _parserFn$Mutation$SettingsConfigureDefaults(
  Map<String, dynamic> data,
) => Mutation$SettingsConfigureDefaults.fromJson(data);
typedef OnMutationCompleted$Mutation$SettingsConfigureDefaults =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$SettingsConfigureDefaults?,
    );

class Options$Mutation$SettingsConfigureDefaults
    extends graphql.MutationOptions<Mutation$SettingsConfigureDefaults> {
  Options$Mutation$SettingsConfigureDefaults({
    String? operationName,
    required Variables$Mutation$SettingsConfigureDefaults variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureDefaults? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureDefaults? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureDefaults>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureDefaults(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureDefaults,
         parserFn: _parserFn$Mutation$SettingsConfigureDefaults,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureDefaults?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SettingsConfigureDefaults
    extends graphql.WatchQueryOptions<Mutation$SettingsConfigureDefaults> {
  WatchOptions$Mutation$SettingsConfigureDefaults({
    String? operationName,
    required Variables$Mutation$SettingsConfigureDefaults variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureDefaults? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSettingsConfigureDefaults,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SettingsConfigureDefaults,
       );
}

extension ClientExtension$Mutation$SettingsConfigureDefaults
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SettingsConfigureDefaults>>
  mutate$SettingsConfigureDefaults(
    Options$Mutation$SettingsConfigureDefaults options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SettingsConfigureDefaults>
  watchMutation$SettingsConfigureDefaults(
    WatchOptions$Mutation$SettingsConfigureDefaults options,
  ) => this.watchMutation(options);
}

class Mutation$SettingsConfigureDefaults$HookResult {
  Mutation$SettingsConfigureDefaults$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SettingsConfigureDefaults runMutation;

  final graphql.QueryResult<Mutation$SettingsConfigureDefaults> result;
}

Mutation$SettingsConfigureDefaults$HookResult
useMutation$SettingsConfigureDefaults([
  WidgetOptions$Mutation$SettingsConfigureDefaults? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SettingsConfigureDefaults(),
  );
  return Mutation$SettingsConfigureDefaults$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SettingsConfigureDefaults>
useWatchMutation$SettingsConfigureDefaults(
  WatchOptions$Mutation$SettingsConfigureDefaults options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SettingsConfigureDefaults
    extends graphql.MutationOptions<Mutation$SettingsConfigureDefaults> {
  WidgetOptions$Mutation$SettingsConfigureDefaults({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureDefaults? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureDefaults? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureDefaults>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureDefaults(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureDefaults,
         parserFn: _parserFn$Mutation$SettingsConfigureDefaults,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureDefaults?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SettingsConfigureDefaults =
    graphql.MultiSourceResult<Mutation$SettingsConfigureDefaults> Function(
      Variables$Mutation$SettingsConfigureDefaults, {
      Object? optimisticResult,
      Mutation$SettingsConfigureDefaults? typedOptimisticResult,
    });
typedef Builder$Mutation$SettingsConfigureDefaults = widgets.Widget Function(
  RunMutation$Mutation$SettingsConfigureDefaults,
  graphql.QueryResult<Mutation$SettingsConfigureDefaults>?,
);

class Mutation$SettingsConfigureDefaults$Widget
    extends graphql_flutter.Mutation<Mutation$SettingsConfigureDefaults> {
  Mutation$SettingsConfigureDefaults$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SettingsConfigureDefaults? options,
    required Builder$Mutation$SettingsConfigureDefaults builder,
  }) : super(
         key: key,
         options: options ?? WidgetOptions$Mutation$SettingsConfigureDefaults(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}

class Mutation$SettingsConfigureDefaults$configureDefaults {
  Mutation$SettingsConfigureDefaults$configureDefaults({
    this.deleteFile,
    this.deleteGenerated,
    this.$__typename = 'ConfigDefaultSettingsResult',
  });

  factory Mutation$SettingsConfigureDefaults$configureDefaults.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$deleteFile = json['deleteFile'];
    final l$deleteGenerated = json['deleteGenerated'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureDefaults$configureDefaults(
      deleteFile: (l$deleteFile as bool?),
      deleteGenerated: (l$deleteGenerated as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final bool? deleteFile;

  final bool? deleteGenerated;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$deleteFile = deleteFile;
    _resultData['deleteFile'] = l$deleteFile;
    final l$deleteGenerated = deleteGenerated;
    _resultData['deleteGenerated'] = l$deleteGenerated;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$deleteFile = deleteFile;
    final l$deleteGenerated = deleteGenerated;
    final l$$__typename = $__typename;
    return Object.hashAll([l$deleteFile, l$deleteGenerated, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureDefaults$configureDefaults ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$deleteFile = deleteFile;
    final lOther$deleteFile = other.deleteFile;
    if (l$deleteFile != lOther$deleteFile) {
      return false;
    }
    final l$deleteGenerated = deleteGenerated;
    final lOther$deleteGenerated = other.deleteGenerated;
    if (l$deleteGenerated != lOther$deleteGenerated) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureDefaults$configureDefaults
    on Mutation$SettingsConfigureDefaults$configureDefaults {
  CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults<
    Mutation$SettingsConfigureDefaults$configureDefaults
  >
  get copyWith => CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults(
    this,
    (i) => i,
  );
}

abstract class CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults<
  TRes
> {
  factory CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults(
    Mutation$SettingsConfigureDefaults$configureDefaults instance,
    TRes Function(Mutation$SettingsConfigureDefaults$configureDefaults) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureDefaults$configureDefaults;

  factory CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults.stub(
    TRes res,
  ) = _CopyWithStubImpl$Mutation$SettingsConfigureDefaults$configureDefaults;

  TRes call({bool? deleteFile, bool? deleteGenerated, String? $__typename});
}

class _CopyWithImpl$Mutation$SettingsConfigureDefaults$configureDefaults<TRes>
    implements
        CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureDefaults$configureDefaults(
    this._instance,
    this._then,
  );

  final Mutation$SettingsConfigureDefaults$configureDefaults _instance;

  final TRes Function(Mutation$SettingsConfigureDefaults$configureDefaults)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? deleteFile = _undefined,
    Object? deleteGenerated = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureDefaults$configureDefaults(
      deleteFile: deleteFile == _undefined
          ? _instance.deleteFile
          : (deleteFile as bool?),
      deleteGenerated: deleteGenerated == _undefined
          ? _instance.deleteGenerated
          : (deleteGenerated as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SettingsConfigureDefaults$configureDefaults<
  TRes
>
    implements
        CopyWith$Mutation$SettingsConfigureDefaults$configureDefaults<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureDefaults$configureDefaults(
    this._res,
  );

  TRes _res;

  call({bool? deleteFile, bool? deleteGenerated, String? $__typename}) => _res;
}

class Variables$Mutation$SettingsConfigureUiSetting {
  factory Variables$Mutation$SettingsConfigureUiSetting({
    required String key,
    Object? value,
  }) => Variables$Mutation$SettingsConfigureUiSetting._({
    r'key': key,
    if (value != null) r'value': value,
  });

  Variables$Mutation$SettingsConfigureUiSetting._(this._$data);

  factory Variables$Mutation$SettingsConfigureUiSetting.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$key = data['key'];
    result$data['key'] = (l$key as String);
    if (data.containsKey('value')) {
      final l$value = data['value'];
      result$data['value'] = l$value == null ? null : anyFromJson(l$value);
    }
    return Variables$Mutation$SettingsConfigureUiSetting._(result$data);
  }

  Map<String, dynamic> _$data;

  String get key => (_$data['key'] as String);

  Object? get value => (_$data['value'] as Object?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$key = key;
    result$data['key'] = l$key;
    if (_$data.containsKey('value')) {
      final l$value = value;
      result$data['value'] = l$value == null ? null : anyToJson(l$value);
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$SettingsConfigureUiSetting<
    Variables$Mutation$SettingsConfigureUiSetting
  >
  get copyWith =>
      CopyWith$Variables$Mutation$SettingsConfigureUiSetting(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$SettingsConfigureUiSetting ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$key = key;
    final lOther$key = other.key;
    if (l$key != lOther$key) {
      return false;
    }
    final l$value = value;
    final lOther$value = other.value;
    if (_$data.containsKey('value') != other._$data.containsKey('value')) {
      return false;
    }
    if (l$value != lOther$value) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$key = key;
    final l$value = value;
    return Object.hashAll([
      l$key,
      _$data.containsKey('value') ? l$value : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Mutation$SettingsConfigureUiSetting<TRes> {
  factory CopyWith$Variables$Mutation$SettingsConfigureUiSetting(
    Variables$Mutation$SettingsConfigureUiSetting instance,
    TRes Function(Variables$Mutation$SettingsConfigureUiSetting) then,
  ) = _CopyWithImpl$Variables$Mutation$SettingsConfigureUiSetting;

  factory CopyWith$Variables$Mutation$SettingsConfigureUiSetting.stub(
    TRes res,
  ) = _CopyWithStubImpl$Variables$Mutation$SettingsConfigureUiSetting;

  TRes call({String? key, Object? value});
}

class _CopyWithImpl$Variables$Mutation$SettingsConfigureUiSetting<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureUiSetting<TRes> {
  _CopyWithImpl$Variables$Mutation$SettingsConfigureUiSetting(
    this._instance,
    this._then,
  );

  final Variables$Mutation$SettingsConfigureUiSetting _instance;

  final TRes Function(Variables$Mutation$SettingsConfigureUiSetting) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? key = _undefined, Object? value = _undefined}) => _then(
    Variables$Mutation$SettingsConfigureUiSetting._({
      ..._instance._$data,
      if (key != _undefined && key != null) 'key': (key as String),
      if (value != _undefined) 'value': (value as Object?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$SettingsConfigureUiSetting<TRes>
    implements CopyWith$Variables$Mutation$SettingsConfigureUiSetting<TRes> {
  _CopyWithStubImpl$Variables$Mutation$SettingsConfigureUiSetting(this._res);

  TRes _res;

  call({String? key, Object? value}) => _res;
}

class Mutation$SettingsConfigureUiSetting {
  Mutation$SettingsConfigureUiSetting({
    required this.configureUISetting,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SettingsConfigureUiSetting.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$configureUISetting = json['configureUISetting'];
    final l$$__typename = json['__typename'];
    return Mutation$SettingsConfigureUiSetting(
      configureUISetting: mapFromJson(l$configureUISetting),
      $__typename: (l$$__typename as String),
    );
  }

  final Map<String, dynamic> configureUISetting;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$configureUISetting = configureUISetting;
    _resultData['configureUISetting'] = mapToJson(l$configureUISetting);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$configureUISetting = configureUISetting;
    final l$$__typename = $__typename;
    return Object.hashAll([l$configureUISetting, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SettingsConfigureUiSetting ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$configureUISetting = configureUISetting;
    final lOther$configureUISetting = other.configureUISetting;
    if (l$configureUISetting != lOther$configureUISetting) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Mutation$SettingsConfigureUiSetting
    on Mutation$SettingsConfigureUiSetting {
  CopyWith$Mutation$SettingsConfigureUiSetting<
    Mutation$SettingsConfigureUiSetting
  >
  get copyWith => CopyWith$Mutation$SettingsConfigureUiSetting(this, (i) => i);
}

abstract class CopyWith$Mutation$SettingsConfigureUiSetting<TRes> {
  factory CopyWith$Mutation$SettingsConfigureUiSetting(
    Mutation$SettingsConfigureUiSetting instance,
    TRes Function(Mutation$SettingsConfigureUiSetting) then,
  ) = _CopyWithImpl$Mutation$SettingsConfigureUiSetting;

  factory CopyWith$Mutation$SettingsConfigureUiSetting.stub(TRes res) =
      _CopyWithStubImpl$Mutation$SettingsConfigureUiSetting;

  TRes call({Map<String, dynamic>? configureUISetting, String? $__typename});
}

class _CopyWithImpl$Mutation$SettingsConfigureUiSetting<TRes>
    implements CopyWith$Mutation$SettingsConfigureUiSetting<TRes> {
  _CopyWithImpl$Mutation$SettingsConfigureUiSetting(this._instance, this._then);

  final Mutation$SettingsConfigureUiSetting _instance;

  final TRes Function(Mutation$SettingsConfigureUiSetting) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? configureUISetting = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$SettingsConfigureUiSetting(
      configureUISetting:
          configureUISetting == _undefined || configureUISetting == null
          ? _instance.configureUISetting
          : (configureUISetting as Map<String, dynamic>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$SettingsConfigureUiSetting<TRes>
    implements CopyWith$Mutation$SettingsConfigureUiSetting<TRes> {
  _CopyWithStubImpl$Mutation$SettingsConfigureUiSetting(this._res);

  TRes _res;

  call({Map<String, dynamic>? configureUISetting, String? $__typename}) => _res;
}

const documentNodeMutationSettingsConfigureUiSetting = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SettingsConfigureUiSetting'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'key')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'value')),
          type: NamedTypeNode(name: NameNode(value: 'Any'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'configureUISetting'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'key'),
                value: VariableNode(name: NameNode(value: 'key')),
              ),
              ArgumentNode(
                name: NameNode(value: 'value'),
                value: VariableNode(name: NameNode(value: 'value')),
              ),
            ],
            directives: [],
            selectionSet: null,
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$SettingsConfigureUiSetting
_parserFn$Mutation$SettingsConfigureUiSetting(Map<String, dynamic> data) =>
    Mutation$SettingsConfigureUiSetting.fromJson(data);
typedef OnMutationCompleted$Mutation$SettingsConfigureUiSetting =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$SettingsConfigureUiSetting?,
    );

class Options$Mutation$SettingsConfigureUiSetting
    extends graphql.MutationOptions<Mutation$SettingsConfigureUiSetting> {
  Options$Mutation$SettingsConfigureUiSetting({
    String? operationName,
    required Variables$Mutation$SettingsConfigureUiSetting variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureUiSetting? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureUiSetting? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureUiSetting>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureUiSetting(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureUiSetting,
         parserFn: _parserFn$Mutation$SettingsConfigureUiSetting,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureUiSetting?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SettingsConfigureUiSetting
    extends graphql.WatchQueryOptions<Mutation$SettingsConfigureUiSetting> {
  WatchOptions$Mutation$SettingsConfigureUiSetting({
    String? operationName,
    required Variables$Mutation$SettingsConfigureUiSetting variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureUiSetting? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSettingsConfigureUiSetting,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SettingsConfigureUiSetting,
       );
}

extension ClientExtension$Mutation$SettingsConfigureUiSetting
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SettingsConfigureUiSetting>>
  mutate$SettingsConfigureUiSetting(
    Options$Mutation$SettingsConfigureUiSetting options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SettingsConfigureUiSetting>
  watchMutation$SettingsConfigureUiSetting(
    WatchOptions$Mutation$SettingsConfigureUiSetting options,
  ) => this.watchMutation(options);
}

class Mutation$SettingsConfigureUiSetting$HookResult {
  Mutation$SettingsConfigureUiSetting$HookResult(this.runMutation, this.result);

  final RunMutation$Mutation$SettingsConfigureUiSetting runMutation;

  final graphql.QueryResult<Mutation$SettingsConfigureUiSetting> result;
}

Mutation$SettingsConfigureUiSetting$HookResult
useMutation$SettingsConfigureUiSetting([
  WidgetOptions$Mutation$SettingsConfigureUiSetting? options,
]) {
  final result = graphql_flutter.useMutation(
    options ?? WidgetOptions$Mutation$SettingsConfigureUiSetting(),
  );
  return Mutation$SettingsConfigureUiSetting$HookResult(
    (variables, {optimisticResult, typedOptimisticResult}) =>
        result.runMutation(
          variables.toJson(),
          optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
        ),
    result.result,
  );
}

graphql.ObservableQuery<Mutation$SettingsConfigureUiSetting>
useWatchMutation$SettingsConfigureUiSetting(
  WatchOptions$Mutation$SettingsConfigureUiSetting options,
) => graphql_flutter.useWatchMutation(options);

class WidgetOptions$Mutation$SettingsConfigureUiSetting
    extends graphql.MutationOptions<Mutation$SettingsConfigureUiSetting> {
  WidgetOptions$Mutation$SettingsConfigureUiSetting({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SettingsConfigureUiSetting? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SettingsConfigureUiSetting? onCompleted,
    graphql.OnMutationUpdate<Mutation$SettingsConfigureUiSetting>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$SettingsConfigureUiSetting(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSettingsConfigureUiSetting,
         parserFn: _parserFn$Mutation$SettingsConfigureUiSetting,
       );

  final OnMutationCompleted$Mutation$SettingsConfigureUiSetting?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

typedef RunMutation$Mutation$SettingsConfigureUiSetting =
    graphql.MultiSourceResult<Mutation$SettingsConfigureUiSetting> Function(
      Variables$Mutation$SettingsConfigureUiSetting, {
      Object? optimisticResult,
      Mutation$SettingsConfigureUiSetting? typedOptimisticResult,
    });
typedef Builder$Mutation$SettingsConfigureUiSetting = widgets.Widget Function(
  RunMutation$Mutation$SettingsConfigureUiSetting,
  graphql.QueryResult<Mutation$SettingsConfigureUiSetting>?,
);

class Mutation$SettingsConfigureUiSetting$Widget
    extends graphql_flutter.Mutation<Mutation$SettingsConfigureUiSetting> {
  Mutation$SettingsConfigureUiSetting$Widget({
    widgets.Key? key,
    WidgetOptions$Mutation$SettingsConfigureUiSetting? options,
    required Builder$Mutation$SettingsConfigureUiSetting builder,
  }) : super(
         key: key,
         options:
             options ?? WidgetOptions$Mutation$SettingsConfigureUiSetting(),
         builder: (run, result) => builder(
           (variables, {optimisticResult, typedOptimisticResult}) => run(
             variables.toJson(),
             optimisticResult:
                 optimisticResult ?? typedOptimisticResult?.toJson(),
           ),
           result,
         ),
       );
}
