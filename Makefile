SCHEME     = boki
PROJECT    = boki.xcodeproj
BUILD_DIR  = .build
APP_NAME   = Boki.app
INSTALL_DIR = $(HOME)/Applications

.PHONY: build install clean run open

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
	@echo "First run: right-click → Open to bypass Gatekeeper"

## Build and run directly
run: build
	open $(BUILD_DIR)/Build/Products/Release/$(APP_NAME)

## Install and open
open: install
	open $(INSTALL_DIR)/$(APP_NAME)

## Clean build artifacts
clean:
	rm -rf $(BUILD_DIR)
	@echo "✅ Cleaned"
