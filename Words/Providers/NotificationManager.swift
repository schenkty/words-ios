import Foundation
import UIKit
import UserNotifications
import Firebase
import FirebaseMessaging

@MainActor
final class NotificationManager: NSObject, ObservableObject {
    private let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
    
    private let firestore: FireStore
    private let deepLinking: DeepLinkingManager
    private let userSource: () -> User?
    
    enum PermissionSetting: Equatable {
        case granted, denied, notRequested
    }
    
    @Published private(set) var settings: PermissionSetting = .notRequested
    
    init(firestore: FireStore, deepLinking: DeepLinkingManager, userResolver: @escaping () -> User?) {
        self.firestore = firestore
        self.deepLinking = deepLinking
        self.userSource = userResolver
        
        super.init()
        
        Task { await fetchSettings() }
    }
    
    func setup() {
        UNUserNotificationCenter.current().delegate = self
        
        Messaging.messaging().delegate = self
        
        if Messaging.messaging().apnsToken != nil {
            fetchCurrentFcmToken()
        }
    }
    
    func request() {
        Task { @MainActor in
            try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            await fetchSettings()
            AnalyticsProvider.track(event: .push_notificiation_permission, properties: [.details: "\(settings)"])
        }
    }
    
//    func subscribe(to creator: String) {
//        Messaging.messaging().subscribe(toTopic: "creator_\(creator)_live")
//    }
//    
//    func unsubscribe(from creator: String) {
//        Messaging.messaging().unsubscribe(fromTopic: "creator_\(creator)_live")
//    }
    
    func registerDeviceToken(_ deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
        
        fetchCurrentFcmToken()
    }
    
    func resetBadgeCount() {
        if #available(iOS 16.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(0)
        } else {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
    
    // MARK: Helper
    
    private func fetchSettings() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        
        switch settings.authorizationStatus {
        case .authorized:
            // "User granted permission for notification"
            self.settings = .granted
        case .denied:
            // "User denied notification permission"
            self.settings = .denied
        case .notDetermined:
            // "Notification permission haven't been asked yet"
            self.settings = .notRequested
        case .provisional:
            // "The application is authorized to post non-interruptive user notifications."
            self.settings = .granted
        case .ephemeral:
            // "The application is temporarily authorized to post notifications. Only available to app clips."
            self.settings = .granted
        @unknown default:
//            DiceLogger.notifications.error("Unknown settings status: \(settings.authorizationStatus)")
            self.settings = .denied
        }
    }
    
    private func fetchCurrentFcmToken() {
        Messaging.messaging().token { token, error in
            if let error = error {
                WordsLogger.notifications.error("Error fetching FCM registration token: \(error)")
            } else if let fcmToken = token {
                self.addFcmTokenToUser(fcmToken)
            }
        }
    }
    
    private func addFcmTokenToUser(_ fcmToken: String) {
        guard let user = userSource() else { return }
        
        Task {
            var updatedDevices = user.devices
            
            let currentDeviceId = deviceId
            
            // ensure FCM token isn't added to more than one device
            if let index = updatedDevices.firstIndex(where: { $0.fcmToken == fcmToken }) {
                let isDifferentDevice = updatedDevices[index].id != currentDeviceId
                if isDifferentDevice {
                    updatedDevices[index] = .init(id: currentDeviceId, fcmToken: fcmToken, lastActive: .now, languageCode: languageCode)
                } else {
                    updatedDevices[index] = .init(id: updatedDevices[index].id, fcmToken: fcmToken, lastActive: .now, languageCode: languageCode)
                }
            } else {
                updatedDevices.append(Device(id: currentDeviceId, fcmToken: fcmToken, lastActive: .now, languageCode: languageCode))
            }
            
            guard updatedDevices != user.devices else { return }
            
            if try await firestore.userDataExists(for: user.id) {
                try await firestore.update(userId: user.id, devices: updatedDevices)
            }
        }
    }
}

extension NotificationManager: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        if let fcmToken {
            addFcmTokenToUser(fcmToken)
        }
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
//        AnalyticsProvider.track(event: .push_notificiation_clicked)
        
        let userInfo = response.notification.request.content.userInfo
        
        deepLinking.handle(userInfo: userInfo)
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }
}
