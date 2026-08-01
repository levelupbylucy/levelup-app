import Foundation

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
    case missingRootViewController
    case missingFirebaseUser

    var errorDescription: String? {
        switch self {
        case .firebaseUnavailable:
            return "Firebase is not available in this build."
        case .googleUnavailable:
            return "Google sign-in is not available in this build."
        case .missingRootViewController:
            return "Could not find a view controller for Google sign-in."
        case .missingFirebaseUser:
            return "Google sign-in did not return a Firebase user."
        }
    }
}

@MainActor
final class AuthService {
    static let shared = AuthService()

    private init() {}

    func configureFirebaseIfNeeded() {
        #if canImport(FirebaseCore)
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        #endif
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

    func signOut() throws {
        #if canImport(GoogleSignIn)
        GIDSignIn.sharedInstance.signOut()
        #endif

        #if canImport(FirebaseAuth)
        try Auth.auth().signOut()
        #endif
    }

    #if canImport(FirebaseAuth)
    private func session(from user: User) -> AuthSession {
        AuthSession(
            userId: user.uid,
            provider: .google,
            email: user.email ?? "",
            displayName: user.displayName ?? "",
            photoUrl: user.photoURL?.absoluteString ?? "",
            lastSyncedAt: nil
        )
    }
    #endif
}

#if canImport(UIKit)
private extension UIApplication {
    var levelUpTopViewController: UIViewController? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController?
            .levelUpTopPresentedController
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
