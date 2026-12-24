<img src="../assets/crimson.jpg" width="100%" alt="SpotX Crimson, tuned to 103.5 FM">

**SpotX Crimson** is a Spotify desktop theme built on [SpotX-Bash](https://github.com/SpotX-Official/SpotX-Bash) for Linux and macOS. The client starts in black and crimson. Play The Weeknd and the colors follow the record, even while you browse another album.

[Install](#install) · [Fullscreen lyrics](#fullscreen-lyrics) · [KDE desktop widget](#kde-desktop-widget) · [Desktop colors](#desktop-colors) · [Ember Stats](#ember-stats) · [Live wallpaper](#live-wallpaper)

<img src="../assets/screenshots/the-noise.png" width="100%" alt="The Noise in Spotify with pink controls and a matching equalizer">
<img src="../assets/screenshots/player.png" width="100%" alt="The Noise playing with a pink progress bar, XO credit and glow">

## Put on a record

*Kiss Land* turns the controls jade. *Trilogy* takes them to silver. The XO logo, library covers, headers, player glow and lyrics change together. The actual cover art stays untouched.

<p align="center">
  <img src="../assets/screenshots/kiss-land.png" width="49%" alt="Kiss Land in jade">
  <img src="../assets/screenshots/trilogy.png" width="49%" alt="Trilogy in silver">
</p>

On *Dawn FM*, look under the seek bar for the radio dial.

<img src="../assets/screenshots/dawn-fm.png" width="100%" alt="The Dawn FM player with an ice blue tuning scale">

Crimson has **39 palettes**. *Starboy* uses gold and its deluxe edition uses blue. “Creepin’” pairs the gold of the flames on *HEROES & VILLAINS* with deep teal. Tracks on that album without a Weeknd credit stay crimson.

The release matters. Play the “Blinding Lights” single and you get amber. Play the same song on *After Hours* and you get the album’s crimson. Featured appearances and tagged local files work when the player supplies the album and artist credits.

<details>
<summary>All 39 palettes and how to edit them</summary>

| Releases | Palettes |
| --- | --- |
| Early releases | The Noise, House of Balloons, Thursday, Echoes of Silence, Trilogy, Kiss Land |
| Studio records and editions | Beauty Behind the Madness, Starboy, Starboy (Deluxe), My Dear Melancholy, After Hours, After Hours (Deluxe), After Hours (Remixes), Dawn FM, Hurry Up Tomorrow |
| Live, compilation and soundtrack | Live at SoFi Stadium, The Highlights, The Idol, The Idol Episode 4, The Idol Episode 5 Part 2 |
| Singles and remixes | King of the Fall, Die For You, Blinding Lights, Take My Breath, Dancing in the Flames, Timeless, Timeless (Remix), São Paulo |
| Collaborations | Odd Look, HEROES & VILLAINS, Planet Her, Moth To A Flame, Legends Never Die, Positions, Black Panther The Album, Over Now, One Right Now, UTOPIA, K-POP |

The player, KDE launcher, desktop widget and color service share [albums.json](../albums.json). Each row lists the release, accent, header color and aliases. The first matching prefix wins, so put special editions before the original. For example, “One of the Girls” is an alias for *The Idol Episode 4*. Unmatched releases keep the default crimson.

After editing a row, close Spotify and [reapply Crimson](#update-or-restore). Run the widget and desktop installers again if you use them. Each keeps its own copy so the checkout can move.

</details>

<img src="../assets/screenshots/after-hours.jpg" width="100%" alt="After Hours in the default crimson palette">

## Fullscreen lyrics

Open **Lyrics**, then click **Full screen**. Or press **Ctrl+Alt+L** (**⌘+Option+L** on macOS). Move the pointer to bring back the player. Press **Esc** to return to the regular lyrics page.

The lyrics stay centered. On wide screens, selected Weeknd portraits fade in to the right. **The background stays black** for “Creepin’”, “Odd Look”, tracks without a Weeknd credit and any cover without a matching crop. The controls and active line keep their playback colors.

<details>
<summary>Which covers appear in fullscreen?</summary>

Crimson recognizes 14 Spotify cover images: *Kiss Land*, *My Dear Melancholy*, the standard and deluxe covers for *Starboy*, *After Hours* and *The Highlights*, both *Dawn FM* and *Dawn FM (Alternate World)*, and the portraits for *Hurry Up Tomorrow*, “Wake Me Up”, “Open Hearts” and “Enjoy The Show”.

The [player script](../crimson.js) matches the image already loaded by Spotify and frames it inside a soft circular fade. A new pressing or alternate cover can share an album’s colors without inheriting its crop. Missing artwork also falls back to black.

</details>

During the intro, the lyrics stay at the start, with the first line near the center of the screen. Entering or leaving fullscreen recenters the current line without seeking. Scroll away and an album-colored **Sync** button appears above the player. Click it to return to the current line.

Spotify supplies lyrics, timing, translations and click-to-seek. Tracks with no synced lyrics keep Spotify’s own behavior. With Lyrics closed, the regular fullscreen button still opens Now Playing.

## KDE desktop widget

**Crimson Now Playing** brings the same XO mark and 39 palettes to Plasma 6. The full cover casts a soft glow onto your wallpaper. The lyrics and controls sit directly on the desktop, so a dark background works best. On *Dawn FM*, the seek bar doubles as a radio dial.

<img src="../assets/screenshots/crimson-widget.png" width="700" alt="Die For You with the full Starboy cover glowing against a dark desktop, gold controls and the XO mark">

Click the cover to open Spotify, drag the bar to seek, middle-click to play or pause, and scroll for volume. The star pins the current track. Close Spotify to see your pins and recent tracks. Use **+** to pin a Spotify link or right-click a cover to remove it.

<img src="../assets/screenshots/crimson-shelf.png" width="644" alt="Jump back in shelf with seven example covers and a plus button for Spotify links">

The shelf shows up to seven covers, with pins first. This preview uses example records. Right-click the widget outside the covers to clear recent tracks while keeping your pins.

The [widget](../widget/) installs separately and works with an unmodified Spotify client. From the [cloned repository](#install), run:

```bash
python3 widget/install.py
```

Right-click your desktop, choose **Add Widgets** and search for **Crimson Now Playing**. Start around 624 × 272 for three lines of lyrics. Right-click the widget and enable **Show synced lyrics (LRCLIB)** to make the lines clickable. This sends the title, artist, album and duration to [LRCLIB](https://lrclib.net/) and is off by default.

<details>
<summary>Requirements, storage and removal</summary>

Tested on Plasma 6.8.4 with Spotify Flatpak. The widget uses Plasma’s MPRIS and Plasma5Support modules, `kpackagetool6`, Python 3, `busctl`, `curl` and the desktop’s `spotify:` link handler. Pasted links use Spotify’s oEmbed service for titles and covers. Plasma stores pins and recent tracks locally. Cover images stay in `$XDG_CACHE_HOME/ember-nowplaying` (normally `~/.cache/ember-nowplaying`).

Run the same command to update the widget after changing [albums.json](../albums.json) or [crimson.svg](../crimson.svg). Sign out and back in if Plasma still shows the old version. The package keeps the Ember Now Playing ID so existing layouts and pins carry over. If you used Ember’s default lyrics setting, enable synced lyrics again after upgrading. The widget retains its [GPL-2.0-or-later license](../widget/LICENSE).

Remove the widget from your desktop, then run `kpackagetool6 -t Plasma/Applet -r org.ember.nowplaying`. The Spotify installer and its uninstall option leave the widget alone.

</details>

## Desktop colors

On Linux, **Crimson Dusk** carries the release colors across Plasma 6. Here’s *My Dear Melancholy,* with the lyrics, player and sunset in sync.

<img src="../assets/screenshots/desktop-melancholy.png" width="1200" alt="I Was Never There playing on the desktop with orange lyrics and controls matching the sunset">

Switch from *Dawn FM* to *Starboy* and the sun, river and system monitor bars change from blue to gold.

<p align="center">
  <img src="../assets/screenshots/desktop-dawn.png" width="49%" alt="Dawn FM turns the sun, water and monitor accents blue">
  <img src="../assets/screenshots/desktop-starboy.png" width="49%" alt="Starboy turns the same details gold">
</p>

The [desktop service](../desktop/colors.py) listens to Spotify’s local MPRIS metadata. It keeps the color while paused and returns to crimson when Spotify closes or the release has no match. It starts at login and updates the palette only when the colors change. It works independently of the player patches and widget.

From the [checkout](#install), run as your regular user:

```bash
python3 desktop/install.py
```

This saves your current Plasma scheme and accent settings, installs [Crimson Dusk](../desktop/CrimsonDusk.colors) and enables `crimson-colors.service` for your user. It needs systemd, `/usr/bin/python3` with PyGObject, `plasma-apply-colorscheme`, `kreadconfig6` and `kwriteconfig6`. Choose a starting scheme in System Settings first. The examples use the standard `~/.config`, `~/.local/share` and `~/.local/bin` locations.

The base install changes Plasma highlights, selections, window colors and compatible KDE apps. Breeze GTK and apps using the desktop portal can pick up the new colors. Some apps use their own themes, approximate the accent or reload colors only when reopened. The [monitor](#ember-stats) and [wallpaper](#live-wallpaper) in the screenshots are separate options.

| Optional integration | Command |
| --- | --- |
| Tint open Konsole and Yakuake tabs for a named profile | `python3 desktop/install.py --tabs 'My Profile'` |
| Match [Hokum](https://hokum.app/) notifications using its Capsule theme | `python3 desktop/install.py --hokum` |

You can combine the flags. Replace `My Profile` with your terminal profile name. The service updates tabs on palette changes and leaves terminal text colors alone. Hokum must already have `theme "capsule"` in `config.kdl`. Rerunning the installer updates the service and remembers your options and original scheme.

```bash
crimson-colors status   # Show service state and RGB accent
crimson-colors off      # Stop syncing and restore the saved colors
crimson-colors on       # Resume now and at login
```

If the command is missing from `PATH`, use `~/.local/bin/crimson-colors`. See `journalctl --user -u crimson-colors.service -n 20` for recent changes. To remove the service and its files, run `python3 desktop/install.py --remove`.

### Ember Stats

<img src="../assets/screenshots/ember-stats.png" width="298" alt="Ember Stats on the desktop with CPU, memory, temperature and free space readings">

I built [Ember Stats](../stats/) for my own desktop. The complete Plasma widget is included here. It follows the system accent on the CPU and storage bars and keeps warnings red. It works with or without Spotify.

```bash
kpackagetool6 -t Plasma/Applet -i "$PWD/stats"
```

Choose **Add Widgets** on the desktop and search for **Ember Stats**. To update it, use `-u` in place of `-i`. Both widgets are version **1.0**.

Ember Stats uses Plasma’s system monitor sensors and Plasma5Support. It looks up the root filesystem with `findmnt` at startup and falls back to the combined disk sensors. The older screenshots above show my original Fedora label. The included widget shows **Root free** or **Disk free**. CPU temperature depends on the sensors available on your machine.

### Live wallpaper

<img src="../assets/screenshots/desktop-crimson.png" width="700" alt="Crimson sunset with red light reflected in the river and dark mountain silhouettes">

The [sunset shader](../desktop/sunset.frag) changes amber light in a video that already has a gold sun and a mostly neutral landscape. It leaves the video file, animation, playback speed and battery rules alone. The clip is personal and is not included. Warm objects elsewhere in a different scene can pick up the tint too.

Use [Smart Video Wallpaper Reborn](https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn) **2.18.0 or later**, installed for your user. Earlier versions leave a `gdbus monitor` process running when the screen locks or unlocks. Select your own video in Plasma, then supply its exact filename below. This needs Qt 6 Shader Tools (`qsb-qt6` or `qsb`) and hardware-accelerated Qt Quick.

```bash
python3 desktop/wallpaper.py --sunset sunset.mp4
```

The helper edits the wallpaper plugin’s `VideoPlayer.qml` and saves the original beside it. Sign out and back in to reload Plasma. The shader follows Plasma’s accent even when Spotify sync is off. Run `python3 desktop/wallpaper.py --restore` before updating the plugin or switching clips, then run the `--sunset` command again and sign back in. If the plugin changed since installation, review its `.crimson-original` backup before replacing anything.

## Install

Clone the whole fork so the installers can find the logo, palettes and player script. If you only want the [widget](#kde-desktop-widget) or [desktop colors](#desktop-colors), stop after `cd` and use the command in that section.

```bash
git clone https://github.com/AaravJuneja/SpotX-Crimson.git
cd SpotX-Crimson
```

To theme Spotify itself, close it first. Run the installer as your regular user. System installations may prompt for sudo.

```bash
bash spotx.sh -f
```

**Premium subscribers:** add `-p`. The default uses the upstream free-tier patches, including ad blocking and experimental features. Add `-h` to hide non-music categories on Home. Developer mode (`-d`) is optional. Crimson works without Spicetify.

Tested with Spotify **1.2.95.453** on Linux Flatpak and KDE Plasma. See the [upstream README](../README.md) for the latest supported client in this checkout. Spotify can change the player markup between builds, so theme features may vary.

### Update or restore

Close Spotify and run `git pull --ff-only` in the checkout to get the latest Crimson changes. Run the installer again with your preferred flags after updating Crimson, updating Spotify or editing the theme.

| What you want | Command |
| --- | --- |
| Reapply Crimson and hide non-music categories | `bash spotx.sh -fh` |
| Keep those patches and remove the theme, icons and fullscreen lyrics changes | `bash spotx.sh -fh --no-theme` |
| Restore the original client from backups | `bash spotx.sh --uninstall` |
| Update the Plasma widget | `python3 widget/install.py` |
| Update the desktop service and palettes | `python3 desktop/install.py` |
| Restore the wallpaper plugin, including before you update it | `python3 desktop/wallpaper.py --restore` |
| Uninstall Ember Stats after removing it from the desktop | `kpackagetool6 -t Plasma/Applet -r org.ember.stats` |
| Restore Plasma colors and remove desktop sync | `python3 desktop/install.py --remove` |
| Uninstall the widget after removing it from the desktop | `kpackagetool6 -t Plasma/Applet -r org.ember.nowplaying` |
| List all options | `bash spotx.sh --help` |

### Flatpak icons

Launch Spotify from the applications menu. Crimson keeps the Flatpak desktop ID and leaves existing custom launchers alone. On KDE, Python 3 with PyGObject lets the [launcher](../crimson-launch.py) change the taskbar icon using Spotify’s local MPRIS metadata. Without those bindings, the launcher keeps the crimson mark.

Spotify sometimes sends only the lead artist to KDE. The launcher also checks guest credits in the title, as on “Creepin’”, and recognizes the Weeknd version of “Odd Look” by its Spotify track ID. If a credit is missing, the taskbar can stay crimson while the player changes color.

Spotify loads the native window icon at startup. Crimson backs up `icons/spotify-linux-512.png` before installing the static XO mark. Both `--no-theme` and `--uninstall` restore that file and remove the launcher override created by this fork.

<details>
<summary>Other installation methods and upstream options</summary>

Use `bash spotx.sh -i` for interactive setup. To specify a client directory, use `-P /opt/spotify` on Linux or `-P "$HOME/Applications"` on macOS.

| Option | Effect |
| --- | --- |
| `-B` | Block client auto-updates on macOS |
| `-c` | Clear the client app cache |
| `-d` | Enable [developer mode](https://github.com/SpotX-Official/SpotX-Bash/wiki/SpotX%E2%80%90Bash-FAQ#what-is-developer-mode) |
| `-e` | Exclude experimental features |
| `-l` | Use black lyrics backgrounds with `--no-theme` |
| `--nocolor` | Disable terminal colors |
| `--noninteractive` | Skip prompts and fail if sudo authorization is missing |
| `-o` | Use the old Home UI on clients 1.1.93.896 through 1.2.13.661 |
| `--installdeb` | Install the latest testing client on APT-based Linux. Add `--stable` for the stable branch. |
| `--installmac` | Install the latest supported build on macOS 13+. This can replace a newer installed version. |
| `--rollback` | Install the previous supported macOS client |
| `-S` | Skip [macOS code signing](https://github.com/SpotX-Official/SpotX-Bash/discussions/3) |
| `-v` | Print the SpotX-Bash version |

**Snap:** run `bash spotx-snap.sh` from this checkout. The local Snap stops receiving automatic Store updates. Use `bash spotx-snap.sh --download` for a fresh build or `bash spotx-snap.sh --restore` to return to the official stable channel and automatic updates.

**Nix:** [SpotX-Nix](https://github.com/SpotX-Official/SpotX-Nix) packages upstream SpotX-Bash separately. Its default configuration does not include Crimson.

</details>

<details>
<summary>Merge new SpotX-Bash patches into this fork</summary>

Start with a clean `main` branch. If this is a fresh clone, add the upstream remote once:

```bash
git remote add upstream https://github.com/SpotX-Official/SpotX-Bash.git
```

For each update, merge the upstream history and test the result before pushing:

```bash
git fetch upstream main
git merge upstream/main
bash tests/crimson.sh
```

The tests patch and restore a temporary client. Node.js enables the palette, backdrop and lyrics tests. Python 3 with PyGObject enables the KDE metadata checks. Run `bash tests/widget.sh` with Qt 6’s `qmltestrunner` on `PATH` to install, upgrade and remove both widgets in a temporary directory and test the player controls. `python3 tests/desktop.py` checks the optional integrations in a temporary home without touching the running desktop.

If a merge conflicts, keep upstream’s version and patch tables, then check the Crimson calls in `spotx.sh` against [crimson.sh](../crimson.sh). The theme lives in [crimson.css](../crimson.css) and [crimson.js](../crimson.js). GitHub displays this guide from `.github/README.md` so upstream can update the root README independently.

</details>

## Credits

[jetfir3](https://github.com/jetfir3) created SpotX-Bash. Thanks to [amd64fox](https://github.com/amd64fox) and [SpotX](https://github.com/SpotX-Official/SpotX). See the [upstream FAQ](https://github.com/SpotX-Official/SpotX-Bash/wiki/SpotX%E2%80%90Bash-FAQ) for client compatibility and recovery.

Fullscreen references: [Fullscreen Lyrics Plus](https://github.com/veryboringhwl/spicetify-extensions/tree/main/extensions/fullscreenLyricsPlus), [Liquid Lyrics](https://github.com/abirwalker/liquid-lyrics), [404Lyrics](https://github.com/Chrisss666/404Lyrics) and [Beautiful Lyrics Reborn](https://github.com/yeahnangua/beautiful-lyrics-reborn).

Widget references: [KDE’s Plasma widget guide](https://develop.kde.org/docs/plasma/widget/setup/), [Plasma Media Controller](https://github.com/KDE/plasma-workspace/tree/master/applets/mediacontroller) and [PlasMusic Toolbar](https://github.com/ccatterina/plasmusic-toolbar).
