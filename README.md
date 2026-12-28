# Reverse Scroll

Reverse Scroll is a Mac menu bar app that lets you set the scroll direction for your mouse and trackpad separately.

By default, you can **roll the mouse wheel down** or **swipe up with two fingers** on the trackpad to move down a page.

<img src="docs/scroll-settings.png" width="350" alt="Reverse Scroll settings with Mouse wheel set to Down, Trackpad set to Up, and Launch at login checked">

## Install

You'll need macOS 13 or later and Apple's Command Line Tools. If you don't have the tools, run `xcode-select --install` in Terminal.

1. On GitHub, choose **Code → Download ZIP** and unzip the file. Skip this step if you already cloned the project.
2. Open Terminal in the project folder and run these commands to build the app and show it in Finder.

   ```sh
   make
   open -R ".build/Reverse Scroll.app"
   ```

3. Move **Reverse Scroll.app** to your Applications folder and open it.
4. When macOS asks for permission, open **System Settings** and turn on **Reverse Scroll**. Look for **Accessibility** or **Device Control and Data Access** under **Privacy & Security**.

If the app is missing from the list, click **+** and select **Reverse Scroll.app**. If you put it in your personal Applications folder, press **⌘ Shift G**, enter `~/Applications`, and press **Return** to find it.

## Change how you scroll

Click the **circled arrows** in the menu bar. For each device, choose the motion you want to use to move **down a page**. For example, choose **Up** next to **Mouse wheel** to reverse just the wheel.

Changes take effect right away and are saved automatically. Horizontal scrolling and your Mac's Natural Scrolling setting stay the same.

- **Launch at login** starts the app when you sign in. It's on by default.
- **Quit** restores your Mac's usual scrolling until you reopen the app.

## Privacy

Reverse Scroll needs [Accessibility permission](https://developer.apple.com/videos/play/wwdc2019/701/) to change scrolling across apps. It's the only privacy permission the app requests. The app handles only scroll events and never records or sends them anywhere.

## Troubleshooting

- **Nothing changes.** Check that Reverse Scroll is running and allowed in System Settings. After rebuilding, you may need to remove its old entry with **−** and add the new copy with **+**.
- **The mouse follows the trackpad setting.** Some touch mice and drivers send the same gestures as a trackpad. Quit any other scroll utilities before testing again.

## For developers

- `make test` checks the scroll directions and saved settings without changing how your Mac scrolls.
- `make check-live` checks that the running app listens only for scroll events. It doesn't generate any input.
- `make SIGN_IDENTITY="your identity"` builds with your own signing identity. By default, `make` signs the app locally.
