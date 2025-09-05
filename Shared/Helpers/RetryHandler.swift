import Foundation

final class RetryHandler {
    
    private(set) var attempts = 0
    
    private let logger: WordsLogger?
    private let maxRetries: Int
    private let delay: TimeInterval
    private let shouldRetry: (Error) -> Bool
    
    init(
        logger: WordsLogger? = nil,
        maxRetries: Int = 3,
        delay: TimeInterval = 1.0,
        shouldRetry: @escaping (Error) -> Bool = { _ in true }
    ) {
        self.logger = logger
        self.maxRetries = maxRetries
        self.delay = delay
        self.shouldRetry = shouldRetry
    }
    
    func execute<T>(description: String? = nil, waitInterval: TimeInterval = 100, _ result: @escaping () -> T?) async throws -> T? {
        attempts = 0
        
        while attempts < maxRetries {
            if let description, attempts > 0 {
                logger?.info("Retry \(description)")
            }
            if let result = result() {
                return result
            }
            attempts += 1
            
            try await Task.sleep(for: .milliseconds(waitInterval))
        }
        
        return nil
    }
    
    func execute<T>(
        description: String? = nil, _ task: @escaping () async throws -> T
    ) async throws -> T {
        attempts = 0
        
        while attempts < maxRetries {
            do {
                if let description, attempts > 0 {
                    logger?.info("Retry \(description)")
                }
                return try await task()
            } catch let error {
                attempts += 1
                if attempts >= maxRetries || !shouldRetry(error) {
                    logger?.error((description.map({ "Retry \($0) failed" }) ?? "Retry failed") + ". Error: \(error)")
                    throw error
                }
                
                let delay = UInt64(attempts) * UInt64(delay * 1_000_000_000)
                try? await Task.sleep(nanoseconds: delay)
            }
        }
        
        // that should never happen
        throw NSError(domain: "RetryHandlerError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Network error"])
    }
}
