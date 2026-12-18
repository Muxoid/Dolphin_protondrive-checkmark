# Proton Drive for Dolphin

Keeps `~/protondrive` in step with a `protondrive` folder on Proton Drive, on Linux with KDE Plasma 6.

- **Green check** in Dolphin on files that are on this computer and synced.
- **Blue down arrow and a percentage** on a file while it downloads.
- **Blue up arrow** on a file while it uploads.
- **Files on demand:** a file that is only on Proton Drive shows as a tiny `name.proton` placeholder. Open it and the real file downloads, takes its place and opens.
- **Two-way:** local changes upload within seconds; Proton Drive is checked about every 5 minutes.

Unofficial, and not affiliated with Proton. It drives Proton's own [Drive CLI](https://proton.me/support/drive-cli), which handles sign-in and encryption; this project never sees your password.

## Install

**Arch Linux**, as a package:

```sh
git clone https://github.com/Muxoid/Dolphin_protondrive-checkmark.git
cd Dolphin_protondrive-checkmark
makepkg -si
protondrive-sync --setup
```

**Other distributions**, from source:

```sh
make
sudo make install
protondrive-sync --setup
```

Then close every Dolphin window and open it again.

`--setup` downloads Proton's CLI from proton.me if you don't have it and checks its checksum, opens the Proton sign-in in your browser, and starts the sync. It is also in the app menu as "Set up Proton Drive for Dolphin".

### What it needs

KDE Plasma 6, systemd, Python 3.11 or newer, `inotifywait` (inotify-tools), `notify-send` (libnotify), and to build: make, a C++20 compiler, pkg-config, qmake6, and the development files of Qt 6 Base and KDE Frameworks 6 KIO. `~/protondrive` must be on a filesystem with extended attributes (btrfs, ext4, xfs).

Dolphin plugins are compiled, so build it on the system that will run it. Made and tested on Arch Linux with Dolphin 26.12, KDE Frameworks 6.33, Qt 6.12 and Proton Drive CLI 0.9.0; other distributions are untested. If their folders differ, set `PLUGINDIR`, `MOC` or `KF6INCLUDE` for `make`.

## How it behaves

| You do | What happens |
|---|---|
| Add or edit a file here | It uploads; an edit becomes a new revision |
| Open `name.proton` | The file downloads, is checked against Proton's checksum, and opens |
| Delete a synced file here | It turns back into a placeholder; Proton Drive keeps it |
| Edit a downloaded file on Proton Drive | The local copy is updated |
| Edit it in both places | Both are kept; the local one is renamed "conflict copy" |
| Delete a file on Proton Drive | The placeholder goes; a downloaded copy stays, without its check |
| Rename or move a file here | It uploads under the new name; the old one stays on Proton Drive |

Nothing is ever deleted on Proton Drive from here.

## Limits

- The percentage needs icons of about 48 px or more to be readable.
- Placeholders are small files, so other programs can't open a cloud-only file by its real name.
- A file downloads completely before it opens: no streaming.
- Proton Docs and Sheets, symlinks, and names containing `/` are skipped.

## Troubleshooting

```sh
journalctl --user -u protondrive-sync -f     # what it is doing
systemctl --user restart protondrive-sync    # check Proton Drive now
```

## Uninstall

This leaves `~/protondrive` and everything on Proton Drive alone.

```sh
systemctl --user disable --now protondrive-sync
sudo pacman -R dolphin-protondrive-git     # or, from source: sudo make uninstall
rm -r ~/.local/state/protondrive-sync
```

## How it works

`protondrive-sync` is a Python service with no dependencies beyond the standard library. It remembers in SQLite what each file held when both sides last agreed, which is how it tells a local change from a remote one. A synced file gets the extended attribute `user.protondrive.synced` (inode, size and modification time), and the Dolphin plugin shows the check while that still matches. During a transfer, `user.protondrive.progress` holds the percentage, or `up` for an upload.

## License

[MIT](LICENSE)
