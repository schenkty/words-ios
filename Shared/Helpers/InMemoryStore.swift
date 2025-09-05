import Foundation

class InMemoryStore: Store {
    
    private var data = [String: Data]()
    
    func data(forKey key: String) -> Data? {
        data[key]
    }
    
    func set(_ data: Data, for key: String) {
        self.data[key] = data
    }
    
    func removeValue(for key: String) {
        data.removeValue(forKey: key)
    }
}
