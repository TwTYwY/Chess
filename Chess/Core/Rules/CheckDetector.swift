//
//  CheckDetector.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class CheckDetector {
    private let moveGenerator: MoveGenerator

    init(moveGenerator: MoveGenerator) {
        self.moveGenerator = moveGenerator
    }

    func isKingInCheck(color: PieceColor, board: ChessBoard) -> Bool {
        guard let kingPosition = findKingPosition(color: color, board: board) else {
            return false
        }

        for row in 0..<BoardPosition.boardSize {
            for col in 0..<BoardPosition.boardSize {
                let position = BoardPosition(row: row, col: col)
                guard let piece = board[position], piece.color != color else { continue }

                let moves = moveGenerator.possibleMoves(
                    for: piece,
                    at: position,
                    board: board.cells
                )

                if moves.contains(kingPosition) {
                    return true
                }
            }
        }

        return false
    }

    private func findKingPosition(color: PieceColor, board: ChessBoard) -> BoardPosition? {
        for row in 0..<BoardPosition.boardSize {
            for col in 0..<BoardPosition.boardSize {
                let position = BoardPosition(row: row, col: col)
                guard let piece = board[position] else { continue }
                if piece.type == .king, piece.color == color {
                    return position
                }
            }
        }

        return nil
    }
}
