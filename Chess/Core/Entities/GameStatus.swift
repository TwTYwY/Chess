//
//  GameStatus.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

enum GameStatus: Codable, Equatable {
    case ongoing
    case check(PieceColor)
    case checkmate(PieceColor)
    case stalemate
}
