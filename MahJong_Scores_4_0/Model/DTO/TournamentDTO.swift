//
//  TournamentDTO.swift
//  MahJong_Scores_4_0
//
//  Data Transfer Object for Tournament serialization
//

import Foundation
import SwiftData

// Data Transfer Object for Score (Codable)
public struct ScoreDTO: Codable, Identifiable {
    public var id: UUID
    var name: String
    var game: Int
    var score: Int
    
    enum CodingKeys: String, CodingKey {
        case id, name, game, score
    }
}

// Data Transfer Object for Tournament (Codable)
public struct TournamentDTO: Codable, Identifiable {
    public var id: UUID
    
    // Tournament wide settings
    var rotateClockwise: Bool?
    var ruleSet: String?
    var startDate: String?
    var windPlayerContinuesOnWin: Bool?
    var windPlayerContinuesOnDraw: Bool?
    var numberOfRounds: Int?

    // Tournament wide values
    var scheduleItem: Int
    var lastGame: Int?
    
    // Player names
    var fpName: String?
    var spName: String?
    var tpName: String?
    var lpName: String?
    
    // Game values
    var windPlayer: [String]?
    var currentWind: String?
    var players: [String]?
    var winds: [String]?
    var gameWinnerName: String?
    
    var ptScore: [String: Int]?
    var pgScore: [String: Int]?
    var windsToPlayersInGame: [String: String]?
    var playersToWindsInGame: [String: String]?
    
    // Scores
    var fpScores: [ScoreDTO]?
    var spScores: [ScoreDTO]?
    var tpScores: [ScoreDTO]?
    var lpScores: [ScoreDTO]?
    
    enum CodingKeys: String, CodingKey {
        case id, rotateClockwise, ruleSet, startDate
        case windPlayerContinuesOnWin, windPlayerContinuesOnDraw, numberOfRounds
        case scheduleItem, lastGame
        case fpName, spName, tpName, lpName
        case windPlayer, currentWind, players, winds, gameWinnerName
        case ptScore, pgScore, windsToPlayersInGame, playersToWindsInGame
        case fpScores, spScores, tpScores, lpScores
    }
}

// Extension to convert Tournament to TournamentDTO
extension Tournament {
    func toDTO() -> TournamentDTO {
        return TournamentDTO(
            id: remoteID ?? UUID(), // Stable across backups once remoteID is set
            rotateClockwise: self.rotateClockwise,
            ruleSet: self.ruleSet,
            startDate: self.startDate,
            windPlayerContinuesOnWin: self.windPlayerContinuesOnWin,
            windPlayerContinuesOnDraw: self.windPlayerContinuesOnDraw,
            numberOfRounds: self.numberOfRounds,
            scheduleItem: self.scheduleItem,
            lastGame: self.lastGame,
            fpName: self.fpName,
            spName: self.spName,
            tpName: self.tpName,
            lpName: self.lpName,
            windPlayer: self.windPlayer,
            currentWind: self.currentWind,
            players: self.players,
            winds: self.winds,
            gameWinnerName: self.gameWinnerName,
            ptScore: self.ptScore,
            pgScore: self.pgScore,
            windsToPlayersInGame: self.windsToPlayersInGame,
            playersToWindsInGame: self.playersToWindsInGame,
            fpScores: self.fpScores?.map { ScoreDTO(id: $0.id, name: $0.name ?? "", game: $0.game ?? 0, score: $0.score ?? 0) },
            spScores: self.spScores?.map { ScoreDTO(id: $0.id, name: $0.name ?? "", game: $0.game ?? 0, score: $0.score ?? 0) },
            tpScores: self.tpScores?.map { ScoreDTO(id: $0.id, name: $0.name ?? "", game: $0.game ?? 0, score: $0.score ?? 0) },
            lpScores: self.lpScores?.map { ScoreDTO(id: $0.id, name: $0.name ?? "", game: $0.game ?? 0, score: $0.score ?? 0) }
        )
    }
}

// Extension to create or update a Tournament from a TournamentDTO
extension Tournament {
    /// Create a new local tournament from a downloaded DTO
    static func make(from dto: TournamentDTO, in context: ModelContext) -> Tournament {
        let tournament = Tournament(
            dto.fpName ?? "",
            dto.spName ?? "",
            dto.tpName ?? "",
            dto.lpName ?? "",
            dto.currentWind ?? "East",
            dto.gameWinnerName ?? ""
        )
        context.insert(tournament)
        tournament.apply(dto, in: context)
        return tournament
    }

    /// Copy all values from the DTO, replacing (not appending to) the scores
    func apply(_ dto: TournamentDTO, in context: ModelContext) {
        remoteID = dto.id
        rotateClockwise = dto.rotateClockwise
        ruleSet = dto.ruleSet
        startDate = dto.startDate
        windPlayerContinuesOnWin = dto.windPlayerContinuesOnWin
        windPlayerContinuesOnDraw = dto.windPlayerContinuesOnDraw
        numberOfRounds = dto.numberOfRounds
        scheduleItem = dto.scheduleItem
        lastGame = dto.lastGame
        fpName = dto.fpName
        spName = dto.spName
        tpName = dto.tpName
        lpName = dto.lpName
        windPlayer = dto.windPlayer
        currentWind = dto.currentWind
        players = dto.players
        winds = dto.winds
        gameWinnerName = dto.gameWinnerName
        ptScore = dto.ptScore
        pgScore = dto.pgScore
        windsToPlayersInGame = dto.windsToPlayersInGame
        playersToWindsInGame = dto.playersToWindsInGame

        fpScores?.forEach { context.delete($0) }
        spScores?.forEach { context.delete($0) }
        tpScores?.forEach { context.delete($0) }
        lpScores?.forEach { context.delete($0) }

        fpScores = (dto.fpScores ?? []).map { s in
            let score = FpScore(s.name, s.game, s.score); score.id = s.id; return score
        }
        spScores = (dto.spScores ?? []).map { s in
            let score = SpScore(s.name, s.game, s.score); score.id = s.id; return score
        }
        tpScores = (dto.tpScores ?? []).map { s in
            let score = TpScore(s.name, s.game, s.score); score.id = s.id; return score
        }
        lpScores = (dto.lpScores ?? []).map { s in
            let score = LpScore(s.name, s.game, s.score); score.id = s.id; return score
        }
    }
}
