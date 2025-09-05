import Firebase
import FirebaseAnalytics

typealias AnalyticsProperties = [PropertyKey: AnyHashable]

final class AnalyticsProvider {
    
    private static var screenHistory = [(screen: Screen, AnalyticsProperties)]()
    
    static func track(event: Event, properties: AnalyticsProperties = [:]) {
        #if DEBUG
        print("Event: \(event) - \(properties)")
        #else
        log(event.rawValue, properties: properties)
        #endif
    }
    
    static func resetScreenHistory() {
        while screenHistory.count > 1 {
            screenHistory.removeLast()
        }
    }
    
    static func track(screen: Screen, newlyAppeared: Bool = true, properties: AnalyticsProperties) {
        if newlyAppeared {
            screenHistory.append((screen, properties))
        }
        
        #if DEBUG
        print("Current screen: \(screen)")
        #else
        var allParameters: [String: Any] = .init(uniqueKeysWithValues: properties.map({ ($0.key.rawValue, $0.value) }))

        allParameters[AnalyticsParameterScreenName] = screen.rawValue
        allParameters[AnalyticsParameterScreenClass] = screen.rawValue

        Analytics.logEvent(AnalyticsEventScreenView, parameters: allParameters)
        #endif
    }
    
    static func screenClosed(_ screen: Screen) {
        guard screenHistory.last?.screen == screen else { return }
        
        screenHistory.removeLast()
        
        if let (current, properties) = screenHistory.last {
            track(screen: current, newlyAppeared: false, properties: properties)
        } else if screen != .home {
            log(error: "Empty screen history after \(screen.rawValue) screen")
        }
    }
    
    static func log(error: String, category: String = "general") {
        #if DEBUG
        print("❌ Error-\(category): \(error)")
        #else
        log("\(category)_error", properties: [.details: error])
        #endif
    }
    
    static func log(warning: String, category: String = "general") {
        #if DEBUG
        print("⚠️ Warning-\(category): \(warning)")
        #else
        log("\(category)_warning", properties: [.details: warning])
        #endif
    }
    
    static func log(info: String, category: String = "general") {
        #if DEBUG
        print("ℹ️ Info-\(category): \(info)")
        #else
        log("\(category)_info", properties: [.details: info])
        #endif
    }
    
    static private func log(_ event: String, properties: AnalyticsProperties = [:]) {
        var allProperties = properties
        
        // workaround to detect client app
        #if os(iOS)
        allProperties[.app_version] = appVersion ?? "-"
        allProperties[.user_id] = Dependencies.user.currentUser?.id ?? "-"
        // TODO: add city and country code
        #endif
        
        let mappedProperties: [String: Any] = .init(uniqueKeysWithValues: allProperties.map({ ($0.key.rawValue, $0.value) }))
        Analytics.logEvent(event, parameters: mappedProperties)
    }
}

enum Event: String {
    case push_notificiation_permission
    case user_login
    case user_username_changed
    case user_created
}

enum PropertyKey: String {
    case id, tier, details, app_version, user_id
}

enum Screen: String {
    case home, notification_permission
}

import SwiftUI

extension View {
    func track(screen: Screen, properties: AnalyticsProperties = [:]) -> some View {
        self
            .onAppear {
                AnalyticsProvider.track(screen: screen, properties: properties)
            }
            .onDisappear {
                AnalyticsProvider.screenClosed(screen)
            }
    }
}
