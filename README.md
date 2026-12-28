# Reverse Scroll

Click the circled arrows in the menu bar. Each row sets the physical motion
that takes you **down a page**. The defaults are **Down** for the mouse wheel
and **Up** for a two-finger trackpad swipe. Changes take effect immediately
and persist across logins. Horizontal scrolling and the system Natural
Scrolling preference stay unchanged.

**Launch at login** starts enabled. Uncheck it to start the app manually.
**Quit** restores the system's scroll behavior until the next launch.

## Privacy

Enable Reverse Scroll in **System Settings → Privacy & Security → Accessibility**.
This is the only privacy permission the app requests.
[macOS requires Accessibility for an active event filter](https://developer.apple.com/videos/play/wwdc2019/701/).
The app subscribes only to scroll events in the current login session. It
changes the vertical deltas in place without logging, storing, or sending
input. It has no Input Monitoring request, network code, or privileged helper.

The filter uses gesture and momentum phases to identify trackpad scrolling.
Some touch mice and third-party drivers report trackpad-style events and may
follow the trackpad setting. Running another scroll reverser can cancel out
the change.

## Build and verify

On macOS 13 or later with the Xcode command line tools installed, run
`make test` for the in-memory scroll tests and `make` for a locally signed
`.build/Reverse Scroll.app`. Quit any running copy and copy the app to
`~/Applications` before opening it. Local ad hoc signing means that after a
rebuild you may have to remove the old Accessibility entry and add the
installed copy again. To use an existing signing identity, pass
`SIGN_IDENTITY="your identity"` to `make`.

Run `make check-live` from the logged-in desktop to verify the installed
app's event subscription. This test reads filter metadata without posting
input. To test the controls by hand, scroll a long page with each device,
change only one row, and verify that only that device changes direction.
