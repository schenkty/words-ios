import Foundation
import FirebaseAuth

enum AuthError: LocalizedError {
    case safeGuardUserData,
         noCurrentUser
}

final class UserProvider: NSObject, ObservableObject {
    @Published private(set) var currentUser: User? {
        didSet {
            localStore.currentUser = currentUser
        }
    }
    @Published private(set) var isAuthenticating = false
    @Published private(set) var authenticated = false
    private let auth: Auth
    private let fireStore: FireStore
    private let imageStore: ImageStore
    private let config: ConfigProvider
    private let localStore: LocalStore
    private let logger = WordsLogger.auth
    private let helper = SignInAppleHelper()
    private let retry = RetryHandler(logger: .auth, shouldRetry: { ($0 as? AuthError) != .safeGuardUserData })
    private var authListener: AuthStateDidChangeListenerHandle?
    
    init(fireStore: FireStore, config: ConfigProvider, imageStore: ImageStore, localStore: LocalStore) {
        self.fireStore = fireStore
        self.imageStore = imageStore
        self.config = config
        self.localStore = localStore
        // enforce re-login is config isn't yet cached (this breaks several tests!)
        if localStore.config != nil {
            self.currentUser = localStore.currentUser
            authenticated = true
        }
        self.auth = Auth.auth()
        super.init()
    }
    
    var isLoggedIn: Bool {
        currentUser != nil && authenticated
    }
    
    func start() {
        if !authenticated {
            executeOnMainThread { self.isAuthenticating = true }
        }
        
        guard let authUser = Auth.auth().currentUser else {
            self.logout()
            return
        }
        
        authUser.getIDTokenForcingRefresh(true) { token, error in
            if let error = error as NSError? {
                if error.code == AuthErrorCode.userDisabled.rawValue {
                    self.logger.info("User \(authUser.uid) is banned")
                    self.logout()
                } else {
                    self.logger.error("Couldn't refresh: \(error)")
                }
                return
            }
            
            Task { @MainActor in
                do {
                    try await self.completeAuthentication()
                    self.subscribeToUserUpdates(id: authUser.uid)
                } catch {
                    self.logger.error("Couldn't complete authentication: \(error)")
                }
                self.isAuthenticating = false
            }
        }
    }
    
    func logout() {
        do {
            try Auth.auth().signOut()
        } catch {
            WordsLogger.auth.error("Logout error: \(error)")
        }
        // TODO: reset new fields
        isAuthenticating = false
        config.reset()
        fireStore.removeAllListeners()
        executeOnMainThread {
            self.currentUser = nil
            self.authenticated = false
        }
    }
    
    func signInApple() async throws {
        guard !isAuthenticating else { return }
        executeOnMainThread { self.isAuthenticating = true }
        defer { executeOnMainThread { self.isAuthenticating = false } }

        switch await helper.startSignInWithAppleFlow() {
        case .cancelled:
            break
        case .success(let result):
            let credential = OAuthProvider.credential(
                providerID: AuthProviderID.apple,
                idToken: result.token,
                rawNonce: result.nonce,
                accessToken: nil // Optional, include if available
            )

            let orbitUser = try await signIn(credential: credential, email: result.email)
            try await completeAuthentication()
            executeOnMainThread { self.currentUser = orbitUser }
            self.subscribeToUserUpdates(id: orbitUser.id)
        case .error(let error):
            throw NSError(domain: "Apple signup error", code: 0, userInfo: [NSLocalizedDescriptionKey: error])
        }
    }
    
    // MARK: Helper
    
    private func completeAuthentication() async throws {
        config.setup()
        if !config.isInitialized {
            try await until { config.isInitialized }
        }
        executeOnMainThread { self.authenticated = true }
    }
    
    private func signIn(credential: AuthCredential, email: String?) async throws -> User {
        let authDataResult = try await Auth.auth().signIn(with: credential)
        let authUser = authDataResult.user
        let wordsUser = User.new(id: authUser.uid, email: email, name: "new user", username: "user1")
        return try await createUserIfNeeded(user: wordsUser)
    }
    
    private func createUserIfNeeded(user: User) async throws -> User {
        if let existingUser = try? await fireStore.userData(for: user.id) {
            AnalyticsProvider.track(event: .user_login)
            
            return existingUser
        } else {
            // make sure we don't overwrite user data when creating a new account due to no player data found or decoding issues
            guard try await fireStore.userDataExists(for: user.id) == false else {
                WordsLogger.auth.error("User data safe guard! \(user.id)")
                throw AuthError.safeGuardUserData
            }
            let result = try await fireStore.create(newUser: user)
            AnalyticsProvider.track(event: .user_created)
            return result
        }
    }
    
    func subscribeToUserUpdates(id: String) {
        fireStore.subscribeToUser(with: id) { updatedUser in
            executeOnMainThread {
                self.currentUser = updatedUser
                
                // we show the user he was banned, rather than logging him/her out without any feedback
//                if updatedUser.banned {
//                    OrbitLogger.auth.info("User \(updatedUser.id) is banned")
//                    self.logout()
//                }
            }
        }
    }
}
