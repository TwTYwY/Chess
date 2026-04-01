//
//  ChessBoard.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

struct ChessBoard: Codable, Equatable {
    private(set) var cells: [[Piece?]]

    init(cells: [[Piece?]]) {
        self.cells = cells
    }

    subscript(position: BoardPosition) -> Piece? {
        get {
            guard position.isValid else { return nil }
            return cells[position.row][position.col]
        }
        set {
            guard position.isValid else { return }
            cells[position.row][position.col] = newValue
        }
    }

    func contains(_ position: BoardPosition) -> Bool {
        position.isValid
    }
}
