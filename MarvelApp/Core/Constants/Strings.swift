enum Strings {
    static let appName = "Hallwander"

    enum General {
        static let retry = "Try again"
        static let close = "Close"
        static let noItems = "Nothing here yet."
    }

    enum Category {
        static let artworks = "Artworks"
        static let artists = "Artists"
        static let exhibitions = "Exhibitions"
        static let galleries = "Galleries"
        static let places = "Places"
    }

    enum Gallery {
        static let closed = "closed"

        static func floor(_ number: String) -> String { "Floor \(number)" }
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
        static let reachedLimit = "The museum shows only the first 1,000 results. Search for something more specific to see others."
    }

    enum Details {
        static let noDescription = "No description available."
        static let noPicture = "This artwork is not marked as public domain, so its picture is not shown."
    }

    enum Credits {
        static let featured = "Art Institute of Chicago, public domain"
        static let publicDomainPicture =
            "Picture: Art Institute of Chicago, public domain ([CC0](https://creativecommons.org/publicdomain/zero/1.0/))."
        static let artworkDescription =
            "Description: Art Institute of Chicago, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Formatting removed."
        static let openData =
            "Data: Art Institute of Chicago ([CC0](https://creativecommons.org/publicdomain/zero/1.0/))."
        static let places =
            "Data: Art Institute of Chicago, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). "
            + "Contains information from the J. Paul Getty Trust, Getty Research Institute, the Getty Thesaurus of Geographic Names, "
            + "available under the [ODC Attribution License](https://opendatacommons.org/licenses/by/1-0/)."
    }

    enum Errors {
        static let generic = "Something went wrong. Please try again."
        static let offline = "You appear to be offline. Check your connection and try again."

        static func server(code: Int) -> String {
            "The server is unavailable right now (error \(code))."
        }
    }
}
