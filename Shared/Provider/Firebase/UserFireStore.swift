//
//  UserFireStore.swift
//  Orbit
//
//  Created by Ty Schenk on 2/5/25.
//

import Combine
import FirebaseFirestore
import FirebaseCore

extension FireStore {
    
    // MARK: User

    func create(newUser: User) async throws -> User {
        let data = try toDict(newUser)
        try await usersCollection.document(newUser.id).setData(data)
        return try await userData(for: newUser.id)
    }
    
    func usernameTaken(username: String) async throws -> String? {
        let query = usersCollection
            .whereField("username", isEqualTo: username)
            .limit(to: 1) // Limit for faster query
        let snapshot = try await query.getDocuments()
        return snapshot.documents.first?.documentID
    }

    func update(username: String, for userId: String) async throws {
        try await usersCollection.document(userId).setData(["username": username], merge: true)
    }
    
    func update(bio: String, for userId: String) async throws {
        try await usersCollection.document(userId).setData(["bio": bio], merge: true)
    }
    
    func userData(for userId: String) async throws -> User {
        let document = try await usersCollection.document(userId).getDocument()
        guard document.exists else {
            throw FirebaseError.userNotFound
        }
        do {
            return try document.data(as: User.self)
        } catch {
            WordsLogger.data.error("User \(userId) decoding error: \(error)")
            throw error
        }
    }
    
    func userDataExists(for userId: String) async throws -> Bool {
        try await usersCollection.document(userId).getDocument().exists
    }
}
