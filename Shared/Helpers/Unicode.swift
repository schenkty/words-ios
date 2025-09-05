//
//  Unicode.swift
//  Words
//
//  Created by Ty Schenk on 2/7/25.
//

@propertyWrapper
struct UnicodeEmoji: Codable, Equatable {
    var wrappedValue: String
    
    init(wrappedValue: String) {
        self.wrappedValue = wrappedValue
    }
    
    init(from decoder: Swift.Decoder) throws {
        let container = try decoder.singleValueContainer()
        let unicode = try container.decode(String.self) // Decode as unicode string to emoji
        self.wrappedValue = UnicodeEmoji.unicodeToEmoji(unicode)
    }
    
    func encode(to encoder: Swift.Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(UnicodeEmoji.emojiToUnicode(wrappedValue)) // Encode emoji as unicode
    }
    
    static func emojiToUnicode(_ emoji: String) -> String {
        return emoji.unicodeScalars.map { String(format: "%X", $0.value) }.joined(separator: "-")
    }

    static func unicodeToEmoji(_ unicode: String) -> String {
        let scalars = unicode.split(separator: "-").compactMap { UInt32($0, radix: 16) }.compactMap { UnicodeScalar($0) }
        return String(String.UnicodeScalarView(scalars))
    }
}
