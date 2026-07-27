//
//  ContentView.swift
//  FilmScan
//

import SwiftUI
import UIKit

struct ContentView: View {
    @State private var manager = BrightnessManager()
    @State private var lastDragY: Double = 0
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Color.white
            .ignoresSafeArea()
            .overlay(alignment: .topLeading) {
                if manager.showingBrightnessLabel {
                    Text("\(Int(manager.brightness * 100))%")
                        .font(.system(.caption, design: .monospaced).bold())
                        .foregroundStyle(Color.black.opacity(0.5))
                        .padding(16)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut, value: manager.showingBrightnessLabel)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let delta = lastDragY - value.translation.height
                        lastDragY = value.translation.height
                        manager.adjustBrightness(by: delta / 400)
                    }
                    .onEnded { _ in
                        lastDragY = 0
                    }
            )
            .onAppear(perform: handleAppear)
            .onChange(of: scenePhase) { _, newPhase in
                UIApplication.shared.isIdleTimerDisabled = newPhase == .active
                if newPhase == .active {
                    manager.applyBrightness()
                }
            }
    }

    private func handleAppear() {
        UIApplication.shared.isIdleTimerDisabled = true
        manager.applyBrightness()
    }
}

#Preview {
    ContentView()
}
