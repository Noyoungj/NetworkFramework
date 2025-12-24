//
//  RequestBuilder.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

/// URL Request 조립
public struct RequestBuilder {
    public init() {}

    public func build(_ target: APITarget) throws -> URLRequest {
        var url = target.baseURL.appendingPathComponent(target.path)
        var request = URLRequest(url: url, timeoutInterval: target.timeout)
        request.httpMethod = target.method.rawValue
        target.headers.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }

        switch target.task {
        case .requestPlain:
            return request

        case .requestData(let data):
            request.httpBody = data
            return request

        case .requestParameters(let params, let encoding):
            switch encoding {
            case .urlQuery:
                guard var comps = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
                    throw URLError(.badURL)
                }
                comps.queryItems = (comps.queryItems ?? []) + params.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
                guard let finalURL = comps.url else { throw URLError(.badURL) }
                request.url = finalURL
                return request

            case .jsonBody:
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                let foundationParams = params.mapValues { $0.toFoundationObject() }
                request.httpBody = try JSONSerialization.data(withJSONObject: foundationParams, options: [])
                return request
            }
        }
    }
}
