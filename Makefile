SWIFTC = xcrun swiftc -module-cache-path .build/modules -warnings-as-errors

.PHONY: test
test:
	@mkdir -p .build
	$(SWIFTC) Sources/ScrollDirections.swift Tests/ScrollTests.swift -o .build/ScrollTests
	.build/ScrollTests
