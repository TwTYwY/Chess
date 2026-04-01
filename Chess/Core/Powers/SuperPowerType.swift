//
//  SuperPowerType.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

enum SuperPowerType: String, Codable {
    case spawnPiece
    case kingAsQueen
    case ballisticMissile

    var title: String {
        switch self {
        case .spawnPiece:
            return "Спавн фигуры"
        case .kingAsQueen:
            return "Король как ферзь"
        case .ballisticMissile:
            return "Баллистическая ракета"
        }
    }
}
