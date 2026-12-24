#!/usr/bin/env python3
"""Follow Spotify's MPRIS album on Plasma while the Flatpak is running."""

import fcntl
import json
import os
from pathlib import Path
import re
import sys
import tempfile

from gi.repository import Gio, GLib

here = Path(__file__).resolve().parent
desktop = here.parent / 'applications/com.spotify.Client.desktop'
icons = here.parent / 'icons/hicolor/scalable/apps'


def palette(metadata, albums):
    album = metadata.get('xesam:album', '').strip().lower()
    artists = {artist.lower() for artist in metadata.get('xesam:artist', [])}
    # Spotify can send only the lead artist and put guests in the title.
    credit = re.search(r'[(\[](?:with|feat\.?|ft\.?)\s+[^)\]]*\bthe weeknd\b',
                       metadata.get('xesam:title', ''), re.I)
    # The vocal mix of Odd Look has no guest credit in either MPRIS field.
    odd_look = metadata.get('xesam:url') == 'https://open.spotify.com/track/3Q6mwJseOFYBJ10d5CXp4o'
    if not (credit or odd_look or artists.intersection({'the weeknd', 'abel tesfaye'})):
        if 'the noise' not in artists or not album.startswith('the noise'):
            return None
    for name, accent, shade, singles in albums:
        if any(album.startswith(prefix.lower()) for prefix in [name, *singles]):
            return accent, shade
    return None


def set_icon(colors):
    if not desktop.is_file() or desktop.is_symlink():
        return
    entry = desktop.read_text()
    if 'X-SpotX-Crimson=true' not in entry.splitlines():
        return
    icon = 'spotx-crimson'
    if colors:
        accent, shade = colors
        if not all(re.fullmatch('#[a-f0-9]{6}', c) for c in colors):
            return
        svg = (icons / 'spotx-crimson.svg').read_text()
        svg = re.sub('#(?:ff5364|fb163c|ff334c)', accent, svg).replace('#ac001d', shade)
        path = here / f'icon-{accent[1:]}-{shade[1:]}.svg'
        if not path.exists():
            with path.open('x') as f:
                f.write(svg)
        icon = str(path)
    # Plasma caches the image by name. Change the reference only on era changes.
    updated = re.sub(r'^Icon=.*$', lambda _: f'Icon={icon}', entry, flags=re.M)
    if updated != entry:
        with tempfile.NamedTemporaryFile('w', dir=desktop.parent, delete=False) as f:
            f.write(updated)
        os.replace(f.name, desktop)


def watch():
    with (here / 'watch.lock').open('a') as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return
        albums = json.loads((here / 'albums.json').read_text())
        loop = GLib.MainLoop()
        player = Gio.DBusProxy.new_for_bus_sync(
            Gio.BusType.SESSION, Gio.DBusProxyFlags.DO_NOT_AUTO_START, None,
            'org.mpris.MediaPlayer2.spotify', '/org/mpris/MediaPlayer2',
            'org.mpris.MediaPlayer2.Player', None)

        def update(*_):
            if not player.get_name_owner():
                loop.quit()
                return
            metadata = player.get_cached_property('Metadata')
            set_icon(palette(metadata.unpack() if metadata else {}, albums))

        player.connect('notify::g-name-owner', update)
        player.connect('g-properties-changed', lambda p, changes, unused:
                       update() if changes.lookup_value('Metadata', None) else None)
        if player.get_name_owner():
            update()
        else:
            GLib.timeout_add_seconds(30, update)
        try:
            loop.run()
        finally:
            set_icon(None)


if __name__ == '__main__':
    # Keep Flatpak's original command, arguments, and desktop activation token.
    if len(sys.argv) > 1 and os.fork():
        os.execv(sys.argv[1], sys.argv[1:])
    watch()
