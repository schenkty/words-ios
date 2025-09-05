import OSLog
import FirebaseFirestore

final class WordsLogger {
    static let auth = WordsLogger(category: "auth")
    static let user = WordsLogger(category: "user")
    static let post = WordsLogger(category: "post")
    static let search = WordsLogger(category: "search")
    static let data = WordsLogger(category: "data")
    static let api = WordsLogger(category: "api")
    static let notifications = WordsLogger(category: "notifications")
    
    private let logger: Logger
    private let category: String
    
    init(category: String) {
        logger = .init(subsystem: Bundle.main.bundleIdentifier!, category: category)
        self.category = category
    }
    
    func error(_ message: String) {
        AnalyticsProvider.log(error: message, category: category)
        #if DEBUG
        #else
        sync(message, severity: "error")
        logger.error("\(message)")
        #endif
    }
    
    func info(_ message: String) {
        AnalyticsProvider.log(info: message, category: category)
        #if DEBUG
        #else
        sync(message, severity: "info")
        logger.info("\(message)")
        #endif
    }
    
    func warning(_ message: String) {
        AnalyticsProvider.log(warning: message, category: category)
        #if DEBUG
        #else
        sync(message, severity: "warning")
        logger.warning("\(message)")
        #endif
    }
    
    // MARK: Helper
    
    private func sync(_ message: String, severity: String) {
        let ref = Firestore.firestore().collection("logs")
        let log = Log(category: category, message: message, severity: severity, userId: Dependencies.user.currentUser?.id)
        
        Task {
            do {
                let data = try log.toDictionary()
                try await ref.addDocument(data: data)
            } catch {
                AnalyticsProvider.log(error: "Couldn't sync log: \(error)", category: category)
            }
        }
    }
}

private struct Log: Encodable {
    let category: String
    let timeStamp: Date = .now
    let message: String
    let severity: String
    let userId: String?
    let appVersion: String? = Bundle.main.appVersion
    let buildNumber: String? = Bundle.main.buildNumber
    #if targetEnvironment(simulator)
    let deviceModel: String = "\(UIDevice.current.model) Simulator"
    #else
    let deviceModel: String = UIDevice.current.model
    #endif
    let systemVersion: String = UIDevice.current.systemVersion
    let batteryLevel: Float = UIDevice.current.batteryLevel
    
    #if DEBUG
    let isDebug: Bool = true
    #else
    let isDebug: Bool = false
    #endif
}
