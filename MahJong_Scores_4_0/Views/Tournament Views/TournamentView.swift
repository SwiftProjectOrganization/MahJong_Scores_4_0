//
//  TournamentView.swift
//  MJS
//
//  Created by Robert Goedman on 3/25/24.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

@MainActor
struct TournamentView {
  @State private var isAddingTournament = false
  #if os(macOS)
  @State private var isPickingBackupFolder = false
  @State private var isRestoring = false
  @State private var backupAfterPicking = false
  @State private var showBackupAlert = false
  @State private var backupAlertTitle = ""
  @State private var backupAlertMessage = ""
  #endif
  @Environment(\.modelContext) private var context
  @Query var tournaments: [Tournament]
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
          #if os(iOS)
          ToolbarItem(placement: .navigationBarLeading) {
            EditButton()
          }
          #endif
          #if os(macOS)
          ToolbarItem(placement: .primaryAction) {
            Menu {
              Button("Back Up Now") { backUpNow() }
              Button("Restore from Backup…") { isRestoring = true }
              Button("Change Backup Folder…") {
                backupAfterPicking = false
                isPickingBackupFolder = true
              }
            } label: {
              Label("Backup", systemImage: "externaldrive")
            }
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
    #if os(macOS)
    .fileImporter(isPresented: $isPickingBackupFolder, allowedContentTypes: [.folder]) { result in
      handleFolderPicked(result)
    }
    .fileImporter(isPresented: $isRestoring, allowedContentTypes: [.json]) { result in
      handleRestorePicked(result)
    }
    .alert(backupAlertTitle, isPresented: $showBackupAlert) {
      Button("OK", role: .cancel) { }
    } message: {
      Text(backupAlertMessage)
    }
    #endif
  }

  #if os(macOS)
  private func showBackup(_ title: String, _ message: String) {
    backupAlertTitle = title
    backupAlertMessage = message
    showBackupAlert = true
  }

  /// Back up straight into the saved folder, asking for the folder first if there isn't one yet
  private func backUpNow() {
    guard let folder = TournamentBackup.resolvedFolder() else {
      backupAfterPicking = true
      isPickingBackupFolder = true
      return
    }
    performBackup(to: folder)
  }

  private func performBackup(to folder: URL) {
    do {
      let file = try TournamentBackup.backup(tournaments, to: folder)
      try? context.save()
      showBackup("Backup Successful", "Saved \(tournaments.count) tournaments to \(file.lastPathComponent)")
    } catch {
      showBackup("Backup Failed", error.localizedDescription)
    }
  }

  private func handleFolderPicked(_ result: Result<URL, Error>) {
    switch result {
    case .success(let folder):
      do {
        try TournamentBackup.saveFolder(folder)
        if backupAfterPicking { performBackup(to: folder) }
      } catch {
        showBackup("Backup Failed", error.localizedDescription)
      }
    case .failure(let error):
      showBackup("Backup Failed", error.localizedDescription)
    }
    backupAfterPicking = false
  }

  private func handleRestorePicked(_ result: Result<URL, Error>) {
    do {
      let file = try result.get()
      let count = try TournamentBackup.restore(from: file, into: context, existing: tournaments)
      showBackup("Restore Successful", "Restored \(count) tournaments")
    } catch {
      showBackup("Restore Failed", error.localizedDescription)
    }
  }
  #endif
}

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

#Preview {
  TournamentView()
    .modelContainer(previewContainer)
}
