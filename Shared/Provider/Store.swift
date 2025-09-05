import Foundation

protocol Store: AnyObject {
    func data(forKey aKey: String) -> Data?
    func set(_ data: Data, for key: String)
    func removeValue(for key: String)
}

extension UserDefaults: Store {
    func removeValue(for key: String) {
        removeObject(forKey: key)
    }
    
    func set(_ data: Data, for key: String) {
        set(data, forKey: key)
    }
}

final class LocalStore {
    
    private let store: Store
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    
    enum LocalStoreKey: String {
    case user, configVersion, environment, remoteConfig
    }
    
    public init(store: Store) {
        self.store = store
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
    }
    
    var currentUser: User? {
        get {
            return try? value(forKey: .user)
        }
        set {
            if let newValue = newValue {
                try! set(newValue, forKey: .user)
            } else {
                removeValue(for: .user)
            }
        }
    }
    
    var config: Config? {
        get { (try? value(forKey: .remoteConfig)) }
        set { try! set(newValue, forKey: .remoteConfig) }
    }
    
    var configVersion: String? {
        get { try? value(forKey: .configVersion) }
        set { try! set(newValue, forKey: .configVersion) }
    }
    
    var environment: StoreEnvironment? {
        get { try? value(forKey: .environment) }
        set {
            try! set(newValue, forKey: .environment)
            #if os(iOS)
            Dependencies.user.logout()
            fatalError("force restart app after env change")
            #endif
        }
    }
    
    private func value<T: Decodable>(forKey key: LocalStoreKey) throws -> T {
        guard let data = store.data(forKey: key.rawValue), !data.isEmpty else {
            throw NSError(domain: "No data found for key: \(key.rawValue)", code: 0)
        }
        return try decoder.decode(T.self, from: data)
    }
    
    private func set<T: Encodable>(_ value: T?, forKey key: LocalStoreKey) throws {
        if let value = value {
            store.set(try encoder.encode(value), for: key.rawValue)
        } else {
            store.removeValue(for: key.rawValue)
        }
    }
    
    private func removeValue(for key: LocalStoreKey) {
        store.removeValue(for: key.rawValue)
    }
}
