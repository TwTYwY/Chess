//
//  GameContracts.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

protocol GameViewProtocol: AnyObject {
    func render(viewModel: GameViewModel)
}

protocol GamePresenterProtocol: AnyObject {
    func viewDidLoad()
    func didTapCell(at position: BoardPosition)
    func didTapNewGame()
    func didTapSuperPower()
    func didSelectSuperPower(_ power: SuperPowerType)
    func didSelectSuperPowerPiece(_ pieceType: PieceType)
    func didCancelSuperPowerSelection()
}

protocol GameInteractorProtocol: AnyObject {
    func startGame()
    func handleTap(at position: BoardPosition)
    func resetGame()
    func activateCurrentSuperPower()
    func selectSuperPower(_ power: SuperPowerType)
    func prepareSuperPowerSpawn(pieceType: PieceType)
    func cancelSuperPowerSelection()
}

protocol GameInteractorOutput: AnyObject {
    func didUpdateGameState(_ state: GameState)
}
