//
//  JSONValue.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

/// Sendable Type 보장을 위한 JSON Value들 정의.
/// Any의 경우, Sendable 보장 타입이 아니기 때문에 필요.
public enum JSONValue: Sendable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case object([String: JSONValue])
    case array([JSONValue])
    case null
}

public extension JSONValue {
    func toFoundationObject() -> Any {
        switch self {
        case .string(let v):
            return v
        case .number(let v):
            return v
        case .bool(let v):
            return v
        case .null:
            return NSNull()
        case .array(let arr):
            return arr.map { $0.toFoundationObject() }
        case .object(let dict):
            return dict.mapValues { $0.toFoundationObject() }
        }
    }
}
