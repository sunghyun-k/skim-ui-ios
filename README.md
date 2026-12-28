<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/c90f923b-a885-4891-a4ab-829f3a5cb861">
  <img alt="SkimUI — a tactile SwiftUI design system for utility apps" src="https://github.com/user-attachments/assets/0ee1aa1d-b808-483a-9612-bfb884fd718b">
</picture>

# SkimUI

**A tactile SwiftUI design system for utility apps.** Quiet gray surfaces, one accent color,
and controls that respond the instant you touch them.

iOS 18+ · macOS 26+ · Swift 6.2 · Light & Dark · Liquid Glass on iOS 26 · MIT

## Built to be touched

Most of SkimUI is about how things *feel*, not just how they look.

- **Presses on touch-down — even inside scroll views.** SwiftUI's `isPressed` arrives late in a `ScrollView`.
  Every SkimUI button runs on `PressableButton`, a UIKit recognizer that shows the pressed state the moment
  a finger lands, hands off to the scroll view when you start scrolling, and stays pressed up to 30pt outside, like UIKit.
- **A stepped slider you can feel.** `SteppedSlider` stops only on real values with a haptic tick at each step;
  the knob stretches and the track presses in while you hold it. − / + buttons on both sides.
- **Numbers roll, gauges fill.** Values animate with `.numericText()` and gauges fill with a fast-start, soft-stop curve
  (`strongOut`) whenever they change.
- **Toasts you can flick away.** `presentToast` shows them above every screen, sheet and cover — they stay when
  the screen that showed them closes — stacks them, dismisses them on a timer or a swipe,
  and shows a compact capsule for one-liners.
- **Gestures that don't fight scrolling.** `HorizontalDragGesture` (segments) and `ScrubGesture` (long-press and drag
  across a chart) decide direction before the scroll view does, so vertical scrolling keeps working.

<table>
  <tr>
    <td colspan="2"><img src="https://github.com/user-attachments/assets/7f51aaa9-ae7c-45c9-97d3-21aa72798e83" alt="Toasts: a compact capsule, then cards that stack; the top one is closed with its button"><br><sub>Toasts</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="https://github.com/user-attachments/assets/d383fd90-94a7-4885-87ea-a096baf8ca15" alt="SteppedSlider: the knob stretches and the track presses in while it is dragged"><br><sub><code>SteppedSlider</code></sub></td>
    <td width="50%"><img src="https://github.com/user-attachments/assets/b1a8c3bb-dc47-41dd-91d9-b7d457eacce5" alt="SegmentedControl: tapping and dragging the pill, the number rolls and the gauge fills"><br><sub><code>SegmentedControl</code> · <code>ValueText</code> · <code>LinearGauge</code></sub></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/383d3632-b052-4fcf-8829-c6cf20d79b90" alt="SelectChip, ChoiceCard and check toggles changing selection"><br><sub><code>SelectChip</code> · <code>ChoiceCard</code> · <code>.toggleStyle(.check)</code></sub></td>
    <td><img src="https://github.com/user-attachments/assets/bcc290e6-e62a-4e39-890f-79570d6052ca" alt="TilePicker with picture tiles and round gradient tiles"><br><sub><code>TilePicker</code></sub></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/e3b5aa0a-f946-48c0-81f4-e5f8492ed46f" alt="ExpandableRow opening one row at a time"><br><sub><code>ExpandableRow</code></sub></td>
    <td><img src="https://github.com/user-attachments/assets/af6864f4-0ad8-4bba-9da5-3c5a74b652f0" alt="A card loading with a skeleton shimmer, then fading into its content"><br><sub><code>.skeleton(isLoading:)</code></sub></td>
  </tr>
</table>

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/sunghyun-k/skim-ui-swift", from: "1.3.3"),
]
```

## Quick start

Pick your accent color once at launch — in the app *and* in every extension — before any view is drawn.
Install toasts once on the scene's root view.

```swift
import SkimUI

@main
struct MyApp: App {
    init() {
        AccentTheme.current = .blue // .lime (default), .blue, .ink (black & white), or your own
    }

    var body: some Scene {
        WindowGroup {
            UsageScreen()
                .installToasts()
        }
    }
}

struct UsageScreen: View {
    @Environment(\.presentToast) private var presentToast
    @State private var limit = 5

    var body: some View {
        ScrollView {
            VStack(spacing: Space.l) {
                VStack(alignment: .leading, spacing: Space.l) {
                    ValueText("42", unit: "GB")
                    MeterRow(value: "1.4GB left", caption: "of 11GB", progress: 9.6 / 11)
                }
                .card()

                SteppedSlider(selection: $limit, steps: Array(1 ... 7)) { "\($0)GB" }
                    .card()
            }
            .systemMargins()
        }
        .screenBackground()
        .bottomBar {
            Button("Save") {
                presentToast(ToastValue(title: "Saved", type: .success))
            }
            .buttonStyle(.floating)
            .systemMargins()
        }
    }
}
```

Every component lives in `Storybook()` — show it from a debug screen or open its `#Preview` to try them all.

## Principles

1. **Neutral by default.** Surfaces, text and lines are steps of gray. Color is for state (caution, alert) and the theme
   (primary button, selection, gauge fill).
2. **Values read at a glance.** A large value with a small unit and one line of context. Digits are monospaced so they don't jitter.
3. **Flat surfaces.** Cards differ from the background by lightness only — no borders, blur or noise.
   Only floating things (a selected pill, a knob, a toast) cast a shallow shadow.
4. **Fast start, soft stop.** One motion curve (`strongOut`) for everything that moves.
5. **System chrome stays.** Tab bars, navigation bars, sheets, menus, alerts and `Form` controls are stock iOS
   (Liquid Glass on iOS 26). SkimUI restyles the surfaces, text and icons inside them.

In screen code, use `Palette` and `.textRole(_:)` instead of system colors (`Color.red`, `.secondary`).
Prefer `Icon` over SF Symbols, and reach for a symbol only when `Icon` has no fitting shape. An app that wants SF Symbols
everywhere can switch as a whole — see [Icons](#icons).

## Components

| | |
|---|---|
| Surfaces | `.screenBackground()`, `.card()`, `CardBackground`, `.formSection()`, `.bottomBar { }`, `Hairline` |
| Text & numbers | `ValueText`, `SectionTitle`, `StatSplit`, `MeterRow`, `LinearGauge` |
| Rows | `RowGroup`, `ActionRow`, `LabeledRow`, `ExpandableRow`, `Disclosure`, `Notice` |
| Buttons | `.primary`, `.secondary`, `.ink`, `.destructive`, `.floating` / `.floatingInk` (Liquid Glass), `.quiet`, `.pressable`, `.pressableRow`, `.pressableCard`, `CircleIconButtonStyle`, `.busyLabel(_:)` |
| Controls | `SegmentedControl`, `SteppedSlider`, `StepProgress`, `.switchTint()`, `.toggleStyle(.check)` |
| Selection | `SelectChip`, `ChipScroller`, `ChoiceCard`, `TilePicker`, `OptionRow`, `RadioDot`, `CheckBox`, `SheetHeader` |
| Form | `Field`, `FieldHeader`, `.textFieldStyle(.field(...))`, `FieldBox`, `FieldSlider`, `RevealButton`, `QuestionHeader`, `.dismissesKeyboardOnTap()` |
| Feedback | `ToneChip`, `Banner`, `EmptyState`, `.installToasts()` + `presentToast`, `.skeleton(isLoading:)` |
| Gestures | `PressableButton`, `HorizontalDragGesture`, `ScrubGesture` |

### Toasts

```swift
WindowGroup {
    RootView()
        .installToasts() // once per scene; `position: .top` for the top edge
}

@Environment(\.presentToast) private var presentToast

presentToast(ToastValue(title: "Copied to clipboard", type: .success))
presentToast(ToastValue(title: "Storage almost full", message: "Free up space to keep syncing.", type: .warning))

let lost = ToastValue(title: "Connection lost", type: .danger, duration: nil) // stays until closed
presentToast(lost)
presentToast.dismiss(lost.id)

let adding = ToastValue(title: "Adding apps", duration: nil, isLoading: true) // a spinner; dismiss it when done
presentToast(adding)
```

`type` picks the badge color (`.default`, `.success`, `.warning`, `.danger`) and `icon:` swaps the glyph inside it.
A title-only toast is a compact capsule; a message or close button makes it a card. The close button appears by default
only on toasts that don't dismiss themselves (`duration: nil`).

Toasts float in a window of their own, above navigation bars, sheets, full-screen covers and the keyboard. They sit at
the bottom by default — above the tab bar, the home indicator and the keyboard — or below the status bar with
`installToasts(position: .top)`. A toast stays when the screen that showed it closes, so a detail screen can confirm "Deleted" and pop.
Touches outside a toast reach the app underneath, and the status bar keeps following the app.

## Tokens

| Token | |
|---|---|
| `Palette` | `void` (screen), `surface` (card), `raised` (floating), `ink1`–`ink4` (text), `hair`, `wash`, `fill1` / `fill3`, `plate`, state colors (`red`, `yellow` / `cautionInk`, `orange` / `orangeInk`), spare hues, and the theme (`theme`, `themeLine`, `themeWash`, `onTheme`) |
| `AccentTheme` | The one thing that differs per app |
| `TextRole` | `.textRole(.hero)` … `.caption` — SF Pro, Dynamic Type, tight tracking, monospaced digits |
| `Space`, `Radius` | 4pt grid; continuous corners (`card` 26, `inner` 15, `track` 12.5, `control` 9) |
| Screen margins | `.systemMargins()`, `.systemScrollMargins()` (the system's container margins: 16 or 20 by device and orientation, uneven on a folded iPhone Duo; 16 before iOS 27.1), `GeometryProxy.systemMargins`. For full-screen media with hidden bars: `.occlusionAwareLayout()` on the container and `.systemMarginsAvoidingOcclusion()` on each bar, which keeps clear of the camera only where a bar meets it. `Space.gutter` (fixed 16) is deprecated |
| `Animation` | `.strongOut`, `.fill`, `.press`, `.roll`, `.soft` |
| `Icon`, `IconView` | Hand-drawn 24pt template icons, or an SF Symbol with `Icon(systemName:)` |
| `IconTheme` | Glyphs the components draw themselves (disclosure, check, close, toast badges): `.drawn` or `.system` |
| `Tone` | `neutral` · `calm` · `caution` · `alert` → `color`, `fillColor`, `isColored` |

Yellow, lime, mint, aqua and cyan are too light for text on white — use them for graphics only.

### Your own theme and colors

```swift
extension AccentTheme {
    static let coral = AccentTheme(
        fill: Color(light: 0xFF6B5B, dark: 0xFF7A6B),
        line: Color(light: 0xD94436, dark: 0xFF7A6B),
        onFill: Color(light: 0xFFFFFF, dark: 0x000000),
    )
}

extension Palette {
    static let brand = Color(light: 0x123456, dark: 0x6789AB)
}
```

## Icons

Bold filled shapes on a 24pt grid with inner details cut out; line icons (arrows, check, chevrons) are 2.4–2.6pt
with round caps and joins. Add your app's own icons to its asset catalog, drawn with the same rules:

```swift
extension Icon {
    static let sim = Icon("sim", bundle: .module)
}

IconView(.sim, size: 20)
Label("Lines", icon: .sim) // tab bars, menus and toolbars keep their system look
Button("Close", icon: .close) { dismiss() }.labelStyle(.icon(18)) // icon only, sized; VoiceOver reads the title
```

To use SF Symbols throughout an app, wrap names in `Icon(systemName:)` wherever an `Icon` is taken, and switch the glyphs
inside the components once at launch:

```swift
IconTheme.current = .system // before any view is drawn, next to AccentTheme.current

Banner(icon: Icon(systemName: "exclamationmark.triangle.fill"), text: "Couldn't sync")
```

`IconView` draws a symbol by font size in a fixed square, so rows line up even though symbols differ in width.

## Development

- **Build:** both platforms — `xcodebuild build -scheme skim-ui-swift -destination 'generic/platform=iOS Simulator'`,
  then the same with `'generic/platform=macOS'`.
- **Icons:** the SVG source is `Tools/icons.py`. Edit it, run `python3 Tools/icons.py`, and add a static member to `Icon`.
- **Header image:** `Tools/HeaderMaker.swiftpm` draws it from real components. Run `Tools/make-header.sh` to rebuild
  `Tools/out/header-light.webp` and `header-dark.webp` on a simulator.
- **Demo animations:** `Tools/Demos` is a demo app whose UI tests tap and drag each screen. Run `Tools/make-demos.sh`
  (or `Tools/make-demos.sh toast slider`) to record them on a simulator into `Tools/out/demo-*.webp`.
- **Images aren't committed.** Drop the files from `Tools/out/` into a GitHub issue comment (no need to post it) and
  put the `user-attachments` URLs into this README. The scripts need `ffmpeg` and `webp` (`brew install ffmpeg webp`).

## License

MIT. See [LICENSE](LICENSE).
