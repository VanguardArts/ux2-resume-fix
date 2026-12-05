PREFIX ?= $(HOME)/.local

.PHONY: install uninstall icons screenshots deb rpm clean

install:
	PREFIX=$(PREFIX) bash install.sh

uninstall:
	PREFIX=$(PREFIX) bash uninstall.sh

icons:
	python3 scripts/make_icons.py

screenshots:
	python3 scripts/make_screenshots.py

deb:
	bash scripts/build-deb.sh

rpm:
	bash scripts/build-rpm.sh

clean:
	rm -rf build
