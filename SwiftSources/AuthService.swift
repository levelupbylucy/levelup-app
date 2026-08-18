import Foundation

#if canImport(AuthenticationServices)
import AuthenticationServices
#endif

#if canImport(CryptoKit)
import CryptoKit
#endif

#if canImport(Security)
import Security
#endif

#if canImport(UIKit)
import UIKit
#endif

#if canImport(FirebaseCore)
import FirebaseCore
#endif

#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

enum AuthServiceError: Error, LocalizedError {
    case firebaseUnavailable
    case googleUnavailable
    case appleUnavailable
    case missingRootViewController
    case missingFirebaseUser
    case noCurrentUser
    case missingAppleIdentityToken

    var errorDescription: String? {
        switch self {
        case .firebaseUnavailable:
            return "Firebase is not available in this build."
        case .googleUnavailable:
            return "Google sign-in is not available in this build."
        case .appleUnavailable:
            return "Sign in with Apple is not available in this build."
        case .missingRootViewController:
            return "Could not find a view controller for Google sign-in."
        case .missingFirebaseUser:
            return "Google sign-in did not return a Firebase user."
        case .noCurrentUser:
            return "No signed-in user was found."
        case .missingAppleIdentityToken:
            return "Apple sign-in did not return an identity token."
        }
    }
}

@MainActor
final class AuthService {
    static let shared = AuthService()
    #if canImport(AuthenticationServices) && canImport(FirebaseAuth) && canImport(CryptoKit) && canImport(UIKit)
    private var appleSignInCoordinator: AppleSignInCoordinator?
    #endif

    private init() {}

    func configureFirebaseIfNeeded() {
        LevelUpFirebaseBootstrap.configureIfNeeded()
    }

    func currentSession() -> AuthSession? {
        #if canImport(FirebaseAuth)
        guard let user = Auth.auth().currentUser else { return nil }
        return session(from: user)
        #else
        return nil
        #endif
    }

    func signInWithGoogle() async throws -> AuthSession {
        #if canImport(FirebaseCore) && canImport(FirebaseAuth) && canImport(GoogleSignIn) && canImport(UIKit)
        configureFirebaseIfNeeded()

        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw AuthServiceError.firebaseUnavailable
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        guard let presenting = UIApplication.shared.levelUpTopViewController else {
            throw AuthServiceError.missingRootViewController
        }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenting)
        guard let idToken = result.user.idToken?.tokenString else {
            throw AuthServiceError.googleUnavailable
        }

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
        let authResult = try await Auth.auth().signIn(with: credential)
        return session(from: authResult.user)
        #else
        throw AuthServiceError.googleUnavailable
        #endif
    }

    func signInWithApple() async throws -> AuthSession {
        #if canImport(AuthenticationServices) && canImport(FirebaseCore) && canImport(FirebaseAuth) && canImport(CryptoKit) && canImport(UIKit)
        configureFirebaseIfNeeded()

        let nonce = randomNonceString()
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)

        return try await withCheckedThrowingContinuation { continuation in
            let controller = ASAuthorizationController(authorizationRequests: [request])
            let coordinator = AppleSignInCoordinator(nonce: nonce) { [weak self] result in
                self?.appleSignInCoordinator = nil
                continuation.resume(with: result)
            }
            appleSignInCoordinator = coordinator
            controller.delegate = coordinator
            controller.presentationContextProvider = coordinator
            controller.performRequests()
        }
        #else
        throw AuthServiceError.appleUnavailable
        #endif
    }

    func signOut() throws {
        #if canImport(GoogleSignIn)
        GIDSignIn.sharedInstance.signOut()
        #endif

        #if canImport(FirebaseAuth)
        try Auth.auth().signOut()
        #endif
    }

    func deleteCurrentAccount() async throws {
        #if canImport(FirebaseAuth)
        guard let user = Auth.auth().currentUser else {
            throw AuthServiceError.noCurrentUser
        }
        try await user.delete()

        #if canImport(GoogleSignIn)
        GIDSignIn.sharedInstance.signOut()
        #endif
        #else
        throw AuthServiceError.firebaseUnavailable
        #endif
    }

    #if canImport(FirebaseAuth)
    private func session(from user: User) -> AuthSession {
        let providerIds = Set(user.providerData.map(\.providerID))
        let provider: AuthProvider = providerIds.contains("apple.com") ? .apple : .google
        let providerUserId = user.providerData.first { providerData in
            provider == .apple
                ? providerData.providerID == "apple.com"
                : providerData.providerID == "google.com"
        }?.uid
        return AuthSession(
            userId: user.uid,
            provider: provider,
            email: user.email ?? "",
            displayName: firstName(from: user.displayName ?? ""),
            photoUrl: user.photoURL?.absoluteString ?? "",
            lastSyncedAt: nil,
            providerUserId: providerUserId
        )
    }
    #endif

    private func firstName(from displayName: String) -> String {
        displayName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: { $0.isWhitespace })
            .first
            .map(String.init) ?? ""
    }
}

#if canImport(AuthenticationServices) && canImport(FirebaseAuth) && canImport(CryptoKit) && canImport(UIKit)
private final class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private let nonce: String
    private let completion: (Result<AuthSession, Error>) -> Void

    init(nonce: String, completion: @escaping (Result<AuthSession, Error>) -> Void) {
        self.nonce = nonce
        self.completion = completion
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let appleCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let tokenData = appleCredential.identityToken,
              let tokenString = String(data: tokenData, encoding: .utf8) else {
            completion(.failure(AuthServiceError.missingAppleIdentityToken))
            return
        }

        let credential = OAuthProvider.appleCredential(
            withIDToken: tokenString,
            rawNonce: nonce,
            fullName: appleCredential.fullName
        )

        Task { @MainActor in
            do {
                let authResult = try await Auth.auth().signIn(with: credential)
                let user = authResult.user
                let appleDisplayName = appleCredential.fullName.flatMap { components -> String? in
                    let name = components.givenName ?? PersonNameComponentsFormatter().string(from: components)
                    return name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : name
                }
                if (user.displayName ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   let appleDisplayName {
                    let changeRequest = user.createProfileChangeRequest()
                    changeRequest.displayName = appleDisplayName
                    try? await changeRequest.commitChanges()
                }
                let resolvedDisplayName = (user.displayName ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? appleDisplayName ?? ""
                    : user.displayName ?? ""

                completion(.success(AuthSession(
                    userId: user.uid,
                    provider: .apple,
                    email: user.email ?? "",
                    displayName: resolvedDisplayName
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .split(whereSeparator: { $0.isWhitespace })
                        .first
                        .map(String.init) ?? "",
                    photoUrl: user.photoURL?.absoluteString ?? "",
                    lastSyncedAt: nil,
                    providerUserId: appleCredential.user
                )))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        completion(.failure(error))
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.levelUpKeyWindow ?? ASPresentationAnchor()
    }
}

private func sha256(_ input: String) -> String {
    let inputData = Data(input.utf8)
    let hashedData = SHA256.hash(data: inputData)
    return hashedData.map { String(format: "%02x", $0) }.joined()
}

private func randomNonceString(length: Int = 32) -> String {
    precondition(length > 0)
    let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
    var result = ""
    var remainingLength = length

    while remainingLength > 0 {
        var randoms = [UInt8](repeating: 0, count: 16)
        let status = SecRandomCopyBytes(kSecRandomDefault, randoms.count, &randoms)
        if status != errSecSuccess {
            fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(status)")
        }

        randoms.forEach { random in
            if remainingLength == 0 { return }
            if random < charset.count {
                result.append(charset[Int(random)])
                remainingLength -= 1
            }
        }
    }

    return result
}
#endif

#if canImport(UIKit)
private extension UIApplication {
    var levelUpTopViewController: UIViewController? {
        levelUpKeyWindow?
            .rootViewController?
            .levelUpTopPresentedController
    }

    var levelUpKeyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }
}

private extension UIViewController {
    var levelUpTopPresentedController: UIViewController {
        if let presentedViewController {
            return presentedViewController.levelUpTopPresentedController
        }
        if let navigation = self as? UINavigationController {
            return navigation.visibleViewController?.levelUpTopPresentedController ?? navigation
        }
        if let tab = self as? UITabBarController {
            return tab.selectedViewController?.levelUpTopPresentedController ?? tab
        }
        return self
    }
}
#endif
