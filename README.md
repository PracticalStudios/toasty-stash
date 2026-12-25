<p align="center">
  <img src="docs/images/mark-96.png" width="96" height="96" alt="Toasty Stash app icon">
</p>

<h1 align="center">Toasty Stash</h1>

<p align="center">
  <strong>A free Android app for browsing a self-hosted Stash library, with feeds that adapt to what you like and watch.</strong>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android-3DDC84" alt="Platform: Android">
  <a href="https://github.com/PracticalStudios/toasty-stash/releases/latest"><img src="https://img.shields.io/github/v/release/PracticalStudios/toasty-stash" alt="Latest release"></a>
</p>

Toasty Stash is an Android app, built with Flutter, for a Stash media library that you host yourself. It connects to your Stash server and plays its videos and photo galleries. The app offers several ways to browse the same library, and a feed that ranks what it shows by what you like and watch.

Toasty Stash is free and open source under the GNU General Public License v3.0.

## Contents

- [About the app](#about-the-app)
- [Requirements](#requirements)
- [Install](#install)
- [Connect to your server](#connect-to-your-server)
- [Build from source](#build-from-source)
- [Full feature list](#full-feature-list)
- [Support](#support)
- [License](#license)

## About the app

<p align="center"><img src="docs/images/foryou-tablet-landscape.webp" width="100%" alt="Toasty Stash on a tablet in landscape."></p>

### A home page of rows that adapts to what you like and watch [Home]

The top of the page is a row of chips built from the front-page rows you saved in the Stash web UI. A style mixer lets you adjust the feed with plain-language weight sliders, presets, a learning-speed control and a switch that pauses learning.

The style mixer is part of For you settings, and its settings apply to Home, Reels and the Feed. Its weight sliders adjust how much each ranking factor counts toward your feed. Its learning-speed control sets how much each like, skip or watch changes your picks, from Slow to Very fast, or Paused.

### A ranked feed of scenes and galleries that adapts to what you like and watch [For you]

<p>The feed is ranked by your likes and viewing. A gallery shelf and recently added galleries and images appear inside it. The same ranking powers the suggestions on the watch page.</p>

<table>
  <tr>
    <td valign="top" width="240">
      <img src="docs/images/foryou-tablet-portrait.webp" width="240" alt="Toasty Stash on a tablet in portrait.">
    </td>
    <td valign="top" width="220">
      <img src="docs/images/demo-foryou.webp" width="220" alt="Animated clip of the ranked feed on a phone.">
    </td>
  </tr>
</table>

### Swipe through vertical videos one at a time [Reels]

<table>
  <tr>
    <td valign="top">
      <p>Full-screen vertical video with a compact info row over the video. The like button sits on the right edge, and double-tap also likes. A volume control is on screen, and the sort and filter options open in their own windows.</p>
    </td>
    <td valign="top" width="220">
      <img src="docs/images/demo-reels.webp" width="220" alt="Animated clip of vertical videos on a phone.">
    </td>
  </tr>
</table>

### A scrolling feed with silent previews [Feed]

<table>
  <tr>
    <td valign="top">
      <p>Scenes and galleries in one scrolling list. Previews play muted inside the list. A tap plays a video full screen with sound. Gallery posts open in a theater view, the gallery page or the image viewer, as set in Settings.</p>
    </td>
    <td valign="top" width="220">
      <img src="docs/images/demo-feed.webp" width="220" alt="Animated clip of the scrolling feed on a phone.">
    </td>
  </tr>
</table>

### A hub of library lists you build from modules [Browse]

Choose the lists the hub shows, from saved filters, recently added items, continue watching, top rated, random picks and library stats. Each list remembers its last sort and has a reset action. A random sort has a reshuffle button.

### A watch page with chapter markers, and a small window that keeps playing [Player and mini player]

<table>
  <tr>
    <td valign="top">
      <p>The watch page has an action row, chapter segments on the seek bar, and suggestions for what to watch next. Swipe the video to change brightness or volume, and double-tap to seek 10 seconds back or forward.</p>
      <p>Swipe the video down to dock it as a floating window that you can resize. It snaps to a corner and keeps playing while you browse.</p>
    </td>
    <td valign="top" width="220">
      <img src="docs/images/demo-miniplayer.webp" width="220" alt="Animated clip of the mini player on a phone.">
    </td>
  </tr>
</table>

### Photo sets in a theater view or an image viewer [Galleries]

<p>Galleries open in a theater view or an image viewer. A segmented position line shows where you are. Tap a segment to jump, or drag to scrub, and a floating preview shows the position. Images sort by file name in natural order.</p>

<table>
  <tr>
    <td valign="top" width="260">
      <img src="docs/images/gallery.webp" width="260" alt="The photo viewer on photo 2 of 6, a pink and steel toaster on a woven mat.">
      <br>
      <sub>Photo viewer for galleries, showing photo 2 of 6</sub>
    </td>
    <td valign="top" width="220">
      <img src="docs/images/demo-gallery.webp" width="220" alt="Animated clip of a photo swiped to the next one, pulled down into the image grid, and the grid paged.">
      <br>
      <sub>From one photo to the image grid</sub>
    </td>
  </tr>
</table>

### Channel-style pages for performers, studios and tags [Performers, studios and tags]

Each page has a header, stats, a favorite button, and a row of chips above an endless grid.

## Requirements

- Android 8.0 (API 26) or newer. The app is built for phones, tablets and foldables.
- A Stash server running version v0.30.0 through v0.32.1, reachable from the phone.

## Install

| Toasty Stash 1.1.0 | Download |
|---|---|
| Most phones and tablets | [ToastyStash-1.1.0-arm64-v8a.apk](https://github.com/PracticalStudios/toasty-stash/releases/download/v1.1.0/ToastyStash-1.1.0-arm64-v8a.apk) |
| Older 32-bit phones | [ToastyStash-1.1.0-armeabi-v7a.apk](https://github.com/PracticalStudios/toasty-stash/releases/download/v1.1.0/ToastyStash-1.1.0-armeabi-v7a.apk) |
| Not sure: works on both | [ToastyStash-1.1.0-universal.apk](https://github.com/PracticalStudios/toasty-stash/releases/download/v1.1.0/ToastyStash-1.1.0-universal.apk) |

An APK is an Android app installation file. On the [Releases page](https://github.com/PracticalStudios/toasty-stash/releases/latest), expand **Assets** and download `ToastyStash-<version>-arm64-v8a.apk` for most phones, or `ToastyStash-<version>-universal.apk` if you are unsure. Open the downloaded file from your browser's downloads or your phone's Files app. If Android asks, open Settings and allow that browser or file manager to install apps from this source. Return to the installer, tap **Install**, then **Open**.

The app updates itself from Settings > About > Check for updates.

Obtainium is a free Android app that installs and updates apps straight from their GitHub Releases. To use it with Toasty Stash, add `https://github.com/PracticalStudios/toasty-stash` as the source and set the APK filter to `ToastyStash-.*-arm64-v8a\.apk`.

If you chose the universal APK, use `ToastyStash-.*-universal\.apk` instead.

## Connect to your server

1. Open the app. On first run, enter the full address you use to open Stash in a browser, including `http://` or `https://` and any port shown in that address. For example: `http://192.168.1.20:9999`. The address must be reachable from the phone.
2. If your server asks for an API key, paste it in. Create the key in your Stash server's settings. The app keeps the key in the phone's secure storage.
3. Not sure of the address? Tap **Find my server**. The app scans your local network for a Stash server. It only finds servers on the same network as the phone.

## Build from source

Clone the repository and run `flutter pub get`, then `flutter build apk --debug`, with a Flutter install whose Dart SDK matches `sdk: ^3.13.4` in `pubspec.yaml`. A plain `flutter build apk` makes a release build, which needs the maintainer's signing key and stops without it. Self-built APKs are debug or self-signed builds.

## Full feature list

<details>
<summary>Show all features</summary>

- **A ranked feed that adapts to what you like and watch.** Shelves of galleries and recently added items sit inside it. [For you]
- **A home page of rows.** Built from the front-page rows you saved in the Stash web UI, with a style mixer for the feed's weights, presets, a learning-speed control and a pause switch. [Home]
- **A hub of library lists.** Saved filters, recently added, continue watching, top rated, random picks, library stats and more. [Browse]
- **Vertical video, one at a time.** Like on the right edge, double-tap to like, a volume control, and separate sort and filter windows. [Reels]
- **A scrolling feed.** Scenes and galleries with inline muted previews, and full-screen playback with sound on tap. [Feed]
- **A watch page.** An action row, chapter segments on the seek bar, suggestions for what to watch next, swipe for brightness and volume, and double-tap to seek 10 seconds. [Player]
- **A floating mini player.** Swipe a video down to dock it in a resizable window that snaps to a corner and keeps playing while you browse. [Mini player]
- **Photo galleries.** A theater view and an image viewer with a segmented position line. Tap a segment to jump, or drag to scrub. Images sort by file name in natural order. [Galleries]
- **Channel-style pages.** A header, stats, a favorite button, and a row of chips over an endless grid. [Performers, studios and tags]
- **A local network scan.** Finds a Stash server on the same network as the phone, and can move a saved server to a new address. [Find my server]
- **Menus and previews.** The card menu includes More like this and Less like this, which add to or take back what For you learns from that item. Hold a thumbnail to preview it. In single-column lists, the card in the middle of the screen plays a muted preview.
- **Resume playback.** Settings > Playback > Partly watched videos sets what happens when you open a video you partly watched: Ask shows a prompt with Continue from [time] or Start over, Always continue resumes at the saved point, and Always start over begins at the start. The scene page offers Resume from [time] and Start from beginning.
- **Settings.** Playback, feeds, vertical video, ranking, appearance themes, and data and storage cache controls.

</details>

## Support

Toasty Stash is free. If you want to support its development, you can do it on Patreon: https://www.patreon.com/c/toastystash

## License

Toasty Stash is free software under the GNU General Public License v3.0 (GPL-3.0). See [LICENSE](LICENSE).

Toasty Stash is not affiliated with the [Stash](https://github.com/stashapp/stash) project.
