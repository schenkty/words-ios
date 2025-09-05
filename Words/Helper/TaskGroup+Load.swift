import Foundation

extension TaskGroup {
    static func loadSafely<IDs: Sequence>(
        _ ids: IDs,
        task: @escaping (IDs.Element) async -> ChildTaskResult?
    ) async -> [ChildTaskResult] {
        await withTaskGroup(of: ChildTaskResult?.self) { group in
            for id in ids {
                group.addTask {
                    await task(id)
                }
            }
            
            var results = [ChildTaskResult]()
            for await result in group {
                if let result {
                    results.append(result)
                }
            }
            
            return results
        }
    }
    
    static func load<IDs: Sequence>(
        _ ids: IDs,
        task: @escaping (IDs.Element) async throws -> ChildTaskResult
    ) async throws -> [ChildTaskResult] {
        try await withThrowingTaskGroup(of: ChildTaskResult.self) { group in
            for id in ids {
                group.addTask {
                    try await task(id)
                }
            }
            
            var results = [ChildTaskResult]()
            for try await result in group {
                results.append(result)
            }
            
            return results
        }
    }
}
