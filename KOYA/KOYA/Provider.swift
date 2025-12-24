//
//  Provider.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

/// 해당 라이브러리 최상위 지닙점.
/// 요청을 어떻게 만들고 / 보내고 / 해석할지
public final class Provider {
    private let builder: RequestBuilder             // APITarget -> URLRequest
    private let client: HTTPClient                  // URLReqeust -> 네트워크 실행 -> HTTPResponse 반환
    private let decoder: JSONDecoder                // Response 디코딩
    private let interceptors: [RequestInterceptor]  // Token Interceptor
    private let retryPolicies: [RetryPolicy]        // Retry 정책

    public init(
        builder: RequestBuilder = .init(),
        client: HTTPClient = .init(),
        decoder: JSONDecoder = .init(),
        interceptors: [RequestInterceptor] = [],
        retryPolicies: [RetryPolicy] = []
    ) {
        self.builder = builder
        self.client = client
        self.decoder = decoder
        self.interceptors = interceptors
        self.retryPolicies = retryPolicies
    }

    /// Response Data 그대로 Return
    public func request(_ target: APITarget) async throws -> Data {
        let resp = try await execute(target, attempt: 0)
        return resp.data
    }

    /// 원하는 형태로 Decoding 후 Return
    public func requestDecodable<T: Decodable>(_ target: APITarget, as type: T.Type = T.self) async throws -> T {
        let data = try await request(target)
        do { return try decoder.decode(T.self, from: data) }
        catch { throw NetworkError.decoding(error) }
    }

    private func execute(_ target: APITarget, attempt: Int) async throws -> HTTPResponse {
        var request = try builder.build(target)

        // Token Interceptor가 있을 경우, Adapt 실행
        for interceptor in interceptors {
            request = try await interceptor.adapt(request, target: target)
        }

        let result: Result<HTTPResponse, Error>
        do {
            let response = try await client.send(request)
            // 여기서는 우선 "응답은 성공으로 보고" statusCode는 아래에서 처리
            result = .success(response)
        } catch {
            result = .failure(error)
        }

        // 1) transport error면 retry 판단 후 처리
        if case .failure(let error) = result {
            if let decision = await retryDecision(target: target, request: request, result: result, attempt: attempt),
               case .retry(let delay) = decision {
                if delay > 0 { try await _Concurrency.Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
                return try await execute(target, attempt: attempt + 1)
            }
            throw error
        }

        // 2) status code 처리
        let response = try result.get()
        if (200..<300).contains(response.http.statusCode) {
            return response
        }

        // 3) 401, 429(200 대 Code가 아닐 경우)등에도 재시도가 가능하다면 retry 판단
        if let decision = await retryDecision(target: target, request: request, result: result, attempt: attempt),
           case .retry(let delay) = decision {
            if delay > 0 { try await _Concurrency.Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
            return try await execute(target, attempt: attempt + 1)
        }

        throw NetworkError.statusCode(response.http.statusCode, response.data)
    }

    private func retryDecision(
        target: APITarget,
        request: URLRequest,
        result: Result<HTTPResponse, Error>,
        attempt: Int
    ) async -> RetryDecision? {
        for policy in retryPolicies {
            let d = await policy.shouldRetry(target: target, request: request, result: result, attempt: attempt)
            // 하나라도 retry면 retry 우선(정책에 따라 다르게 합성 가능)
            if case .retry = d { return d }
        }
        return .doNotRetry
    }
}

