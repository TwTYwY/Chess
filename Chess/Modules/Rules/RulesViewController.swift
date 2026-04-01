//
//  RulesViewController.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit
import WebKit

struct RulesViewModel {
    let title: String
    let text: String
    let sourceURL: URL?
    let sourceTitle: String
}

struct RulesContent {
    let title: String
    let sourceTitle: String
    let sourceURL: URL?
    let fallbackText: String
}

final class RulesViewController: UIViewController, RulesViewProtocol {
    var presenter: RulesPresenterProtocol?

    private let headerCardView = UIView()
    private let contentCardView = UIView()
    private let headerLabel = UILabel()
    private let sourceLabel = UILabel()
    private let textView = UITextView()
    private let webView = WKWebView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private var currentSourceURL: URL?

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

    func render(viewModel: RulesViewModel) {
        title = viewModel.title
        textView.text = viewModel.text
        sourceLabel.text = "Источник: \(viewModel.sourceTitle)"
        currentSourceURL = viewModel.sourceURL

        if let sourceURL = viewModel.sourceURL {
            activityIndicator.startAnimating()
            webView.isHidden = false
            webView.load(URLRequest(url: sourceURL))
        } else {
            showFallback()
        }
    }

    private func setupUI() {
        title = "Правила"

        [headerCardView, contentCardView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.layer.cornerRadius = 22
            $0.layer.cornerCurve = .continuous
            $0.layer.shadowOpacity = 1
            $0.layer.shadowRadius = 18
            $0.layer.shadowOffset = CGSize(width: 0, height: 8)
        }

        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        headerLabel.text = "Правила игры"

        sourceLabel.translatesAutoresizingMaskIntoConstraints = false
        sourceLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        sourceLabel.numberOfLines = 0

        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.font = .preferredFont(forTextStyle: .body)
        textView.isEditable = false
        textView.isHidden = true
        textView.layer.cornerRadius = 18
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)

        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.layer.cornerRadius = 18
        webView.layer.masksToBounds = true

        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true

        view.addSubview(headerCardView)
        view.addSubview(contentCardView)
        headerCardView.addSubview(headerLabel)
        headerCardView.addSubview(sourceLabel)
        contentCardView.addSubview(webView)
        contentCardView.addSubview(textView)
        contentCardView.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            headerCardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            headerCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            headerLabel.topAnchor.constraint(equalTo: headerCardView.topAnchor, constant: 18),
            headerLabel.leadingAnchor.constraint(equalTo: headerCardView.leadingAnchor, constant: 18),
            headerLabel.trailingAnchor.constraint(equalTo: headerCardView.trailingAnchor, constant: -18),

            sourceLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 8),
            sourceLabel.leadingAnchor.constraint(equalTo: headerCardView.leadingAnchor, constant: 18),
            sourceLabel.trailingAnchor.constraint(equalTo: headerCardView.trailingAnchor, constant: -18),
            sourceLabel.bottomAnchor.constraint(equalTo: headerCardView.bottomAnchor, constant: -18),

            contentCardView.topAnchor.constraint(equalTo: headerCardView.bottomAnchor, constant: 12),
            contentCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            contentCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            contentCardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),

            webView.topAnchor.constraint(equalTo: contentCardView.topAnchor, constant: 14),
            webView.leadingAnchor.constraint(equalTo: contentCardView.leadingAnchor, constant: 14),
            webView.trailingAnchor.constraint(equalTo: contentCardView.trailingAnchor, constant: -14),
            webView.bottomAnchor.constraint(equalTo: contentCardView.bottomAnchor, constant: -14),

            textView.topAnchor.constraint(equalTo: contentCardView.topAnchor, constant: 14),
            textView.leadingAnchor.constraint(equalTo: contentCardView.leadingAnchor, constant: 14),
            textView.trailingAnchor.constraint(equalTo: contentCardView.trailingAnchor, constant: -14),
            textView.bottomAnchor.constraint(equalTo: contentCardView.bottomAnchor, constant: -14),

            activityIndicator.centerXAnchor.constraint(equalTo: webView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: webView.centerYAnchor)
        ])

        applyTheme()
    }

    private func showFallback() {
        activityIndicator.stopAnimating()
        webView.isHidden = true
        textView.isHidden = false
    }

    @objc
    private func handleThemeChanged() {
        navigationItem.rightBarButtonItem = makeThemeBarButtonItem()
        applyTheme()
    }

    private func applyTheme() {
        let palette = ThemeManager.shared.palette
        view.backgroundColor = palette.background

        [headerCardView, contentCardView].forEach {
            $0.backgroundColor = palette.cardBackground
            $0.layer.shadowColor = palette.shadow.cgColor
        }

        headerLabel.textColor = palette.primaryText
        sourceLabel.textColor = palette.secondaryText
        textView.textColor = palette.primaryText
        textView.backgroundColor = palette.secondaryCardBackground
        textView.keyboardAppearance = ThemeManager.shared.currentTheme == .dark ? .dark : .light
        webView.scrollView.backgroundColor = palette.webBackground
        webView.backgroundColor = palette.webBackground
        webView.isOpaque = false
        activityIndicator.color = palette.accent
    }
}

extension RulesViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        activityIndicator.stopAnimating()
        textView.isHidden = true
        webView.isHidden = false
    }

    func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation!,
        withError error: Error
    ) {
        showFallback()
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        showFallback()
    }
}
