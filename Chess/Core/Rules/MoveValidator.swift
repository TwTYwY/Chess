//
//  MoveValidator.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

protocol MoveValidator {
    func isMoveLegal(_ move: Move, state: GameState) -> Bool
}

final class LegalMoveValidator: MoveValidator {
    private let moveGenerator: MoveGenerator
    private let checkDetector: CheckDetector

    init(moveGenerator: MoveGenerator, checkDetector: CheckDetector) {
        self.moveGenerator = moveGenerator
        self.checkDetector = checkDetector
    }

    func isMoveLegal(_ move: Move, state: GameState) -> Bool {
        guard move.from != move.to else { return false }
        guard let piece = state.board[move.from], piece.color == state.currentTurn else { return false }
        guard move.capturedPiece?.type != .king else { return false }

        let possibleMoves = moveGenerator.possibleMoves(
            for: piece,
            at: move.from,
            board: state.board.cells
        )
        guard possibleMoves.contains(move.to) else { return false }

        var board = state.board
        var movedPiece = piece
        if let promotionType = move.promotionType {
            movedPiece = Piece(type: promotionType, color: piece.color, hasMoved: true)
        } else {
            movedPiece.hasMoved = true
        }
        board[move.from] = nil
        board[move.to] = movedPiece

        return !checkDetector.isKingInCheck(color: piece.color, board: board)
    }
}
