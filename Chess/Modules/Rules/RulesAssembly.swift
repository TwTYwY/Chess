//
//  RulesAssembly.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

final class RulesAssembly {
    static func build() -> UIViewController {
        let view = RulesViewController()
        let presenter = RulesPresenter()
        let interactor = RulesInteractor()
        let router = RulesRouter()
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
