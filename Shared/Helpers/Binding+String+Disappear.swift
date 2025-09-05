import SwiftUI

extension Binding<String?> {
    func assignTemporarily(_ text: String?, delay: Double = 3) {
        wrappedValue = text
        if text != nil {
            resetDelayed(after: delay)
        }
    }
    
    func resetDelayed(after duration: Double = 2) {
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            wrappedValue = nil
        }
    }
}

extension Binding<Bool> {
    func assignTemporarily(_ value: Bool, delay: Double = 3) {
        wrappedValue = value
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            wrappedValue = !value
        }
    }
}
