//
//  SubscriptionsFirestore.swift
//  Orbit
//
//  Created by Ty Schenk on 2/5/25.
//

import Combine
import FirebaseFirestore
import FirebaseCore

extension FireStore {
    
    // MARK: Subscriptions
    
    func subscribeToUser(with userId: String, update: @escaping (User) -> Void) {
        userListener?.remove()
//        userListener = userData(for: userId)
    }
    
    // MARK: Clean Listeners
    
    // Removes all ListenerRegistration instances using reflection
    func removeAllListeners() {
        let mirror = Mirror(reflecting: self)

        for child in mirror.children {
            if let listener = child.value as? ListenerRegistration {
                listener.remove()
            }
        }
    }
    
    func removeUserListener() {
        userListener?.remove()
        userListener = nil
    }
}
