//
//  CompleteGameView.swift
//  MJS
//
//  Created by Robert Goedman on 3/28/24.
//

import SwiftUI
import SwiftData

struct CompleteTraditionalGameView {
  //@Binding var tournament: Tournament
  @Binding var isCompleteGameViewDisplayed: Bool
  
  @State private var gameWinnerName: String = ""
  @State private var gameSpName: String = ""
  @State private var gameTpName: String = ""
  @State private var gameLpName: String = ""
  @State private var gameWinnerScore: String = ""
  @State private var gameSpScore: String = ""
  @State private var gameTpScore: String = ""
  @State private var gameLpScore: String = ""
  @Environment(\.scenePhase) private var scenePhase
  @FocusState private var focusedField
  @Environment(\.dismiss) private var dismiss
  @Environment(\.modelContext) private var context
  var tournament: Tournament
}


extension CompleteTraditionalGameView: View {
    var body: some View {
      Form {
        ZStack {
          Section {
            Text("Press `Rotate` until the game winner is on the top line. Then enter game scores and press `Save`.")
              .font(.title2)
              .padding()
              .glassEffect(.clear.tint(Color(red: 0.78, green: 0.87, blue: 0.97).opacity(0.7)).interactive(), in: .rect)
          }
        }
          Section {
            HStack {
              Text("\(gameWinnerName):")
              Spacer()
              TextField("Game score", text: $gameWinnerScore)
                .focused($focusedField)
                .multilineTextAlignment(.trailing)
            }
            HStack {
              Text("\(gameSpName):")
              Spacer()
              TextField("Game score", text: $gameSpScore)
                .multilineTextAlignment(.trailing)
            }
            HStack {
              Text("\(gameTpName):")
              Spacer()
              TextField("Game score", text: $gameTpScore)
                .multilineTextAlignment(.trailing)
            }
            HStack {
              Text("\(gameLpName):")
              Spacer()
              TextField("Game score", text: $gameLpScore)
                .multilineTextAlignment(.trailing)
            }
        }
        #if os(iOS)
        .keyboardType(.numberPad)
        #endif
        #if os(iOS)
        ZStack {
          Rectangle()
            .fill(Color(red: 1.0, green: 0.87, blue: 0.75).gradient)
          Section {
            HStack {
              Spacer()
              Button("Cancel",
                     role: .cancel) {
                isCompleteGameViewDisplayed = false
                dismiss()
              }
              .buttonStyle(.bordered)
              Button("Rotate") {
                rotate()
              }
              .buttonStyle(.glassProminent)
              .tint(Color(red: 0.98, green: 0.78, blue: 0.60))
              .foregroundStyle(.primary)
              Spacer()
              Button("Save") {
                isCompleteGameViewDisplayed = false
                save(tournament)
              }
              .disabled(anyFieldEmpty())
              .buttonStyle(.glassProminent)
              .tint(Color(red: 0.62, green: 0.78, blue: 0.95))
              .foregroundStyle(.primary)
              Spacer()
            }
          }
        }
        #endif
      }
      .scrollContentBackground(.hidden)
      .readableOverBoard()
      .macPanelSize()
      .macSheetSize()
      #if os(macOS)
      .safeAreaInset(edge: .bottom) {
        GlassEffectContainer(spacing: 16) {
          HStack(spacing: 16) { actionButtons }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 20)
        .glassEffect(.regular, in: .capsule)
        .padding(.bottom, 16)
      }
      #endif
      .boardBackground(onMac: false)
      .onAppear {
        gameWinnerName = tournament.players![0]
        gameSpName = tournament.players![1]
        gameTpName = tournament.players![2]
        gameLpName = tournament.players![3]
        gameWinnerScore = ""
        gameSpScore = ""
        gameTpScore = ""
        gameLpScore = ""
        focusedField = true
      }
    }
}

extension CompleteTraditionalGameView {
  /// Floating button bar content used on macOS
  @ViewBuilder
  private var actionButtons: some View {
    Button("Cancel", role: .cancel) {
      isCompleteGameViewDisplayed = false
      dismiss()
    }
    .buttonStyle(.glass)
    Button("Rotate") {
      rotate()
    }
    .buttonStyle(.glassProminent)
    .tint(Color(red: 0.98, green: 0.78, blue: 0.60))
    .foregroundStyle(.primary)
    Button("Save") {
      isCompleteGameViewDisplayed = false
      save(tournament)
    }
    .disabled(anyFieldEmpty())
    .buttonStyle(.glassProminent)
    .tint(Color(red: 0.62, green: 0.78, blue: 0.95))
    .foregroundStyle(.primary)
  }

  func anyFieldEmpty() -> Bool {
    let namesEmpty = gameWinnerName.isEmpty || gameSpName.isEmpty || gameTpName.isEmpty || gameLpName.isEmpty
    let scoresEmpty = gameWinnerScore.isEmpty || gameSpScore.isEmpty || gameTpScore.isEmpty || gameLpScore.isEmpty
    return namesEmpty || scoresEmpty
  }
}

extension CompleteTraditionalGameView {
  func rotate() {
    //print("Rotate called")
    let tmpName = gameWinnerName
    gameWinnerName = gameSpName
    gameSpName = gameTpName
    gameTpName = gameLpName
    gameLpName = tmpName
  }
}

extension CompleteTraditionalGameView {
  private func save(_ tournament: Tournament) {
    tournament.lastGame! += 1
    tournament.gameWinnerName = gameWinnerName
    tournament.pgScore![gameWinnerName] = Int(gameWinnerScore)
    tournament.pgScore![gameSpName] = Int(gameSpScore)
    tournament.pgScore![gameTpName] = Int(gameTpScore)
    tournament.pgScore![gameLpName] = Int(gameLpScore)
    updateTraditionalTournamentScore(tournament)
    focusedField = false
    dismiss()
  }
}

func updateTraditionalTournamentScore(_ tournament: Tournament) {
  if tournament.gameWinnerName == tournament.windPlayer!.last {
    for i in 0...3 {
      // Settle between winner and other players if game winner is wind player
      let pi = tournament.players![i]
      if pi == tournament.gameWinnerName {
        tournament.ptScore![pi]! += 6 * tournament.pgScore![tournament.gameWinnerName!]!
      } else {
        tournament.ptScore![pi]! -= 2 * tournament.pgScore![tournament.gameWinnerName!]!
        for j in 0...3 {
          let pj = tournament.players![j]
          if pi != pj && pj != tournament.gameWinnerName {
            // Settle between non-winners
            tournament.ptScore![pi]! += tournament.pgScore![pi]! - tournament.pgScore![pj]!
          }
        }
      }
    }
    tournament.windPlayer = tournament.windPlayer! + [tournament.windPlayer!.last!]
  } else {
    // Game winner is not the wind player
    for i in 0...3 {
      let pi = tournament.players![i]
      if pi == tournament.gameWinnerName {
        tournament.ptScore![pi]! += 4 * tournament.pgScore![tournament.gameWinnerName!]!
      } else {
        if pi == tournament.windPlayer!.last {
          tournament.ptScore![pi]! -= 2 * tournament.pgScore![tournament.gameWinnerName!]!
        } else {
          tournament.ptScore![pi]! -= 1 * tournament.pgScore![tournament.gameWinnerName!]!
        }
        for j in 0...3 {
          let pj = tournament.players![j]
          if pi != pj {
            if pi != tournament.gameWinnerName && pj != tournament.gameWinnerName {
              // Settle between non-winners
              let dif = tournament.pgScore![pi]! - tournament.pgScore![pj]!
              if pi == tournament.windPlayer!.last || pj == tournament.windPlayer!.last {
                tournament.ptScore![pi]! += 2 * dif
              } else {
                tournament.ptScore![pi]! += 1 * dif
              }
            }
          }
        }
      }
    }
    tournament.scheduleItem += 1
    tournament.updateTournamentStatus()
   }
  tournament.updateGameScores()
}


