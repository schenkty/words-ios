import Foundation

final class ThreadSafeDictionary<Key: Hashable, Value> {
    private var dictionary: [Key: Value] = [:]
    private let queue = DispatchQueue(label: "ThreadSafeDictionary_\(UUID().uuidString)", attributes: .concurrent)

    var count: Int {
        queue.sync { dictionary.count }
    }

    init() {}
    
    init(_ values: Set<Value>) where Value: Identifiable, Value.ID == Key {
        dictionary = .create(from: values)
    }
    
    subscript(key: Key) -> Value? {
        get {
            queue.sync { dictionary[key] }
        }
        set {
            queue.async(flags: .barrier) {
                self.dictionary[key] = newValue
            }
        }
    }

    func removeValue(forKey key: Key) {
        queue.async(flags: .barrier) {
            self.dictionary.removeValue(forKey: key)
        }
    }

    func removeFirst() -> (Key, Value) {
        let (key, value) = queue.sync { dictionary.first! }
        
        queue.async(flags: .barrier) {
            self.dictionary.removeValue(forKey: key)
        }
        
        return (key, value)
    }
    
    func removeAll() {
        queue.async(flags: .barrier) {
            self.dictionary.removeAll()
        }
    }
    
    func contains(key: Key) -> Bool {
        queue.sync { dictionary[key] != nil }
    }

    func allKeys() -> [Key] {
        queue.sync { Array(dictionary.keys) }
    }

    func allValues() -> [Value] {
        queue.sync { Array(dictionary.values) }
    }
}
