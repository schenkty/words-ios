//
//  Date.swift
//  Words
//
//  Created by Ty Schenk on 2/15/25.
//

import Foundation

extension Date {
    
    /// Checks if the date is before another date
    func isBefore(_ otherDate: Date) -> Bool {
        return self < otherDate
    }
    
    /// Checks if the date is after another date
    func isAfter(_ otherDate: Date) -> Bool {
        return self > otherDate
    }
}
