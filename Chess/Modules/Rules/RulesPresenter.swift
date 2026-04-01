//
//  RulesPresenter.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class RulesPresenter: RulesPresenterProtocol, RulesInteractorOutput {
    weak var view: RulesViewProtocol?
    var interactor: RulesInteractorProtocol?
    var router: RulesRouterProtocol?

    func viewDidLoad() {
        interactor?.loadContent()
    }

    func didLoadRules(content: RulesContent) {
        view?.render(
            viewModel: RulesViewModel(
                title: content.title,
                text: content.fallbackText,
                sourceURL: content.sourceURL,
                sourceTitle: content.sourceTitle
            )
        )
    }
}
