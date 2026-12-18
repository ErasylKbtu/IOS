# Liftoff 🚀

**Every rocket launch on Earth in one app: a live countdown to liftoff, the launch webcast, and a reminder before the start.**

## Team

**Karas Yerassyl** · Information Systems · KBTU. Solo project.

## API

[Launch Library 2](https://thespacedevs.com/llapi) by The Space Devs. It is free and needs no API key.

- **Docs:** https://ll.thespacedevs.com/docs/
- **Upcoming launches:** `GET https://ll.thespacedevs.com/2.3.0/launches/upcoming/?mode=detailed&hide_recent_previous=true&limit=15&offset=0` (`hide_recent_previous` drops launches that already lifted off in the last 24 hours)
- **Now** (in flight or lifted off in the last 24 hours): `GET https://ll.thespacedevs.com/2.3.0/launches/?mode=detailed&net__gte=<now − 24 h>&net__lte=<now + 10 min>&ordering=-net&limit=15&offset=0`
- **Past launches:** `GET https://ll.thespacedevs.com/2.3.0/launches/previous/?mode=detailed&net__lt=<now − 24 h>&limit=15&offset=0`
- The time in these requests is rounded down to 10 minutes, so the URL stays the same for 10 minutes and the cached response is reused.
- **Filters** (sent to the server, not applied on the device):
  - `search=` finds a rocket or mission.
  - `lsp__id=` picks the agency: 121 SpaceX, 63 Roscosmos, 44 NASA, 147 Rocket Lab, 88 CASC.
  - `status__ids=` picks the status: 1 Go, 2/8 TBD/TBC, 3/9 Success (9 = payload deployed), 4/7 Failure.

A second, optional API translates the English texts that come from Launch Library (mission goal, rocket description, launch timeline):

- **[MyMemory Translation API](https://mymemory.translated.net/doc/spec.php)** · free, no key: `GET https://api.mymemory.translated.net/get?q=<text>&langpair=en|ru`
- One query may hold at most 500 characters, so `TranslationService` cuts long texts at sentence ends and sends the pieces in parallel.
- Without a key the service translates about 5 000 characters a day. Every translation is cached in `UserDefaults`, so a text is translated only once. When the limit is used up or the network fails, the app simply shows the original English text.

Launch Library allows **15 requests per hour**. The app deals with this limit in three ways:

1. `mode=detailed` already returns the rocket (with its specs and flight statistics), the mission, the first stage, the launch timeline, the pad and webcast links. The detail, rocket and mission screens make **no extra request**.
2. `NetworkClient` keeps responses in an in-memory cache for 10 minutes.
3. On **HTTP 429**, `LaunchService` repeats the same request on the official dev mirror, `lldev.thespacedevs.com`. That server has no rate limit, but its data can be a little older. The list then shows a note that the data comes from the backup server.

## Screens

| # | Screen | What it does |
|---|---|---|
| 1 | **Launches** (`LaunchListViewController`) | `UITableView` of launches in three tabs: **Upcoming**, **Now** (in flight or lifted off in the last 24 hours, with "3 hours ago") and **Past**. Segmented control, pagination, pull-to-refresh, loading/empty/error states with **Try again** |
| 2 | **Launch detail** (`LaunchDetailViewController`, push) | Photo, status, **● LIVE** badge during a webcast, live countdown `DD HH MM SS`, chance of good weather, rocket/orbit/launch window/pad, **About the rocket** button, mission card with a **Mission details** link, **Webcast** / **Watch LIVE** / **Watch replay**, **Remind me**, ☆ favourite |
| 2b | **Rocket** (`RocketViewController`, push from detail) | Rocket photo, launches / success rate / landings tiles, height, diameter, mass, payload to low Earth orbit (LEO) and geostationary transfer orbit (GTO), thrust, launch cost, first flight, reusability, description, **Wikipedia** link |
| 2c | **Mission** (`MissionViewController`, push from detail) | Mission patch, mission type, orbit, customer, programme, full mission goal, first stage (booster serial, which flight it is, reused or new, landing site), launch timeline from T−38 min to orbit |
| 3 | **Reminder** (`ReminderViewController`, modal) | `UISwitch`, offset (15 min / 1 h / 1 day), note `UITextField`. Sends the result **back to the detail screen through a custom delegate** |
| 4 | **Filters** (`FilterViewController`, modal) | Search, agency menu, status. Sends the result **back through a closure** `onApply` |
| 5 | **Favourites** (`FavoritesViewController`, tab) | Saved launches in two tabs (**Upcoming** / **Past**), a 🔔 badge when a reminder is set, swipe to delete, stored in `UserDefaults`, work offline |
| 6 | **Settings** (`SettingsViewController`, tab) | Interface language (Қазақша / Русский / English) and theme (system / light / dark). Both apply at once, no restart |
| – | **Webcast** (`SFSafariViewController`, modal) | Opens the YouTube / X / NASA+ link from `vid_urls` inside the app |

## Screenshots

| Upcoming | Now (empty state) | Loading | Detail (countdown) |
|:---:|:---:|:---:|:---:|
| ![Upcoming launches](Screenshots/list.jpg) | ![Now tab, empty state](Screenshots/now.jpg) | ![Loading](Screenshots/loading.jpg) | ![Launch detail with countdown](Screenshots/detail.jpg) |

| Rocket | Filters (modal) | Favourites | Settings | Dark theme, English |
|:---:|:---:|:---:|:---:|:---:|
| ![Rocket](Screenshots/rocket.jpg) | ![Filters](Screenshots/filters.jpg) | ![Favourites](Screenshots/favorites.jpg) | ![Settings](Screenshots/settings.jpg) | ![Dark theme in English](Screenshots/dark-english.jpg) |

## Languages and theme

- **Three languages:** Kazakh, Russian (default) and English. All interface texts live in `ru.lproj`, `kk.lproj` and `en.lproj/Localizable.strings`.
- The language is chosen **inside the app**, not taken from the iPhone settings. `L10n` reads strings from the `.lproj` bundle of the chosen language. Storyboard labels get their key through a *User Defined Runtime Attribute* (`l10nKey`), so the layout stays in the storyboard.
- Changing the language rebuilds the screens from the storyboard, so every label is redrawn in the new language at once. Dates and numbers follow the chosen language too (`11 дек.`, `11 жел.`, `Dec 11`).
- Plural forms: Russian has three (1 запуск, 2 запуска, 5 запусков), English two, Kazakh one.
- **Dark theme:** every color is a system color (`systemBackground`, `secondarySystemBackground`, `label`…), so the app follows the iPhone theme. Settings can also force light or dark through `window.overrideUserInterfaceStyle`.

## Swift Package Manager

| Package | Version | Why |
|---|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) | 8.12.x (`upToNextMinor`) | Loads and caches rocket photos (memory + disk), with a fade-in. Each download is tied to one `UIImageView`, so a reused cell never shows the wrong rocket after fast scrolling. `cancelDownloadTask()` runs in `prepareForReuse`. |

`Package.resolved` is committed in `Liftoff.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/`.

Kingfisher **8.13 and later** need Xcode 26 (`swift-tools-version: 6.2`). The project therefore pins it to 8.12.x, so it also builds in Xcode 16.

## Architecture

```
Liftoff/
├── App/          AppDelegate (notifications delegate), SceneDelegate
├── Models/       Launch, RocketInfo, MissionInfo, LaunchStatus, TimePrecision, Countdown, LaunchFilter, Reminder, SavedLaunch, AppTheme, ViewState
├── Networking/   NetworkClient (URLSession + Codable), NetworkError, LaunchAPI, LaunchDTO (+Mapping), LaunchService, TranslationAPI
├── Services/     FavoritesStore (UserDefaults), ReminderScheduler (UserNotifications), Localization (AppLanguage, L10n), TranslationService
├── Controllers/  8 view controllers + MainTabBarController
├── Views/        LaunchCell (.swift + .xib), PaddingLabel
├── Extensions/   Formatters, Kingfisher wrapper, styles, localization helpers, helpers
├── Base.lproj/   Main.storyboard, LaunchScreen.storyboard
└── ru/kk/en.lproj/  Localizable.strings
```

- **Networking is separate from the view controllers.** A view controller only calls `LaunchProviding.fetchLaunches(...)` and gets `Result<LaunchPage, NetworkError>` on the main thread.
- **DTO → model.** `LaunchDTO` mirrors the JSON and uses `CodingKeys` (`window_start`, `vid_urls`, `launch_service_provider`, …). `toDomain()` turns it into `Launch`, the struct the UI works with.
- **Layout** is built only in the storyboard and XIB with Auto Layout. There are no constraints in code.

## Run

1. Open `Liftoff.xcodeproj` in **Xcode 16 or later**. Xcode resolves Kingfisher on its own (*File → Packages → Resolve Package Versions*).
2. Choose the **Liftoff** scheme and an iPhone simulator, then press **Run**. The app needs iOS 15 or later.
