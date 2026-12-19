# SseomKey

An English reply keyboard for iPhone. Type an incoming message, pick a tone, and tap one of three drafts to put it in your chat. You decide what to send.

Sseom is the Korean word for the in-between stage when two people are starting to like each other.

<p align="center">
  <img width="30%" src="Media/compose.png" alt="Choose a tone for a message">
  <img width="30%" src="Media/replies.png" alt="Three playful reply options">
  <img width="30%" src="Media/keyboard.png" alt="Reply panel inside the iOS keyboard">
</p>

[Watch the 24-second iPhone simulator demo](https://github.com/SongJunX/SseomKey/releases/download/v1.0.0/SseomKey-English-X.mp4)

## Try it

Open **SseomKey.xcodeproj** in Xcode, select the **SseomKey** scheme, and run on an iPhone simulator. Tap **Try an example** and **Get replies**. No signup, API keys or package downloads are required.

To try the extension, open **Settings → General → Keyboard → Keyboards → Add New Keyboard** and select **SseomKey**. Return to a text field and hold the globe to switch keyboards. Tap **Reply** to type the incoming message privately inside the keyboard. Tap a suggestion to insert it. You can still edit before sending.

For a physical device, set your development team and unique bundle IDs on both targets. Keep the extension ID prefixed with the app ID and a dot. The minimum deployment target is iOS 17. Build with Xcode 26 or newer.

## How it works

- Four voices, three relationship stages, casual and polished text styles.
- English QWERTY, numbers, symbols, and a Korean two-set layout with a local Hangul composer.
- Built-in replies cover common situations offline. They are hand-authored suggestions selected by phrases, so they can miss context. Review every draft.
- On supported iOS 26+ devices, Apple Foundation Models can suggest other replies locally. Unrecognized topics try the model automatically when available. Sensitive topics detected by the phrase rules keep using the built-in options.
- Saved replies live in the app. No analytics, accounts, chat logs, hosted AI or network client. Full Access is optional for pasting into the extension. It is never required to type a message or use the built-in suggestions. Some apps and secure fields disable third-party keyboards.

## Development

The Xcode project is checked in. Run the following from the project directory on macOS.

```sh
Tools/check.sh
Tools/build.sh sim
DEVICE="iPhone 18 Pro Max" Tools/build.sh test
```

Use the name of an installed simulator for DEVICE. The fast checks cover every modern Hangul syllable, deletion and built-in suggestion combinations. The UI tests exercise the English app and its keyboard. The keyboard test is optional. For that test, enable the keyboard first and select it in the simulator’s test field. It skips if SseomKey is unavailable. To regenerate the project after adding new files, use XcodeGen 2.49.1 with project.yml. Run Tools/art.sh to rerender the original app icon and characters using the included C++ source.

| Directory | Contents |
| --- | --- |
| App | Composer, results, saved replies, setup guide |
| Keyboard | UIInputViewController, QWERTY and Korean input, reply panel |
| Shared | Text composition, local phrase matching, model availability and generation |
| Tests and UITests | Standalone Swift checks and XCUITest |
| docs | Support and privacy in Korean and English |

[Support and privacy](https://songjunx.github.io/SseomKey/#en) · [Report an issue](https://github.com/SongJunX/SseomKey/issues) · [MIT license](LICENSE)

Please use fictional messages in tests, bug reports, and screenshots.
