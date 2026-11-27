# Assignment 11 · Superheroes: List & Detail with a Real API

**Karas Yerassyl · Information Systems · KBTU**

**Superheroes** loads all 563 heroes from the public [Superhero API](https://github.com/akabab/superhero-api) with one request. The **Heroes** list shows each hero's name and a gender mark. Tap a hero to open a detail page with a large portrait and 20 properties from four JSON groups. The properties are split into three tabs: **Stats**, **Appearance** and **Bio**.

## Run

Open `Superheroes.xcodeproj` in Xcode 16 or later. Choose the **Superheroes** scheme and an iPhone Simulator, then press **Run**. The app uses UIKit with storyboards and supports iOS 15 or later. It has no third-party libraries.

## Screenshots

| Heroes list | Detail — hero 1 | Detail — hero 2 |
|:---:|:---:|:---:|
| ![Heroes list](Screenshots/list.png) | ![Detail of the first hero](Screenshots/detail-1.png) | ![Detail of the second hero](Screenshots/detail-2.png) |

## List screen

- `Main.storyboard` has a `UINavigationController` with the **Heroes** large title, the `UITableView`, the `HeroCell` prototype cell and the `showHeroDetail` Show segue.
- `all.json` loads once, in `viewDidLoad`. A large `UIActivityIndicatorView` spins while it loads. If loading fails, an alert offers **Try again**.
- **Cell:** each cell shows only the name and the gender. Gender is an SF Symbol in a coloured circle:
  - Male: a blue figure.
  - Female: a pink figure in a dress.
  - Unknown (`"-"`): a grey question mark.
- **Interactive cell:** while you hold a row, its card shrinks to 96 % and darkens. When you release it, it springs back (`setHighlighted(_:animated:)`).
- **Fast scrolling:** `configure(with:)` sets the name and the gender mark synchronously from the model. `prepareForReuse()` resets the cell. A reused cell can never show the previous hero.
- Extra: a search bar filters heroes by name or full name.

## Detail page: the 20 properties

`prepare(for:sender:)` passes the selected `Hero` forward, so the detail page never downloads the hero again. The `lg` image (480×640) is downloaded with `URLSession` and shown with `UIImage(data:)`. A placeholder and a spinner stay on screen until it arrives.

**Header:** image + name + full name · publisher + a coloured HERO / VILLAIN / NEUTRAL chip from `alignment`. Tap the picture to hide or show the text and see the full artwork.

| # | Group | Property | How it is presented |
|---|---|---|---|
| 1 | powerstats | intelligence | Row with an icon, a value and an animated colour bar (purple) |
| 2 | powerstats | strength | Animated bar (red) |
| 3 | powerstats | speed | Animated bar (teal) |
| 4 | powerstats | durability | Animated bar (green) |
| 5 | powerstats | power | Animated bar (orange) |
| 6 | powerstats | combat | Animated bar (pink) |
| – | powerstats | *(all six)* | **Power score** ring: animated average of the known stats + the strongest stat |
| 7 | appearance | gender | Tile with the gender symbol in the gender colour |
| 8 | appearance | race | Tile |
| 9 | appearance | height | Tile: **tap to flip** between cm and ft |
| 10 | appearance | weight | Tile: **tap to flip** between kg and lb |
| 11 | appearance | eyeColor | Tile with a colour dot that matches the colour name |
| 12 | appearance | hairColor | Tile with a colour dot |
| 13 | biography | fullName | List row with an icon |
| 14 | biography | aliases | List row. Long text is cut to 2 lines; **tap to expand** |
| 15 | biography | placeOfBirth | List row |
| 16 | biography | firstAppearance | List row, expandable |
| 17 | biography | publisher | List row |
| 18 | biography | alignment | Coloured row (green / red / orange) + the chip in the header |
| 19 | work | occupation | List row, expandable |
| 20 | work | base | List row |

**Interactions:**
- A segmented control switches **Stats / Appearance / Bio**. The cards slide in one after another, with haptic feedback.
- Bars and the ring animate when they appear.
- Tap a stat to flip its number to a rank (Legendary / Strong / Average / Weak) and replay the bar.
- The navigation bar title fades in when the big name scrolls away.

**Design details:**
- Cards with 20 pt corners.
- A gradient over the photo keeps white text readable.
- Each stat has its own colour.
- The layout uses system colours, so it works in light and dark mode.
- Everything is pinned with Auto Layout. The header height follows the screen width (`height = width + 70`), so it looks right on every iPhone size.

## Messy data

- `Clean.text(_:)` turns `nil`, `""`, `"-"` and `"null"` into `nil`, and the UI shows a grey **Unknown**.
- `Clean.measurement(_:)` treats `"0 cm"`, `"0 kg"` and `"- lb"` as unknown.
- `Powerstats` decodes each value as a number, a numeric string or `null` without throwing.
- Each hero is decoded on its own (`LossyDecodable`), so one broken hero would be skipped instead of breaking the list.
- Array values are read with a bounds check, never with a raw index.

## How data travels (URLSession → table view)

1. `HeroService.fetchAllHeroes` starts `URLSession.shared.dataTask` with a **completion handler**.
2. The completion handler runs on a **background** thread. It checks the error and the HTTP status, then decodes `Data` into `[Hero]` with `JSONDecoder` and the `Codable` models.
3. `HeroesViewController` receives `Result<[Hero], Error>` and calls `DispatchQueue.main.async { … }`. There it stops the spinner, stores the array and calls `tableView.reloadData()`.
4. The table asks `numberOfRowsInSection` and `cellForRowAt`, and each `HeroCell` is configured from `heroes[indexPath.row]`.
5. On tap, the storyboard segue fires and `prepare(for:sender:)` hands the same `Hero` value to `HeroDetailViewController`.

**Why `DispatchQueue.main`:** UIKit is not thread-safe. Every view may only be changed on the main thread, which also runs the run loop that draws the screen. `URLSession` calls its completion handler on a background queue. Changing views directly there can give crashes, missed updates or random layout bugs. That is why every UI update after networking (the list, the spinner, the alert and the image) is wrapped in `DispatchQueue.main.async`.

## Project structure

```
Superheroes/
├── App/            AppDelegate, SceneDelegate
├── Models/         Hero (Codable), HeroDisplay (cleaning, gender, alignment, stats)
├── Networking/     HeroService (all.json), ImageLoader (URLSession + UIImage(data:))
├── Controllers/    HeroesViewController, HeroDetailViewController
├── Views/          HeroCell, StatRowView, PowerRingView, InfoTileView, BioRowView, helpers
└── Base.lproj/     Main.storyboard, LaunchScreen.storyboard
```
