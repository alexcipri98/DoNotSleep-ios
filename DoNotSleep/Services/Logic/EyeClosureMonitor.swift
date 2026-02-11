//
//  AlertService.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import Foundation

final class EyeClosureMonitor {

    private var closedSince: Date?
    private var hasTriggered = false

    var threshold: TimeInterval = 2.0

    func update(with eyeState: EyeState) -> Bool {
        switch eyeState {
        case .closed:
            if closedSince == nil {
                closedSince = Date()
            }

            if !hasTriggered,
               let since = closedSince,
               Date().timeIntervalSince(since) >= threshold {
                hasTriggered = true
                return true
            }

        case .open:
            reset()

        case .unknown:
            break
        }
        return false
    }

    func reset() {
        closedSince = nil
        hasTriggered = false
    }
}
