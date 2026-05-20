import Foundation

// Hält den Highscore (persistent)
// und den ausgewählten Charakter (pro App Lauf)
class GameData {
    static var highscore: Int {
        get { UserDefaults.standard.integer(forKey: "highscore") }
        set { UserDefaults.standard.set(newValue, forKey: "highscore") }
    }
    static var selectedCharacter: String = "john" //default charakter
}
