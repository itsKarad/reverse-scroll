SWIFTC = xcrun swiftc -target $(shell uname -m)-apple-macosx13.0 -module-cache-path .build/modules -warnings-as-errors

.build/ReverseScroll: $(wildcard Sources/*.swift) Makefile
	@mkdir -p .build
	$(SWIFTC) -Osize -whole-module-optimization Sources/*.swift -o $@

.PHONY: test
test:
	@mkdir -p .build
	$(SWIFTC) Sources/ScrollDirections.swift Tests/ScrollTests.swift -o .build/ScrollTests
	.build/ScrollTests
