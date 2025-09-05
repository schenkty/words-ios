//  Dictionary+.swift

extension Dictionary {
    static func create<T: Identifiable>(from set: Set<T>) -> [T.ID: T] {
        var result: [T.ID: T] = [:]
        for value in set {
            result[value.id] = value // Overwrites duplicates safely
        }
        return result
    }
}
