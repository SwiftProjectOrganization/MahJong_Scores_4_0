//
//  ViewModifiers+Board.swift
//  MahJong_Scores_4_0
//
//  Layout helpers shared by the tournament and game views.
//

import SwiftUI

extension View {
  /// Faded board photo behind the view; the overlay keeps the fill size from widening the layout.
  /// Pass `onMac: false` to leave the background off on macOS.
  @ViewBuilder
  func boardBackground(onMac: Bool = true) -> some View {
    #if os(macOS)
    if onMac {
      boardPhotoBackground()
    } else {
      self
    }
    #else
    boardPhotoBackground()
    #endif
  }

  private func boardPhotoBackground() -> some View {
    background {
      Color.clear
        .overlay {
          Image("Board5886")
            .resizable()
            .scaledToFill()
            .opacity(0.5)
        }
        .clipped()
        .ignoresSafeArea(edges: .all)
    }
  }
}

extension View {
  /// On macOS, pads the content inside the window; no-op elsewhere
  @ViewBuilder
  func readableOverBoard() -> some View {
    #if os(macOS)
    self
      .padding()
    #else
    self
    #endif
  }

  /// On macOS, sheets open at their smallest size, so give them a usable minimum; no-op elsewhere
  @ViewBuilder
  func macSheetSize(minWidth: CGFloat = 600, minHeight: CGFloat = 520) -> some View {
    #if os(macOS)
    self.frame(minWidth: minWidth, maxWidth: .infinity,
               minHeight: minHeight, maxHeight: .infinity)
    #else
    self
    #endif
  }

  /// On macOS, caps the panel size so it sits centered in a larger sheet instead of stretching to fill it; no-op elsewhere
  @ViewBuilder
  func macPanelSize(maxWidth: CGFloat = 520, maxHeight: CGFloat = 480) -> some View {
    #if os(macOS)
    self.frame(maxWidth: maxWidth, maxHeight: maxHeight)
    #else
    self
    #endif
  }
}
