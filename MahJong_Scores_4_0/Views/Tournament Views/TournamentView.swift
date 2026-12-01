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
  @AppStorage("dirName") private var dirName = "MahjongScore"
  @AppStorage("urlPath") private var urlPath = "http://Rob-Travel-M5.local:8081/"

  @State private var isAddingTournament = false
  @State private var isShowingSyncView = false
  @State private var tournamentToUpload: Tournament?
  @State private var showUploadSuccess = false
  @State private var showUploadError = false
  @State private var uploadErrorMessage = ""
  @Environment(\.modelContext) private var context
  @Query var tournaments: [Tournament]
  
  private let apiService = TournamentAPIService()
}

extension TournamentView: View {
  var body: some View {
    NavigationStack {
      ZStack {
        List {
          ForEach(tournaments) { tournament in
            NavigationLink(value: tournament) {
              // Glass is applied to the text itself so it always fits all title lines
              Text(tournament.title)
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
              Button {
                Task {
                  await uploadTournament(tournament)
                }
              } label: {
                Label("Upload to Server", systemImage: "arrow.up.circle")
              }
              
              Button(role: .destructive) {
                context.delete(tournament)
              } label: {
                Label("Delete", systemImage: "trash")
              }
            }
          }
          
          .onDelete { indexSet in
            if let index = indexSet.first {
              context.delete(tournaments[index])
            }
          }
        }
        .scrollContentBackground(.hidden)
        .toolbar {
          ToolbarItem(placement: .navigationBarLeading) {
            EditButton()
          }
          ToolbarItem(placement: .navigationBarTrailing) {
            Button {
              isShowingSyncView = true
            } label: {
              Label("Sync", systemImage: "arrow.triangle.2.circlepath")
            }
          }
          ToolbarItem(placement: .navigationBarTrailing) {
            Button {
              isAddingTournament = true
            } label: {
              Label("Add Tournament", systemImage: "plus")
            }
          }
        }
        .navigationTitle("Tournaments")
        .navigationDestination(for: Tournament.self) { tournament in
          IndividualTournamentView(tournament: tournament)
        }
        Spacer()
      }
      .boardBackground()
    }
    .sheet(isPresented: $isAddingTournament) {
        AddTournamentView()
    }
    .sheet(isPresented: $isShowingSyncView) {
        SyncTournamentView()
    }
    .alert("Upload Successful", isPresented: $showUploadSuccess) {
      Button("OK", role: .cancel) { }
    } message: {
      Text("Tournament uploaded to server successfully")
    }
    .alert("Upload Failed", isPresented: $showUploadError) {
      Button("OK", role: .cancel) { }
    } message: {
      Text(uploadErrorMessage)
    }
  }
  
  private func uploadTournament(_ tournament: Tournament) async {
    do {
      let dto = tournament.toDTO()
      _ = try await apiService.uploadTournament(dto)
      await MainActor.run {
        showUploadSuccess = true
      }
    } catch {
      await MainActor.run {
        uploadErrorMessage = error.localizedDescription
        showUploadError = true
      }
    }
  }
}

extension View {
  /// Faded board photo behind the view; the overlay keeps the fill size from widening the layout
  func boardBackground() -> some View {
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

#Preview {
  TournamentView()
    .modelContainer(previewContainer)
}
