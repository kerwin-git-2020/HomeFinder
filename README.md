# HomeFinder 🏠🔍

Never lose track of where you put things at home again. HomeFinder lets you
snap a photo of an item, record **where you stored it**, and find it instantly
by searching the name, place, or a tag.

> "Where's the passport?" → search *passport* → **Bedroom · Top drawer**.

📖 **用户手册（中文）：[docs/USER_GUIDE.zh-CN.md](docs/USER_GUIDE.zh-CN.md)**

## Features

- 📷 **Photo-first capture** — add items straight from the camera or photo library.
- 📍 **Places** — record a location (e.g. *Top drawer*) with an optional area (e.g. *Bedroom*).
- 🎙️ **Voice dictation** — speak the location details ("south room bookshelf, first shelf") and they're transcribed into text, on-device.
- 🪄 **Smart split** — separates a spoken place into an *area* + *detail* (e.g. 南屋书架第一层 → 南屋 / 书架第一层). A pluggable `LocationExtractor` layer uses instant on-device **rules** on every phone, and automatically upgrades to Apple's **on-device language model** (iOS 26+, Apple Intelligence) when available. Both run fully on-device — **no network, no API key, no regional limits**, so it works the same in China and the US.
- 🔎 **Instant search** — match by item name, place, notes, or tags.
- 🗂️ **Browse by place** — see everything stored in a given spot.
- 🏷️ **Tags & notes** — organize and add reminders ("hide until March").
- 🔒 **Private by design** — all data stays on-device using SwiftData. No account, no cloud.

## Tech stack

- SwiftUI + SwiftData (iOS 17+)
- `PhotosPicker` for the library, `UIImagePickerController` for the camera
- On-device local persistence with automatic photo compression

## Getting started

1. Open `HomeFinder.xcodeproj` in **Xcode 16** or later.
2. Select an iOS 17+ simulator or a connected device.
3. Press **⌘R** to build and run.

> The camera is only available on a physical device. On the simulator, use **Library**.

## Project structure

```
HomeFinder/
├── HomeFinderApp.swift        # App entry point + ModelContainer
├── PreviewData.swift          # Sample data for SwiftUI previews
├── Models/
│   ├── Item.swift             # An item you want to find later
│   ├── StorageLocation.swift  # A place where items are stored
│   ├── LocationParser.swift   # Rule-based area/detail splitter
│   ├── LocationIntelligence.swift      # Resolver: picks best extractor
│   ├── OnDeviceLocationExtractor.swift # Apple on-device LLM (iOS 26+)
│   └── ...
└── Views/
    ├── RootView.swift         # Tab bar: Items / Places
    ├── ItemsListView.swift    # Searchable list of items
    ├── ItemEditView.swift     # Create / edit an item
    ├── ItemDetailView.swift   # Item details
    ├── LocationPickerView.swift
    ├── LocationsListView.swift
    ├── CameraPicker.swift      # Camera capture + image compression
    ├── SpeechRecognizer.swift  # Live speech-to-text engine
    └── DictationButton.swift   # Mic button that dictates into a text field
```

## Roadmap ideas

- Barcode / receipt scanning to auto-fill item names
- "Lend out" tracking (who borrowed it, when)
- iCloud sync across family devices
- Expiry / warranty reminders

## License

MIT — see [LICENSE](LICENSE).
