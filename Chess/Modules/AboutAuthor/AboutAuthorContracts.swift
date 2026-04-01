//
//  AboutAuthorContracts.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

protocol AboutAuthorViewProtocol: AnyObject {
    func render(viewModel: AboutAuthorViewModel)
}

protocol AboutAuthorPresenterProtocol: AnyObject {
    func viewDidLoad()
}

protocol AboutAuthorInteractorProtocol: AnyObject {
    func loadContent()
}

protocol AboutAuthorInteractorOutput: AnyObject {
    func didLoadAuthor(content: AboutAuthorContent)
}
