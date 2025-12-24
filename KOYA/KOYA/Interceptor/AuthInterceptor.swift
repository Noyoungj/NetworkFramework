//
//  AuthInterceptor.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

public struct AuthInterceptor: RequestInterceptor {
    private let tokenStore: TokenStore

    public init(tokenStore: TokenStore) {
        self.tokenStore = tokenStore
    }

    public func adapt(_ request: URLRequest, target: APITarget) async throws -> URLRequest {
        var req = request
        
        switch target.authRequirement {
        case .none:
            return req
            
        case .bearer:
            if let token = await tokenStore.getAccessToken() {
                req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
            return req
        }
    }
}
