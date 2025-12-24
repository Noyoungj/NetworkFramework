//
//  AuthRefresher.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

public protocol AuthRefreshing: Sendable {
    func refresh(using refreshToken: String) async throws -> AuthToken
}

public actor AuthRefresher {
    private var inFlight: _Concurrency.Task<AuthToken, Error>?

    private let tokenStore: TokenStore
    private let refresher: AuthRefreshing

    public init(tokenStore: TokenStore, refresher: AuthRefreshing) {
        self.tokenStore = tokenStore
        self.refresher = refresher
    }

    public func refreshIfNeeded() async throws -> AuthToken {
        if let task = inFlight {
            return try await task.value
        }

        guard let refreshToken = await tokenStore.getRefreshToken() else {
            throw NetworkError.statusCode(401, Data()) // 혹은 별도 AuthError
        }

        let task = _Concurrency.Task<AuthToken, Error> {
            let newToken = try await refresher.refresh(using: refreshToken)
            await tokenStore.setToken(newToken)
            return newToken
        }
        inFlight = task

        do {
            let token = try await task.value
            inFlight = nil
            return token
        } catch {
            inFlight = nil
            // refresh 실패 시 토큰 제거(선택)
            await tokenStore.setToken(nil)
            throw error
        }
    }
}
