//
//  AboutAuthorPresenter.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

final class AboutAuthorPresenter: AboutAuthorPresenterProtocol, AboutAuthorInteractorOutput {
    weak var view: AboutAuthorViewProtocol?
    var interactor: AboutAuthorInteractorProtocol?
    var router: AboutAuthorRouterProtocol?

    func viewDidLoad() {
        interactor?.loadContent()
    }

    func didLoadAuthor(content: AboutAuthorContent) {
        view?.render(
            viewModel: AboutAuthorViewModel(
                title: content.title,
                name: content.name,
                description: content.description,
                telegramTitle: content.telegramTitle,
                telegramURL: content.telegramURL,
                githubTitle: content.githubTitle,
                githubURL: content.githubURL
            )
        )
    }
}
