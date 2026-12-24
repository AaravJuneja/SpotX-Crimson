#!/usr/bin/python3
"""Follow Spotify release colors in a KDE Plasma session."""
import json
from pathlib import Path
import re
import runpy
import subprocess
import sys
from gi.repository import Gio, GLib

home = Path.home()
here = Path(__file__).resolve().parent
settings = json.loads((here / 'settings.json').read_text())
palette = runpy.run_path(str(here / 'crimson-launch.py'))['palette']
albums = json.loads((here / 'albums.json').read_text())
default = ('#ff354d', '#650819')
known = {accent for _, accent, _, _ in albums} | {default[0]}
unit = 'crimson-colors.service'
bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)


def run(*args):
    subprocess.run(args, check=True, timeout=10)


def tabs(accent):
    def call(name, path, interface, method, args=None):
        return bus.call_sync(name, path, interface, method, args, None,
                             Gio.DBusCallFlags.NO_AUTO_START, 750, None).unpack()

    names, = call('org.freedesktop.DBus', '/org/freedesktop/DBus', 'org.freedesktop.DBus', 'ListNames')
    for name in names:
        if name != 'org.kde.yakuake' and not re.fullmatch(r'org.kde.konsole-\d+', name):
            continue
        try:
            xml, = call(name, '/Sessions', 'org.freedesktop.DBus.Introspectable', 'Introspect')
            for number in re.findall(r'<node name="(\d+)"', xml):
                session = (name, '/Sessions/' + number, 'org.kde.konsole.Session')
                if call(*session, 'profile')[0] != settings['tabs']:
                    continue
                current = call(*session, 'tabColor')[0]
                if current in known or (accent and current == '#000000'):
                    call(*session, 'setTabColor', GLib.Variant('(s)', (accent,)))
        except GLib.Error:
            continue  # A terminal may close during a track change.


def notify_theme(accent, shade):
    path = home / '.config/hokum/themes/crimson.kdl'
    path.parent.mkdir(exist_ok=True)
    rgb = [int(shade[n:n+2], 16) for n in (1, 3, 5)]
    tint = '#' + ''.join(f'{int(channel * 0.32 + 17):02x}' for channel in rgb)
    theme = f'''theme "capsule"
name "Crimson"
tokens {{
    fill "{tint}" "#101014"
    text "#faf7fb"
    muted "#c7c3ce"
    border 1 "{accent}66"
    accent "{accent}"
}}
'''
    tmp = path.with_suffix('.tmp')
    tmp.write_text(theme)
    tmp.replace(path)


def preference(key, value):
    run('kwriteconfig6', '--file', 'kdeglobals', '--group', 'General', '--key', key, value or '--delete')


def apply(colors):
    if colors:
        if not all(re.fullmatch('#[a-f0-9]{6}', color) for color in colors):
            raise ValueError('Bad palette')
        accent, shade = colors
        scheme = 'CrimsonDusk'
        rgb = ','.join(str(int(accent[n:n+2], 16)) for n in (1, 3, 5))
    else:
        scheme = settings['ColorScheme']
        rgb = settings['AccentColor']
    # Plasma 6.8.4 applies -a transiently. Also persist the custom accent preference.
    preference('accentColorFromWallpaper', 'false' if colors else settings['accentColorFromWallpaper'])
    preference('AccentColor', rgb)
    active = subprocess.check_output(['kreadconfig6', '--file', 'kdeglobals', '--group', 'General',
                                      '--key', 'ColorScheme'], text=True).strip()
    if active != scheme:
        run('plasma-apply-colorscheme', scheme)
    elif colors:
        run('plasma-apply-colorscheme', '--accent-color', accent)
    # 6.8.4 can announce the palette before its writes reach disk. Refresh the
    # GTK bridge and the Qt application palette once the tool has exited.
    bus.emit_signal(None, '/kdeglobals', 'org.kde.kconfig.notify', 'ConfigChanged',
                    GLib.Variant('(a{saay})', ({'General': [b'AccentColor', b'ColorScheme'],
                                                'Colors:Selection': [b'BackgroundNormal']},)))
    bus.emit_signal(None, '/KGlobalSettings', 'org.kde.KGlobalSettings', 'notifyChange',
                    GLib.Variant('(ii)', (0, 0)))
    bus.flush_sync(None)
    if settings['tabs']:
        tabs(accent if colors else '')
    if not settings['hokum']:
        return
    config = home / '.config/hokum/config.kdl'
    if not config.is_file():
        return
    if colors:
        notify_theme(accent, shade)
    old = config.read_text()
    before, after = ('capsule', 'crimson') if colors else ('crimson', 'capsule')
    new = re.sub(rf'^theme "{before}"$', f'theme "{after}"', old, count=1, flags=re.M)
    if new != old:
        config.write_text(new)


def watch():
    player = Gio.DBusProxy.new_sync(bus, Gio.DBusProxyFlags.DO_NOT_AUTO_START, None,
                                    'org.mpris.MediaPlayer2.spotify', '/org/mpris/MediaPlayer2',
                                    'org.mpris.MediaPlayer2.Player', None)
    last = pending = None

    def refresh():
        nonlocal last, pending
        pending = None
        metadata = player.get_cached_property('Metadata') if player.get_name_owner() else None
        colors = palette(metadata.unpack(), albums) if metadata else None
        colors = colors or default
        if colors != last:
            try:
                apply(colors)
                last = colors
            except (OSError, subprocess.SubprocessError, GLib.Error) as error:
                print(error, file=sys.stderr)
        return False

    def queue(*_):
        nonlocal pending
        if pending:
            GLib.source_remove(pending)
        pending = GLib.timeout_add(300, refresh)

    player.connect('notify::g-name-owner', queue)
    player.connect('g-properties-changed', lambda p, changes, invalidated:
                   queue() if changes.lookup_value('Metadata', None) or 'Metadata' in invalidated else None)
    refresh()
    GLib.MainLoop().run()


if __name__ == '__main__':
    command = sys.argv[1] if len(sys.argv) > 1 else 'status'
    if command == 'watch':
        watch()
    elif command == 'on':
        run('systemctl', '--user', 'enable', '--now', unit)
    elif command == 'off':
        run('systemctl', '--user', 'disable', '--now', unit)
        apply(None)
    elif command == 'status':
        subprocess.run(['systemctl', '--user', 'is-active', unit])
        run('kreadconfig6', '--file', 'kdeglobals', '--group', 'General', '--key', 'AccentColor')
    else:
        sys.exit('Usage: crimson-colors [on|off|status]')
