//
//  HomeView.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import SwiftUI

struct HomeView: View {

    @StateObject private var vm = HomeViewModel()
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 20) {

            HStack {
                Spacer()
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape")
                }
                .sheet(isPresented: $showSettings) {
                    SettingsView()
                }
            }

            cameraPreview

            HStack {
                StatusCardView(
                    icon: "eye",
                    title: "Estado ojos",
                    value: vm.eyeState.rawValue
                )

                StatusCardView(
                    icon: "shield",
                    title: "Protección",
                    value: vm.protectionState.rawValue
                )
            }

            howItWorksSection


            powerButtonView
        }
        .padding()
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    var cameraPreview: some View {
        ZStack {
            CameraPreviewView(session: vm.cameraManager.session)
                .cornerRadius(16)

            if !vm.isMonitoring {
                Text("Inactive Camera")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(height: 220)
    }

    var powerButtonView: some View {
        Button {
            vm.toggleProtection()
        } label: {
            Image(systemName: "power")
                .font(.largeTitle)
                .foregroundStyle(.black)
                .frame(width: 80, height: 80)
                .background(Color.white)
                .clipShape(Circle())
        }
        .padding(.top, 20)
    }

    var howItWorksSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("How it works")
                .font(.headline)
                .foregroundStyle(.blue)

            HowItWorksView(
                index: 1,
                title: "Place your device in front of your face.",
                detail: "Make sure your face is clearly visible using the front camera, with enough light for accurate detection."
            )

            HowItWorksView(
                index: 2,
                title: "Start monitoring using the button below.",
                detail: "When monitoring is active, the app analyzes your eye state in real time."
            )

            HowItWorksView(
                index: 3,
                title: "Your privacy is protected.",
                detail: "All eye detection is processed locally on your device. No images, videos, or personal data are recorded, stored, or shared at any time."
            )
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(14)
    }
}
