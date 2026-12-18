#!/usr/bin/env bash
# Builds the Dolphin badge plugin. Install: sudo install -Dm755 protondriveoverlay.so /usr/lib/qt6/plugins/kf6/overlayicon/
set -euo pipefail
cd "$(dirname "$0")"
inc="$(pkg-config --cflags Qt6Core Qt6Gui Qt6Widgets Qt6Network) -I/usr/include/KF6/KIOCore -I/usr/include/KF6/KIO -I/usr/include/KF6/KCoreAddons -I/usr/include/KF6/KService -I/usr/include/KF6/KConfigCore"
/usr/lib/qt6/moc $inc protondriveoverlay.cpp -o protondriveoverlay.moc
g++ -std=c++20 -O2 -fPIC -shared $inc -I. protondriveoverlay.cpp -o protondriveoverlay.so $(pkg-config --libs Qt6Core) -lKF6KIOCore
