import Foundation

extension String {
    var isValidEmail: Bool {
        regexMatch("[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}")
    }
    
    var isValidUSPhoneNumber: Bool {
        regexMatch("^[0-9+]{0,1}+[0-9]{5,16}$")
    }
    
    private func regexMatch(_ pattern: String) -> Bool {
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: .caseInsensitive)
            return regex.firstMatch(in: self, range: NSMakeRange(0, self.count)) != nil
        } catch {
            return false
        }
    }
    
    var isValidURL: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme == "http" || url.scheme == "https"
    }
    
    var isValidRoutingNumber: Bool {
        // Ensure it's 9 digits long
        guard count == 9, allSatisfy(\.isNumber) else {
            return false
        }

        // Apply the ABA checksum formula
        let digits = compactMap { Int(String($0)) }
        let checksum = (3 * (digits[0] + digits[3] + digits[6]) +
                        7 * (digits[1] + digits[4] + digits[7]) +
                        1 * (digits[2] + digits[5] + digits[8])) % 10
        
        return checksum == 0
    }
    
    var isValidIBAN: Bool {
        // 1. Clean IBAN (remove spaces and uppercase)
        let cleanedIBAN = replacingOccurrences(of: " ", with: "").uppercased()
        
        // 2. Basic check: length and allowed characters
        guard cleanedIBAN.count >= 15, cleanedIBAN.allSatisfy({ $0.isLetter || $0.isNumber }) else {
            return false
        }

        // 3. Move the first four characters to the end
        let rearranged = cleanedIBAN.dropFirst(4) + cleanedIBAN.prefix(4)
        
        // 4. Convert letters to numbers (A = 10, ..., Z = 35)
        let numericIBAN = rearranged.compactMap { char -> String? in
            if let digit = char.wholeNumberValue {
                return String(digit)
            } else if let ascii = char.asciiValue {
                return String(Int(ascii) - 55) // A=65 -> 10
            }
            return nil
        }.joined()
        
        // 5. Perform modulo 97 operation
        var checksum = ""
        for character in numericIBAN {
            checksum.append(character)
            if let number = Int(checksum), number >= 97 {
                checksum = String(number % 97)
            }
        }
        
        return Int(checksum) == 1
    }

}
