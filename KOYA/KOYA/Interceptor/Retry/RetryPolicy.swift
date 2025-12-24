//
//  RetryPolicy.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

public protocol RetryPolicy: Sendable {
    func shouldRetry(
        target: APITarget,
        request: URLRequest,
        result: Result<HTTPResponse, Error>,
        attempt: Int
    ) async -> RetryDecision
}
