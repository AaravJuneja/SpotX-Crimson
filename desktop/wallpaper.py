#!/usr/bin/env python3
"""Add a sunset shader to a user-installed Smart Video Wallpaper Reborn plugin."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess

plasma = Path.home() / '.local/share/plasma'
video = plasma / 'wallpapers/luisbocanegra.smart.video.wallpaper.reborn/contents/ui/VideoPlayer.qml'
shader = video.with_name('crimson-sunset.frag.qsb')


def sunset(text, name):
    marker = '    VideoOutput {\n        id: videoOutput\n'
    if text.count(marker) != 1 or 'layer.effect:' in text or 'import QtMultimedia\n' not in text:
        raise SystemExit('Unrecognized VideoPlayer.qml. Leaving it unchanged.')
    if not name or Path(name).name != name or name in ('.', '..'):
        raise SystemExit('Pass only the video filename, including its extension.')
    compiler = shutil.which('qsb-qt6') or shutil.which('qsb')
    if not compiler or shader.exists():
        raise SystemExit('Install Qt 6 Shader Tools and check for a previous shader installation.')
    subprocess.run([compiler, '--glsl', '100 es,120,150', '-o', shader,
                    Path(__file__).with_name('sunset.frag')], check=True)
    text = text.replace('import QtMultimedia\n', 'import QtMultimedia\nimport org.kde.kirigami as Kirigami\n')
    return text.replace(marker, marker + '''        layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software &&
            String(root.playerSource?.filename || "").endsWith(''' + json.dumps('/' + name) + ''') &&
            !Qt.colorEqual(Kirigami.Theme.focusColor, "#efab39")
        layer.effect: ShaderEffect {
            property color accent: videoOutput.Kirigami.Theme.focusColor
            Behavior on accent { ColorAnimation { duration: 720; easing.type: Easing.InOutCubic } }
            fragmentShader: "crimson-sunset.frag.qsb"
        }
''')


def change(file, name):
    backup = file.with_suffix('.qml.crimson-original')
    installed = file.with_suffix('.qml.crimson-installed')
    if not file.is_file() or file.is_symlink():
        raise SystemExit(f'Expected a local plugin file at {file}')
    if backup.exists() or installed.exists():
        raise SystemExit(f'Already customized. Restore {file} before reapplying.')
    updated = sunset(file.read_text(), name)
    shutil.copyfile(file, backup)
    installed.write_text(updated)
    file.write_text(updated)


def restore(file):
    backup = file.with_suffix('.qml.crimson-original')
    installed = file.with_suffix('.qml.crimson-installed')
    if not backup.exists():
        return
    if not installed.exists() or not file.is_file() or file.read_bytes() != installed.read_bytes():
        raise SystemExit(f'{file} changed after installation. Review {backup} before restoring.')
    backup.replace(file)
    installed.unlink()
    shader.unlink(missing_ok=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--sunset', metavar='FILENAME', help='tint amber light in one Smart Video Wallpaper Reborn clip')
    group.add_argument('--restore', action='store_true', help='restore the original wallpaper plugin')
    args = parser.parse_args()
    if args.restore:
        restore(video)
    else:
        change(video, args.sunset)
