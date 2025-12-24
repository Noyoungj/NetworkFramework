//
//  AuthRetryPolicy.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

public struct AuthRetryPolicy: RetryPolicy {
    private let authRefresher: AuthRefresher

    public init(authRefresher: AuthRefresher) {
        self.authRefresher = authRefresher
    }

    public func shouldRetry(
        target: APITarget,
        request: URLRequest,
        result: Result<HTTPResponse, Error>,
        attempt: Int
    ) async -> RetryDecision {

        // 1) 네트워크 끊김은 즉시 실패
        if case .failure(let err) = result,
           let urlErr = err.asURLError,
           urlErr.code == .notConnectedToInternet {
            return .doNotRetry
        }

        // 2) 401이면 refresh 후 1회 재시도
        guard attempt == 0 else { return .doNotRetry }

        if case .success(let resp) = result, resp.http.statusCode == 401, target.authRequirement == .bearer {
            do {
                _ = try await authRefresher.refreshIfNeeded()
                return .retry(after: 0)
            } catch {
                return .doNotRetry
            }
        }

        return .doNotRetry
    }
}

private extension Error {
    var asURLError: URLError? {
        if let e = self as? URLError { return e }
        if let e = (self as? NetworkError),
           case .transport(let underlying) = e,
           let url = underlying as? URLError {
            return url
        }
        return nil
    }
}
