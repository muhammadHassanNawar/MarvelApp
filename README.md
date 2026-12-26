<p align="center">
  <img src="MarvelApp/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="120" alt="Hallwander app icon">
</p>

<h1 align="center">Hallwander</h1>

An iOS app for exploring the open collection of the Art Institute of Chicago: artworks, artists, exhibitions, galleries and places. It is a sample project for **MVVM with Clean Architecture**, built with **SwiftUI** and **Combine**.

Hallwander is an independent project. It is not an official app of the Art Institute of Chicago and is not endorsed by it.

> This version is work in progress. The project, target and module are still named `MarvelApp`, from an older version of this app. Screenshots will follow with the final design.

## Features

- Home screen with featured artworks and one row per type. Each row loads, fails and retries on its own.
- Search within a type. More results load as you scroll.
- Details screen with the description, the credit and the licence.
- Pictures only for artworks the museum marks as public domain.

## Requirements

- Xcode 16 or later
- iOS 16 or later
- An internet connection. The app doesn't need a key.

## Getting started

```bash
git clone https://github.com/muhammadHassanNawar/MarvelApp.git
cd MarvelApp
open MarvelApp.xcodeproj
```

Pick a simulator and press **Run**. Xcode downloads the only dependency, [SDWebImageSwiftUI](https://github.com/SDWebImage/SDWebImageSwiftUI), through Swift Package Manager. To run on a device, select your own team under *Signing & Capabilities*.

## Data source

Everything comes from the [Art Institute of Chicago API](https://api.artic.edu/docs).

- The museum asks apps to introduce themselves. The name and contact are in `MuseumAPI` in `Config/Info.plist`. **Change them if you fork this project.**
- The museum allows 60 requests per minute without a key.
- One search can show at most 1,000 results. The app stops there and says so.
- Galleries are searched on the device, because the museum's search knows only some of them.

### Credits and licences

| Content | Licence | Shown |
|---|---|---|
| Pictures | Public domain (CC0). Other artworks have a note instead of a picture. | On the featured slides and in the details |
| Artwork descriptions | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), Art Institute of Chicago | In the details |
| Places | CC BY 4.0, with data from the Getty Thesaurus of Geographic Names (ODC Attribution License) | In the details |
| Other data | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | In the details |

Exhibition pictures come without licence information, so the app shows a neutral symbol instead. The recorded answers in `MarvelAppTests/Fixtures` are under the same licences.

## Architecture

The app follows **Clean Architecture** with **MVVM** in the presentation layer. Dependencies point inward: presentation and data both depend on the domain, and the domain depends on neither.

```mermaid
flowchart LR
    subgraph Presentation
        View --> ViewModel
        View --> AppRouter
    end
    subgraph Domain
        UseCase[FetchCatalogUseCase]
        Entities
        RepositoryProtocol[CatalogRepository protocol]
    end
    subgraph Data
        Repository[DefaultCatalogRepository] --> DataSource[CatalogDataSource protocol]
        Museum[MuseumCatalogDataSource] -.-> DataSource
        Museum --> HTTPClient[HTTPClient protocol]
    end
    ViewModel --> UseCase
    UseCase --> RepositoryProtocol
    Repository -.-> RepositoryProtocol
```

Solid arrows mean "uses". Dotted arrows mean "implements".

| Layer | Contains | Rule |
|---|---|---|
| **Presentation** | SwiftUI views, view models | Views hold no business logic. View models know only the use case. |
| **Domain** | Entities, use case, repository protocol | No JSON, networking or SwiftUI. |
| **Data** | Repository, data sources, DTOs | DTOs are mapped to entities here and never leave this layer. |

### Loading a page

1. The view tells its view model that it appeared, or that the last item is visible.
2. The view model runs `FetchCatalogUseCase`, which cleans the query and sets the page size.
3. The data source asks the museum and maps DTOs to entities. The repository delivers the page on the main queue.
4. The view model publishes the new state, and SwiftUI redraws the view.

Starting a new search cancels the previous one, so a slow old response can't replace newer results.

### Design patterns

| Pattern | Where | Why |
|---|---|---|
| MVVM | `HomeViewModel`, `SearchViewModel`, `DetailsViewModel` | Keeps screen logic out of views and testable |
| Repository | `CatalogRepository` | Hides where the data comes from |
| Use case | `FetchCatalogUseCase` | One place for the paging and query rules |
| Dependency injection | `AppContainer` | Creates concrete types once and passes them in, with no singletons |
| Router | `AppRouter` | Owns navigation, so screens don't create each other |
| Observer | Combine publishers, `@Published` | Views react to state changes |
| Adapter | `RemoteImage` | Only one file knows the image library |

### Project structure

```
MarvelApp
├── App                 Entry point, AppContainer, AppRouter, RootView
├── Core
│   ├── Constants       User-facing strings
│   ├── DesignSystem    Colors, dimensions, icons, shared components
│   └── Network         HTTPClient, NetworkError, APIConfiguration
├── Modules
│   ├── Catalog         Domain and data layers shared by every screen
│   ├── Home            View and view model
│   ├── Search          View and view model
│   └── Details         View and view model
└── Resources           Assets and colors
```

## Tests

Press **⌘U**, or run:

```bash
xcodebuild test -project MarvelApp.xcodeproj -scheme MarvelApp \
  -destination 'platform=iOS Simulator,name=<simulator name>'
```

| Target | Covers | Connection |
|---|---|---|
| `MarvelAppTests` | View models, router, use case, HTTP client, and the data source with recorded real answers | Not needed |
| `LiveMuseumTests` | The real API. Also renews the recordings. Skipped unless `LIVE_API_TESTS` is switched on in the scheme. | Needed |
| `MarvelAppUITests` | The main flow and paging. Screenshots stay in the test report. | Needed |

## Code style

[SwiftLint](https://github.com/realm/SwiftLint) checks the code with the rules in `.swiftlint.yml`:

```bash
brew install swiftlint
swiftlint --strict
```

- Everything is `private` unless another type needs it. Classes are `final`.
- Protocols have the plain name (`CatalogRepository`). Implementations say what makes them different (`DefaultCatalogRepository`, `MuseumCatalogDataSource`).
