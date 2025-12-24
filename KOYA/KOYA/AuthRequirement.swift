//
//  AuthRequirement.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

/// Token Type. 필요 시 추가 가능
public enum AuthRequirement: Sendable {
    case none
    case bearer
}
