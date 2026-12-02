//
//  GameActionBar.swift
//  MahJong_Scores_4_0
//
//  Floating Cancel / middle action / Save bar shared by both game sheets on every platform.
//

import SwiftUI

struct GameActionBar: View {
  let middleTitle: LocalizedStringKey
  let saveDisabled: Bool
  let onCancel: () -> Void
  let onMiddle: () -> Void
  let onSave: () -> Void

  var body: some View {
    GlassEffectContainer(spacing: 16) {
      HStack(spacing: 16) {
        Button("Cancel", role: .cancel, action: onCancel)
          .buttonStyle(.glass)
        Button(middleTitle, action: onMiddle)
          .buttonStyle(.glassProminent)
          .tint(Color(red: 0.98, green: 0.78, blue: 0.60))
          .foregroundStyle(.primary)
        Button("Save", action: onSave)
          .disabled(saveDisabled)
          .buttonStyle(.glassProminent)
          .tint(Color(red: 0.62, green: 0.78, blue: 0.95))
          .foregroundStyle(.primary)
      }
    }
    .padding(.vertical, 12)
    .padding(.horizontal, 20)
    .glassEffect(.regular, in: .capsule)
    .padding(.bottom, 16)
  }
}
