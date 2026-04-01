//
//  AboutAuthorInteractor.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//
import UIKit

final class AboutAuthorInteractor: AboutAuthorInteractorProtocol {
    weak var output: AboutAuthorInteractorOutput?

    func loadContent() {
        output?.didLoadAuthor(
            content: AboutAuthorContent(
                title: "Об авторе",
                name: "Anzhelika Ignatova",
                description: """
                Учебный проект по iOS-разработке: 
                приложение для игры в шахматы 
                на одном iPhone устройстве

                Ниже можно открыть Telegram и GitHub автора.
                """,
                telegramTitle: "@TwT_YwY",
                telegramURL: URL(string: "https://t.me/TwT_YwY"),
                githubTitle: "github.com/TwTYwY",
                githubURL: URL(string: "https://github.com/TwTYwY")
            )
        )
    }
}
