//
//  Base62.swift
//  Words
//
//  Created by Ty Schenk on 1/26/25.
//

import Foundation

struct Base62 {
    private static let characters = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
    private static let base = 62
    
    static func encode(_ value: Int) -> String {
        var num = value
        var result = ""
        
        repeat {
            let remainder = num % base
            result.insert(characters[remainder], at: result.startIndex)
            num /= base
        } while num > 0
        
        return result
    }
    
    static func decode(_ value: String) -> Int {
        var result = 0
        for char in value {
            if let index = characters.firstIndex(of: char) {
                result = result * base + index
            }
        }
        return result
    }
}
