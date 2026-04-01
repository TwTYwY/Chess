//
//  GameViewModel.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

struct GameCellViewModel {
    let title: String
    let titleColor: UIColor
    let titleShadowColor: UIColor
    let backgroundColor: UIColor
    let borderColor: UIColor
}

struct GameViewModel {
    let title: String
    let board: [[GameCellViewModel]]
    let statusText: String
    let subtitleText: String
    let movesText: String
    let isSuperPowerAvailable: Bool
    let isSuperPowerPending: Bool
    let isSuperPowerSelectionInProgress: Bool
    let currentSuperPower: SuperPowerType?
    let superPowerButtonTitle: String
}
