import Combine
import XCTest

extension XCTestCase {
    /// Waits for `publisher` to finish and returns its last value, or throws its error.
    func value<P: Publisher>(of publisher: P) throws -> P.Output {
        let finished = expectation(description: "finished")
        var result: Result<P.Output, Error>?
        let cancellable = publisher.sink(
            receiveCompletion: { completion in
                if case .failure(let error) = completion { result = .failure(error) }
                finished.fulfill()
            },
            receiveValue: { result = .success($0) }
        )
        wait(for: [finished], timeout: 5)
        cancellable.cancel()
        return try XCTUnwrap(result).get()
    }
}
