import Foundation
import AuthenticationServices
import CryptoKit

@Observable
class SignInWithAppleService: NSObject {
    static let shared = SignInWithAppleService()
    
    var isSignedIn: Bool = false
    var userIdentifier: String?
    var userEmail: String?
    var userName: String?
    
    private override init() {
        super.init()
        checkSignInStatus()
    }
    
    func checkSignInStatus() {
        // Check if user is already signed in using Keychain
        if let userID = KeychainService.getUserIdentifier() {
            self.userIdentifier = userID
            self.isSignedIn = true
            self.userEmail = KeychainService.getUserEmail()
            self.userName = KeychainService.getUserName()
        }
    }
    
    func signIn() {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    func signOut() {
        _ = KeychainService.deleteUserIdentifier()
        _ = KeychainService.deleteUserEmail()
        _ = KeychainService.deleteUserName()
        
        self.isSignedIn = false
        self.userIdentifier = nil
        self.userEmail = nil
        self.userName = nil
    }
}

extension SignInWithAppleService: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userID = appleIDCredential.user
            let email = appleIDCredential.email
            let fullName = appleIDCredential.fullName
            
            // Save to Keychain
            _ = KeychainService.saveUserIdentifier(userID)
            if let email = email {
                _ = KeychainService.saveUserEmail(email)
            }
            if let givenName = fullName?.givenName, let familyName = fullName?.familyName {
                let name = "\(givenName) \(familyName)"
                _ = KeychainService.saveUserName(name)
            }
            
            // Update state
            self.userIdentifier = userID
            self.isSignedIn = true
            if let email = email {
                self.userEmail = email
            }
            if let givenName = fullName?.givenName, let familyName = fullName?.familyName {
                self.userName = "\(givenName) \(familyName)"
            }
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Sign in with Apple failed: \(error.localizedDescription)")
    }
}

extension SignInWithAppleService: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            fatalError("No window available")
        }
        return window
    }
}
