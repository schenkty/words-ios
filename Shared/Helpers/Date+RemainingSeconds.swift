import Foundation

extension Date {
    func remainingSeconds(from now: Date = .now) -> Int {
        Int(max(0, timeIntervalSince(now)))
    }
}
