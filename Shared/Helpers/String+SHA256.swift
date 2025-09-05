//
//  String+SHA256.swift
//  Words
//
//  Created by Ty Schenk on 1/21/25.
//

import Foundation
import CryptoKit

extension String {
    func sha256() -> String {
        let inputData = Data(utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap {
            String(format: "%02x", $0)
        }.joined()
        
        return hashString
    }
}
