//
//  TokenStore.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

public struct AuthToken: Sendable {
    public let accessToken: String
    public let refreshToken: String
}

public actor TokenStore {
    private var token: AuthToken?

    public init(initial: AuthToken? = nil) {
        self.token = initial
    }

    public func getAccessToken() -> String? { token?.accessToken }
    public func getRefreshToken() -> String? { token?.refreshToken }

    public func setToken(_ new: AuthToken?) { token = new }
}
