//
//  TournamentView.swift
//  MJS
//
//  Created by Robert Goedman on 3/25/24.
//

import SwiftUI
import SwiftData

@MainActor
struct TournamentView {
  @State private var isAddingTournament = false
  @State private var selectedTournament: Tournament?
  @Environment(\.modelContext) private var context
  @Query var tournaments: [Tournament]
}

extension TournamentView: View {
  var body: some View {
    // Collapses to a stack on iPhone and a folded iPhone Duo, two columns when there is room
    NavigationSplitView {
      List(selection: $selectedTournament) {
        ForEach(tournaments) { tournament in
          NavigationLink(value: tournament) {
            // Glass is applied to the text itself so it always fits all title lines
            Text(tournament.title)
              .lineLimit(nil)
              .fixedSize(horizontal: false, vertical: true)
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(12)
              .glassEffect(
                .regular.tint(Color(red: 0.80, green: 0.93, blue: 0.84).opacity(0.7)).interactive(),
                in: .rect(cornerRadius: 16)
              )
          }
          .listRowBackground(Color.clear)
          .listRowSeparator(.hidden)
          .contextMenu {
            Button(role: .destructive) {
              delete(tournament)
            } label: {
              Label("Delete", systemImage: "trash")
            }
          }
        }
        .onDelete { indexSet in
          if let index = indexSet.first {
            delete(tournaments[index])
          }
        }
      }
      .scrollContentBackground(.hidden)
      .boardBackground()
      .navigationSplitViewColumnWidth(min: 280, ideal: 340, max: 480)
      .toolbar {
        #if os(iOS)
        ToolbarItem(placement: .navigationBarLeading) {
          EditButton()
        }
        #endif
        ToolbarItem(placement: .primaryAction) {
          Button {
            isAddingTournament = true
          } label: {
            Label("Add Tournament", systemImage: "plus")
          }
        }
      }
      .tournamentBackupCommands(tournaments: tournaments)
      .navigationTitle("Tournaments")
    } detail: {
      if let selectedTournament {
        // Identity per tournament so the detail is rebuilt (not reused) when the selection changes
        IndividualTournamentView(tournament: selectedTournament)
          .id(selectedTournament.persistentModelID)
      } else {
        ContentUnavailableView("Select a tournament", systemImage: "list.bullet.rectangle")
      }
    }
    .sheet(isPresented: $isAddingTournament) {
      AddTournamentView()
    }
  }

  private func delete(_ tournament: Tournament) {
    if selectedTournament == tournament {
      selectedTournament = nil
    }
    context.delete(tournament)
  }
}

#Preview {
  TournamentView()
    .modelContainer(previewContainer)
}
