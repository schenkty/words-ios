import Foundation

extension Int {
    func displayFormatted() -> String {
        Double(self).displayFormatted()
    }
}

extension Double {
    func displayFormatted() -> String {
        if self >= 1_000_000 {
            String(format: "%.1fM", self / 1_000_000).replacingOccurrences(of: ".0", with: "")
        } else if self >= 100_000 {
            "\(Int(self / 1_000))k"
        } else if self >= 1_000 {
            String(format: "%.1fk", self / 1_000).replacingOccurrences(of: ".0", with: "")
        } else {
            "\(Int(self))"
        }
    }
}
