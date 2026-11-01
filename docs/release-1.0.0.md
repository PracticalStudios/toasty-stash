<p align="center">
  <img src="images/mark-96.png" width="96" height="96" alt="Toasty Stash app icon">
</p>

# Toasty Stash 1.0.0

Toasty Stash is a free Android app for a Stash media library that you host yourself. It plays your server's videos and photo galleries, with several ways to browse and a feed that ranks what it shows by what you like and watch.

[Download](https://github.com/Unstable-Enjoyer/toasty-stash/releases/tag/v1.0.0) | [Source code](https://github.com/Unstable-Enjoyer/toasty-stash) | [Support on Patreon](https://www.patreon.com/c/toastystash)

<p align="center"><img src="images/foryou-tablet-landscape.webp" width="100%" alt="Toasty Stash on a tablet in landscape."></p>

## Requirements

- Android 8.0 (API 26) or newer.
- A Stash server running v0.30.0 through v0.31.1, reachable from the phone. Newer versions are not supported yet; the app names the versions it supports and does not connect. Servers that need a client certificate are not supported.

## Install

An APK is an Android app installation file.

1. On the [v1.0.0 release](https://github.com/Unstable-Enjoyer/toasty-stash/releases/tag/v1.0.0), open **Assets** and download `ToastyStash-1.0.0-arm64-v8a.apk` for most phones, or `ToastyStash-1.0.0-universal.apk` if you are unsure.
2. Open the downloaded file. If Android asks, open Settings, allow your browser or file manager to install apps from this source, then go back to the installer.
3. Tap **Install**, then **Open**.
4. On first run, enter the address you use to open Stash in a browser, including `http://` or `https://` and any port shown in that address. If your server has a password, sign in with your Stash username and password (the app does not keep the password), or tap **Use an API key instead**. Not sure of the address? Tap **More options**, then **Find Stash on my network**.

## Ways to browse

- **Home.** A row of chips built from the front-page rows you saved in the Stash web UI, with a gallery shelf and recently added rows. Search covers scenes, galleries, images, performers, studios, tags, groups and markers.
- **For you.** A feed ranked by your likes and viewing. A Customize panel sets the mix, and a switch pauses learning.
- **Reels.** Full-screen vertical videos, one at a time. Double-tap to like. Sort and filter open in their own windows.
- **Feed.** Scenes and galleries in one scrolling list, with muted previews inside the list and full-screen playback with sound on tap.
- **Browse.** Lists of all eight kinds with filters, saved filters and sorting, plus a hub of modules such as recently added, continue watching, top rated, random picks and library stats.
- **Performer, studio, tag and group pages.** A header, stats, a favorite button and chips over a grid that keeps loading.

<div align="center">
<table>
  <tr>
    <td valign="top" width="220"><img src="images/demo-reels.webp" width="220" alt="Animated clip of vertical videos on a phone."><br><sub>Reels</sub></td>
    <td valign="top" width="220"><img src="images/demo-feed.webp" width="220" alt="Animated clip of the scrolling feed on a phone."><br><sub>Feed</sub></td>
    <td valign="top" width="220"><img src="images/demo-miniplayer.webp" width="220" alt="Animated clip of the mini player on a phone."><br><sub>Mini player</sub></td>
  </tr>
</table>
</div>

## Watching and photos

- **Player.** A watch page with an action row, marker chapters on the seek bar, zoom, speed and captions. Swipe for brightness and volume, double-tap to skip 10 seconds.
- **Mini player.** Swipe a video down to dock it in a floating window that you can resize. It snaps to a corner and keeps playing while you browse.
- **Galleries.** A Theater view and an image viewer with swiping, zoom, slideshow and a position line split into segments (tap to jump, drag to scrub).

## Update

The app updates itself from Settings > About Toasty Stash > Check for updates. The first time, Android asks you to allow Toasty Stash to install apps; allow it, then go back.

You can also use [Obtainium](https://github.com/ImranR98/Obtainium), a free Android app that installs and updates apps from their GitHub Releases. Add `https://github.com/Unstable-Enjoyer/toasty-stash` as the source and set the APK filter to `ToastyStash-.*-arm64-v8a\.apk` (or `ToastyStash-.*-universal\.apk` if you chose the universal APK).

## What's new in 1.0.0

Highlights of this release:

- Connect by address or a local-network scan, with sign-in, HTTPS and reverse proxy support. Several servers can be saved and switched in Settings.
- A ranked For you feed shared across Home, Reels and Feed, with More like this and Less like this on every card menu.
- Saved filters in Browse, Feed and Reels, with a name search when a Feed or Browse list has more than 10.
- A rebuilt Reels filter window around one search field.
- Edit and delete for all eight kinds, and create for performers, studios, tags, groups, galleries and markers.
- Server tools: server settings, running and stopping server tasks, a view-only server log, and statistics.
- Offline: when the server cannot be reached, loaded content stays on screen and reloads once the server answers.
- No ads, no analytics, no tracking.

The full list is in the [changelog](https://github.com/Unstable-Enjoyer/toasty-stash/blob/main/CHANGELOG.md).

## Support

Toasty Stash is free and open source (GPL-3.0), and nothing in it is locked behind a payment. If you want to support development, you can do it on [Patreon](https://www.patreon.com/c/toastystash).

Found a bug? Open an issue on [GitHub](https://github.com/Unstable-Enjoyer/toasty-stash/issues).

Toasty Stash is not affiliated with the [Stash](https://github.com/stashapp/stash) project.
