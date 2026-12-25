import Foundation

/// Address and credentials of a server that speaks the Marvel Comics API format.
struct APIConfiguration: Equatable {
    let baseURL: URL
    let publicKey: String
    let hash: String
    let timestamp: String
}

extension APIConfiguration {
    /// Reads the `CatalogAPI` dictionary of Info.plist.
    init?(bundle: Bundle) {
        self.init(dictionary: bundle.object(forInfoDictionaryKey: "CatalogAPI") as? [String: String] ?? [:])
    }

    /// Fails unless `BaseURL` is a valid https address.
    init?(dictionary: [String: String]) {
        guard let value = dictionary["BaseURL"],
              let url = URL(string: value),
              url.scheme == "https",
              url.host != nil
        else { return nil }

        self.init(
            baseURL: url,
            publicKey: dictionary["PublicKey"] ?? "",
            hash: dictionary["Hash"] ?? "",
            timestamp: dictionary["Timestamp"] ?? ""
        )
    }
}
