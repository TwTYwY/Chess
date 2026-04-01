//
//  AboutAuthorAssembly.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

final class AboutAuthorAssembly {
    static func build() -> UIViewController {
        let view = AboutAuthorViewController()
        let presenter = AboutAuthorPresenter()
        let interactor = AboutAuthorInteractor()
        let router = AboutAuthorRouter()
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
