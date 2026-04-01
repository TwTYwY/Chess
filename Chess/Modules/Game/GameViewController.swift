//
//  GameViewController.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//
import UIKit

final class GameViewController: UIViewController, GameViewProtocol {

    var presenter: GamePresenterProtocol?

    private var cellViews: [[UIButton]] = []
    private var fileLabels: [UILabel] = []
    private var rankLabels: [UILabel] = []

    private let headerCardView = UIView()
    private let buttonContainerView = UIView()
    private let boardCardView = UIView()
    private let footerCardView = UIView()
    private let statusLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let movesTitleLabel = UILabel()
    private let movesTextView = UITextView()
    private let newGameButton = UIButton(type: .system)
    private let superPowerButton = UIButton(type: .system)
    private let buttonStackView = UIStackView()
    private let boardStackView = UIStackView()
    private let contentStackView = UIStackView()
    private let boardGridContainer = UIStackView()
    private var isSuperPowerAvailable = false
    private var isSuperPowerPending = false
    private var isSuperPowerSelectionInProgress = false
    private var currentSuperPower: SuperPowerType?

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
    
    private func setupUI() {
        title = "Шахматы"

        setupCards()
        setupStatusLabel()
        setupSubtitleLabel()
        setupMovesViews()
        setupButton()
        setupBoard()
        setupLayout()
        applyTheme()
    }

    func render(viewModel: GameViewModel) {
        title = viewModel.title
        statusLabel.text = viewModel.statusText

        for row in 0..<viewModel.board.count {
            for col in 0..<viewModel.board[row].count {
                let cell = viewModel.board[row][col]
                let button = cellViews[row][col]
                button.setTitle(cell.title, for: .normal)
                button.setTitleColor(cell.titleColor, for: .normal)
                button.backgroundColor = cell.backgroundColor
                button.layer.borderColor = cell.borderColor.cgColor
                button.titleLabel?.layer.shadowColor = cell.titleShadowColor.cgColor
            }
        }

        subtitleLabel.text = viewModel.subtitleText
        movesTextView.text = viewModel.movesText
        isSuperPowerAvailable = viewModel.isSuperPowerAvailable
        isSuperPowerPending = viewModel.isSuperPowerPending
        isSuperPowerSelectionInProgress = viewModel.isSuperPowerSelectionInProgress
        currentSuperPower = viewModel.currentSuperPower
        superPowerButton.setTitle(viewModel.superPowerButtonTitle, for: .normal)
        superPowerButton.isEnabled = viewModel.isSuperPowerAvailable || viewModel.isSuperPowerPending
        superPowerButton.alpha = superPowerButton.isEnabled ? 1 : 0.55
    }

    private func setupLayout() {
        contentStackView.axis = .vertical
        contentStackView.spacing = 8
        contentStackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(contentStackView)
        [headerCardView, buttonContainerView, boardCardView, footerCardView].forEach(contentStackView.addArrangedSubview)

        headerCardView.addSubview(statusLabel)
        buttonContainerView.addSubview(buttonStackView)
        buttonStackView.addArrangedSubview(newGameButton)
        buttonStackView.addArrangedSubview(superPowerButton)
        footerCardView.addSubview(subtitleLabel)
        footerCardView.addSubview(movesTitleLabel)
        footerCardView.addSubview(movesTextView)
        boardCardView.addSubview(boardGridContainer)

        [statusLabel, buttonStackView, newGameButton, superPowerButton, subtitleLabel, movesTitleLabel, movesTextView, boardGridContainer].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            contentStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            contentStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            contentStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            contentStackView.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -14),

            statusLabel.topAnchor.constraint(equalTo: headerCardView.topAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: headerCardView.leadingAnchor, constant: 18),
            statusLabel.trailingAnchor.constraint(equalTo: headerCardView.trailingAnchor, constant: -18),
            statusLabel.bottomAnchor.constraint(equalTo: headerCardView.bottomAnchor, constant: -12),

            buttonStackView.topAnchor.constraint(equalTo: buttonContainerView.topAnchor),
            buttonStackView.leadingAnchor.constraint(equalTo: buttonContainerView.leadingAnchor),
            buttonStackView.trailingAnchor.constraint(equalTo: buttonContainerView.trailingAnchor),
            buttonStackView.bottomAnchor.constraint(equalTo: buttonContainerView.bottomAnchor),

            newGameButton.heightAnchor.constraint(equalToConstant: 42),
            superPowerButton.heightAnchor.constraint(equalToConstant: 42),

            boardGridContainer.topAnchor.constraint(equalTo: boardCardView.topAnchor, constant: 12),
            boardGridContainer.leadingAnchor.constraint(equalTo: boardCardView.leadingAnchor, constant: 12),
            boardGridContainer.trailingAnchor.constraint(equalTo: boardCardView.trailingAnchor, constant: -12),
            boardGridContainer.bottomAnchor.constraint(equalTo: boardCardView.bottomAnchor, constant: -12),
            boardStackView.heightAnchor.constraint(equalTo: boardStackView.widthAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: footerCardView.topAnchor, constant: 10),
            subtitleLabel.leadingAnchor.constraint(equalTo: footerCardView.leadingAnchor, constant: 18),
            subtitleLabel.trailingAnchor.constraint(equalTo: footerCardView.trailingAnchor, constant: -18),

            movesTitleLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 10),
            movesTitleLabel.leadingAnchor.constraint(equalTo: footerCardView.leadingAnchor, constant: 18),
            movesTitleLabel.trailingAnchor.constraint(equalTo: footerCardView.trailingAnchor, constant: -18),
            movesTitleLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 20),

            movesTextView.topAnchor.constraint(equalTo: movesTitleLabel.bottomAnchor, constant: 6),
            movesTextView.leadingAnchor.constraint(equalTo: footerCardView.leadingAnchor, constant: 14),
            movesTextView.trailingAnchor.constraint(equalTo: footerCardView.trailingAnchor, constant: -14),
            movesTextView.bottomAnchor.constraint(equalTo: footerCardView.bottomAnchor, constant: -10),
            movesTextView.heightAnchor.constraint(equalToConstant: 64)
        ])
    }

    private func setupCards() {
        [headerCardView, boardCardView, footerCardView].forEach {
            $0.layer.cornerRadius = 22
            $0.layer.cornerCurve = .continuous
            $0.layer.shadowOpacity = 1
            $0.layer.shadowRadius = 18
            $0.layer.shadowOffset = CGSize(width: 0, height: 8)
        }

        buttonContainerView.backgroundColor = .clear
    }

    private func setupStatusLabel() {
        statusLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.adjustsFontSizeToFitWidth = true
        statusLabel.minimumScaleFactor = 0.75
    }

    private func setupSubtitleLabel() {
        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
    }

    private func setupMovesViews() {
        movesTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        movesTitleLabel.text = "Нотация ходов"
        movesTitleLabel.numberOfLines = 1
        movesTitleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        movesTitleLabel.setContentHuggingPriority(.required, for: .vertical)

        movesTextView.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .medium)
        movesTextView.layer.cornerRadius = 14
        movesTextView.isEditable = false
        movesTextView.showsVerticalScrollIndicator = true
        movesTextView.textContainerInset = UIEdgeInsets(top: 8, left: 10, bottom: 8, right: 10)
    }

    private func setupButton() {
        buttonStackView.axis = .vertical
        buttonStackView.spacing = 8

        var configuration = UIButton.Configuration.filled()
        configuration.title = "Новая игра"
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 9, leading: 16, bottom: 9, trailing: 16)
        configuration.cornerStyle = .large
        configuration.background.strokeWidth = 0
        newGameButton.configuration = configuration
        newGameButton.clipsToBounds = false
        newGameButton.layer.cornerCurve = .continuous
        newGameButton.layer.shadowOpacity = 1
        newGameButton.layer.shadowRadius = 10
        newGameButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        newGameButton.configurationUpdateHandler = { button in
            let palette = ThemeManager.shared.palette
            button.configuration?.baseBackgroundColor = button.isHighlighted ? palette.accentPressed : palette.accent
            button.configuration?.baseForegroundColor = palette.accentContrast
        }
        newGameButton.addTarget(self, action: #selector(didTapNewGame), for: .touchUpInside)

        var superPowerConfiguration = UIButton.Configuration.filled()
        superPowerConfiguration.title = "Суперспособность"
        superPowerConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 9, leading: 16, bottom: 9, trailing: 16)
        superPowerConfiguration.cornerStyle = .large
        superPowerButton.configuration = superPowerConfiguration
        superPowerButton.clipsToBounds = false
        superPowerButton.layer.cornerCurve = .continuous
        superPowerButton.layer.shadowOpacity = 1
        superPowerButton.layer.shadowRadius = 10
        superPowerButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        superPowerButton.configurationUpdateHandler = { button in
            let palette = ThemeManager.shared.palette
            button.configuration?.baseBackgroundColor = button.isHighlighted ? palette.secondaryText : palette.secondaryCardBackground
            button.configuration?.baseForegroundColor = palette.primaryText
        }
        superPowerButton.addTarget(self, action: #selector(didTapSuperPower), for: .touchUpInside)
    }

    private func setupBoard() {
        boardGridContainer.axis = .vertical
        boardGridContainer.spacing = 6

        let topFiles = makeFilesStackView()
        let bottomFiles = makeFilesStackView()
        let middleBoardRow = UIStackView()
        middleBoardRow.axis = .horizontal
        middleBoardRow.spacing = 6
        middleBoardRow.alignment = .fill

        let leftRanks = makeRanksStackView()
        let rightRanks = makeRanksStackView()

        boardStackView.axis = .vertical
        boardStackView.spacing = 0
        boardStackView.distribution = .fillEqually
        boardStackView.layer.cornerRadius = 18
        boardStackView.layer.cornerCurve = .continuous
        boardStackView.layer.masksToBounds = true

        for row in 0..<BoardPosition.boardSize {
            let rowStackView = UIStackView()
            rowStackView.axis = .horizontal
            rowStackView.spacing = 0
            rowStackView.distribution = .fillEqually

            var rowViews: [UIButton] = []

            for col in 0..<BoardPosition.boardSize {
                let button = UIButton(type: .system)
                button.tag = row * BoardPosition.boardSize + col
                button.titleLabel?.font = UIFont.systemFont(ofSize: 28, weight: .bold)
                button.titleLabel?.layer.shadowOpacity = 1
                button.titleLabel?.layer.shadowRadius = 2
                button.titleLabel?.layer.shadowOffset = CGSize(width: 0, height: 1)
                button.setTitleColor(.label, for: .normal)
                button.backgroundColor = .clear
                button.layer.borderWidth = 1
                button.addTarget(self, action: #selector(didTapCell(_:)), for: .touchUpInside)

                rowStackView.addArrangedSubview(button)
                rowViews.append(button)
            }

            boardStackView.addArrangedSubview(rowStackView)
            cellViews.append(rowViews)
        }

        middleBoardRow.addArrangedSubview(leftRanks)
        middleBoardRow.addArrangedSubview(boardStackView)
        middleBoardRow.addArrangedSubview(rightRanks)

        boardGridContainer.addArrangedSubview(topFiles)
        boardGridContainer.addArrangedSubview(middleBoardRow)
        boardGridContainer.addArrangedSubview(bottomFiles)
    }

    private func makeFilesStackView() -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually

        for title in ["A", "B", "C", "D", "E", "F", "G", "H"] {
            let label = UILabel()
            label.text = title
            label.textAlignment = .center
            label.font = UIFont.systemFont(ofSize: 12, weight: .bold)
            fileLabels.append(label)
            stackView.addArrangedSubview(label)
        }

        return stackView
    }

    private func makeRanksStackView() -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.widthAnchor.constraint(equalToConstant: 14).isActive = true

        for rank in stride(from: 8, through: 1, by: -1) {
            let label = UILabel()
            label.text = "\(rank)"
            label.textAlignment = .center
            label.font = UIFont.systemFont(ofSize: 12, weight: .bold)
            rankLabels.append(label)
            stackView.addArrangedSubview(label)
        }

        return stackView
    }

    @objc
    private func handleThemeChanged() {
        navigationItem.rightBarButtonItem = makeThemeBarButtonItem()
        applyTheme()
    }

    private func applyTheme() {
        let palette = ThemeManager.shared.palette
        view.backgroundColor = palette.background

        [headerCardView, boardCardView, footerCardView].forEach {
            $0.backgroundColor = palette.cardBackground
            $0.layer.shadowColor = palette.shadow.cgColor
        }

        statusLabel.textColor = palette.primaryText
        subtitleLabel.textColor = palette.secondaryText
        movesTitleLabel.textColor = palette.primaryText
        movesTextView.textColor = palette.primaryText
        movesTextView.backgroundColor = palette.secondaryCardBackground
        movesTextView.keyboardAppearance = ThemeManager.shared.currentTheme == .dark ? .dark : .light

        fileLabels.forEach { $0.textColor = palette.secondaryText }
        rankLabels.forEach { $0.textColor = palette.secondaryText }

        newGameButton.layer.shadowColor = palette.shadow.cgColor
        newGameButton.configuration?.baseBackgroundColor = palette.accent
        newGameButton.configuration?.baseForegroundColor = palette.accentContrast
        superPowerButton.layer.shadowColor = palette.shadow.cgColor
        superPowerButton.configuration?.baseBackgroundColor = palette.secondaryCardBackground
        superPowerButton.configuration?.baseForegroundColor = palette.primaryText
    }

    @objc
    private func didTapCell(_ sender: UIButton) {
        let row = sender.tag / BoardPosition.boardSize
        let col = sender.tag % BoardPosition.boardSize
        presenter?.didTapCell(at: BoardPosition(row: row, col: col))
    }

    @objc
    private func didTapNewGame() {
        presenter?.didTapNewGame()
    }

    @objc
    private func didTapSuperPower() {
        if isSuperPowerPending {
            presenter?.didCancelSuperPowerSelection()
            return
        }

        if isSuperPowerSelectionInProgress {
            presentSuperPowerSelectionSheet()
            return
        }

        guard isSuperPowerAvailable else { return }

        switch currentSuperPower {
        case .spawnPiece:
            presentSpawnPieceSheet()
        case .kingAsQueen, .ballisticMissile:
            presenter?.didTapSuperPower()
        case nil:
            break
        }
    }

    private func presentSuperPowerSelectionSheet() {
        let alert = UIAlertController(
            title: "Выбор суперспособности",
            message: "Выбери 1 из 3 суперспособностей.",
            preferredStyle: .actionSheet
        )

        let options: [SuperPowerType] = [.spawnPiece, .kingAsQueen, .ballisticMissile]
        for power in options {
            alert.addAction(UIAlertAction(title: power.title, style: .default) { [weak self] _ in
                self?.presenter?.didSelectSuperPower(power)
            })
        }

        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        configurePopover(for: alert)
        present(alert, animated: true)
    }

    private func presentSpawnPieceSheet() {
        let alert = UIAlertController(
            title: "Суперспособность",
            message: "Выбери фигуру для появления на доске. Ферзь недоступен.",
            preferredStyle: .actionSheet
        )

        let options: [(String, PieceType)] = [
            ("Ладья", .rook),
            ("Слон", .bishop),
            ("Конь", .knight),
            ("Пешка", .pawn)
        ]

        for (title, pieceType) in options {
            alert.addAction(UIAlertAction(title: title, style: .default) { [weak self] _ in
                self?.presenter?.didSelectSuperPowerPiece(pieceType)
            })
        }

        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        configurePopover(for: alert)
        present(alert, animated: true)
    }

    private func configurePopover(for alert: UIAlertController) {
        if let popover = alert.popoverPresentationController {
            popover.sourceView = superPowerButton
            popover.sourceRect = superPowerButton.bounds
        }
    }
}
