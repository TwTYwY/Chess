//
//  Piece.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

struct Piece: Codable, Equatable {
    let type: PieceType
    let color: PieceColor
    var hasMoved: Bool = false
}
