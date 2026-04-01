//
//  GameAssembly.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

final class GameAssembly {
    static func build() -> UIViewController {
        let view = GameViewController()
        let presenter = GamePresenter()
        let moveGenerator = ChessMoveGenerator()
        let checkDetector = CheckDetector(moveGenerator: moveGenerator)
        let moveValidator = LegalMoveValidator(
            moveGenerator: moveGenerator,
            checkDetector: checkDetector
        )
        let superPowerExecutor = SuperPowerExecutor(
            moveGenerator: moveGenerator,
            checkDetector: checkDetector
        )
        let notationBuilder = NotationBuilder()
        let storage = UserDefaultsGameStorage()
        let checkmateDetector = CheckmateDetector(
            moveGenerator: moveGenerator,
            moveValidator: moveValidator
        )
        let interactor = GameInteractor(
            boardFactory: BoardFactory(),
            moveGenerator: moveGenerator,
            moveValidator: moveValidator,
            checkDetector: checkDetector,
            checkmateDetector: checkmateDetector,
            notationBuilder: notationBuilder,
            superPowerExecutor: superPowerExecutor,
            storage: storage
        )
        let router = GameRouter()
        let navigationController = UINavigationController(rootViewController: view)

        view.presenter = presenter

        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router

        interactor.output = presenter
        router.viewController = view

        return navigationController
    }
}
