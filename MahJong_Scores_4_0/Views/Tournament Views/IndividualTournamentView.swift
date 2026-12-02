//
//  IndividualTournamentView.swift
//  MJS
//
//  Created by Robert Goedman on 3/25/24.
//

import SwiftUI
import SwiftData

struct IndividualTournamentView {
  //@Binding var tournament: Tournament
  
  @State private var title = ""
  @State private var isAddingGame = false
  @State private var isCompleteGameViewDisplayed = false
  @Environment(\.dismiss) private var dismiss
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  var tournament: Tournament
}

extension IndividualTournamentView: View {
  var body: some View {
    Group {
      if isCompleteGameViewDisplayed {
        if tournament.ruleSet == "Traditional" {
          CompleteTraditionalGameView(isCompleteGameViewDisplayed: $isCompleteGameViewDisplayed,
                                      tournament: tournament)
        } else {
          CompleteAmericanGameView(isCompleteGameViewDisplayed: $isCompleteGameViewDisplayed,
                                   tournament: tournament)
        }
      } else {
        detailsList
      }
    }
    .animation(.default, value: isCompleteGameViewDisplayed)
    // The sidebar already shows the board when both columns are visible
    .modifier(CompactBoardBackground(isCompact: horizontalSizeClass == .compact))
    .onChange(of: tournament) {
      isCompleteGameViewDisplayed = false
    }
    .onAppear {
      printTournament(tournament)
      title = tournament.title
    }
    .onDisappear {
      title = tournament.title
    }
  }
}

/// Shows the board photo only when the detail is the sole visible column
private struct CompactBoardBackground: ViewModifier {
  let isCompact: Bool

  func body(content: Content) -> some View {
    if isCompact {
      content.boardBackground(onMac: false)
    } else {
      content
    }
  }
}

extension IndividualTournamentView {
  private var graphSection: some View {
    Section("Graph") {
      VStack {
        GameGraphView(tournament: tournament)
      }
    }
  }

  private var detailsList: some View {
    List {
      Section("Tournament") {
        VStack {
          TournamentTitleView(tournament: tournament)
        }
      }
      Section("Player positions") {
        HStack {
          Spacer()
          if tournament.fpName == tournament.windPlayer!.last {
            Text(createPlayerLabel(tournament, 0))
              .font(.headline)
              .foregroundColor(.blue)
          } else {
            Text(createPlayerLabel(tournament, 0))
              .font(.headline)
          }
          Spacer()
        }
        HStack {
          if tournament.spName == tournament.windPlayer!.last {
            Text(createPlayerLabel(tournament, 1))
              .font(.headline)
              .foregroundColor(.blue)
          } else {
            Text(createPlayerLabel(tournament, 1))
              .font(.headline)
          }
          Spacer()
          if tournament.lpName == tournament.windPlayer!.last {
            Text(createPlayerLabel(tournament, 3))
              .font(.headline)
              .foregroundColor(.blue)
          } else {
            Text(createPlayerLabel(tournament, 3))
              .font(.headline)
          }
        }
        .font(.headline)

        HStack {
          Spacer()
          if tournament.tpName == tournament.windPlayer!.last {
            Text(createPlayerLabel(tournament, 2))
              .font(.headline)
              .foregroundColor(.blue)
          } else {
            Text(createPlayerLabel(tournament, 2))
              .font(.headline)
          }
          Spacer()
        }
        .font(.headline)
      }
      graphSection
    }
    .scrollContentBackground(.hidden)
    .safeAreaInset(edge: .bottom) {
      GlassEffectContainer {
        Button("Game completed") {
          isCompleteGameViewDisplayed = true
        }
        .disabled(tournament.currentWind == "Done")
        .buttonStyle(.glassProminent)
        .tint(.blue)
      }
      .padding(.vertical, 12)
      .padding(.horizontal, 20)
      .glassEffect(.regular, in: .capsule)
      .padding(.bottom, 16)
    }
    #if os(iOS)
    .listSectionSpacing(.compact)
    .contentMargins(.horizontal, 8, for: .scrollContent)
    #endif
  }

  private func createPlayerLabel(_ tournament: Tournament, _ index: Int) -> String {
    let player = [tournament.fpName!, tournament.spName!, tournament.tpName!, tournament.lpName!][index]
    let currentWind = tournament.playersToWindsInGame![player]
    let score = tournament.ptScore![player]
    let playerLabel = "\(currentWind!):" + "\(player)" + " (\(score!))"
    return playerLabel
  }
}
