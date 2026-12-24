<img src="../assets/crimson.jpg" width="100%" alt="SpotX Crimson, tuned to 103.5 FM">

**SpotX Crimson** is a Spotify desktop theme built on [SpotX-Bash](https://github.com/SpotX-Official/SpotX-Bash) for Linux and macOS. The client starts in black and crimson. Play The Weeknd and the colors follow the record, even while you browse another album. Open [fullscreen lyrics](#fullscreen-lyrics) for a quieter view, or jump to [installation](#install).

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

The player and KDE launcher share [albums.json](../albums.json). Each row lists the release, accent, header color and aliases. The first matching prefix wins, so put special editions before the original. For example, “One of the Girls” is an alias for *The Idol Episode 4*. Unmatched releases keep the default crimson.

After editing a row, close Spotify and [reapply Crimson](#update-or-restore).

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

## Install

Close Spotify first. Clone the whole fork so the installer can find the logo, palettes and player script. Run it as your regular user. System installations may prompt for sudo.

```bash
git clone https://github.com/AaravJuneja/SpotX-Crimson.git
cd SpotX-Crimson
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

The tests patch and restore a temporary client. Node.js enables the palette, backdrop and lyrics tests. Python 3 with PyGObject enables the KDE metadata checks.

If a merge conflicts, keep upstream’s version and patch tables, then check the Crimson calls in `spotx.sh` against [crimson.sh](../crimson.sh). The theme lives in [crimson.css](../crimson.css) and [crimson.js](../crimson.js). GitHub displays this guide from `.github/README.md` so upstream can update the root README independently.

</details>

## Credits

[jetfir3](https://github.com/jetfir3) created SpotX-Bash. Thanks to [amd64fox](https://github.com/amd64fox) and [SpotX](https://github.com/SpotX-Official/SpotX). See the [upstream FAQ](https://github.com/SpotX-Official/SpotX-Bash/wiki/SpotX%E2%80%90Bash-FAQ) for client compatibility and recovery.

Fullscreen references: [Fullscreen Lyrics Plus](https://github.com/veryboringhwl/spicetify-extensions/tree/main/extensions/fullscreenLyricsPlus), [Liquid Lyrics](https://github.com/abirwalker/liquid-lyrics), [404Lyrics](https://github.com/Chrisss666/404Lyrics) and [Beautiful Lyrics Reborn](https://github.com/yeahnangua/beautiful-lyrics-reborn).
