//
//  EyeDetectionService.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import Foundation
import Vision
import AVFoundation

final class EyeDetectionService {

    func process(
        sampleBuffer: CMSampleBuffer,
        completion: @escaping @Sendable (EyeState) -> Void
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            completion(.unknown)
            return
        }

        let sequenceHandler = VNSequenceRequestHandler()

        let request = VNDetectFaceLandmarksRequest { request, _ in
            guard
                let results = request.results as? [VNFaceObservation],
                let face = results.first,
                let landmarks = face.landmarks,
                let leftEye = landmarks.leftEye,
                let rightEye = landmarks.rightEye
            else {
                completion(.unknown)
                return
            }

            let leftEAR = Self.eyeAspectRatio(leftEye)
            let rightEAR = Self.eyeAspectRatio(rightEye)

            let ear = (leftEAR + rightEAR) / 2
            let eyesClosed = ear < 0.16

            completion(eyesClosed ? .closed : .open)
        }

        try? sequenceHandler.perform([request], on: pixelBuffer)
    }

    // MARK: - Helpers estáticos (sin estado)

    private static func eyeAspectRatio(_ eye: VNFaceLandmarkRegion2D) -> CGFloat {
        let points = eye.normalizedPoints
        guard points.count >= 6 else { return 1.0 }

        let v1 = distance(points[1], points[5])
        let v2 = distance(points[2], points[4])
        let h  = distance(points[0], points[3])

        return (v1 + v2) / (2 * h)
    }

    private static func distance(_ p1: CGPoint, _ p2: CGPoint) -> CGFloat {
        hypot(p1.x - p2.x, p1.y - p2.y)
    }
}
