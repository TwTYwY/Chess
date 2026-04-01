//
//  GameRouter.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import UIKit

protocol GameRouterProtocol: AnyObject {}

final class GameRouter: GameRouterProtocol {
    weak var viewController: UIViewController?
}
