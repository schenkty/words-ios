import Foundation
import CryptoKit

struct User: Codable, Identifiable, Copyable, Equatable {
    let id: String
    @FirebaseDate var joinDate: Date
    let name: String
    let username: String
    let email: String?
    let devices: [Device]
    
    // permission
    let appAdmin: Bool
    
    static func new(id: String, email: String?, name: String, username: String) -> User {
        return .init(
            id: id,
            joinDate: .now,
            name: name,
            username: username,
            email: nil,
            devices: [],
            appAdmin: false
        )
    }
}
