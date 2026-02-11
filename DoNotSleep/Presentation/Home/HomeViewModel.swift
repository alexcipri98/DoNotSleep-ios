//
//  HomeViewModel.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import Foundation
import Combine
import CoreMedia
import UIKit

@MainActor
final class HomeViewModel: ObservableObject {

    @Published var isMonitoring = false
    @Published var eyeState: EyeState = .unknown
    @Published var protectionState: ProtectionState = .inactive

    let cameraManager = CameraManager()
    let settings = SettingsStore.shared

    private var cancellables = Set<AnyCancellable>()

    init() {
        cameraManager.onEyeState = { [weak self] state in
            guard let self else { return }
            Task { @MainActor in
                self.eyeState = state
            }
        }

        settings.$alertDelay
            .removeDuplicates()
            .debounce(for: .milliseconds(200), scheduler: RunLoop.main)
            .sink { [weak self] newDelay in
                self?.cameraManager.updateAlertDelay(newDelay)
            }
            .store(in: &cancellables)

        settings.$soundEnabled
            .removeDuplicates()
            .sink { [weak self] enabled in
                self?.cameraManager.updateSoundEnabled(enabled)
            }
            .store(in: &cancellables)

        settings.$vibrationEnabled
            .removeDuplicates()
            .sink { [weak self] enabled in
                self?.cameraManager.updateVibrationEnabled(enabled)
            }
            .store(in: &cancellables)
    }

    func toggleProtection() {
        isMonitoring.toggle()
        protectionState = isMonitoring ? .active : .inactive

        if isMonitoring {
            UIApplication.shared.isIdleTimerDisabled = true
            cameraManager.start()
        } else {
            UIApplication.shared.isIdleTimerDisabled = false
            cameraManager.stop()
        }
    }
}
