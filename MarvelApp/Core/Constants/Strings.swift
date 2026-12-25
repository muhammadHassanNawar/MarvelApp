import Foundation

enum Strings {
    static let appName = "Comicverse"

    enum General {
        static let retry = "Try again"
        static let close = "Close"
        static let noItems = "Nothing here yet."
    }

    enum Category {
        static let characters = "Characters"
        static let comics = "Comics"
        static let events = "Events"
        static let series = "Series"
        static let stories = "Stories"
    }

    enum Home {
        static let seeAll = "See all"
    }

    enum Search {
        static let title = "Search"
        static let placeholder = "Search by name"
        static let clear = "Clear search"
        static let type = "Type"
        static let chooseType = "Search type"
        static let noResults = "No results. Try another name or type."
    }

    enum Details {
        static let noDescription = "No description available."
    }

    enum Errors {
        static let generic = "Something went wrong. Please try again."
        static let offline = "You appear to be offline. Check your connection and try again."

        static func server(code: Int) -> String {
            "The server is unavailable right now (error \(code))."
        }
    }
}
