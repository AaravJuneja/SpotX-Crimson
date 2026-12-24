#!/usr/bin/env python3
"""Install the optional Plasma integration in the current user's home."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess

source = Path(__file__).resolve().parent
home = Path.home()
data = home / '.local/share'
dest = data / 'crimson-desktop'
settings = dest / 'settings.json'
scheme = data / 'color-schemes/CrimsonDusk.colors'
unit = home / '.config/systemd/user/crimson-colors.service'
command = home / '.local/bin/crimson-colors'
hokum = home / '.config/hokum'


def read(key):
    return subprocess.check_output(['kreadconfig6', '--file', 'kdeglobals', '--group', 'General',
                                    '--key', key], text=True).strip()


def systemctl(*args):
    subprocess.run(['systemctl', '--user', *args], check=True)


def install(args):
    for tool in ('systemctl', 'kwriteconfig6', 'kreadconfig6', 'plasma-apply-colorscheme'):
        if not shutil.which(tool):
            raise SystemExit(f'Missing {tool}')
    subprocess.run(['/usr/bin/python3', '-c', 'from gi.repository import Gio, GLib'], check=True)
    if settings.exists():
        saved = json.loads(settings.read_text())
        if command.is_symlink() and command.resolve() != dest / 'colors.py':
            raise SystemExit(f'Unexpected command at {command}')
    else:
        for path in (dest, scheme, unit, command):
            if path.exists() or path.is_symlink():
                raise SystemExit(f'Refusing to overwrite {path}')
        saved = {key: read(key) for key in ('ColorScheme', 'AccentColor', 'accentColorFromWallpaper')}
        if not saved['ColorScheme'] or saved['ColorScheme'] == 'CrimsonDusk':
            raise SystemExit('Choose a starting color scheme in Plasma before installing.')
    if args.hokum and not saved.get('hokum'):
        config = hokum / 'config.kdl'
        if not config.is_file() or 'theme "capsule"' not in config.read_text().splitlines():
            raise SystemExit('The optional Hokum integration requires the Capsule theme.')
        if (hokum / 'themes/crimson.kdl').exists():
            raise SystemExit('A custom Hokum theme named crimson already exists.')
    saved['hokum'] = args.hokum or saved.get('hokum', False)
    saved['tabs'] = args.tabs or saved.get('tabs', '')
    for directory in (dest, scheme.parent, unit.parent, command.parent):
        directory.mkdir(parents=True, exist_ok=True)
    settings.write_text(json.dumps(saved, indent=2))
    for file in (source / 'colors.py', source.parent / 'albums.json', source.parent / 'crimson-launch.py'):
        shutil.copyfile(file, dest / file.name)
    (dest / 'colors.py').chmod(0o755)
    shutil.copyfile(source / scheme.name, scheme)
    shutil.copyfile(source / unit.name, unit)
    if not command.is_symlink():
        command.symlink_to(dest / 'colors.py')
    systemctl('daemon-reload')
    systemctl('enable', unit.name)
    systemctl('restart', unit.name)


def remove():
    if not settings.is_file():
        raise SystemExit('Desktop sync is not installed.')
    saved = json.loads(settings.read_text())
    subprocess.run([dest / 'colors.py', 'off'], check=True)
    if command.is_symlink() and command.resolve() == dest / 'colors.py':
        command.unlink()
    for path in (unit, scheme, dest / 'colors.py', dest / 'crimson-launch.py', dest / 'albums.json'):
        path.unlink(missing_ok=True)
    if saved['hokum']:
        (hokum / 'themes/crimson.kdl').unlink(missing_ok=True)
    settings.unlink()
    if not any(dest.iterdir()):
        dest.rmdir()
    systemctl('daemon-reload')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--tabs', metavar='PROFILE', help='tint Konsole and Yakuake tabs using this profile')
    parser.add_argument('--hokum', action='store_true', help='tint Capsule notifications')
    parser.add_argument('--remove', action='store_true', help='restore the saved colors and remove the service')
    args = parser.parse_args()
    if args.remove:
        remove()
    else:
        install(args)
