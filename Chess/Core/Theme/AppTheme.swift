//
//  AppTheme.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

enum AppTheme: String {
    case light
    case dark

    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

struct ThemePalette {
    let background: UIColor
    let cardBackground: UIColor
    let secondaryCardBackground: UIColor
    let primaryText: UIColor
    let secondaryText: UIColor
    let accent: UIColor
    let accentPressed: UIColor
    let accentContrast: UIColor
    let border: UIColor
    let shadow: UIColor
    let webBackground: UIColor
    let navBackground: UIColor
    let tabBackground: UIColor

    static func palette(for theme: AppTheme) -> ThemePalette {
        switch theme {
        case .light:
            return ThemePalette(
                background: UIColor(red: 0.93, green: 0.94, blue: 0.90, alpha: 1),
                cardBackground: .white,
                secondaryCardBackground: UIColor(red: 0.96, green: 0.96, blue: 0.93, alpha: 1),
                primaryText: UIColor(red: 0.15, green: 0.19, blue: 0.18, alpha: 1),
                secondaryText: UIColor(red: 0.33, green: 0.37, blue: 0.35, alpha: 1),
                accent: UIColor(red: 0.18, green: 0.34, blue: 0.27, alpha: 1),
                accentPressed: UIColor(red: 0.14, green: 0.28, blue: 0.22, alpha: 1),
                accentContrast: .white,
                border: UIColor.black.withAlphaComponent(0.08),
                shadow: UIColor.black.withAlphaComponent(0.08),
                webBackground: .white,
                navBackground: UIColor(red: 0.93, green: 0.94, blue: 0.90, alpha: 1),
                tabBackground: UIColor(red: 0.95, green: 0.96, blue: 0.92, alpha: 1)
            )
        case .dark:
            return ThemePalette(
                background: UIColor(red: 0.11, green: 0.13, blue: 0.12, alpha: 1),
                cardBackground: UIColor(red: 0.16, green: 0.18, blue: 0.17, alpha: 1),
                secondaryCardBackground: UIColor(red: 0.20, green: 0.22, blue: 0.21, alpha: 1),
                primaryText: UIColor(red: 0.95, green: 0.96, blue: 0.93, alpha: 1),
                secondaryText: UIColor(red: 0.72, green: 0.76, blue: 0.73, alpha: 1),
                accent: UIColor(red: 0.38, green: 0.58, blue: 0.47, alpha: 1),
                accentPressed: UIColor(red: 0.30, green: 0.49, blue: 0.39, alpha: 1),
                accentContrast: UIColor(red: 0.08, green: 0.10, blue: 0.09, alpha: 1),
                border: UIColor.white.withAlphaComponent(0.08),
                shadow: UIColor.black.withAlphaComponent(0.28),
                webBackground: UIColor(red: 0.16, green: 0.18, blue: 0.17, alpha: 1),
                navBackground: UIColor(red: 0.11, green: 0.13, blue: 0.12, alpha: 1),
                tabBackground: UIColor(red: 0.14, green: 0.16, blue: 0.15, alpha: 1)
            )
        }
    }
}

final class ThemeManager {
    static let shared = ThemeManager()
    static let didChangeNotification = Notification.Name("ThemeManager.didChangeNotification")

    private let storageKey = "selected_app_theme"

    private(set) var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: storageKey)
        }
    }

    var palette: ThemePalette {
        ThemePalette.palette(for: currentTheme)
    }

    private init() {
        let savedValue = UserDefaults.standard.string(forKey: storageKey)
        currentTheme = AppTheme(rawValue: savedValue ?? "") ?? .light
    }

    func setTheme(_ theme: AppTheme) {
        guard currentTheme != theme else { return }
        currentTheme = theme
        applyGlobalAppearance()
        applyToConnectedWindows()
        NotificationCenter.default.post(name: Self.didChangeNotification, object: nil)
    }

    func apply(window: UIWindow?) {
        window?.overrideUserInterfaceStyle = currentTheme.interfaceStyle
        applyGlobalAppearance()
    }

    func applyToConnectedWindows() {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .forEach { $0.overrideUserInterfaceStyle = currentTheme.interfaceStyle }
    }

    func applyGlobalAppearance() {
        let palette = palette

        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithOpaqueBackground()
        navigationAppearance.backgroundColor = palette.navBackground
        navigationAppearance.titleTextAttributes = [.foregroundColor: palette.primaryText]
        navigationAppearance.largeTitleTextAttributes = [.foregroundColor: palette.primaryText]
        navigationAppearance.shadowColor = .clear

        UINavigationBar.appearance().standardAppearance = navigationAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationAppearance
        UINavigationBar.appearance().compactAppearance = navigationAppearance
        UINavigationBar.appearance().tintColor = palette.accent

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = palette.tabBackground
        tabAppearance.stackedLayoutAppearance.selected.iconColor = palette.accent
        tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: palette.accent]
        tabAppearance.stackedLayoutAppearance.normal.iconColor = palette.secondaryText
        tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: palette.secondaryText]

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
        UITabBar.appearance().tintColor = palette.accent
        UITabBar.appearance().unselectedItemTintColor = palette.secondaryText
    }
}

extension UIViewController {
    func makeThemeBarButtonItem() -> UIBarButtonItem {
        let currentTheme = ThemeManager.shared.currentTheme
        let lightAction = UIAction(
            title: "Светлая",
            image: UIImage(systemName: "sun.max.fill"),
            state: currentTheme == .light ? .on : .off
        ) { _ in
            ThemeManager.shared.setTheme(.light)
        }

        let darkAction = UIAction(
            title: "Тёмная",
            image: UIImage(systemName: "moon.fill"),
            state: currentTheme == .dark ? .on : .off
        ) { _ in
            ThemeManager.shared.setTheme(.dark)
        }

        return UIBarButtonItem(
            image: UIImage(systemName: "circle.lefthalf.filled"),
            menu: UIMenu(title: "Тема", children: [lightAction, darkAction])
        )
    }
}
