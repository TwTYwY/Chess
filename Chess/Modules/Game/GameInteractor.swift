//
//  GameInteractor.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class GameInteractor: GameInteractorProtocol {

    weak var output: GameInteractorOutput?

    private let boardFactory: BoardFactory
    private let moveGenerator: MoveGenerator
    private let moveValidator: MoveValidator
    private let checkDetector: CheckDetector
    private let checkmateDetector: CheckmateDetector
    private let notationBuilder: NotationBuilder
    private let superPowerExecutor: SuperPowerExecutor
    private let storage: GameStorage
    private var state: GameState?

    init(
        boardFactory: BoardFactory,
        moveGenerator: MoveGenerator,
        moveValidator: MoveValidator,
        checkDetector: CheckDetector,
        checkmateDetector: CheckmateDetector,
        notationBuilder: NotationBuilder,
        superPowerExecutor: SuperPowerExecutor,
        storage: GameStorage
    ) {
        self.boardFactory = boardFactory
        self.moveGenerator = moveGenerator
        self.moveValidator = moveValidator
        self.checkDetector = checkDetector
        self.checkmateDetector = checkmateDetector
        self.notationBuilder = notationBuilder
        self.superPowerExecutor = superPowerExecutor
        self.storage = storage
    }

    func startGame() {
        if let savedState = loadSavedState() {
            let restoredState = updatedStatus(for: savedState)
            self.state = restoredState
            output?.didUpdateGameState(restoredState)
            return
        }

        let board = boardFactory.makeInitialBoard()
        let state = GameState(
            board: board,
            currentTurn: .white,
            selectedPosition: nil,
            availableMoves: [],
            moves: [],
            notationHistory: [],
            status: .ongoing,
            superPowerState: SuperPowerState()
        )
        let initialState = updatedStatus(for: state)
        self.state = initialState
        save(state: initialState)
        output?.didUpdateGameState(initialState)
    }

    func handleTap(at position: BoardPosition) {
        guard var state else { return }
        guard !state.superPowerState.isSelectionInProgress else { return }
        guard state.status != .checkmate(.white),
              state.status != .checkmate(.black),
              state.status != .stalemate else { return }

        if let pendingPower = state.superPowerState.pendingPower {
            handlePendingSuperPower(pendingPower, tapAt: position, state: &state)
        } else if state.availableMoves.contains(position) {
            performMove(to: position, state: &state)
        } else {
            updateSelection(at: position, state: &state)
        }

        self.state = state
        if state.selectedPosition == nil {
            save(state: state)
        }
        output?.didUpdateGameState(state)
    }

    func resetGame() {
        storage.clearGame()
        startGame()
    }

    func activateCurrentSuperPower() {
        guard var state else { return }
        guard !state.superPowerState.isSelectionInProgress else { return }
        guard state.status != .checkmate(.white),
              state.status != .checkmate(.black),
              state.status != .stalemate else { return }
        guard state.superPowerState.canUsePower(for: state.currentTurn) else { return }
        guard let selectedPower = state.superPowerState.selectedPower(for: state.currentTurn) else { return }

        state.selectedPosition = nil
        state.availableMoves = []
        state.superPowerState.clearPendingSelection()

        switch selectedPower {
        case .spawnPiece:
            self.state = state
            output?.didUpdateGameState(state)
            return
        case .kingAsQueen:
            if let kingMove = superPowerExecutor.legalKingAsQueenMoves(
                for: state.currentTurn,
                board: state.board
            ) {
                state.superPowerState.pendingPower = .kingAsQueen
                state.superPowerState.pendingSourcePosition = kingMove.source
                state.selectedPosition = kingMove.source
                state.availableMoves = kingMove.moves
            }
        case .ballisticMissile:
            state.superPowerState.pendingPower = .ballisticMissile
            state.availableMoves = superPowerExecutor.legalMissileTargets(
                for: state.currentTurn,
                board: state.board
            )
        }

        self.state = state
        output?.didUpdateGameState(state)
    }

    func selectSuperPower(_ power: SuperPowerType) {
        guard var state else { return }
        guard let selectionColor = state.superPowerState.currentSelectionColor else { return }

        state.superPowerState.selectPower(power, for: selectionColor)
        state.superPowerState.clearPendingSelection()
        state.selectedPosition = nil
        state.availableMoves = []
        self.state = state
        save(state: state)
        output?.didUpdateGameState(state)
    }

    func prepareSuperPowerSpawn(pieceType: PieceType) {
        guard var state else { return }
        guard !state.superPowerState.isSelectionInProgress else { return }
        guard state.status != .checkmate(.white),
              state.status != .checkmate(.black),
              state.status != .stalemate else { return }
        guard state.superPowerState.selectedPower(for: state.currentTurn) == .spawnPiece else { return }
        guard state.superPowerState.canUsePower(for: state.currentTurn) else { return }
        guard superPowerExecutor.allowedSpawnPieceTypes.contains(pieceType) else { return }

        state.selectedPosition = nil
        state.superPowerState.pendingPower = .spawnPiece
        state.superPowerState.pendingPieceType = pieceType
        state.availableMoves = superPowerExecutor.legalSpawnTargets(
            for: state.currentTurn,
            pieceType: pieceType,
            board: state.board
        )

        self.state = state
        output?.didUpdateGameState(state)
    }

    func cancelSuperPowerSelection() {
        guard var state else { return }
        guard !state.superPowerState.isSelectionInProgress else { return }
        state.superPowerState.clearPendingSelection()
        state.selectedPosition = nil
        state.availableMoves = []
        self.state = state
        output?.didUpdateGameState(state)
    }

    private func updateSelection(at position: BoardPosition, state: inout GameState) {
        guard let piece = state.board[position], piece.color == state.currentTurn else {
            state.selectedPosition = nil
            state.availableMoves = []
            return
        }

        if state.selectedPosition == position {
            state.selectedPosition = nil
            state.availableMoves = []
            return
        }

        let candidateMoves = moveGenerator.possibleMoves(
            for: piece,
            at: position,
            board: state.board.cells
        )
        let legalMoves = candidateMoves.filter { destination in
            moveValidator.isMoveLegal(
                Move(
                    from: position,
                    to: destination,
                    piece: piece,
                    capturedPiece: state.board[destination],
                    promotionType: promotionType(for: piece, destination: destination)
                ),
                state: state
            )
        }

        state.selectedPosition = position
        state.availableMoves = legalMoves
    }

    private func performMove(to destination: BoardPosition, state: inout GameState) {
        guard
            let source = state.selectedPosition,
            let originalPiece = state.board[source]
        else {
            return
        }

        let capturedPiece = state.board[destination]
        var movingPiece = originalPiece
        let promotionType = promotionType(for: originalPiece, destination: destination)
        if let promotionType {
            movingPiece = Piece(type: promotionType, color: movingPiece.color, hasMoved: true)
        } else {
            movingPiece.hasMoved = true
        }

        state.board[source] = nil
        state.board[destination] = movingPiece
        let move = Move(
            from: source,
            to: destination,
            piece: originalPiece,
            capturedPiece: capturedPiece,
            promotionType: promotionType
        )
        state.moves.append(move)
        state.currentTurn = state.currentTurn.opposite
        state.selectedPosition = nil
        state.availableMoves = []
        state = updatedStatus(for: state)
        state.notationHistory.append(
            notationBuilder.buildNotation(for: move, resultingStatus: state.status)
        )
    }

    private func performSuperPowerSpawn(
        pieceType: PieceType,
        to destination: BoardPosition,
        state: inout GameState
    ) {
        guard state.board[destination] == nil else { return }

        state.board[destination] = Piece(type: pieceType, color: state.currentTurn, hasMoved: true)
        let currentPlayer = state.currentTurn
        state.superPowerState.consumePower(for: currentPlayer)
        state.superPowerState.clearPendingSelection()
        state.selectedPosition = nil
        state.availableMoves = []
        state.currentTurn = currentPlayer.opposite
        state = updatedStatus(for: state)
        state.notationHistory.append(
            superPowerExecutor.notation(for: pieceType, at: destination)
        )
    }

    private func performKingAsQueenMove(to destination: BoardPosition, state: inout GameState) {
        guard
            let source = state.superPowerState.pendingSourcePosition,
            let king = state.board[source]
        else {
            return
        }

        let currentPlayer = state.currentTurn
        state.board[source] = nil
        state.board[destination] = Piece(type: .king, color: king.color, hasMoved: true)
        state.superPowerState.consumePower(for: currentPlayer)
        state.superPowerState.clearPendingSelection()
        state.selectedPosition = nil
        state.availableMoves = []
        state.currentTurn = currentPlayer.opposite
        state = updatedStatus(for: state)
        state.notationHistory.append(
            superPowerExecutor.kingAsQueenNotation(from: source, to: destination)
        )
    }

    private func performBallisticMissile(at destination: BoardPosition, state: inout GameState) {
        guard let targetPiece = state.board[destination] else { return }
        guard targetPiece.type != .king, targetPiece.type != .queen else { return }

        let currentPlayer = state.currentTurn
        state.board[destination] = nil
        state.superPowerState.consumePower(for: currentPlayer)
        state.superPowerState.clearPendingSelection()
        state.selectedPosition = nil
        state.availableMoves = []
        state.currentTurn = currentPlayer.opposite
        state = updatedStatus(for: state)
        state.notationHistory.append(
            superPowerExecutor.missileNotation(at: destination)
        )
    }

    private func handlePendingSuperPower(
        _ power: SuperPowerType,
        tapAt position: BoardPosition,
        state: inout GameState
    ) {
        if state.availableMoves.contains(position) {
            switch power {
            case .spawnPiece:
                if let pendingPieceType = state.superPowerState.pendingPieceType {
                    performSuperPowerSpawn(pieceType: pendingPieceType, to: position, state: &state)
                }
            case .kingAsQueen:
                performKingAsQueenMove(to: position, state: &state)
            case .ballisticMissile:
                performBallisticMissile(at: position, state: &state)
            }
            return
        }

        state.superPowerState.clearPendingSelection()
        state.selectedPosition = nil
        state.availableMoves = []
        updateSelection(at: position, state: &state)
    }

    private func updatedStatus(for state: GameState) -> GameState {
        var updatedState = state
        let playerToMove = updatedState.currentTurn
        let inCheck = checkDetector.isKingInCheck(color: playerToMove, board: updatedState.board)
        let hasLegalMove = checkmateDetector.hasAnyLegalMove(for: playerToMove, state: updatedState)

        if inCheck && !hasLegalMove {
            updatedState.status = .checkmate(playerToMove.opposite)
        } else if !inCheck && !hasLegalMove {
            updatedState.status = .stalemate
        } else if inCheck {
            updatedState.status = .check(playerToMove)
        } else {
            updatedState.status = .ongoing
        }

        return updatedState
    }

    private func loadSavedState() -> GameState? {
        guard let snapshot = storage.loadGame() else { return nil }

        return GameState(
            board: snapshot.board,
            currentTurn: snapshot.currentTurn,
            selectedPosition: nil,
            availableMoves: [],
            moves: snapshot.moves,
            notationHistory: snapshot.notationHistory,
            status: snapshot.status,
            superPowerState: snapshot.superPowerState
        )
    }

    private func save(state: GameState) {
        storage.saveGame(
            GameSnapshot(
                board: state.board,
                currentTurn: state.currentTurn,
                moves: state.moves,
                notationHistory: state.notationHistory,
                status: state.status,
                superPowerState: state.superPowerState
            )
        )
    }

    private func promotionType(for piece: Piece, destination: BoardPosition) -> PieceType? {
        guard piece.type == .pawn else { return nil }
        let promotionRow = piece.color == .white ? 0 : 7
        return destination.row == promotionRow ? .queen : nil
    }
}
