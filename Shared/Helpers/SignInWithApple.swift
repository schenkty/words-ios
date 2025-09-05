//
//  SignInWithAppleButtonWrapper.swift
//  Words
//
//  Created by Ty Schenk on 1/21/25.
//

import Foundation
import SwiftUI
import AuthenticationServices

#if os(iOS)
struct SignInWithAppleButtonWrapper: UIViewRepresentable {
    
    let type: ASAuthorizationAppleIDButton.ButtonType
    let style: ASAuthorizationAppleIDButton.Style
    
    func makeUIView(context: Context) -> ASAuthorizationAppleIDButton {
        ASAuthorizationAppleIDButton(authorizationButtonType: type, authorizationButtonStyle: style)
    }
    
    func updateUIView(_ uiView: ASAuthorizationAppleIDButton, context: Context) {}
}
#elseif os(macOS)
struct SignInWithAppleButtonWrapper: NSViewRepresentable {
    let type: ASAuthorizationAppleIDButton.ButtonType
    let style: ASAuthorizationAppleIDButton.Style
    
    func makeNSView(context: Context) -> ASAuthorizationAppleIDButton {
        ASAuthorizationAppleIDButton(authorizationButtonType: type, authorizationButtonStyle: style)
    }
    
    func updateNSView(_ nsView: ASAuthorizationAppleIDButton, context: Context) {}
}
#endif

enum AuthResult {
    case success(SignInWithAppleResult)
    case cancelled
    case error(String)
}

struct SignInWithAppleResult {
    let token: String
    let nonce: String
    let name: String?
    let email: String?
}

final class SignInAppleHelper: NSObject {
    
    private var currentNonce: String?
    private var completionHandler: ((AuthResult) -> Void)? = nil
    
    @MainActor
    func startSignInWithAppleFlow() async -> AuthResult {
        await withCheckedContinuation { continuation in
            self.startSignInWithAppleFlow { result in
                continuation.resume(returning: result)
            }
        }
    }
    
    @MainActor
    private func startSignInWithAppleFlow(completion: @escaping (AuthResult) -> Void) {
        guard let topVC = topViewController() else {
            completion(.error("Invalid view hierarchy"))
            return
        }
        
        let nonce = String.randomNonceString()
        currentNonce = nonce
        completionHandler = completion
        
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = nonce.sha256()
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = topVC
        
        executeOnMainThread {
            authorizationController.performRequests()
        }
    }
}

extension SignInAppleHelper: ASAuthorizationControllerDelegate {
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
            let appleIDToken = appleIDCredential.identityToken,
            let idTokenString = String(data: appleIDToken, encoding: .utf8),
            let nonce = currentNonce else {
            complete(.error("Bad server response"))
            return
        }
        let name = appleIDCredential.fullName?.givenName
        let email = appleIDCredential.email
        
        let tokens = SignInWithAppleResult(token: idTokenString, nonce: nonce, name: name, email: email)
        complete(.success(tokens))
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        guard let authError = error as? ASAuthorizationError else {
            complete(.error("Sign in with Apple failed with unknown error: \(error.localizedDescription)"))
            return
        }
        
        let message: String? = switch authError.code {
        case .canceled: nil
        case .unknown: "An unknown error occurred."
        case .invalidResponse: "Invalid response from the authorization request."
        case .notHandled: "Authorization request not handled."
        case .failed: "Authorization request failed."
        default: "Unhandled Apple Sign In error: \(error)."
        }
        
        if let message {
            complete(.error(message))
        } else {
            complete(.cancelled)
        }
    }
    
    private func complete(_ result: AuthResult) {
        completionHandler?(result)
        completionHandler = nil
    }
}

#if os(iOS)
extension UIViewController: ASAuthorizationControllerPresentationContextProviding {
    public func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        view.window!
    }
}

private func topViewController(controller: UIViewController? = nil) -> UIViewController? {
    let controller = controller ?? UIApplication.shared.keyWindow?.rootViewController
    
    if let navigationController = controller as? UINavigationController {
        return topViewController(controller: navigationController.visibleViewController)
    }
    if let tabController = controller as? UITabBarController {
        if let selected = tabController.selectedViewController {
            return topViewController(controller: selected)
        }
    }
    if let presented = controller?.presentedViewController {
        return topViewController(controller: presented)
    }
    return controller
}
#elseif os(macOS)
extension NSViewController: ASAuthorizationControllerPresentationContextProviding {
    public func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        view.window!
    }
}

func topViewController(controller: NSViewController? = nil) -> NSViewController? {
    let controller = controller ?? NSApplication.shared.mainWindow?.contentViewController
    
    // TODO: handle more complex view hierachy
    
    return controller
}
#endif
