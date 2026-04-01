//
//  RulesContracts.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

protocol RulesViewProtocol: AnyObject {
    func render(viewModel: RulesViewModel)
}

protocol RulesPresenterProtocol: AnyObject {
    func viewDidLoad()
}

protocol RulesInteractorProtocol: AnyObject {
    func loadContent()
}

protocol RulesInteractorOutput: AnyObject {
    func didLoadRules(content: RulesContent)
}
