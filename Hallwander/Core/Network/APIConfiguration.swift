import Foundation

/// Address of the museum API and how the app introduces itself to it.
struct APIConfiguration: Equatable {
    static let userAgentHeader = "AIC-User-Agent"

    let baseURL: URL
    /// The museum asks every app for its name and a contact.
    let userAgent: String
}

extension APIConfiguration {
    /// Reads the `MuseumAPI` dictionary of Info.plist, the only place that holds these values.
    init?(bundle: Bundle) {
        self.init(dictionary: bundle.object(forInfoDictionaryKey: "MuseumAPI") as? [String: String] ?? [:])
    }

    /// Fails without an https address, an app name and a contact.
    init?(dictionary: [String: String]) {
        guard let address = dictionary["BaseURL"],
              let url = URL(string: address),
              url.scheme == "https",
              url.host != nil,
              let name = dictionary["AppName"], !name.isEmpty,
              let contact = dictionary["Contact"], !contact.isEmpty
        else { return nil }

        self.init(baseURL: url, userAgent: "\(name) (\(contact))")
    }
}
