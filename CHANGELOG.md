# Changelog

All notable changes to Toasty Stash are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project intends to use [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.1.0] - 2026-12-25

### Added
- Play all: play any list of videos from the top, or start at one with “Play from here”.
- Slideshow button on image lists and gallery pages.

### Changed
- Reels controls hide while you watch. Tap to bring them back, or turn this off in Settings.
- Reels loads again after you sign in again or switch servers.
- Videos pause when you leave the app, and you come back to where you were.
- Home loads its chips ahead, so they open faster.
- If Stash blocks an address or proxy, the app names the setting.

## [1.0.1] - 2026-11-15

### Changed
- Newer Stash servers are accepted: the app no longer stops at the newest version it was tested with.
- A server older than v0.30.0 is no longer refused: the app connects and shows a notice that can be dismissed. Only a server whose version cannot be read is refused.

## [1.0.0] - 2026-11-01

First stable release. Toasty Stash is an Android app for phones and tablets that browses and plays a Stash server's library.

### Added
- Setup: connect to a Stash server (tested with v0.31.1) by address or with a local-network scan, with sign-in, HTTPS, reverse proxy support and a certificate review step. Client certificates are not supported. Several servers can be saved and switched in Settings, and Find my server can move a saved server to a new address.
- For you: a feed ranked by likes and viewing, shared across Home, Reels and Feed. A Customize panel sets the mix with weight sliders, presets, a learning-speed control and a switch that pauses learning. Every card menu has More like this and Less like this.
- Home: a chip row built from the saved front-page rows in the Stash web UI, a gallery shelf and recently added rows, and search across scenes, galleries, images, performers, studios, tags, groups and markers.
- Browse: lists of all eight kinds with filters, saved filters and sorting. Each list remembers its last sort, and a Random sort has a Reshuffle button. A hub page collects modules such as saved filters, recently added, continue watching, top rated, random picks and library stats.
- Reels: full-screen vertical video with double-tap to like, a volume control, and separate Sort by and Filter windows. The filter picker lists saved filters, performers, studios, tags and groups.
- Feed: scenes and galleries with muted previews in the list and full-screen playback with sound on tap. Gallery posts open in Theater, the gallery page or the image viewer, as set in Settings.
- Player: a watch page with an action row, marker chapters on the seek bar, zoom, speed and captions, swipe gestures for brightness and volume, and double-tap to skip 10 seconds. Up next keeps playing For you suggestions. A setting chooses whether to ask, always continue or always start over when a scene was partly watched.
- Mini player: swipe a video down to dock it in a floating window that can be resized, snaps to a corner and keeps playing while browsing.
- Galleries: a Theater view and an image viewer with swiping, zoom, slideshow and a position line split into segments (tap to jump, drag to scrub). Grid sizes are 4, 6, 9 and 12, and images sort by file name in natural order.
- Performer, studio, tag and group pages with a header, stats, a favorite button and chips for Videos, Galleries and more over a grid that keeps loading.
- Cards: hold a thumbnail to preview it, and previews play on their own in single-column lists. One card menu is shared by Home, Browse and Feed.
- Editing: edit and delete for all eight kinds, and create for performers, studios, tags, groups, galleries and markers, with performer, tag and link pickers that load more names while scrolling.
- Server tools: server settings, running and stopping server tasks, a view-only server log, and statistics.
- Offline: when the server cannot be reached, loaded content stays on screen and reloads once the server answers.
- Settings for playback, Feed, Reels, appearance themes, haptics, and Data & storage cache controls.
- Support: the Support page links to Patreon.
- No ads, no analytics, no tracking.

### Since 1.0.0-beta.5
- About: a Support the app row opens the Support page, which links to Patreon.
- Launch: the splash stays up until Home is ready behind it (at most 1.5 s longer) and then shows it in place, with no slide. First-run setup opens the same way. Home chips appear in place and the For you preview starts once the splash is gone.
- Photo set grids: the full resolution switch and the grid size are one shared choice, the last one set in any photo set grid, whether the set was opened from Home, Feed or Browse, and they stay after a restart.
- Photo viewer: switching from a single image to the grid before the thumbnails load no longer flashes a dark frame.
- Double-tap seek: the marker and the screen reader show only the signed number again (+10, −10, adding up on repeated double taps), with no words.
- Feed: picking a saved filter that has search text adds a search chip for that type (Scenes or Galleries) in the Filter window; typing in the search box removes it. Saving from the Feed keeps the search in effect.
- Saved filters in the Feed and Browse: a name search box appears when a list has more than 10 filters.
- Feed: saved filters. A Saved chip in the Filter window lists the server's saved filters, with separate lists for Scenes and Galleries; picking one applies its conditions, and the current Feed filter can be saved, renamed or deleted with the same dialogs as Browse.
- Browse: the preset quick chips (Unorganized, Has markers, 4K, Unplayed, O-count and the rest) are removed. Active filters show in one row only when a filter is on, and the filter panel strip shows only the selected filters plus Saved. The Feed filter window works the same way.
- Two- and three-button switches (Feed Scenes and Galleries, sort direction, Grid, List and Wall, and others) take only the width of their buttons.
- Studio pages: a Performers chip after Images lists the studio's performers. About is a bordered row at the top of the page that opens and closes; it is closed each time the page opens, and the About chip is gone from studio pages. Tag, group and performer pages are unchanged.
- Reels: the Filter window is rebuilt around one search field that finds titles, performers, studios, tags and groups. Title, Performers, Studios, Tags and Groups each open a list inside the window with includes, includes all and excludes, and names show their scene count. Length, Orientation, Favorites, Unwatched and Recently added follow, and More filters holds Rating, Resolution, Organized, Has markers, Interactive and Favorite performer. Active filters stay as chips, folded to two lines with +N more.
- Reels: the current filter can be saved, and saved filters renamed or deleted, from the Filter window. Choosing a saved filter keeps the other filters; its own conditions are edited in Browse.
- Browse: the Resumable quick filter. A saved filter that uses it still shows it as an applied condition that can be edited or removed.
- Reels: the quick filters, their pins and the Reels quick filters card in Settings. A quick filter that was on before the update stays on as a normal filter.
- Saved filters: the Save and Rename name dialog fits a phone in landscape with the keyboard up, and shows the name field when it opens.
- Feed and Browse filter pages stay usable on a phone in landscape with the keyboard up: the page scrolls as one so the field and Apply can be reached.
- Saved filters: after a rename or delete in one screen, the active saved filter name updates in the others.
- Feed: on a library that has been fully shown, the Feed no longer gets stuck on "Nothing to show yet" after the For you style changes outside it; it starts over instead, and pull to refresh works on the empty screen.
- Feed: the Filter window opens on a phone in landscape again.
- Hub module settings: the sort row no longer runs off the screen at large text sizes.
- Reels: a tap on Filter or Sort right after switching to Reels is no longer ignored; the window opens once Reels is ready, if that takes no longer than 5 seconds.
- Reels: a length filter no longer stops Reels from loading. The old Under 60 s quick filter sent a length the server refused.
- Reels: a title with % or _ in it matches only that title.

## [1.0.0-beta.5] - 2026-10-17

Pre-release for testing ahead of 1.0.0.

### Changed
- The For you Customize panel is tidier: shorter labels, no extra hint boxes, and the change count matches the editor.
- Cleaner text: no long dashes, arrows or check symbols in labels and messages.
- The seek buttons read "Back 10 s" and "Forward 10 s", menu items that open a dialog lose the trailing dots, and screen readers say "by", "times" and "to" instead of reading symbols.

### Fixed
- On first launch, the app no longer flashes a black or white screen before it opens, and the server search no longer checks a port used only for testing.
- Switching servers no longer waits for the old server when it is slow to answer, and likes made on one server never show up or get saved on another.
- A like or a For you change made right after switching servers and back is no longer lost when an earlier save finishes late.
- The performer, tag and link pickers in the edit screens load more names as you scroll, so libraries with more than 40 can pick any of them.
- A server certificate's validity dates now show the year.
- Reopening a video that is playing in the mini window continues the same player instead of starting a second one, and Back or Next on a page stacked over the same video no longer leaves two videos playing.
- Rotating the phone in the Feed's two-column layout keeps the card at the top in place instead of jumping or losing it.
- Tapping a video that is already playing in the mini window, from a list or its own page, grows the mini window back instead of asking where to resume. Marker times and "Start from beginning" still jump to their time.
- On performer, studio, tag and group pages, switching between Videos, Galleries and the other chips fades the new list in and returns to where you were in it. A chip that joins the Home chip row fades in and grows to its width. A next page that fails to load is no longer requested over and over.
- The Reels picker lists Saved filters first, then Performers, Studios, Tags and Groups, and opens on Saved filters. When saved filters cannot be read, Retry and switching tabs no longer fail or leave the list loading.
- Likes, hides and For you changes made while the saved Feed state could not be read are kept on the device, so they survive closing the app and are applied once when the state can be read again.
- A proxy that asks for a client certificate no longer sends the setup back to the certificate screen over and over after the certificate was trusted; it now shows a connection error, since client certificates are not supported. Three connection messages are reworded.
- Gallery grid size: the cropped "By device" option is gone; the viewer Options sheet and Settings > Feed & Reels offer only 4, 6, 9 and 12, with the size in use selected when none was picked (6 on phones, 9 on tablets), and gallery images load in batches that follow that size.
- Reverse proxy setup: the first-run page points to More options, then Advanced, for servers behind a proxy; an address that redirects to HTTPS offers Switch to HTTPS; a 404 at a root address suggests adding the folder Stash runs in; a refused proxy sign-in says so and points to Advanced; a changed server certificate shows a Review certificate step and nothing is trusted until Trust is tapped; the image and live-update check runs on every setup.

## [1.0.0-beta.4] - 2026-10-15

Pre-release for testing. Same app as 1.0.0-beta.1; only the release build's signing check changed.

## [1.0.0-beta.3] - 2026-10-15

Pre-release for testing. Same app as 1.0.0-beta.1; only the release build's settings changed.

## [1.0.0-beta.2] - 2026-10-15

Pre-release for testing. Same app as 1.0.0-beta.1; only the release build's signing checks changed.

## [1.0.0-beta.1] - 2026-10-15

This is a pre-release for testing ahead of 1.0.0. It is not the final release.

### Changed
- For you learns from your likes sooner: a like counts toward the next cards right away, a second taste is no longer crowded out, and "Less like this" takes a like back cleanly.
- The Reels filter's Add or search list shows the real picture for performers, studios, tags and groups when one exists.

### Fixed
- The Reels seek bar responds to touch again when the tab bar hides and in landscape.

[1.1.0]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.1.0
[1.0.1]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.0.1
[1.0.0]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.0.0
[1.0.0-beta.5]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.0.0-beta.5
[1.0.0-beta.4]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.0.0-beta.4
[1.0.0-beta.3]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.0.0-beta.3
[1.0.0-beta.2]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.0.0-beta.2
[1.0.0-beta.1]: https://github.com/PracticalStudios/Toasty-Stash/releases/tag/v1.0.0-beta.1
