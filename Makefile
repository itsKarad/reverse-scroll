SWIFTC = xcrun swiftc -target $(shell uname -m)-apple-macosx13.0 -module-cache-path .build/modules -warnings-as-errors
APP = .build/Reverse Scroll.app
SIGN_IDENTITY ?= -

.PHONY: app
app: .build/ReverseScroll .build/ReverseScroll.icns Resources/Info.plist
	plutil -lint Resources/Info.plist
	@mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	cp Resources/Info.plist "$(APP)/Contents/"
	cp .build/ReverseScroll "$(APP)/Contents/MacOS/"
	cp .build/ReverseScroll.icns "$(APP)/Contents/Resources/"
	codesign --force --sign "$(SIGN_IDENTITY)" "$(APP)"
	codesign --verify --strict "$(APP)"

.build/ReverseScroll.icns: Resources/ReverseScroll.svg Scripts/RenderIcon.swift
	@mkdir -p .build/ReverseScroll.iconset
	$(SWIFTC) Scripts/RenderIcon.swift -o .build/RenderIcon
	.build/RenderIcon $< .build/ReverseScroll.iconset
	iconutil -c icns .build/ReverseScroll.iconset -o $@

.build/ReverseScroll: $(wildcard Sources/*.swift) Makefile
	@mkdir -p .build
	$(SWIFTC) -Osize -whole-module-optimization Sources/*.swift -o $@

.PHONY: test
test:
	@mkdir -p .build
	$(SWIFTC) Sources/ScrollDirections.swift Tests/ScrollTests.swift Tests/FilterScope.swift -o .build/ScrollTests
	.build/ScrollTests

.PHONY: check-live
check-live:
	@mkdir -p .build
	$(SWIFTC) Tests/LiveCheck.swift Tests/FilterScope.swift -o .build/LiveCheck
	.build/LiveCheck
