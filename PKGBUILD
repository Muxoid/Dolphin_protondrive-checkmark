# Arch package: makepkg -si
pkgname=dolphin-protondrive-git
pkgver=r0
pkgrel=1
pkgdesc="Proton Drive sync for Dolphin: green checks, transfer arrows and files on demand (unofficial)"
arch=('x86_64' 'aarch64')
url="https://github.com/Muxoid/Dolphin_protondrive-checkmark"
license=('MIT')
depends=('python' 'inotify-tools' 'libnotify' 'kio' 'qt6-base' 'shared-mime-info' 'xdg-utils' 'systemd')
optdepends=('dolphin: the file manager the badges are for')
makedepends=('git')
options=('!debug')
provides=('dolphin-protondrive')
conflicts=('dolphin-protondrive')
install=dolphin-protondrive.install
source=("$pkgname::git+$url.git")
sha256sums=('SKIP')

pkgver() {
  cd "$pkgname"
  printf 'r%s.%s' "$(git rev-list --count HEAD)" "$(git rev-parse --short HEAD)"
}

build() {
  make -C "$pkgname"
}

package() {
  make -C "$pkgname" DESTDIR="$pkgdir" install
}
