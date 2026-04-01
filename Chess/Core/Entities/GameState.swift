//
//  GameState.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

struct GameState: Codable, Equatable {
    var board: ChessBoard
    var currentTurn: PieceColor
    var selectedPosition: BoardPosition?
    var availableMoves: [BoardPosition]
    var moves: [Move]
    var notationHistory: [String]
    var status: GameStatus
    var superPowerState: SuperPowerState
}
