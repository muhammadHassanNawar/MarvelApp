<p align="center">
  <img src="MarvelApp/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="120" alt="Comicverse app icon">
</p>

<h1 align="center">Comicverse</h1>

An iOS app for browsing and searching Marvel characters, comics, events, series and stories. It is a sample project for **MVVM with Clean Architecture**, built with **SwiftUI** and **Combine**.

## Screenshots

| Home | Browse a type | Search | Choose a type | Details |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01-home.png" width="170" alt="Home screen"> | <img src="docs/screenshots/03-browse.png" width="170" alt="Browsing characters"> | <img src="docs/screenshots/04-search.png" width="170" alt="Search results"> | <img src="docs/screenshots/05-types.png" width="170" alt="Type picker"> | <img src="docs/screenshots/02-details.png" width="170" alt="Details screen"> |

## Features

- Home screen with one row per type. Each row loads, fails and retries on its own.
- Search within a type. More results load as you scroll.
- Details screen with artwork and description.
- Loading, empty and error states with a retry button.

## Requirements

- Xcode 16 or later
- iOS 16 or later

## Getting started

```bash
git clone https://github.com/muhammadHassanNawar/MarvelApp.git
cd MarvelApp
open MarvelApp.xcodeproj
```

Pick a simulator and press **Run**. Xcode downloads the only dependency, [SDWebImageSwiftUI](https://github.com/SDWebImage/SDWebImageSwiftUI), through Swift Package Manager. To run on a device, select your own team under *Signing & Capabilities*.

The app shows up as **Comicverse**. The project, target and module are still named `MarvelApp`.

## Data source

Marvel retired its public API (`gateway.marvel.com`) in late 2025, so the app ships with a small sample catalog in `MarvelApp/Resources/Catalog`. Text works offline. Artwork is downloaded from [superhero-api](https://github.com/akabab/superhero-api) and cached; comics, events, series and stories show the artwork of a related character.

To use a server that speaks the Marvel API format, fill in `CatalogAPI` in `Config/Info.plist`:

| Key | Value |
|---|---|
| `BaseURL` | `https` URL, for example `https://example.com/v1/public`. Leave it empty to use the sample catalog. |
| `PublicKey` | Public API key |
| `Timestamp` | Timestamp used to create the hash |
| `Hash` | MD5 of timestamp + private key + public key |

Never add the private key to the app, and don't commit real keys.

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
        Bundled[BundledCatalogDataSource] -.-> DataSource
        Remote[RemoteCatalogDataSource] -.-> DataSource
        Remote --> HTTPClient[HTTPClient protocol]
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
3. The repository asks the data source, maps DTOs to entities and delivers the page on the main queue.
4. The view model publishes the new state, and SwiftUI redraws the view.

Starting a new search cancels the previous one, so a slow old response can't replace newer results.

### Design patterns

| Pattern | Where | Why |
|---|---|---|
| MVVM | `HomeViewModel`, `SearchViewModel`, `DetailsViewModel` | Keeps screen logic out of views and testable |
| Repository | `CatalogRepository` | Hides where the data comes from |
| Strategy | `CatalogDataSource` | Swaps the sample catalog for a server without touching other code |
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
└── Resources           Assets, colors, sample catalog
```

## Tests

Press **⌘U**, or run:

```bash
xcodebuild test -project MarvelApp.xcodeproj -scheme MarvelApp \
  -destination 'platform=iOS Simulator,name=<simulator name>'
```

| Target | Covers |
|---|---|
| `MarvelAppTests` | View models, router, use case, data sources, HTTP client and the sample catalog |
| `MarvelAppUITests` | The main flow and paging. On a simulator it also refreshes `docs/screenshots`, which needs a connection for the artwork. |

## Code style

[SwiftLint](https://github.com/realm/SwiftLint) checks the code with the rules in `.swiftlint.yml`:

```bash
brew install swiftlint
swiftlint --strict
```

- Everything is `private` unless another type needs it. Classes are `final`.
- Protocols have the plain name (`CatalogRepository`). Implementations say what makes them different (`DefaultCatalogRepository`, `RemoteCatalogDataSource`).

## Disclaimer

This is an unofficial, educational project. It is not affiliated with or endorsed by Marvel. Marvel names, characters and artwork belong to their owners.
