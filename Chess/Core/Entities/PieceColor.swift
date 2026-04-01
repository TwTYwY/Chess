//
//  PieceColor.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

enum PieceColor: String, Codable {
    case white
    case black

    var opposite: PieceColor {
        self == .white ? .black : .white
    }
}
