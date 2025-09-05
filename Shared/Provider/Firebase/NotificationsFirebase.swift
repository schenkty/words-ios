//
//  NotificationsFirebase.swift
//  Words
//
//  Created by Ty Schenk on 2/5/25.
//

import Combine
import FirebaseFirestore
import FirebaseCore

extension FireStore {
    
    // MARK: Notifications
    
    func updateNotificationSettings(userId: String, creatorId: String, live: Bool) async throws {
        let userNotificationsRef = usersCollection
            .document(userId)
            .collection("notifications")
            .document(creatorId)

        var updates: [String: Any] = [
            "live": live
        ]

        try await userNotificationsRef.setData(updates, merge: true)
    }
}
