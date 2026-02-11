//
//  AlertService.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import Foundation
import AVFoundation
import AudioToolbox

final class AlertService {

    private var player: AVAudioPlayer?

    var soundEnabled: Bool = true
    var vibrationEnabled: Bool = true

    init() {
        preparePlayer()
    }

    private func preparePlayer() {
        guard let url = Bundle.main.url(forResource: "alert", withExtension: "wav") else {
            return
        }

        player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = 1.0          // 🔊 máximo volumen del player
        player?.numberOfLoops = 0
        player?.prepareToPlay()
    }

    private func activateAudioSession() {
        let session = AVAudioSession.sharedInstance()

        do {
            try session.setCategory(
                .playAndRecord,
                mode: .default,
                options: [
                    .defaultToSpeaker,   // 🔊 fuerza altavoz
                    .duckOthers          // 🔉 baja otros sonidos
                ]
            )
            try session.setActive(true)
        } catch {
            print("Audio session error:", error)
        }
    }

    func trigger() {
        activateAudioSession()

        if soundEnabled {
            player?.play()
        }

        if vibrationEnabled {
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        }
    }
}
