//
//  WordsError.swift
//  Words
//
//  Created by Ty Schenk on 3/4/25.
//

import Foundation

struct WordsError: LocalizedError {
    let message: String

    init(_ message: String) {
        self.message = message
    }

    var errorDescription: String? {
        return message
    }
}
