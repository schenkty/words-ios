import Foundation

final class Debouncer<Result> {
    
    /// delay in seconds
    init(delay: TimeInterval = 2) {
        self.delay = delay
    }
    
    private let delay: TimeInterval
    private var pendingTask: Task<Result, Error>?

    func debounce(_ input: Result, completion: @escaping (Result) async throws -> Void) {
        Task {
            let result = try await debounce(task: { input })
            try await completion(result)
        }
    }
    
    func debounce(task: @escaping () async throws -> Result) async throws -> Result {
        cancel()
        
        let pendingTask = Task {
            try await Task.sleep(for: .seconds(delay))
            return try await task()
        }
        
        self.pendingTask = pendingTask
        
        return try await pendingTask.value
    }
    
    func cancel() {
        pendingTask?.cancel()
    }
}
