//
//  RetryDecision.swift
//  KOYA
//
//  Created by 노영재(Youngjae No)_인턴 on 12/22/25.
//

import Foundation

public enum RetryDecision {
    case retry(after: TimeInterval)
    case doNotRetry
}
