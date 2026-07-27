//
//  BrightnessManager.swift
//  FilmScan
//

import SwiftUI
import UIKit

@Observable
@MainActor
final class BrightnessManager {
    private(set) var brightness: Double
    private(set) var showingBrightnessLabel = false

    private var hideTask: Task<Void, Never>?

    private var screen: UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.screen
    }

    init() {
        let saved = UserDefaults.standard.object(forKey: "savedBrightness") as? Double
        self.brightness = saved ?? Double(UIScreen.main.brightness)
    }

    func applyBrightness() {
        screen?.brightness = brightness
    }

    func adjustBrightness(by delta: Double) {
        brightness = max(0, min(1, brightness + delta))
        screen?.brightness = brightness
        UserDefaults.standard.set(brightness, forKey: "savedBrightness")
        scheduleHideLabel()
    }

    private func scheduleHideLabel() {
        showingBrightnessLabel = true
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            showingBrightnessLabel = false
        }
    }
}
