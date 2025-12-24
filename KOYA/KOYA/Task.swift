//
//  Task.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

public enum KOYATask {
    case requestPlain
//    case requestJSONEncodable(Encodable) // Encodable은 Sendable을 보장하지 않음.
    case requestParameters([String: JSONValue], encoding: ParameterEncoding)
    case requestData(Data)  // Data는 Encodable까지 대응하도록
}

public enum ParameterEncoding {
    case urlQuery
    case jsonBody
}
