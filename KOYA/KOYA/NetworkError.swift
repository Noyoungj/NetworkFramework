//
//  NetworkError.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

/// Network에서 발생 가능한 에러 모음
public enum NetworkError: Error {
    case invalidResponse
    case statusCode(Int, Data)
    case decoding(Error)
    case transport(Error)
    case cancelled
}
