# make && sudo make install, then run as yourself: protondrive-sync --setup
PREFIX     ?= /usr
BINDIR     ?= $(PREFIX)/bin
DATADIR    ?= $(PREFIX)/share
UNITDIR    ?= $(PREFIX)/lib/systemd/user
QMAKE      ?= $(firstword $(shell command -v qmake6 qmake-qt6) qmake6)
PLUGINDIR  ?= $(shell $(QMAKE) -query QT_INSTALL_PLUGINS)/kf6/overlayicon
MOC        ?= $(shell $(QMAKE) -query QT_HOST_LIBEXECS)/moc
KF6INCLUDE ?= /usr/include/KF6
CXXFLAGS   ?= -O2

INC  = $(shell pkg-config --cflags Qt6Core Qt6Gui) -I$(KF6INCLUDE)/KIOCore -I$(KF6INCLUDE)/KIO -I$(KF6INCLUDE)/KCoreAddons
LIBS = $(shell pkg-config --libs Qt6Core) -lKF6KIOCore
TEXT = build/protondrive-sync.service build/protondrive-open.desktop build/protondrive-setup.desktop

all: build/protondriveoverlay.so $(TEXT)

build/protondriveoverlay.so: dolphin/protondriveoverlay.cpp
	@mkdir -p build
	$(MOC) $(INC) $< -o build/protondriveoverlay.moc
	$(CXX) -std=c++20 -fPIC -shared $(CPPFLAGS) $(CXXFLAGS) $(INC) -Ibuild $< -o $@ $(LDFLAGS) $(LIBS)

build/%: data/%.in Makefile
	@mkdir -p build
	sed 's#@BINDIR@#$(BINDIR)#g' $< > $@

install: all
	install -Dm755 build/protondriveoverlay.so "$(DESTDIR)$(PLUGINDIR)/protondriveoverlay.so"
	install -Dm755 protondrive-sync "$(DESTDIR)$(BINDIR)/protondrive-sync"
	install -Dm644 build/protondrive-sync.service "$(DESTDIR)$(UNITDIR)/protondrive-sync.service"
	install -Dm644 build/protondrive-open.desktop "$(DESTDIR)$(DATADIR)/applications/protondrive-open.desktop"
	install -Dm644 build/protondrive-setup.desktop "$(DESTDIR)$(DATADIR)/applications/protondrive-setup.desktop"
	install -Dm644 data/protondrive-placeholder.xml "$(DESTDIR)$(DATADIR)/mime/packages/protondrive-placeholder.xml"
	install -Dm644 LICENSE "$(DESTDIR)$(DATADIR)/licenses/dolphin-protondrive/LICENSE"
	if [ -z "$(DESTDIR)" ]; then update-mime-database "$(DATADIR)/mime"; fi

uninstall:
	rm -f "$(DESTDIR)$(PLUGINDIR)/protondriveoverlay.so" "$(DESTDIR)$(BINDIR)/protondrive-sync" \
	  "$(DESTDIR)$(UNITDIR)/protondrive-sync.service" "$(DESTDIR)$(DATADIR)/applications/protondrive-open.desktop" \
	  "$(DESTDIR)$(DATADIR)/applications/protondrive-setup.desktop" "$(DESTDIR)$(DATADIR)/mime/packages/protondrive-placeholder.xml"
	rm -rf "$(DESTDIR)$(DATADIR)/licenses/dolphin-protondrive"
	if [ -z "$(DESTDIR)" ]; then update-mime-database "$(DATADIR)/mime"; fi

clean:
	rm -rf build

.PHONY: all install uninstall clean
