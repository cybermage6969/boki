SCHEME     = boki
PROJECT    = boki.xcodeproj
BUILD_DIR  = .build
APP_NAME   = Boki.app
DMG_NAME   = Boki.dmg
DMG_TMP    = $(BUILD_DIR)/dmg_staging
INSTALL_DIR = $(HOME)/Applications

.PHONY: build install clean run open dmg

## Build Release binary
build:
	xcodebuild \
		-project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration Release \
		-derivedDataPath $(BUILD_DIR) \
		CODE_SIGN_IDENTITY="-" \
		CODE_SIGNING_REQUIRED=NO \
		CODE_SIGNING_ALLOWED=NO \
		build
	@echo "✅ Build succeeded: $(BUILD_DIR)/Build/Products/Release/$(APP_NAME)"

## Install to ~/Applications (no sudo required)
install: build
	@mkdir -p $(INSTALL_DIR)
	@rm -rf $(INSTALL_DIR)/$(APP_NAME)
	@cp -r $(BUILD_DIR)/Build/Products/Release/$(APP_NAME) $(INSTALL_DIR)/
	@echo "✅ Installed to $(INSTALL_DIR)/$(APP_NAME)"

## Build and run directly
run: build
	open $(BUILD_DIR)/Build/Products/Release/$(APP_NAME)

## Install and open
open: install
	open $(INSTALL_DIR)/$(APP_NAME)

## Create distributable DMG (drag-to-install)
dmg: build
	@echo "Creating DMG..."
	@rm -rf "$(DMG_TMP)"
	@mkdir -p "$(DMG_TMP)"
	@cp -r "$(BUILD_DIR)/Build/Products/Release/$(APP_NAME)" "$(DMG_TMP)/"
	@ln -sf /Applications "$(DMG_TMP)/Applications"
	@hdiutil create \
		-volname "Boki" \
		-srcfolder "$(DMG_TMP)" \
		-ov \
		-format UDZO \
		-quiet \
		"$(DMG_NAME)"
	@rm -rf "$(DMG_TMP)"
	@echo "✅ DMG ready: $(DMG_NAME)"
	@open .

## Clean build artifacts
clean:
	@rm -rf $(BUILD_DIR)
	@rm -f $(DMG_NAME)
	@echo "✅ Cleaned"
