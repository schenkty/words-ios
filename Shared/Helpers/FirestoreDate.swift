//
//  FirestoreDate.swift
//  Words
//
//  Created by Ty Schenk on 1/28/25.
//

import Foundation

@propertyWrapper
struct FirebaseDate: Codable, Hashable {
    var wrappedValue: Date
    
    init(wrappedValue: Date) {
        self.wrappedValue = wrappedValue
    }
    
    init(from decoder: Swift.Decoder) throws {
        let container = try decoder.singleValueContainer()
        let seconds = try container.decode(Double.self) // Decode as seconds since 1970
        self.wrappedValue = Date(timeIntervalSince1970: seconds)
    }
    
    func encode(to encoder: Swift.Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue.timeIntervalSince1970) // Encode as seconds since 1970
    }
}

@propertyWrapper
struct OptionalFirebaseDate: Codable, Hashable {
    var wrappedValue: Date?
    
    init(wrappedValue: Date?) {
        self.wrappedValue = wrappedValue
    }
    
    init(from decoder: Swift.Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        // Attempt to decode a Double; if it fails, set wrappedValue to nil
        if let seconds = try? container.decode(Double.self) {
            self.wrappedValue = Date(timeIntervalSince1970: seconds)
        } else {
            self.wrappedValue = nil
        }
    }
    
    func encode(to encoder: Swift.Encoder) throws {
        var container = encoder.singleValueContainer()
        if let date = wrappedValue {
            try container.encode(date.timeIntervalSince1970) // Encode as seconds since 1970
        } else {
            try container.encodeNil() // Encode as null if the value is nil
        }
    }
}

extension FirebaseDate {
    static func now() -> TimeInterval {
        Date.now.timeIntervalSince1970
    }
}
