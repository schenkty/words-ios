import SwiftUI

// shouldn't been used but are...
let topSafeArea = UIApplication.shared.keyWindow?.safeAreaInsets.top ?? 0
let bottomSafeArea = UIApplication.shared.keyWindow?.safeAreaInsets.bottom ?? 0

//@main
//struct WordsApp: App {
//    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
//    
//    @ObservedObject var user: UserProvider
//    @ObservedObject var config: ConfigProviderImpl
//    
//    init() {
//        Fonts.register()
//        Dependencies.setup()
//        
//        _user = .init(initialValue: Dependencies.user)
//        _config = .init(initialValue: Dependencies.config)
//        
//        UISegmentedControl.appearance().selectedSegmentTintColor = .interactive01
//        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.text01], for: .selected)
//        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.text01], for: .normal)
//    }
//    
//    var body: some Scene {
//        WindowGroup {
//            ZStack {
//                if user.isLoggedIn {
//                    MainView()
//                        .onOpenURL { url in
//                            handleURL(url: url)
//                        }
//                } else {
//                    LoginView()
//                }
//                
//                if config.value.updateRequired(for: appVersion) {
//                    OverlayView(action: .init(title: "Update Now", action: openAppStore)) {
//                        VStack(spacing: 16) {
//                            Text("Your app is outdated!")
//                                .orbitText(.title_nav)
//                                .stretchHorizontally()
//                            
//                            Text("We've been busy making Orbit even better. Please go to the AppStore to download the latest version.")
//                                .orbitText()
//                        }
//                    }
//                }
//            }
//        }
//    }
//    
//    private func openAppStore() {
//        if let url = URL(string: appStoreUrl) {
//            UIApplication.shared.open(url)
//        }
//    }
//    
//    private func handleURL(url: URL) {
//        switch url.host {
//        case "login":
//            Task {
//                guard let currentUser = user.currentUser else { return }
//                let rechargeUrl = Dependencies.config.value.rechargeUrl
//                let env = Dependencies.env.rawValue
//                do {
//                    let jwt = try await RechargeJWT.generateToken(
//                        userId: currentUser.id, env: env, secret: Dependencies.config.value.rechargeJWTSecret
//                    )
//                    let urlString = "\(rechargeUrl)/auth/\(jwt)"
//                    executeOnMainThread {
//                        openInSafari(urlString: urlString)
//                    }
//                } catch {
//                    OrbitLogger.auth.error("Failed to generate jwt: \(error)")
//                }
//            }
//        default:
//            break
//        }
//    }
//    
//    func openInSafari(urlString: String) {
//        if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
//            UIApplication.shared.open(url, options: [:], completionHandler: nil)
//        } else {
//            print("Invalid URL.")
//        }
//    }
//}
