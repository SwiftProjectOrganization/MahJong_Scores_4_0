//
//  TournamentBackup.swift
//  MahJong_Scores_4_0
//
//  Backs up all tournaments as JSON into a user-chosen folder (macOS, sandbox-safe via a security-scoped bookmark)
//

#if os(macOS)
import Foundation
import SwiftData

enum TournamentBackup {
  private static let bookmarkKey = "backupFolderBookmark"

  /// Remember the folder the user picked so later backups need no picker
  static func saveFolder(_ url: URL) throws {
    let didAccess = url.startAccessingSecurityScopedResource()
    defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
    let data = try url.bookmarkData(options: .withSecurityScope,
                                    includingResourceValuesForKeys: nil,
                                    relativeTo: nil)
    UserDefaults.standard.set(data, forKey: bookmarkKey)
  }

  /// The saved backup folder, or nil if none was chosen (or it can no longer be resolved)
  static func resolvedFolder() -> URL? {
    guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return nil }
    var isStale = false
    guard let url = try? URL(resolvingBookmarkData: data,
                             options: .withSecurityScope,
                             relativeTo: nil,
                             bookmarkDataIsStale: &isStale) else { return nil }
    if isStale { try? saveFolder(url) }
    return url
  }

  /// Write all tournaments to a timestamped JSON file in the folder; returns the file URL
  static func backup(_ tournaments: [Tournament], to folder: URL) throws -> URL {
    let didAccess = folder.startAccessingSecurityScopedResource()
    defer { if didAccess { folder.stopAccessingSecurityScopedResource() } }

    // A stable id lets restore match tournaments instead of duplicating them
    for tournament in tournaments where tournament.remoteID == nil {
      tournament.remoteID = UUID()
    }

    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    let data = try encoder.encode(tournaments.map { $0.toDTO() })

    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd_HHmmss"
    let file = folder.appendingPathComponent("Tournaments-\(formatter.string(from: Date())).json")
    try data.write(to: file, options: .atomic)
    return file
  }

  /// Read a backup file, updating tournaments that already exist and creating the rest; returns the count
  @MainActor
  static func restore(from file: URL, into context: ModelContext, existing: [Tournament]) throws -> Int {
    let didAccess = file.startAccessingSecurityScopedResource()
    defer { if didAccess { file.stopAccessingSecurityScopedResource() } }

    let dtos = try JSONDecoder().decode([TournamentDTO].self, from: Data(contentsOf: file))
    for dto in dtos {
      if let match = existing.first(where: { $0.remoteID == dto.id }) {
        match.apply(dto, in: context)
      } else {
        _ = Tournament.make(from: dto, in: context)
      }
    }
    try context.save()
    return dtos.count
  }
}
#endif
