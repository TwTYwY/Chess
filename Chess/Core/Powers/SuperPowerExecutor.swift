//
//  SuperPowerExecutor.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class SuperPowerExecutor {
    private let moveGenerator: MoveGenerator
    private let checkDetector: CheckDetector

    init(moveGenerator: MoveGenerator, checkDetector: CheckDetector) {
        self.moveGenerator = moveGenerator
        self.checkDetector = checkDetector
    }

    var allowedSpawnPieceTypes: [PieceType] {
        [.rook, .bishop, .knight, .pawn]
    }

    func legalSpawnTargets(
        for color: PieceColor,
        pieceType: PieceType,
        board: ChessBoard
    ) -> [BoardPosition] {
        var positions: [BoardPosition] = []

        for row in 0..<BoardPosition.boardSize {
            for col in 0..<BoardPosition.boardSize {
                let position = BoardPosition(row: row, col: col)

                guard board[position] == nil else { continue }
                guard canPlace(pieceType: pieceType, at: position) else { continue }

                var updatedBoard = board
                updatedBoard[position] = Piece(type: pieceType, color: color, hasMoved: true)

                if !checkDetector.isKingInCheck(color: color, board: updatedBoard) {
                    positions.append(position)
                }
            }
        }

        return positions
    }

    func legalKingAsQueenMoves(
        for color: PieceColor,
        board: ChessBoard
    ) -> (source: BoardPosition, moves: [BoardPosition])? {
        guard let kingPosition = findPiecePosition(type: .king, color: color, board: board) else {
            return nil
        }

        let queenLikeMoves = moveGenerator.possibleMoves(
            for: Piece(type: .queen, color: color),
            at: kingPosition,
            board: board.cells
        )

        let legalMoves = queenLikeMoves.filter { destination in
            guard board[destination]?.type != .king else { return false }
            var updatedBoard = board
            updatedBoard[kingPosition] = nil
            updatedBoard[destination] = Piece(type: .king, color: color, hasMoved: true)
            return !checkDetector.isKingInCheck(color: color, board: updatedBoard)
        }

        return (source: kingPosition, moves: legalMoves)
    }

    func legalMissileTargets(
        for color: PieceColor,
        board: ChessBoard
    ) -> [BoardPosition] {
        var positions: [BoardPosition] = []

        for row in 0..<BoardPosition.boardSize {
            for col in 0..<BoardPosition.boardSize {
                let position = BoardPosition(row: row, col: col)
                guard let piece = board[position], piece.color != color else { continue }
                guard piece.type != .king, piece.type != .queen else { continue }

                var updatedBoard = board
                updatedBoard[position] = nil

                if !checkDetector.isKingInCheck(color: color, board: updatedBoard) {
                    positions.append(position)
                }
            }
        }

        return positions
    }

    func notation(for pieceType: PieceType, at position: BoardPosition) -> String {
        "SP:\(symbol(for: pieceType))@\(position.algebraicNotation.uppercased())"
    }

    func kingAsQueenNotation(from: BoardPosition, to: BoardPosition) -> String {
        "SQ:K\(from.algebraicNotation.uppercased())-\(to.algebraicNotation.uppercased())"
    }

    func missileNotation(at position: BoardPosition) -> String {
        "BR:@\(position.algebraicNotation.uppercased())"
    }

    private func canPlace(pieceType: PieceType, at position: BoardPosition) -> Bool {
        guard pieceType == .pawn else { return true }
        return position.row != 0 && position.row != BoardPosition.boardSize - 1
    }

    private func symbol(for type: PieceType) -> String {
        switch type {
        case .king: return "K"
        case .queen: return "Q"
        case .rook: return "R"
        case .bishop: return "B"
        case .knight: return "N"
        case .pawn: return "P"
        }
    }

    private func findPiecePosition(
        type: PieceType,
        color: PieceColor,
        board: ChessBoard
    ) -> BoardPosition? {
        for row in 0..<BoardPosition.boardSize {
            for col in 0..<BoardPosition.boardSize {
                let position = BoardPosition(row: row, col: col)
                guard let piece = board[position] else { continue }
                if piece.type == type, piece.color == color {
                    return position
                }
            }
        }

        return nil
    }
}
