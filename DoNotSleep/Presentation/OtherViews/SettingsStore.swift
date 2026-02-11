//
//  SettingsStore.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import Foundation
import Combine

@MainActor
final class SettingsStore: ObservableObject {

    static let shared = SettingsStore()

    @Published var alertDelay: Double {
        didSet { UserDefaults.standard.set(alertDelay, forKey: "alertDelay") }
    }

    @Published var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "soundEnabled") }
    }

    @Published var vibrationEnabled: Bool {
        didSet { UserDefaults.standard.set(vibrationEnabled, forKey: "vibrationEnabled") }
    }

    private init() {
        alertDelay = UserDefaults.standard.double(forKey: "alertDelay")
        soundEnabled = UserDefaults.standard.object(forKey: "soundEnabled") as? Bool ?? true
        vibrationEnabled = UserDefaults.standard.object(forKey: "vibrationEnabled") as? Bool ?? true
        if alertDelay == 0 { alertDelay = 2 }
    }
}
