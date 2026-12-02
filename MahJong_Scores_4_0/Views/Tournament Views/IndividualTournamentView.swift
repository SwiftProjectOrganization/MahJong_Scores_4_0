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
    VStack {
      Group {
        if horizontalSizeClass == .regular {
          // Room to spare (iPad, Mac, unfolded iPhone Duo): graph beside the details
          HStack(spacing: 0) {
            detailsList(includeGraph: false)
            List {
              graphSection
            }
            .scrollContentBackground(.hidden)
          }
        } else {
          detailsList(includeGraph: true)
        }
      }
      .readableOverBoard()
      .sheet(isPresented: $isCompleteGameViewDisplayed) {
        if tournament.ruleSet == "Traditional" {
          CompleteTraditionalGameView(isCompleteGameViewDisplayed: .constant(true),
                                      tournament: tournament)
        } else {
          CompleteAmericanGameView(isCompleteGameViewDisplayed: .constant(true),
                                   tournament: tournament,
                           )
        }
      }
    }
    .boardBackground(onMac: false)
    .onAppear {
      printTournament(tournament)
      title = tournament.title
    }
    .onDisappear {
      title = tournament.title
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

  private func detailsList(includeGraph: Bool) -> some View {
    List {
      Section("Tournament") {
        VStack {
          TournamentTitleView(tournament: tournament)
        }
      }
      if includeGraph {
        graphSection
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
      HStack {
        Spacer()
        Button("Game completed") {
          isCompleteGameViewDisplayed = true
        }
        .disabled(tournament.currentWind == "Done")
        .buttonStyle(.glassProminent)
        .tint(.blue)
      }
    }
    .scrollContentBackground(.hidden)
    #if os(iOS)
    .listSectionSpacing(.compact)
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
