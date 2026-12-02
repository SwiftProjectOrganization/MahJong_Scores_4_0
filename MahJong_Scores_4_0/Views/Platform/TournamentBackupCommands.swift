//
//  TournamentBackupCommands.swift
//  MahJong_Scores_4_0
//
//  macOS-only backup/restore menu, file pickers and alerts for the tournament list.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

extension View {
  /// Adds the backup/restore menu and its pickers on macOS; no-op elsewhere
  @ViewBuilder
  func tournamentBackupCommands(tournaments: [Tournament]) -> some View {
    #if os(macOS)
    modifier(TournamentBackupCommands(tournaments: tournaments))
    #else
    self
    #endif
  }
}

#if os(macOS)
private struct TournamentBackupCommands: ViewModifier {
  let tournaments: [Tournament]

  @Environment(\.modelContext) private var context
  @State private var isPickingBackupFolder = false
  @State private var isRestoring = false
  @State private var backupAfterPicking = false
  @State private var showBackupAlert = false
  @State private var backupAlertTitle = ""
  @State private var backupAlertMessage = ""

  func body(content: Content) -> some View {
    content
      .toolbar {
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
      }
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
  }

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
}
#endif
