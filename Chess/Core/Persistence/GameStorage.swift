//
//  GameStorage.swift
//  Chess
//
//  Created by Anzhelika Ignatova on 01.04.2026.
//

import Foundation

protocol GameStorage {
    func loadGame() -> GameSnapshot?
    func saveGame(_ snapshot: GameSnapshot)
    func clearGame()
}

final class UserDefaultsGameStorage: GameStorage {
    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let storageKey = "saved_chess_game"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadGame() -> GameSnapshot? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        return try? decoder.decode(GameSnapshot.self, from: data)
    }

    func saveGame(_ snapshot: GameSnapshot) {
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: storageKey)
    }

    func clearGame() {
        defaults.removeObject(forKey: storageKey)
    }
}
