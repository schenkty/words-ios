import Foundation

struct TimeOutError: Error {}

func until(
    timeout: TimeInterval = 3,
    interval: TimeInterval = 100,
    error: Error? = nil,
    _ until: () async throws -> Bool
) async throws {
    let started = Date.now
    
    while try await !until() {
        if started.addingTimeInterval(timeout) < Date.now {
            throw (error ?? TimeOutError())
        }
        try await Task.sleep(for: .milliseconds(interval))
    }
}

func result<T>(timeout: TimeInterval = 3, error: (() -> String)? = nil, _ until: () -> T?) async throws -> T {
    let started = Date.now
    
    repeat {
        if let result = until() {
            return result
        }
        try await Task.sleep(for: .milliseconds(100))
    } while started.addingTimeInterval(timeout) > Date.now
    
    throw NSError(domain: error?() ?? "Timed out waiting for result", code: 0)
}
