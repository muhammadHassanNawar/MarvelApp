import Foundation

enum NetworkError: LocalizedError {
    case invalidRequest
    case invalidResponse
    case status(code: Int)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidRequest, .invalidResponse:
            return Strings.Errors.generic
        case .status(let code):
            return Strings.Errors.server(code: code)
        case .transport(let error as URLError) where error.code == .notConnectedToInternet:
            return Strings.Errors.offline
        case .transport(let error):
            return error.localizedDescription
        }
    }
}
