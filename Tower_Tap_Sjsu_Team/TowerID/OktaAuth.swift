//
//  OktaAuth.swift
//  TowerID
//
//  Real sign-in with Okta, written directly on Apple's
//  ASWebAuthenticationSession (no Okta package needed).
//
//  Flow (OAuth 2.0 Authorization Code + PKCE, what Okta recommends
//  for mobile apps):
//    1. Open Okta's sign-in page in Apple's secure sign-in sheet
//    2. Okta sends back a one-time code to com.okta.integrator-7179103:/callback
//    3. The app swaps the code for tokens
//    4. Tokens are saved in the Keychain; the name comes from /userinfo
//
//  Settings are read from Okta.plist (issuer, clientId, redirectUri, scopes).
//

import Foundation
import AuthenticationServices
import CryptoKit
import Security
import UIKit

/// What we read from Okta after sign-in.
struct OktaProfile: Sendable {
    var firstName: String?
    var lastName: String?
    var sjsuID: String?     // optional custom claim "sjsuId"
    var role: String?       // optional custom claim "sjsuRole"
}

enum OktaAuthError: LocalizedError {
    case notConfigured
    case cancelled
    case okta(String)
    case badResponse

    var errorDescription: String? {
        switch self {
        case .notConfigured: "Okta isn't set up. Check that Okta.plist is in the app target."
        case .cancelled:     "Sign-in cancelled"
        case .okta(let msg): msg
        case .badResponse:   "Okta sent an unexpected response. Please try again."
        }
    }
}

@MainActor
enum OktaAuth {

    // MARK: - Public

    /// "Sign in with SJSU" → Okta page → back to the app.
    static func signIn() async throws -> OktaProfile {
        let config = try Config.load()

        // PKCE: a secret only this app knows, so a stolen code is useless.
        let verifier = randomString()
        let challenge = base64url(Data(SHA256.hash(data: Data(verifier.utf8))))
        let state = randomString()

        var parts = URLComponents(url: config.endpoint("authorize"), resolvingAgainstBaseURL: false)!
        parts.queryItems = [
            .init(name: "client_id", value: config.clientId),
            .init(name: "response_type", value: "code"),
            .init(name: "scope", value: config.scopes),
            .init(name: "redirect_uri", value: config.redirectUri),
            .init(name: "state", value: state),
            .init(name: "code_challenge", value: challenge),
            .init(name: "code_challenge_method", value: "S256"),
        ]

        // 1–2. Show Okta's page and wait for the callback.
        let callback = try await openBrowser(url: parts.url!, scheme: config.callbackScheme)

        let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems ?? []
        func value(_ name: String) -> String? { items.first { $0.name == name }?.value }

        if let error = value("error") {
            throw OktaAuthError.okta(value("error_description") ?? error)
        }
        guard value("state") == state, let code = value("code") else {
            throw OktaAuthError.badResponse
        }

        // 3. Swap the code for tokens.
        let tokens = try await requestTokens(config, form: [
            "grant_type": "authorization_code",
            "client_id": config.clientId,
            "redirect_uri": config.redirectUri,
            "code": code,
            "code_verifier": verifier,
        ])
        Keychain.save(tokens)

        // 4. Read the student's name.
        return try await userInfo(config, accessToken: tokens.accessToken)
    }

    /// Restores the last session when the app opens again.
    static func restore() async -> OktaProfile? {
        guard let config = try? Config.load(), var tokens = Keychain.load() else { return nil }
        do {
            if tokens.expiresAt < .now.addingTimeInterval(60) {
                tokens = try await refresh(config, tokens)
            }
            return try await userInfo(config, accessToken: tokens.accessToken)
        } catch {
            Keychain.delete()
            return nil
        }
    }

    /// Asks Okta if this user is still allowed in.
    /// If an admin deactivated the user, Okta refuses the refresh,
    /// and the app signs them out. This is the "revoke" demo.
    static func isStillValid() async -> Bool {
        guard let config = try? Config.load(), let tokens = Keychain.load() else { return false }
        do {
            _ = try await refresh(config, tokens)
            return true
        } catch {
            Keychain.delete()
            return false
        }
    }

    static func signOut() async {
        if let config = try? Config.load(), let tokens = Keychain.load() {
            // Tell Okta to cancel the refresh token so it can't be reused.
            var request = URLRequest(url: config.endpoint("revoke"))
            request.httpMethod = "POST"
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.httpBody = formBody([
                "client_id": config.clientId,
                "token": tokens.refreshToken ?? tokens.accessToken,
                "token_type_hint": tokens.refreshToken == nil ? "access_token" : "refresh_token",
            ])
            _ = try? await URLSession.shared.data(for: request)
        }
        Keychain.delete()
    }

    // MARK: - Okta calls

    private static func refresh(_ config: Config, _ tokens: Tokens) async throws -> Tokens {
        guard let refreshToken = tokens.refreshToken else { throw OktaAuthError.badResponse }
        var new = try await requestTokens(config, form: [
            "grant_type": "refresh_token",
            "client_id": config.clientId,
            "refresh_token": refreshToken,
            "scope": config.scopes,
        ])
        if new.refreshToken == nil { new.refreshToken = refreshToken }
        Keychain.save(new)
        return new
    }

    private static func requestTokens(_ config: Config, form: [String: String]) async throws -> Tokens {
        var request = URLRequest(url: config.endpoint("token"))
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = formBody(form)

        let (data, response) = try await URLSession.shared.data(for: request)
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]

        guard (response as? HTTPURLResponse)?.statusCode == 200,
              let access = json["access_token"] as? String else {
            let message = json["error_description"] as? String ?? json["error"] as? String
            throw message.map { OktaAuthError.okta($0) } ?? OktaAuthError.badResponse
        }
        let expiresIn = json["expires_in"] as? Double ?? 3600
        return Tokens(accessToken: access,
                      refreshToken: json["refresh_token"] as? String,
                      expiresAt: .now.addingTimeInterval(expiresIn))
    }

    private static func userInfo(_ config: Config, accessToken: String) async throws -> OktaProfile {
        var request = URLRequest(url: config.endpoint("userinfo"))
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw OktaAuthError.badResponse
        }
        // The SJSU ID is the Okta username (e.g. "012345678"), which Okta sends
        // as "preferred_username". A custom "sjsuId" claim wins if you add one.
        let username = json["preferred_username"] as? String
        let idFromUsername = username.flatMap { $0.allSatisfy(\.isNumber) ? $0 : nil }
        return OktaProfile(firstName: json["given_name"] as? String,
                           lastName: json["family_name"] as? String,
                           sjsuID: (json["sjsuId"] as? String) ?? idFromUsername,
                           role: json["sjsuRole"] as? String)
    }

    // MARK: - Apple's sign-in sheet

    private static var session: ASWebAuthenticationSession?   // kept alive while open
    private static let presenter = AuthPresenter()

    private static func openBrowser(url: URL, scheme: String) async throws -> URL {
        try await withCheckedThrowingContinuation { continuation in
            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: scheme) { callback, error in
                if let callback {
                    continuation.resume(returning: callback)
                } else if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
                    continuation.resume(throwing: OktaAuthError.cancelled)
                } else {
                    continuation.resume(throwing: error ?? OktaAuthError.badResponse)
                }
            }
            // Fresh login every time, so you can switch test students.
            session.prefersEphemeralWebBrowserSession = true
            session.presentationContextProvider = presenter
            self.session = session
            if !session.start() {
                continuation.resume(throwing: OktaAuthError.badResponse)
            }
        }
    }

    // MARK: - Helpers

    private static func randomString() -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return base64url(Data(bytes))
    }

    private static func base64url(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private static func formBody(_ form: [String: String]) -> Data {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return form.map { key, value in
            "\(key)=\(value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value)"
        }
        .joined(separator: "&")
        .data(using: .utf8)!
    }
}

// MARK: - Okta.plist

private struct Config {
    let issuer: String
    let clientId: String
    let redirectUri: String
    let scopes: String

    var callbackScheme: String { URL(string: redirectUri)?.scheme ?? "" }

    func endpoint(_ name: String) -> URL {
        URL(string: "\(issuer)/v1/\(name)")!
    }

    static func load() throws -> Config {
        guard let url = Bundle.main.url(forResource: "Okta", withExtension: "plist"),
              let dict = NSDictionary(contentsOf: url) as? [String: Any],
              let issuer = dict["issuer"] as? String,
              let clientId = dict["clientId"] as? String,
              let redirectUri = dict["redirectUri"] as? String
        else { throw OktaAuthError.notConfigured }

        return Config(issuer: issuer.hasSuffix("/") ? String(issuer.dropLast()) : issuer,
                      clientId: clientId,
                      redirectUri: redirectUri,
                      scopes: dict["scopes"] as? String ?? "openid profile offline_access")
    }
}

// MARK: - Tokens in the Keychain

private struct Tokens: Codable {
    var accessToken: String
    var refreshToken: String?
    var expiresAt: Date
}

private enum Keychain {
    private static let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "edu.sjsu.towerid",
        kSecAttrAccount as String: "okta-tokens",
    ]

    static func save(_ tokens: Tokens) {
        guard let data = try? JSONEncoder().encode(tokens) else { return }
        SecItemDelete(query as CFDictionary)
        var item = query
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }

    static func load() -> Tokens? {
        var search = query
        search[kSecReturnData as String] = true
        search[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(search as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(Tokens.self, from: data)
    }

    static func delete() {
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Tells iOS which window shows the sign-in sheet

@MainActor
private final class AuthPresenter: NSObject, @preconcurrency ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.flatMap(\.windows).first { $0.isKeyWindow }
            ?? scenes.first.map { UIWindow(windowScene: $0) }
            ?? UIWindow()
    }
}
