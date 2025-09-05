import Combine
import FirebaseFirestore
import FirebaseCore

enum FirebaseError: LocalizedError {
    case internalError,
         documentDoesNotExist,
         userNotFound
}

final class FireStore: NSObject {
    
    let encoder = Firestore.Encoder()
    
    let usersCollection: CollectionReference
    let postsCollection: CollectionReference
    
    var postListener: ListenerRegistration?
    var userListener: ListenerRegistration?

    init(environment: StoreEnvironment) {
        let collection: (String) -> CollectionReference = { name in
            Firestore.firestore().collection(environment.postfix(name))
        }
        usersCollection = collection("users")
        postsCollection = collection("posts")
    }
   
    // MARK: Devices

    private struct DevicesData: Encodable {
        let devices: [Device]
    }

    func update(userId: String, devices: [Device]) async throws {
        let data = try toDict(DevicesData(devices: devices))
        try await usersCollection.document(userId).setData(data, merge: true)
    }

    // MARK: Batch Write
    
    func writeBatch(_ configure: (WriteBatch, Firestore.Encoder) throws -> Void) async throws {
        let batch = Firestore.firestore().batch()
        try configure(batch, encoder)
        try await batch.commit()
    }

    func toDict<T: Encodable>(_ element: T, isCreation: Bool = true) throws -> [String: Any] {
        var values = try encoder.encode(element)
        
        // FireStore will crash when trying to create a new document including a delete command
        if !isCreation {
            /*
             * Encoder skip optional fields that are nil,
             * therefore we have to manually add a FireStore
             * delete "command" for all optional fields with
             * value 'nil' to ensure remotely stored values
             * are deleted correctly.
             */
            let mirror = Mirror(reflecting: element)
            for (key, value) in mirror.children {
                if let key, let optionalValue = value as? Nilable, optionalValue.isNil {
                    values[key] = FieldValue.delete()
                }
            }
        }
        
        return values
    }

}

protocol Nilable {
    var isNil: Bool { get }
}

extension Optional: Nilable {
    var isNil: Bool {
        self == nil
    }
    
    var isNotNil: Bool {
        self != nil
    }
}

extension CollectionReference {
    func first<T: Decodable>(where field: String, equals: Any) async throws -> T {
        let result = try await whereField(field, isEqualTo: equals)
            .limit(to: 1)
            .getDocuments()
        
        return try first(from: result)
    }
    
    func first<T: Decodable>(from result: QuerySnapshot) throws -> T {
        guard let document = result.documents.first, document.exists else {
            throw FirebaseError.documentDoesNotExist
        }
        return try document.data(as: T.self)
    }
}
