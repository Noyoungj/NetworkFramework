//
//  HTTPResponse.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

// 응답 최소값 Response. 401, 204 등 어떤 상태인지 판단되지 않은 상태.
public struct HTTPResponse {
    public let data: Data
    public let http: HTTPURLResponse
}
