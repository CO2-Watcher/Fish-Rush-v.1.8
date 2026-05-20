import SpriteKit

// MARK: - Physik

// Jede kategorie bekommt ein eigenes Bit
struct PhysicsCategory {
    static let none: UInt32      = 0
    static let player: UInt32    = 1
    static let deadly: UInt32    = 2
    static let slowing: UInt32   = 4
    static let shell: UInt32     = 8
    static let edge: UInt32      = 16
}

// MARK: - Spielparameter

enum GameConfig {

    static let laneCount: Int = 3

    // Start-Tempo -> wie schnell es pro Sekunde steigt
    static let baseScrollSpeed: CGFloat = 350.0
    static let scrollSpeedIncrease: CGFloat = 5.0

    // Wenn man Seegras/koralle berührt -> Verlangsamung
    static let slowdownFactor: CGFloat = 0.5
    static let slowdownDuration: TimeInterval = 2.5

    // Wann das nächste Hindernis kommt
    static let minObstacleInterval: TimeInterval = 0.7
    static let maxObstacleInterval: TimeInterval = 1.6

    // Hai/Anglerfisch -> wie lange von oben nach unten
    static let movingObstacleMinDuration: TimeInterval = 2.5
    static let movingObstacleMaxDuration: TimeInterval = 4.0

    static let pointsPerSecond: Int = 2

    // wie schnell der Bahnwechsel ist und ab wann ein Wisch zählt
    static let laneSwitchDuration: TimeInterval = 0.18
    static let swipeThreshold: CGFloat = 30.0
}

// MARK: - Charaktere

// Die 4 Fische
struct CharacterInfo {
    let id: String
    let displayName: String

    static let allCharacters: [CharacterInfo] = [
        CharacterInfo(id: "john",   displayName: "John"),
        CharacterInfo(id: "paul",   displayName: "Paul"),
        CharacterInfo(id: "george", displayName: "George"),
        CharacterInfo(id: "ringo",  displayName: "Ringo")
    ]
}

// MARK: - Hindernistypen

enum ObstacleType {
    case felsen, seeigel, krabbe      // tödlich und statisch
    case seegras, koralle             // bremsen und statisch
    case hai, anglerfisch             // tödlich und bewegen sich

    // Kill bei berührung oder nicht
    var isDeadly: Bool {
        switch self {
        case .felsen, .seeigel, .krabbe, .hai, .anglerfisch: return true
        case .seegras, .koralle: return false
        }
    }

    // Hai und Anglerfisch haben eigene Bewegung, dürfen nicht zusätzlich gescrollt werden
    var isMoving: Bool {
        switch self {
        case .hai, .anglerfisch: return true
        default: return false
        }
    }

    // Größe der Sprites
    var size: CGSize {
        switch self {
        case .felsen:      return CGSize(width: 90,  height: 80)
        case .seeigel:     return CGSize(width: 80,  height: 80)
        case .krabbe:      return CGSize(width: 95,  height: 80)
        case .seegras:     return CGSize(width: 90,  height: 200)
        case .koralle:     return CGSize(width: 130, height: 140)
        case .hai:         return CGSize(width: 110, height: 90)
        case .anglerfisch: return CGSize(width: 110, height: 100)
        }
    }

    // Name vom Bild im asset-katalog
    var assetName: String {
        switch self {
        case .felsen:      return "felsen"
        case .seeigel:     return "seeigel"
        case .krabbe:      return "krabbe"
        case .seegras:     return "seegras"
        case .koralle:     return "koralle"
        case .hai:         return "hai"
        case .anglerfisch: return "anglerfisch"
        }
    }
}
