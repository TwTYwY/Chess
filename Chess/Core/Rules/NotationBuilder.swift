//
//  NotationBuilder.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class NotationBuilder {
    func buildNotation(for move: Move, resultingStatus: GameStatus) -> String {
        let pieceSymbol = symbol(for: move.piece.type)
        let captureMark = move.capturedPiece == nil ? "" : "x"
        let destination = move.to.algebraicNotation.uppercased()
        let originFile = move.from.algebraicNotation.prefix(1).uppercased()
        let promotionSuffix = move.promotionType.map { "=\(symbol(for: $0))" } ?? ""

        let baseNotation: String
        if move.piece.type == .pawn {
            baseNotation = move.capturedPiece == nil
                ? "\(destination)\(promotionSuffix)"
                : "\(originFile)\(captureMark)\(destination)\(promotionSuffix)"
        } else {
            baseNotation = "\(pieceSymbol)\(captureMark)\(destination)"
        }

        switch resultingStatus {
        case .check:
            return "\(baseNotation)+"
        case .checkmate:
            return "\(baseNotation)#"
        default:
            return baseNotation
        }
    }

    private func symbol(for type: PieceType) -> String {
        switch type {
        case .king: return "K"
        case .queen: return "Q"
        case .rook: return "R"
        case .bishop: return "B"
        case .knight: return "N"
        case .pawn: return ""
        }
    }
}
