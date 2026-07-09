//
//  SettingsView.swift
//  simple-weights-tracker
//
//  App settings: appearance, theme color, and weight unit.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SettingsKeys.appearance) private var appearance: AppearanceMode = .system
    @AppStorage(SettingsKeys.themeColor) private var themeColor: ThemeColor = .flame
    @AppStorage(SettingsKeys.weightUnit) private var weightUnit: WeightUnit = .kilograms

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Appearance", selection: $appearance) {
                        ForEach(AppearanceMode.allCases) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Theme Color") {
                    ForEach(ThemeColor.allCases) { theme in
                        Button {
                            themeColor = theme
                        } label: {
                            HStack {
                                Circle()
                                    .fill(theme.gradient)
                                    .frame(width: 24, height: 24)
                                Text(theme.label)
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                if theme == themeColor {
                                    Image(systemName: "checkmark")
                                        .fontWeight(.semibold)
                                        .foregroundStyle(theme.color)
                                }
                            }
                        }
                    }
                }

                Section {
                    Picker("Weight Unit", selection: $weightUnit) {
                        ForEach(WeightUnit.allCases) { unit in
                            Text(unit.symbol).tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Units")
                } footer: {
                    Text("Changes the label shown next to weights. Existing numbers are not converted.")
                }

                Section("About") {
                    LabeledContent("Version", value: appVersion)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
