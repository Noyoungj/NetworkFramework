//
//  RequestInterceptor.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

public protocol RequestInterceptor: Sendable {
    func adapt(_ request: URLRequest, target: APITarget) async throws -> URLRequest
}
