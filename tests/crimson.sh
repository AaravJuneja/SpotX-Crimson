#!/usr/bin/env bash
# Exercise the Linux patch and restore paths without an installed Spotify client.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export HOME="$work" SPOTX_BUILD_MODE=1
client="$work/test client"
spa="$client/Apps/xpui.spa"
mkdir -p "$client/Apps" "$work/ui"
printf '#!/bin/sh\nexit 0\n' > "$client/spotify"
chmod +x "$client/spotify"
printf 'void 0;\n' > "$work/ui/xpui.js"
printf '.encore-dark-theme{--background-base:#121212;--text-bright-accent:#1ED760}\n' > "$work/ui/xpui.css"
printf '.line.active{view-timeline:--scroll-to-viewport-button-anim block;color:var(--lyrics-color-active)}\n' >> "$work/ui/xpui.css"
printf '.on{background:#1db95480;color:#fff}.off{background:#123456}\n' > "$work/ui/settings.css"
(cd "$work/ui" && zip -q "$spa" ./*)
cp "$spa" "$work/original.spa"

patch_client() {
  bash spotx.sh --noninteractive --nocolor -P "$client" -F 1.2.95.453 -pe "$@"
}

patch_client
patch_client -fh
unzip -tqq "$spa"
css=$(unzip -p "$spa" xpui.css)
[[ $(grep -Fc '/* SpotX Crimson */' <<< "$css") == 1 ]]
[[ "$css" == *"$(cat crimson.css)" ]]
[[ "$css" == *'main [data-testid="home-page"] { padding-top: 24px; }'* ]]
[[ "$css" == *'--background-base:#090809;--text-bright-accent:var(--crimson)'* ]]
[[ "$css" == *'--crimson-focus:crimson-focus;view-timeline:--scroll-to-viewport-button-anim block'* ]]
[[ $(unzip -p "$spa" settings.css) == '.on{background:color-mix(in srgb, var(--crimson-press) 50.196%, transparent);color:#fff}.off{background:#123456}' ]]
js=$(unzip -p "$spa" xpui.js)
[[ $(grep -Fc '// SpotX Crimson:' <<< "$js") == 1 ]]
[[ "$js" == *'The Noise'* && "$js" == *'Dawn FM'* && "$js" != *'__SPOTX_'* ]]
if command -v node >/dev/null; then
  node --check <<< "$js"
  node tests/player.cjs <<< "$js"
fi

patch_client -f --no-theme
[[ $(unzip -p "$spa" xpui.js) != *'SpotX Crimson'* ]]
for sheet in xpui.css settings.css; do
  cmp "$work/ui/$sheet" <(unzip -p "$spa" "$sheet")
done
patch_client --uninstall
cmp "$work/original.spa" "$spa"

# Exercise the icon helpers in an isolated deployment with no desktop services.
eval "$(sed -n -e '/^client_check_paths() {/,/^}/p' -e '/^sudo_run() {/,/^}/p' \
  -e '/^protected_prepare_file() {/,/^}/p' -e '/^protected_remove_files() {/,/^}/p' spotx.sh)"
source ./crimson.sh
set +u
unset SPOTX_BUILD_MODE
export XDG_DATA_HOME="$work/data" XDG_CURRENT_DESKTOP=KDE
appPath="$client"
flatpakClient=true
crimsonTheme=true
crimsonDir=$PWD
flatpak() { echo "$work"; }
kbuildsycoca6() { :; }
entry=applications/com.spotify.Client.desktop
mkdir -p "$work/export/share/applications" "$client/icons"
printf '[Desktop Entry]\nType=Application\nName=Spotify\nIcon=com.spotify.Client\nExec=/usr/bin/flatpak run com.spotify.Client %%U\n' > "$work/export/share/$entry"
png="$client/icons/spotify-linux-512.png"
printf original > "$png"
ln "$png" "$work/original.png"
sync_flatpak_icon
sync_flatpak_icon
cmp assets/crimson-512.png "$png"
[[ $(cat "$work/original.png") == original ]]
cmp "$png.spotx-bak" "$work/original.png"
if [[ -f "$XDG_DATA_HOME/spotx-crimson/crimson-launch.py" ]]; then
  /usr/bin/python3 - <<'PY'
import json, os, runpy
from pathlib import Path

helper = Path(os.environ['XDG_DATA_HOME']) / 'spotx-crimson'
palette = runpy.run_path(helper / 'crimson-launch.py')['palette']
albums = json.loads((helper / 'albums.json').read_text())
for name, accent, shade, singles in albums:
    for title in [name, *singles]:
        assert palette({'xesam:artist': ['The Weeknd'], 'xesam:album': title}, albums) == (accent, shade), title
metro = {'xesam:artist': ['Metro Boomin'], 'xesam:album': 'HEROES & VILLAINS'}
assert palette(metro, albums) is None
metro['xesam:title'] = "Creepin' (with The Weeknd & 21 Savage)"
assert palette(metro, albums) == ('#ffb347', '#153f40')
odd = {'xesam:artist': ['Kavinsky'], 'xesam:album': 'Odd Look'}
assert palette(odd, albums) is None
odd['xesam:url'] = 'https://open.spotify.com/track/3Q6mwJseOFYBJ10d5CXp4o'
assert palette(odd, albums) == ('#66baff', '#192865')
PY
fi
grep -qxF 'Icon=spotx-crimson' "$XDG_DATA_HOME/$entry"
if command -v desktop-file-validate >/dev/null; then desktop-file-validate "$XDG_DATA_HOME/$entry"; fi
crimsonTheme='' sync_flatpak_icon
cmp "$png" "$work/original.png"
[[ ! -e "$png.spotx-bak" && ! -e "$XDG_DATA_HOME/$entry" && ! -d "$XDG_DATA_HOME/spotx-crimson" ]]
printf custom > "$XDG_DATA_HOME/$entry"
sync_flatpak_icon
uninstallSpotx=true sync_flatpak_icon
[[ $(cat "$XDG_DATA_HOME/$entry") == custom ]]
cmp "$png" "$work/original.png"
