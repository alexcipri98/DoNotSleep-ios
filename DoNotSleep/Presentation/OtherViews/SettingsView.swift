//
//  SettingsView.swift
//  DoNotSleep
//
//  Created by Alex Ciprian lopez on 31/1/26.
//

import SwiftUI

import SwiftUI

struct SettingsView: View {

    @StateObject private var settings = SettingsStore.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {

                Section("Alert") {
                    VStack(alignment: .leading) {
                        Text("Alert delay: \(Int(settings.alertDelay)) seconds")
                        Slider(value: $settings.alertDelay, in: 1...4, step: 1)
                    }

                    Toggle("Sound", isOn: $settings.soundEnabled)
                    Toggle("Vibration", isOn: $settings.vibrationEnabled)
                }

                Section("Privacy") {
                    Text("All processing is done locally on your device. No images or videos are stored or shared.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
