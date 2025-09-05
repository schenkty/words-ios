//
//  AppDelegate.swift
//  Words
//
//  Created by Ty Schenk on 1/20/25.
//

import UIKit
import Firebase
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
        
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        Dependencies.notification.setup()
        application.registerForRemoteNotifications()
        
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        Dependencies.notification.resetBadgeCount()
    }
    
    func applicationWillTerminate(_ application: UIApplication) {}
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Dependencies.notification.registerDeviceToken(deviceToken)
    }
}
