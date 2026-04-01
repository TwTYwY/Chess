//
//  BoardFactory.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class BoardFactory {
    func makeInitialBoard() -> ChessBoard {
        var cells = Array(
            repeating: Array(repeating: nil as Piece?, count: 8),
            count: 8
        )

        let backRow: [PieceType] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]

        for col in 0..<8 {
            cells[0][col] = Piece(type: backRow[col], color: .black)
            cells[1][col] = Piece(type: .pawn, color: .black)
            cells[6][col] = Piece(type: .pawn, color: .white)
            cells[7][col] = Piece(type: backRow[col], color: .white)
        }

        return ChessBoard(cells: cells)
    }
}
