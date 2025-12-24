//
//  APITarget.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

// EndPoint 관리 프로토콜.
public protocol APITarget: Sendable {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var task: KOYATask { get }
    var timeout: TimeInterval { get }
    var sampleData: Data { get }   // 테스트용. 네트워크 없이 Response 값 호출 가능.
    
    var authRequirement: AuthRequirement { get }    // Token 확인 전용 API
}

// 기본값 설정
public extension APITarget {
    var timeout: TimeInterval { 10 }
    var authRequirement: AuthRequirement { .none }
    var sampeData: Data { Data() }
}
