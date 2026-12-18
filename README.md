# Proton Drive for Dolphin

Keeps `~/protondrive` in step with a `protondrive` folder on Proton Drive, on Linux with KDE Plasma 6.

- **Green check** in Dolphin on files that are on this computer and synced.
- **Blue down arrow and a percentage** on a file while it downloads.
- **Blue up arrow** on a file while it uploads.
- **Files on demand:** a file that is only on Proton Drive shows as a tiny `name.proton` placeholder. Open it and the real file downloads, takes its place and opens.
- **Two-way:** local changes upload within seconds; Proton Drive is checked about every 5 minutes.

Unofficial, and not affiliated with Proton. It drives Proton's own [Drive CLI](https://proton.me/support/drive-cli), which handles sign-in and encryption; this project never sees your password.

## Requirements

Made and tested on Arch Linux with Dolphin 26.12, KDE Frameworks 6.33, Qt 6.12 and Proton Drive CLI 0.9.0.

```sh
sudo pacman -S --needed python inotify-tools libnotify gcc pkgconf qt6-base kio shared-mime-info xdg-utils
```

Python 3.11 or newer. The folder must be on a filesystem with extended attributes (btrfs, ext4, xfs).

## Install

1. Download the CLI from [Proton](https://proton.me/download/drive/cli/index.html), save it as `~/.local/bin/proton-drive` and make it executable.
2. Sign in: `~/.local/bin/proton-drive auth login`
3. Run `./install.sh`. It asks for sudo once, to put the plugin in `/usr/lib/qt6/plugins/kf6/overlayicon/`.
4. Close every Dolphin window and open it again.

The plugin path is Arch's; other distributions may use another one.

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
rm ~/.local/bin/protondrive-sync ~/.config/systemd/user/protondrive-sync.service
rm ~/.local/share/applications/protondrive-open.desktop ~/.local/share/mime/packages/protondrive-placeholder.xml
update-mime-database ~/.local/share/mime
rm -r ~/.local/state/protondrive-sync
sudo rm /usr/lib/qt6/plugins/kf6/overlayicon/protondriveoverlay.so
```

## How it works

`protondrive-sync` is a Python service with no dependencies beyond the standard library. It remembers in SQLite what each file held when both sides last agreed, which is how it tells a local change from a remote one. A synced file gets the extended attribute `user.protondrive.synced` (inode, size and modification time), and the Dolphin plugin shows the check while that still matches. During a transfer, `user.protondrive.progress` holds the percentage, or `up` for an upload.

## License

[MIT](LICENSE)
