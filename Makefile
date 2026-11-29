# Kiln, compiled into one program (the Cabby libraries in it; it needs only
# SDL 3), and installed with its launcher and icon, for one user: run
# without sudo.
#
#     make                  kiln, compiled
#     make install          in ~/.local: bin/kiln, its .desktop file, its icon
#     make test             its tests, interpreted and compiled
#     make uninstall, make clean
#
# CABBY is the cabby to compile with (make CABBY=../cabby/cabby); PREFIX is
# where it goes (make install PREFIX=/usr/local, with sudo, for everyone).

CABBY ?= cabby
PREFIX ?= $(HOME)/.local
BINDIR ?= $(PREFIX)/bin
DATADIR ?= $(PREFIX)/share
NEEDS = 1.68.0
SOURCES = kiln.cby editor.hby tools.hby icons.hby photos.hby poses.hby model.hby model.cby

# the launchers' and icons' caches brought up to date (when the computer
# has the programs for them)
CACHES = if command -v update-desktop-database > /dev/null; then \
		update-desktop-database $(DESTDIR)$(DATADIR)/applications; fi; \
	if command -v gtk-update-icon-cache > /dev/null; then \
		gtk-update-icon-cache -q -f -t $(DESTDIR)$(DATADIR)/icons/hicolor; fi; true

all: kiln

# (Cabby is checked first: an older one says only what it hasn't got)
kiln: $(SOURCES)
	@have=$$($(CABBY) --version 2> /dev/null | sed -n '1s/^Cabby \([0-9.]*\).*/\1/p'); \
	if [ -z "$$have" ]; then \
		echo "Kiln needs Cabby, and $(CABBY) isn't found: make CABBY=path/to/cabby"; exit 1; fi; \
	if [ "$$(printf '%s\n%s\n' $(NEEDS) $$have | sort -t. -k1,1n -k2,2n -k3,3n | head -1)" != "$(NEEDS)" ]; then \
		echo "Kiln needs Cabby $(NEEDS) or newer, and $(CABBY) is $$have:"; \
		echo "in Cabby's folder, git pull, make and sudo make install"; exit 1; fi
	$(CABBY) -c kiln.cby -o kiln

test:
	tests/run.sh $(CABBY) run
	tests/run.sh $(CABBY) compile

install: kiln
	install -d $(DESTDIR)$(BINDIR) $(DESTDIR)$(DATADIR)/applications $(DESTDIR)$(DATADIR)/icons/hicolor/scalable/apps
	install -m 755 kiln $(DESTDIR)$(BINDIR)/kiln
	sed 's|^Exec=kiln|Exec=$(BINDIR)/kiln|' kiln.desktop > $(DESTDIR)$(DATADIR)/applications/kiln.desktop
	chmod 644 $(DESTDIR)$(DATADIR)/applications/kiln.desktop
	install -m 644 icons/kiln.svg $(DESTDIR)$(DATADIR)/icons/hicolor/scalable/apps/kiln.svg
	@$(CACHES)
	@echo "Kiln installed: $(BINDIR)/kiln, and in $(DATADIR) its launcher and icon"

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/kiln $(DESTDIR)$(DATADIR)/applications/kiln.desktop \
		$(DESTDIR)$(DATADIR)/icons/hicolor/scalable/apps/kiln.svg
	@$(CACHES)

clean:
	rm -f kiln

.PHONY: all test install uninstall clean
