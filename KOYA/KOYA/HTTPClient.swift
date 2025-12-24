//
//  HTTPClient.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

/// HTTP Transfer 담당.
/// URLRequest -> 네트워크 수행 -> HTTPResponse 변환
public final class HTTPClient {
    private let session: URLSession

    public init(session: URLSession = .shared) { self.session = session }

    public func send(_ request: URLRequest) async throws -> HTTPResponse {
        do {
            // 테스크 취소 요청 여부 확인
            try _Concurrency.Task.checkCancellation()
            let (data, resp) = try await session.data(for: request)
            guard let http = resp as? HTTPURLResponse else { throw NetworkError.invalidResponse }
            return HTTPResponse(data: data, http: http)
        } catch is CancellationError {  // 요청으로 취소된 경우
            throw NetworkError.cancelled
        } catch {                       // DNS 실패. 타임아웃. 네트워크 끊김. TLS 에러 등.
            throw NetworkError.transport(error)
        }
    }
}


