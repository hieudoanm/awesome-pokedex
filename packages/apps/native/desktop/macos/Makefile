APP_NAME := Pokebar
ROOT := ../../../../..
BUILD_DIR := build
APP := $(BUILD_DIR)/$(APP_NAME).app
RESOURCES := $(APP)/Contents/Resources
FRONT_SPRITES := $(ROOT)/packages/assets/images/front
MONSTERS_JSON := $(ROOT)/packages/landing/src/data/pocket-monsters.json

.PHONY: build run clean sprites check

build: check
	swift build -c release
	rm -rf "$(APP)"
	mkdir -p "$(APP)/Contents/MacOS" "$(RESOURCES)/front"
	cp ".build/release/$(APP_NAME)" "$(APP)/Contents/MacOS/$(APP_NAME)"
	cp Info.plist "$(APP)/Contents/Info.plist"
	./scripts/make-icon.sh "$(ROOT)/assets/branding/svg/logo.svg" "$(RESOURCES)/AppIcon.icns"
	cp "$(MONSTERS_JSON)" "$(RESOURCES)/pocket-monsters.json"
	rsync -a --delete "$(FRONT_SPRITES)/" "$(RESOURCES)/front/"
	codesign --force --sign - "$(APP)" >/dev/null 2>&1 || true
	plutil -lint "$(APP)/Contents/Info.plist" >/dev/null
	@echo "built $(APP)"

check:
	@test -f "$(MONSTERS_JSON)" || { echo "missing $(MONSTERS_JSON)"; exit 1; }
	@test -f "$(FRONT_SPRITES)/1.png" || { echo "missing front sprites — run make sprites"; exit 1; }

sprites:
	cd "$(ROOT)" && pnpm --filter @awesome-pokedex/data download:front-sprites

run: build
	open "$(APP)"

clean:
	rm -rf .build build
