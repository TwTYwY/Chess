//
//  AppRootBuilder.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

enum AppRootBuilder {
    static func build() -> UIViewController {
        let tabBarController = UITabBarController()

        let game = GameAssembly.build()
        game.tabBarItem = UITabBarItem(
            title: "Игра",
            image: UIImage(systemName: "checkerboard.rectangle"),
            selectedImage: UIImage(systemName: "checkerboard.rectangle.fill")
        )

        let rules = RulesAssembly.build()
        rules.tabBarItem = UITabBarItem(
            title: "Правила",
            image: UIImage(systemName: "book"),
            selectedImage: UIImage(systemName: "book.fill")
        )

        let aboutAuthor = AboutAuthorAssembly.build()
        aboutAuthor.tabBarItem = UITabBarItem(
            title: "Автор",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )

        tabBarController.viewControllers = [game, rules, aboutAuthor]
        return tabBarController
    }
}
