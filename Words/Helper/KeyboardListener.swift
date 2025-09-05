import SwiftUI
import Combine
import UIKit

protocol KeyboardReadable {
    var keyboardPublisher: AnyPublisher<Bool, Never> { get }
}

extension KeyboardReadable {
    var keyboardPublisher: AnyPublisher<Bool, Never> {
        Publishers.Merge(
            NotificationCenter.default
                .publisher(for: UIResponder.keyboardWillShowNotification)
                .map { _ in true },
            
            NotificationCenter.default
                .publisher(for: UIResponder.keyboardWillHideNotification)
                .map { _ in false }
        )
        .eraseToAnyPublisher()
    }
}

struct KeyboardProvider: ViewModifier {
    
    @Binding var keyboardHeight: CGFloat
    
    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
                guard let userInfo = notification.userInfo else { return }
                
                if let keyboardRect = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    keyboardHeight = keyboardRect.height
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                keyboardHeight = 0
            }
    }
}

extension View {
    func keyboardHeight(_ state: Binding<CGFloat>) -> some View {
        modifier(KeyboardProvider(keyboardHeight: state))
    }
}

struct KeyboardPadding: ViewModifier {
    
    @State var keyboardHeight: CGFloat = 0
    
    let offset: CGFloat
    
    func body(content: Content) -> some View {
        content
            .keyboardHeight($keyboardHeight)
            .offset(y: -max(0, keyboardHeight - offset))
            .animation(.easeInOut, value: keyboardHeight)
    }
}

extension View {
    @ViewBuilder
    func keyboardBottomPadding(_ enabled: Bool = true, offset: CGFloat = 0) -> some View {
        if enabled {
            modifier(KeyboardPadding(offset: offset))
        } else {
            self
        }
    }
}
