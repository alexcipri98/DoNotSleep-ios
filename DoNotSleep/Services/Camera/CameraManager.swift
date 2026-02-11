//
//  CameraManager.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import Foundation
import Combine
import AVFoundation

import Foundation
import AVFoundation

final class CameraManager: NSObject {

    // MARK: - Public

    let session = AVCaptureSession()
    var onEyeState: (@Sendable (EyeState) -> Void)?

    // MARK: - Private

    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    private let videoQueue = DispatchQueue(label: "video.frame.queue")

    private let videoOutput = AVCaptureVideoDataOutput()

    private let eyeService = EyeDetectionService()
    private let closureMonitor = EyeClosureMonitor()
    private let alertService = AlertService()

    private let analysisInterval: TimeInterval = 0.15
    private var lastAnalysisTime: Date = .distantPast

    // MARK: - Init

    override init() {
        super.init()
        configureSession()
        loadSettings()

        closureMonitor.threshold = 2.0
    }

    // MARK: - Configuration

    private func configureSession() {
        sessionQueue.async {
            self.session.beginConfiguration()
            self.session.sessionPreset = .high

            guard
                let device = AVCaptureDevice.default(
                    .builtInWideAngleCamera,
                    for: .video,
                    position: .front
                ),
                let input = try? AVCaptureDeviceInput(device: device),
                self.session.canAddInput(input)
            else {
                return
            }

            self.session.addInput(input)

            self.videoOutput.setSampleBufferDelegate(self, queue: self.videoQueue)
            if self.session.canAddOutput(self.videoOutput) {
                self.session.addOutput(self.videoOutput)
            }

            self.session.commitConfiguration()
        }
    }

    private func loadSettings() {
        let defaults = UserDefaults.standard

        let delay = defaults.double(forKey: "alertDelay")
        closureMonitor.threshold = delay == 0 ? 2.0 : delay

        alertService.soundEnabled =
            defaults.object(forKey: "soundEnabled") as? Bool ?? true

        alertService.vibrationEnabled =
            defaults.object(forKey: "vibrationEnabled") as? Bool ?? true
    }

    // MARK: - Control

    func updateAlertDelay(_ delay: TimeInterval) {
        videoQueue.async { [weak self] in
            self?.closureMonitor.threshold = delay
        }
    }

    func updateSoundEnabled(_ enabled: Bool) {
        alertService.soundEnabled = enabled
    }

    func updateVibrationEnabled(_ enabled: Bool) {
        alertService.vibrationEnabled = enabled
    }

    func start() {
        sessionQueue.async {
            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }

    func stop() {
        sessionQueue.async {
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    // MARK: - Frame processing

    private func handleFrame(_ buffer: CMSampleBuffer) {
        let now = Date()
        guard now.timeIntervalSince(lastAnalysisTime) >= analysisInterval else {
            return
        }
        lastAnalysisTime = now

        eyeService.process(sampleBuffer: buffer) { [weak self] state in
            self?.handleEyeState(state)
        }
    }

    private func handleEyeState(_ state: EyeState) {
        if closureMonitor.update(with: state) {
            alertService.trigger()
        }
        onEyeState?(state)
    }
}

// MARK: - AVCapture delegate

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {

    nonisolated func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        handleFrame(sampleBuffer)
    }
}
