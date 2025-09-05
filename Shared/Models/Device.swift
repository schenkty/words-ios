//
//  Device.swift
//  Orbit
//
//  Created by Ty Schenk on 1/19/25.
//

import Foundation

struct Device: Codable, Equatable, Copyable {
    let id: String
    let fcmToken: String
    let lastActive: Date?
    let languageCode: String?
}
