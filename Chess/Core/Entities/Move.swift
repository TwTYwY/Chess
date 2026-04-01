//
//  Move.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

struct Move: Codable, Equatable {
    let from: BoardPosition
    let to: BoardPosition
    let piece: Piece
    let capturedPiece: Piece?
    let promotionType: PieceType?
}
