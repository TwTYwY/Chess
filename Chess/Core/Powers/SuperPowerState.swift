//
//  SuperPowerState.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

struct SuperPowerState: Codable, Equatable {
    var whiteSelectedPower: SuperPowerType?
    var blackSelectedPower: SuperPowerType?
    var currentSelectionColor: PieceColor? = .white
    var whitePowerAvailable: Bool = true
    var blackPowerAvailable: Bool = true
    var pendingPower: SuperPowerType?
    var pendingPieceType: PieceType?
    var pendingSourcePosition: BoardPosition?

    var isSelectionInProgress: Bool {
        currentSelectionColor != nil
    }

    func selectedPower(for color: PieceColor) -> SuperPowerType? {
        switch color {
        case .white:
            return whiteSelectedPower
        case .black:
            return blackSelectedPower
        }
    }

    func canUsePower(for color: PieceColor) -> Bool {
        guard selectedPower(for: color) != nil else { return false }
        switch color {
        case .white:
            return whitePowerAvailable
        case .black:
            return blackPowerAvailable
        }
    }

    mutating func selectPower(_ power: SuperPowerType, for color: PieceColor) {
        switch color {
        case .white:
            whiteSelectedPower = power
            currentSelectionColor = .black
        case .black:
            blackSelectedPower = power
            currentSelectionColor = nil
        }
    }

    mutating func consumePower(for color: PieceColor) {
        switch color {
        case .white:
            whitePowerAvailable = false
        case .black:
            blackPowerAvailable = false
        }
    }

    mutating func clearPendingSelection() {
        pendingPower = nil
        pendingPieceType = nil
        pendingSourcePosition = nil
    }
}
