//
//  ChessMoveGenerator.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class ChessMoveGenerator: MoveGenerator {
    func possibleMoves(
        for piece: Piece,
        at position: BoardPosition,
        board: [[Piece?]]
    ) -> [BoardPosition] {
        switch piece.type {
        case .pawn:
            return pawnMoves(for: piece, at: position, board: board)
        case .rook:
            return slidingMoves(
                from: position,
                color: piece.color,
                directions: [(1, 0), (-1, 0), (0, 1), (0, -1)],
                board: board
            )
        case .bishop:
            return slidingMoves(
                from: position,
                color: piece.color,
                directions: [(1, 1), (1, -1), (-1, 1), (-1, -1)],
                board: board
            )
        case .queen:
            return slidingMoves(
                from: position,
                color: piece.color,
                directions: [
                    (1, 0), (-1, 0), (0, 1), (0, -1),
                    (1, 1), (1, -1), (-1, 1), (-1, -1)
                ],
                board: board
            )
        case .knight:
            return stepMoves(
                from: position,
                color: piece.color,
                offsets: [
                    (2, 1), (2, -1), (-2, 1), (-2, -1),
                    (1, 2), (1, -2), (-1, 2), (-1, -2)
                ],
                board: board
            )
        case .king:
            return stepMoves(
                from: position,
                color: piece.color,
                offsets: [
                    (-1, -1), (-1, 0), (-1, 1),
                    (0, -1),           (0, 1),
                    (1, -1),  (1, 0),  (1, 1)
                ],
                board: board
            )
        }
    }

    private func pawnMoves(
        for piece: Piece,
        at position: BoardPosition,
        board: [[Piece?]]
    ) -> [BoardPosition] {
        var moves: [BoardPosition] = []
        let direction = piece.color == .white ? -1 : 1
        let startRow = piece.color == .white ? 6 : 1

        let oneStep = BoardPosition(row: position.row + direction, col: position.col)
        if isEmpty(oneStep, board: board) {
            moves.append(oneStep)

            let twoStep = BoardPosition(row: position.row + (2 * direction), col: position.col)
            if position.row == startRow, isEmpty(twoStep, board: board) {
                moves.append(twoStep)
            }
        }

        for offset in [-1, 1] {
            let diagonal = BoardPosition(row: position.row + direction, col: position.col + offset)
            guard diagonal.isValid, let target = pieceAt(diagonal, board: board) else { continue }
            if target.color != piece.color {
                moves.append(diagonal)
            }
        }

        return moves.filter(\.isValid)
    }

    private func slidingMoves(
        from position: BoardPosition,
        color: PieceColor,
        directions: [(Int, Int)],
        board: [[Piece?]]
    ) -> [BoardPosition] {
        var moves: [BoardPosition] = []

        for (rowStep, colStep) in directions {
            var currentRow = position.row + rowStep
            var currentCol = position.col + colStep

            while true {
                let candidate = BoardPosition(row: currentRow, col: currentCol)
                guard candidate.isValid else { break }

                if let piece = pieceAt(candidate, board: board) {
                    if piece.color != color {
                        moves.append(candidate)
                    }
                    break
                }

                moves.append(candidate)
                currentRow += rowStep
                currentCol += colStep
            }
        }

        return moves
    }

    private func stepMoves(
        from position: BoardPosition,
        color: PieceColor,
        offsets: [(Int, Int)],
        board: [[Piece?]]
    ) -> [BoardPosition] {
        offsets.compactMap { rowOffset, colOffset in
            let candidate = BoardPosition(row: position.row + rowOffset, col: position.col + colOffset)
            guard candidate.isValid else { return nil }

            if let piece = pieceAt(candidate, board: board), piece.color == color {
                return nil
            }

            return candidate
        }
    }

    private func isEmpty(_ position: BoardPosition, board: [[Piece?]]) -> Bool {
        position.isValid && pieceAt(position, board: board) == nil
    }

    private func pieceAt(_ position: BoardPosition, board: [[Piece?]]) -> Piece? {
        guard position.isValid else { return nil }
        return board[position.row][position.col]
    }
}
