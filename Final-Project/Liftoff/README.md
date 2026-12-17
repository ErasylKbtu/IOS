# Liftoff 🚀

**Every rocket launch on Earth in one app: a live countdown to liftoff, the launch webcast, and a reminder before the start.**

## Team

**Karas Yerassyl** · Information Systems · KBTU. Solo project.

## API

[Launch Library 2](https://thespacedevs.com/llapi) by The Space Devs. It is free and needs no API key.

- **Docs:** https://ll.thespacedevs.com/docs/
- **Upcoming launches:** `GET https://ll.thespacedevs.com/2.3.0/launches/upcoming/?mode=detailed&limit=15&offset=0`
- **Past launches:** `GET https://ll.thespacedevs.com/2.3.0/launches/previous/?mode=detailed&limit=15&offset=0`
- **Filters** (sent to the server, not applied on the device):
  - `search=` finds a rocket or mission.
  - `lsp__id=` picks the agency: 121 SpaceX, 63 Roscosmos, 44 NASA, 147 Rocket Lab, 88 CASC.
  - `status__ids=` picks the status: 1 Go, 2/8 TBD/TBC, 3 Success, 4/7 Failure.

The API allows **15 requests per hour**. The app deals with this limit in three ways:

1. `mode=detailed` already returns the rocket (with its specs and flight statistics), the mission, the first stage, the launch timeline, the pad and webcast links. The detail, rocket and mission screens make **no extra request**.
2. `NetworkClient` keeps responses in an in-memory cache for 10 minutes.
3. On **HTTP 429**, `LaunchService` repeats the same request on the official dev mirror, `lldev.thespacedevs.com`. That server has no rate limit, but its data can be a little older. The list then shows a note that the data comes from the backup server.

## Screens

| # | Screen | What it does |
|---|---|---|
| 1 | **Launches** (`LaunchListViewController`) | `UITableView` of upcoming or past launches. Segmented control, pagination, pull-to-refresh, loading/empty/error states with **Retry** |
| 2 | **Launch detail** (`LaunchDetailViewController`, push) | Photo, live countdown `DD HH MM SS`, rocket/orbit/launch window/pad, mission text, **Watch webcast**, ☆ favourite |
| 2b | **Rocket** (`RocketViewController`, push from detail) | Rocket photo, launches / success rate / landings tiles, height, diameter, mass, payload to LEO/GTO, thrust, launch cost, first flight, reusability, description, **Wikipedia** link |
| 2c | **Mission** (`MissionViewController`, push from detail) | Mission patch, mission type, orbit, customer, programme, full mission goal, first stage (booster serial, which flight it is, reused or new, landing site), launch timeline from T−38 min to orbit |
| 3 | **Reminder** (`ReminderViewController`, modal) | `UISwitch`, offset (15 min / 1 h / 1 day), note `UITextField`. Sends the result **back to the detail screen through a custom delegate** |
| 4 | **Filters** (`FilterViewController`, modal) | Search, agency menu, status. Sends the result **back through a closure** `onApply` |
| 5 | **Favourites** (`FavoritesViewController`, tab) | Saved launches with a 🔔 badge, swipe to delete, stored in `UserDefaults` |
| – | **Webcast** (`SFSafariViewController`, modal) | Opens the YouTube / X / NASA+ link from `vid_urls` inside the app |

## Screenshots

| Launches | Loading | Error | Detail (countdown) |
|:---:|:---:|:---:|:---:|
| ![List](Screenshots/list.png) | ![Loading](Screenshots/loading.png) | ![Error](Screenshots/error.png) | ![Detail](Screenshots/detail.png) |

| Rocket | Mission | Webcast | Reminder (modal) | Filters (modal) | Favourites |
|:---:|:---:|:---:|:---:|:---:|:---:|
| ![Rocket](Screenshots/rocket.png) | ![Mission](Screenshots/mission.png) | ![Webcast](Screenshots/webcast.png) | ![Reminder](Screenshots/reminder.png) | ![Filters](Screenshots/filters.png) | ![Favourites](Screenshots/favorites.png) |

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
├── Models/       Launch, RocketInfo, MissionInfo, LaunchStatus, TimePrecision, Countdown, LaunchFilter, Reminder, SavedLaunch, ViewState
├── Networking/   NetworkClient (URLSession + Codable), NetworkError, LaunchAPI, LaunchDTO (+Mapping), LaunchService
├── Services/     FavoritesStore (UserDefaults), ReminderScheduler (UserNotifications)
├── Controllers/  7 view controllers
├── Views/        LaunchCell (.swift + .xib), PaddingLabel
├── Extensions/   Formatters, Kingfisher wrapper, styles, helpers
└── Base.lproj/   Main.storyboard, LaunchScreen.storyboard
```

- **Networking is separate from the view controllers.** A view controller only calls `LaunchProviding.fetchLaunches(...)` and gets `Result<LaunchPage, NetworkError>` on the main thread.
- **DTO → model.** `LaunchDTO` mirrors the JSON and uses `CodingKeys` (`window_start`, `vid_urls`, `launch_service_provider`, …). `toDomain()` turns it into `Launch`, the struct the UI works with.
- **Layout** is built only in the storyboard and XIB with Auto Layout. There are no constraints in code.

## Run

1. Open `Liftoff.xcodeproj` in **Xcode 16 or later**. Xcode resolves Kingfisher on its own (*File → Packages → Resolve Package Versions*).
2. Choose the **Liftoff** scheme and an iPhone simulator, then press **Run**. The app needs iOS 15 or later.
