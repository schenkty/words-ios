import Foundation
import FirebaseAppCheck
import Firebase

let appId = ""
let appStoreUrl = "https://apps.apple.com/app/id\(appId)"
let appVersion = Bundle.main.appVersion
let buildNumber = Bundle.main.buildNumber
let supportEmail = "support@words.forum"

extension Bundle {
    var appVersion: String? { infoDictionary?["CFBundleShortVersionString"] as? String }
    var buildNumber: String? { infoDictionary?["CFBundleVersion"] as? String }
}

struct Dependencies {
    
    static func setup() {
        #if targetEnvironment(simulator)
        let providerFactory = WordsAppCheckProviderFactory()
        AppCheck.setAppCheckProviderFactory(providerFactory)
        #endif
        
        FirebaseApp.configure()
        
        // configure local cache
        let settings = FirestoreSettings()
        settings.cacheSettings = PersistentCacheSettings()
        let db = Firestore.firestore()
        db.settings = settings
        
        config.setup()
        
        // force eager instantiation
        _ = db
        
        user.start()
        
        if user.authenticated {
//            feed.prefetch()
//            chats.prefetch()
        }
    }
    
    static var env: StoreEnvironment {
        localStore.environment ?? .production
    }
    
    static let deepLinking = DeepLinkingManager()
    
    static let db = FireStore(environment: env)
    static let imageStore = ImageStore(environment: env)
    
    static let config = ConfigProviderImpl(localStore: localStore)
    static let localStore = LocalStore(store: UserDefaults(suiteName: "Words")!)
    
//    static let search = SearchProvider(config: config, env: env)
    static let user = UserProvider(fireStore: db, config: config, imageStore: imageStore, localStore: localStore)
    
    @MainActor
    static let notification = NotificationManager(firestore: db, deepLinking: deepLinking, userResolver: { user.currentUser })
}
