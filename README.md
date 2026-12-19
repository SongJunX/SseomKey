# SseomKey

An open-source iPhone keyboard and dating coach for anyone who gets stuck writing back. Bring a message or a short chat, choose what you want to say, and get three drafts with a private tip for each. Every reply is generated on the device with Apple Foundation Models.

**AI replies require iOS 26 or later on an eligible device with Apple Intelligence enabled and its English model ready.** Typing and bookmarks work from iOS 17. If generation is unavailable, the app explains why. There are no canned replies or cloud fallback.

Sseom is the Korean word for the in-between stage when two people are starting to like each other.

<p align="center">
  <img width="30%" src="Media/compose.png" alt="Choose a tone for a message">
  <img width="30%" src="Media/replies.png" alt="Three generated replies and tips">
  <img width="30%" src="Media/keyboard.png" alt="Reply panel inside the iOS keyboard">
</p>

[Watch the simulator demo](https://github.com/SongJunX/SseomKey/releases/download/v1.1.0/SseomKey-English-X.mp4)

## Try it

Open **SseomKey.xcodeproj** in Xcode 26 or later. Choose the **SseomKey** scheme and run on a compatible iPhone or simulator with Apple Intelligence available. On a physical device, set your development team and unique bundle IDs on both targets. Keep the extension ID prefixed with the app ID and a dot.

1. Tap **Try an example** or enter a real message. For several turns, put each on a separate line and end with their message. Only the last 600 characters are used.

   > Me: Do you still want to see the photo exhibit?
   > Them: I work Saturday. What about Sunday afternoon?

2. You can also choose a screenshot in the app. Apple Vision reads it on the device. Mark the speaker of each line to include. Check the text after importing.
3. Optionally add a fact such as “I can make Sunday at 3” in your private note. Choose a relationship, tone and goal. Tap **Get AI replies**. Read the tips, check for invented details, and edit before you send.
4. To use the keyboard, open **Settings → General → Keyboard → Keyboards → Add New Keyboard** and enable **SseomKey**. Hold the globe in a text field, switch to SseomKey and tap **Reply**. Enter their message or tap **Paste** with Full Access enabled. The lightbulb toggles [coaching tips](Media/tips.png). Tapping a draft inserts only the text. You decide when to send it.

## How it works

- The app and extension share a structured generation pipeline built with \`SystemLanguageModel.default\`, \`LanguageModelSession\` and \`@Generable\`. Each request starts a fresh session. Regenerating excludes the previous drafts.
- Five goals, four tones, three relationship stages, casual and polished styles. Basic checks catch duplicates, some unsupported dates and times, and explicit requests to stop contact. They cannot guarantee accuracy or infer how someone feels.
- The keyboard cannot read conversations in other apps. Input is manual. No server, tracking, analytics, network client or API keys. Only replies you bookmark and their settings persist. Never use real messages in bug reports.
- English QWERTY, numbers, symbols and a Korean two-set layout with a local Hangul composer. Some apps and secure fields disable third-party keyboards.

## Development

The Xcode project is checked in. Run the following from the project directory on macOS.

```sh
Tools/check.sh
Tools/check.sh --ocr   # recognize a synthetic conversation using Vision
Tools/check.sh --live  # local model smoke test on a compatible Mac
Tools/build.sh sim
DEVICE="iPhone 18 Pro Max" Tools/build.sh test
```

Use the name of an installed simulator for DEVICE. The fast checks cover every modern Hangul syllable, deletion, speaker attribution, output validation, cancellation and error handling. The UI tests require a working on-device model. They exercise the English app and its keyboard. The keyboard test is optional. For that test, enable the keyboard first and select it in the simulator’s test field. It skips if SseomKey is unavailable. To regenerate the project after adding new files, use XcodeGen 2.49.1 with project.yml. Run Tools/art.sh to rerender the original app icon and characters using the included C++ source.

| Directory | Contents |
| --- | --- |
| App | Composer, Vision screenshot import, results, saved replies, setup guide |
| Keyboard | UIInputViewController, QWERTY and Korean input, reply panel |
| Shared | Text composition, conversation parsing, model availability and generation |
| Tests and UITests | Standalone Swift checks and XCUITest |
| docs | Support and privacy in Korean and English |

[Support and privacy](https://songjunx.github.io/SseomKey/#en) · [Report an issue](https://github.com/SongJunX/SseomKey/issues) · [MIT license](LICENSE)

Please use fictional messages in tests, bug reports, and screenshots.
