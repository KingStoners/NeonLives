
import SwiftUI

@MainActor
final class GameState: ObservableObject {

    @Published var money = 2500
    @Published var energy = 100
    @Published var relationship = 50
    @Published var reputation = 0
    @Published var day = 1

    @Published var movement = CGPoint.zero

    @Published var notification = "Welcome to Neon City"

    private let saveKey = "NEON_LIVES_SAVE"

    init() {
        load()
    }

    func work() {
        guard energy >= 15 else {
            notification = "You're too exhausted."
            return
        }

        money += 180
        energy -= 15
        reputation += 2
        notification = "Shift completed. +$180"
        save()
    }

    func cook() {
        energy = min(100, energy + 10)
        relationship = min(100, relationship + 3)
        notification = "Dinner prepared together."
        save()
    }

    func clean() {
        relationship = min(100, relationship + 2)
        notification = "Apartment cleaned."
        save()
    }

    func talk() {
        relationship = min(100, relationship + 5)
        notification = "You spent time together."
        save()
    }

    func sleep() {
        energy = 100
        day += 1
        notification = "A new day begins."
        save()
    }

    func save() {
        let data: [String: Int] = [
            "money": money,
            "energy": energy,
            "relationship": relationship,
            "reputation": reputation,
            "day": day
        ]

        UserDefaults.standard.set(data, forKey: saveKey)
    }

    func load() {
        guard let data = UserDefaults.standard.dictionary(
            forKey: saveKey
        ) else { return }

        money = data["money"] as? Int ?? 2500
        energy = data["energy"] as? Int ?? 100
        relationship = data["relationship"] as? Int ?? 50
        reputation = data["reputation"] as? Int ?? 0
        day = data["day"] as? Int ?? 1
    }
}
