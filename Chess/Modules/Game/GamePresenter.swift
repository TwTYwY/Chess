//
//  GamePresenter.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

final class GamePresenter: GamePresenterProtocol, GameInteractorOutput {
    weak var view: GameViewProtocol?
    var interactor: GameInteractorProtocol?
    var router: GameRouterProtocol?

    func viewDidLoad() {
        interactor?.startGame()
    }

    func didTapCell(at position: BoardPosition) {
        interactor?.handleTap(at: position)
    }

    func didTapNewGame() {
        interactor?.resetGame()
    }

    func didTapSuperPower() {
        interactor?.activateCurrentSuperPower()
    }

    func didSelectSuperPower(_ power: SuperPowerType) {
        interactor?.selectSuperPower(power)
    }

    func didSelectSuperPowerPiece(_ pieceType: PieceType) {
        interactor?.prepareSuperPowerSpawn(pieceType: pieceType)
    }

    func didCancelSuperPowerSelection() {
        interactor?.cancelSuperPowerSelection()
    }

    func didUpdateGameState(_ state: GameState) {
        let boardCells = state.board.cells.enumerated().map { row, cells in
            cells.enumerated().map { col, piece in
                let position = BoardPosition(row: row, col: col)
                let squareStyle = style(
                    for: position,
                    selectedPosition: state.selectedPosition,
                    availableMoves: state.availableMoves
                )

                guard let piece else {
                    return GameCellViewModel(
                        title: state.availableMoves.contains(position) ? "•" : "",
                        titleColor: state.availableMoves.contains(position)
                            ? UIColor(red: 0.19, green: 0.35, blue: 0.54, alpha: 1)
                            : .clear,
                        titleShadowColor: .clear,
                        backgroundColor: squareStyle.backgroundColor,
                        borderColor: squareStyle.borderColor
                    )
                }

                return GameCellViewModel(
                    title: symbol(for: piece.type),
                    titleColor: color(for: piece.color),
                    titleShadowColor: shadowColor(for: piece.color),
                    backgroundColor: squareStyle.backgroundColor,
                    borderColor: squareStyle.borderColor
                )
            }
        }

        let viewModel = GameViewModel(
            title: "Шахматы",
            board: boardCells,
            statusText: statusText(for: state),
            subtitleText: subtitleText(for: state),
            movesText: movesText(for: state.notationHistory),
            isSuperPowerAvailable: state.superPowerState.isSelectionInProgress || state.superPowerState.canUsePower(for: state.currentTurn),
            isSuperPowerPending: state.superPowerState.pendingPower != nil,
            isSuperPowerSelectionInProgress: state.superPowerState.isSelectionInProgress,
            currentSuperPower: state.superPowerState.selectedPower(for: state.currentTurn),
            superPowerButtonTitle: superPowerButtonTitle(for: state)
        )

        view?.render(viewModel: viewModel)
    }

    private func statusText(for state: GameState) -> String {
        if let selectionColor = state.superPowerState.currentSelectionColor {
            return "Выбор суперспособности: \(selectionColor == .white ? "белые" : "чёрные")"
        }

        switch state.status {
        case .ongoing:
            return "Ход: \(state.currentTurn == .white ? "белые" : "чёрные")"
        case .check(let color):
            return "Шах: \(color == .white ? "белым" : "чёрным")"
        case .checkmate(let winner):
            return "Мат. Победили \(winner == .white ? "белые" : "чёрные")"
        case .stalemate:
            return "Пат"
        }
    }

    private func symbol(for type: PieceType) -> String {
        switch type {
        case .king: return "♔"
        case .queen: return "♕"
        case .rook: return "♖"
        case .bishop: return "♗"
        case .knight: return "♘"
        case .pawn: return "♙"
        }
    }

    private func color(for color: PieceColor) -> UIColor {
        switch color {
        case .white:
            return UIColor(red: 0.97, green: 0.95, blue: 0.88, alpha: 1)
        case .black:
            return UIColor(red: 0.12, green: 0.15, blue: 0.18, alpha: 1)
        }
    }

    private func shadowColor(for color: PieceColor) -> UIColor {
        switch color {
        case .white:
            return UIColor.black.withAlphaComponent(0.35)
        case .black:
            return UIColor.white.withAlphaComponent(0.15)
        }
    }

    private func subtitleText(for state: GameState) -> String {
        if let selectionColor = state.superPowerState.currentSelectionColor {
            return selectionColor == .white
                ? "Белые выбирают 1 из 3 суперспособностей. Чёрные, не подглядывайте."
                : "Теперь чёрные выбирают 1 из 3 суперспособностей. Белые, отвернитесь."
        }

        if state.superPowerState.pendingPower == .spawnPiece,
           let pieceType = state.superPowerState.pendingPieceType {
            let legalTargets = state.availableMoves.count
            if legalTargets == 0 {
                return "Суперспособность: для \(localizedName(for: pieceType)) сейчас нет допустимых клеток."
            }

            return "Суперспособность: выбери пустую клетку для \(localizedName(for: pieceType)). Доступно: \(legalTargets)."
        }

        if state.superPowerState.pendingPower == .kingAsQueen {
            return "Суперспособность: выбери клетку, куда король сходит как ферзь."
        }

        if state.superPowerState.pendingPower == .ballisticMissile {
            return "Суперспособность: выбери цель для ракеты. Короля и ферзя уничтожать нельзя."
        }

        if let selectedPosition = state.selectedPosition {
            return "Выбрана \(selectedPosition.algebraicNotation.uppercased()). Доступно ходов: \(state.availableMoves.count)."
        }

        if let lastNotation = state.notationHistory.last {
            return "Последний ход: \(lastNotation)."
        }

        return "Выбери фигуру текущего игрока, затем нажми на допустимую клетку."
    }

    private func superPowerButtonTitle(for state: GameState) -> String {
        if state.superPowerState.isSelectionInProgress {
            return "Выбрать суперспособность"
        }

        if state.superPowerState.pendingPower == .spawnPiece,
           let pendingPieceType = state.superPowerState.pendingPieceType {
            return "Отмена: \(localizedName(for: pendingPieceType))"
        }

        if state.superPowerState.pendingPower == .kingAsQueen {
            return "Отмена: король как ферзь"
        }

        if state.superPowerState.pendingPower == .ballisticMissile {
            return "Отмена: баллистическая ракета"
        }

        if let selectedPower = state.superPowerState.selectedPower(for: state.currentTurn),
           state.superPowerState.canUsePower(for: state.currentTurn) {
            return selectedPower.title
        }

        return "Суперспособность использована"
    }

    private func movesText(for notationHistory: [String]) -> String {
        guard !notationHistory.isEmpty else {
            return "История ходов появится здесь после первого хода."
        }

        var rows: [String] = []
        var moveNumber = 1
        var index = 0

        while index < notationHistory.count {
            let whiteMove = notationHistory[index]
            let blackMove = index + 1 < notationHistory.count ? notationHistory[index + 1] : ""
            rows.append("\(moveNumber). \(whiteMove) \(blackMove)".trimmingCharacters(in: .whitespaces))
            moveNumber += 1
            index += 2
        }

        return rows.joined(separator: "\n")
    }

    private func style(
        for position: BoardPosition,
        selectedPosition: BoardPosition?,
        availableMoves: [BoardPosition]
    ) -> (backgroundColor: UIColor, borderColor: UIColor) {
        if selectedPosition == position {
            return (
                backgroundColor: UIColor(red: 0.98, green: 0.88, blue: 0.48, alpha: 1),
                borderColor: UIColor(red: 0.74, green: 0.53, blue: 0.12, alpha: 1)
            )
        }

        if availableMoves.contains(position) {
            return (
                backgroundColor: UIColor(red: 0.78, green: 0.88, blue: 0.96, alpha: 1),
                borderColor: UIColor(red: 0.28, green: 0.49, blue: 0.72, alpha: 1)
            )
        }

        if (position.row + position.col).isMultiple(of: 2) {
            return (
                backgroundColor: UIColor(red: 0.95, green: 0.90, blue: 0.80, alpha: 1),
                borderColor: UIColor(red: 0.78, green: 0.70, blue: 0.57, alpha: 1)
            )
        }

        return (
            backgroundColor: UIColor(red: 0.53, green: 0.67, blue: 0.52, alpha: 1),
            borderColor: UIColor(red: 0.39, green: 0.51, blue: 0.37, alpha: 1)
        )
    }

    private func localizedName(for type: PieceType) -> String {
        switch type {
        case .king:
            return "короля"
        case .queen:
            return "ферзя"
        case .rook:
            return "ладьи"
        case .bishop:
            return "слона"
        case .knight:
            return "коня"
        case .pawn:
            return "пешки"
        }
    }
}
