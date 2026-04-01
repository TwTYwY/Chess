//
//  AboutAuthorViewController.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

struct AboutAuthorViewModel {
    let title: String
    let name: String
    let description: String
    let telegramTitle: String
    let telegramURL: URL?
    let githubTitle: String
    let githubURL: URL?
}

struct AboutAuthorContent {
    let title: String
    let name: String
    let description: String
    let telegramTitle: String
    let telegramURL: URL?
    let githubTitle: String
    let githubURL: URL?
}

final class AboutAuthorViewController: UIViewController, AboutAuthorViewProtocol {
    var presenter: AboutAuthorPresenterProtocol?

    private let cardView = UIView()
    private let nameLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let telegramButton = UIButton(type: .system)
    private let githubButton = UIButton(type: .system)
    private var telegramURL: URL?
    private var githubURL: URL?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        navigationItem.rightBarButtonItem = makeThemeBarButtonItem()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleThemeChanged),
            name: ThemeManager.didChangeNotification,
            object: nil
        )
        presenter?.viewDidLoad()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func render(viewModel: AboutAuthorViewModel) {
        title = viewModel.title
        nameLabel.text = viewModel.name
        descriptionLabel.text = viewModel.description
        telegramButton.setTitle(viewModel.telegramTitle, for: .normal)
        githubButton.setTitle(viewModel.githubTitle, for: .normal)
        telegramURL = viewModel.telegramURL
        githubURL = viewModel.githubURL
    }

    private func setupUI() {
        title = "Об авторе"

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.layer.cornerRadius = 24
        cardView.layer.cornerCurve = .continuous
        cardView.layer.shadowOpacity = 1
        cardView.layer.shadowRadius = 18
        cardView.layer.shadowOffset = CGSize(width: 0, height: 8)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        nameLabel.numberOfLines = 0
        nameLabel.textAlignment = .center

        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.textAlignment = .center

        configure(button: telegramButton, title: "Telegram")
        configure(button: githubButton, title: "GitHub")

        telegramButton.addTarget(self, action: #selector(didTapTelegram), for: .touchUpInside)
        githubButton.addTarget(self, action: #selector(didTapGitHub), for: .touchUpInside)

        view.addSubview(cardView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(descriptionLabel)
        cardView.addSubview(telegramButton)
        cardView.addSubview(githubButton)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 28),
            nameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),

            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 16),
            descriptionLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),

            telegramButton.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 24),
            telegramButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            telegramButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            telegramButton.heightAnchor.constraint(equalToConstant: 52),

            githubButton.topAnchor.constraint(equalTo: telegramButton.bottomAnchor, constant: 12),
            githubButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            githubButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            githubButton.heightAnchor.constraint(equalToConstant: 52),
            githubButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24)
        ])

        applyTheme()
    }

    private func configure(button: UIButton, title: String) {
        button.translatesAutoresizingMaskIntoConstraints = false
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.cornerStyle = .large
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 20, bottom: 14, trailing: 20)
        button.configuration = configuration
    }

    @objc
    private func handleThemeChanged() {
        navigationItem.rightBarButtonItem = makeThemeBarButtonItem()
        applyTheme()
    }

    private func applyTheme() {
        let palette = ThemeManager.shared.palette
        view.backgroundColor = palette.background
        cardView.backgroundColor = palette.cardBackground
        cardView.layer.shadowColor = palette.shadow.cgColor
        nameLabel.textColor = palette.primaryText
        descriptionLabel.textColor = palette.secondaryText

        telegramButton.configuration?.baseBackgroundColor = palette.accent
        telegramButton.configuration?.baseForegroundColor = palette.accentContrast
        githubButton.configuration?.baseBackgroundColor = palette.secondaryCardBackground
        githubButton.configuration?.baseForegroundColor = palette.primaryText
    }

    @objc
    private func didTapTelegram() {
        open(url: telegramURL)
    }

    @objc
    private func didTapGitHub() {
        open(url: githubURL)
    }

    private func open(url: URL?) {
        guard let url else { return }
        UIApplication.shared.open(url)
    }
}
