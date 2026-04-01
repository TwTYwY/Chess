//
//  CheckmateDetector.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class CheckmateDetector {
    private let moveGenerator: MoveGenerator
    private let moveValidator: MoveValidator

    init(moveGenerator: MoveGenerator, moveValidator: MoveValidator) {
        self.moveGenerator = moveGenerator
        self.moveValidator = moveValidator
    }

    func hasAnyLegalMove(for color: PieceColor, state: GameState) -> Bool {
        for row in 0..<BoardPosition.boardSize {
            for col in 0..<BoardPosition.boardSize {
                let from = BoardPosition(row: row, col: col)
                guard let piece = state.board[from], piece.color == color else { continue }

                let moves = moveGenerator.possibleMoves(
                    for: piece,
                    at: from,
                    board: state.board.cells
                )

                for to in moves {
                    let move = Move(
                        from: from,
                        to: to,
                        piece: piece,
                        capturedPiece: state.board[to],
                        promotionType: promotionType(for: piece, destination: to)
                    )

                    if moveValidator.isMoveLegal(move, state: state) {
                        return true
                    }
                }
            }
        }

        return false
    }

    private func promotionType(for piece: Piece, destination: BoardPosition) -> PieceType? {
        guard piece.type == .pawn else { return nil }
        let promotionRow = piece.color == .white ? 0 : 7
        return destination.row == promotionRow ? .queen : nil
    }
}
