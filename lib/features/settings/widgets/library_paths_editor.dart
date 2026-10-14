import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../../l10n/app_localizations.dart';

/// Library folder list (`general.stashes`): view only (D107). The folders
/// and their skip flags are shown; changes are made in the Stash web
/// interface. Settings never writes `stashes`.
class LibraryPathsEditor extends StatelessWidget {
  const LibraryPathsEditor({
    super.key,
    required this.label,
    required this.desc,
    required this.paths,
  });

  final String label;
  final String? desc;
  final List<LibraryPath> paths;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ListTile(
          title: Text(label),
          subtitle: desc == null ? null : Text(desc!),
        ),
        if (paths.isEmpty)
          ListTile(
            leading: const Icon(Icons.folder_off_outlined),
            title: Text(l.settingsLibraryNoFolders),
          ),
        for (int i = 0; i < paths.length; i++)
          ListTile(
            key: ValueKey<String>('library-path-$i'),
            leading: const Icon(Icons.folder_outlined),
            title: Text(paths[i].path),
            subtitle: paths[i].excludeVideo || paths[i].excludeImage
                ? Text(
                    <String>[
                      if (paths[i].excludeVideo) l.settingsLibraryExcludeVideo,
                      if (paths[i].excludeImage) l.settingsLibraryExcludeImage,
                    ].join(' · '),
                  )
                : null,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space4,
            StashTokens.space3,
          ),
          child: Text(
            l.settingsLibraryChangeInWebInterface,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
