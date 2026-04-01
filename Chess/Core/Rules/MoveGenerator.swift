//
//  MoveGenerator.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

protocol MoveGenerator {
    func possibleMoves(
        for piece: Piece,
        at position: BoardPosition,
        board: [[Piece?]]
    ) -> [BoardPosition]
}
