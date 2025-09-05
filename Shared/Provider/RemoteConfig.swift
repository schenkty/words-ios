import Foundation
import Combine
import FirebaseCore
import FirebaseRemoteConfig

struct Config: Codable, Equatable, Copyable {
    let minAppVersion: String
    
    // Algolia
    let algoliaApiKey: String
    let algoliaAppId: String
    
    func updateRequired(for appVersion: String?) -> Bool {
        guard let appVersion else { return false }
        return Version(appVersion) < Version(minAppVersion)
    }

    static let `default` = Config(
        minAppVersion: "1.0",
        algoliaApiKey: "",
        algoliaAppId: ""
    )
}

protocol ConfigProvider {
    var value: Config { get }
    var isInitialized: Bool { get }
    func setup()
    func reset()
}

final class ConfigProviderImpl: ObservableObject, ConfigProvider {
    
    private enum Key: String {
        case minAppVersion = "MIN_APP_VERSION",
             algoliaApiKey = "ALGOLIA_API_KEY",
             algoliaAppId = "ALGOLIA_APP_ID"
    }
    
    @Published private(set) var value: Config
    @Published private(set) var isInitialized: Bool
    
    private let remoteConfig: RemoteConfig
    private let localStore: LocalStore
    private let version = "1.0"
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()
    
    init(localStore: LocalStore) {
        remoteConfig = RemoteConfig.remoteConfig()
        self.localStore = localStore
        
        if let cached = localStore.config {
            value = cached
            isInitialized = true
        } else {
            value = .default // empty
            isInitialized = false
        }
        
        let settings = RemoteConfigSettings()
        #if DEBUG
        settings.minimumFetchInterval = 0.1
        #else
        settings.minimumFetchInterval = 1
        #endif
        
        remoteConfig.configSettings = settings
    }
    
    func setup() {
        guard !isInitialized else { return }
        
        let localVersion = localStore.configVersion
        let isInitial = localVersion == nil
        
        if version != localVersion {
            var defaults = [String: NSObject]()
            
            if isInitial {
                defaults[Key.minAppVersion.rawValue] = Config.default.minAppVersion as NSObject
                
                // Algolia
                defaults[Key.algoliaApiKey.rawValue] = Config.default.algoliaApiKey as NSObject
                defaults[Key.algoliaAppId.rawValue] = Config.default.algoliaAppId as NSObject
            }
            
            remoteConfig.setDefaults(defaults)
            localStore.configVersion = version
        }
        
        remoteConfig.addOnConfigUpdateListener { update, error in
            guard let update, !update.updatedKeys.isEmpty else { return }
            
            self.remoteConfig.activate { completed, error in
                if completed {
                    self.updateConfig()
                }
            }
        }
        
        remoteConfig.fetchAndActivate { status, error in
            self.updateConfig()
        }
    }
    
    func reset() {
        isInitialized = false
        localStore.config = nil
        value = .default
    }
    
    private func updateConfig() {
        let config = Config(
            minAppVersion: configValue(for: .minAppVersion).stringValue,
            
            // Algolia
            algoliaApiKey: configValue(for: .algoliaApiKey).stringValue,
            algoliaAppId: configValue(for: .algoliaAppId).stringValue,
        )
        
        guard self.value != config else { return }
        
        self.localStore.config = config
        
        executeOnMainThread {
            self.value = config
            
            if !self.isInitialized {
                self.isInitialized = true
            }
        }
    }
    
    private func configValue(for key: Key) -> RemoteConfigValue {
        remoteConfig.configValue(forKey: key.rawValue)
    }
}
