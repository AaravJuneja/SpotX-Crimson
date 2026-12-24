#!/usr/bin/env bash
# Build, upgrade and remove the widget with an isolated Plasma data directory.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export XDG_DATA_HOME="$work/share" XDG_CONFIG_HOME="$work/config" QT_QPA_PLATFORM=offscreen
kpackagetool6 -t Plasma/Applet -i "$PWD/stats"
kpackagetool6 -t Plasma/Applet -u "$PWD/stats"
kpackagetool6 -t Plasma/Applet -r org.ember.stats
package="$XDG_DATA_HOME/plasma/plasmoids/org.ember.nowplaying"
python3 widget/install.py
python3 widget/install.py
cp tests/tst_widget.qml "$package/contents/"
qmltestrunner -input "$package/contents/tst_widget.qml"
kpackagetool6 -t Plasma/Applet -r org.ember.nowplaying
[[ ! -e $package ]]
