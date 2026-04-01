//
//  BoardPosition.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

struct BoardPosition: Codable, Equatable, Hashable {
    static let boardSize = 8

    let row: Int
    let col: Int

    var isValid: Bool {
        (0..<Self.boardSize).contains(row) && (0..<Self.boardSize).contains(col)
    }

    var algebraicNotation: String {
        let file = Character(UnicodeScalar(col + 97) ?? UnicodeScalar(97))
        let rank = Self.boardSize - row
        return "\(file)\(rank)"
    }
}
