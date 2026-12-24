#!/usr/bin/env python3
"""Stage a self-contained Plasma package with the current Crimson assets."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


def install():
    source = Path(__file__).resolve().parent
    metadata = json.loads((source / 'metadata.json').read_text())
    data = Path(os.environ.get('XDG_DATA_HOME') or Path.home() / '.local/share')
    target = data / 'plasma/plasmoids' / metadata['KPlugin']['Id']
    with tempfile.TemporaryDirectory() as tmp:
        package = Path(tmp)
        shutil.copytree(source / 'contents', package / 'contents')
        for name in ('metadata.json', 'LICENSE'):
            shutil.copyfile(source / name, package / name)
        albums = json.loads((source.parent / 'albums.json').read_text())
        logo = (source.parent / 'crimson.svg').read_text()
        (package / 'contents/ui/Assets.js').write_text(
            f'var albums = {json.dumps(albums)};\nvar logo = {json.dumps(logo)};\n')
        action = '--upgrade' if target.exists() else '--install'
        subprocess.run(['kpackagetool6', '-t', 'Plasma/Applet', action, tmp], check=True)


if __name__ == '__main__':
    install()
