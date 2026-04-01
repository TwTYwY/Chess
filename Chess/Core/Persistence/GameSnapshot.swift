//
//  GameSnapshot.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

struct GameSnapshot: Codable {
    let board: ChessBoard
    let currentTurn: PieceColor
    let moves: [Move]
    let notationHistory: [String]
    let status: GameStatus
    let superPowerState: SuperPowerState
}
