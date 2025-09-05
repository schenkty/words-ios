//
//  Dictionary.swift
//  Words
//
//  Created by Ty Schenk on 1/27/25.
//

import Foundation

extension Encodable {
    func toDictionary(
        dateEncodingStrategy: JSONEncoder.DateEncodingStrategy = .secondsSince1970
    ) throws -> [String: Any] {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = dateEncodingStrategy
        let data = try encoder.encode(self)
        let json = try JSONSerialization.jsonObject(with: data)
        
        guard let jsonObject = json as? [String: Any] else {
            throw NSError(domain: "Invalid JSON: \(json)", code: 0)
        }
        return jsonObject
    }
}
