import SpriteKit

// Regelmäßiges Spawnen von Hindernissen
class ObstacleSpawner {

    private let lanePositions: [CGFloat]
    private let spawnY: CGFloat       // oben spawnen
    private let bottomY: CGFloat      // unten verschwinden

    private var elapsedSinceLastSpawn: TimeInterval = 0
    private var nextSpawnInterval: TimeInterval

    init(lanePositions: [CGFloat], spawnY: CGFloat, bottomY: CGFloat) {
        self.lanePositions = lanePositions
        self.spawnY = spawnY
        self.bottomY = bottomY
        // erstes Spawn-intervall zufällig setzen damit die erste runde nicht immer gleich startet
        self.nextSpawnInterval = Double.random(in: GameConfig.minObstacleInterval...GameConfig.maxObstacleInterval)
    }

    // MARK: - Update

    // wird jeden Frame abgerufen
    func update(dt: TimeInterval, in scene: SKScene, difficulty: CGFloat) {
        elapsedSinceLastSpawn += dt
        if elapsedSinceLastSpawn >= nextSpawnInterval {
            elapsedSinceLastSpawn = 0
            // mit der Zeit kürzere Abstände → schwieriger
            let speedFactor = max(0.5, 1.0 - difficulty * 0.05)
            nextSpawnInterval = Double.random(
                in: GameConfig.minObstacleInterval * speedFactor ...
                    GameConfig.maxObstacleInterval * speedFactor
            )
            spawnRow(in: scene, difficulty: difficulty)
        }
    }

    // MARK: - Spawn-Logik

    // 1 oder 2 Hindernisse und ggf eine Muschel
    private func spawnRow(in scene: SKScene, difficulty: CGFloat) {
        // ab Schwierigkeit 4 manchmal 2 Hindernisse gleichzeitig
        let obstacleCount = (difficulty > 4 && Bool.random()) ? 2 : 1

        // Bahnen vaarieren
        var availableLanes = Array(0..<lanePositions.count)
        availableLanes.shuffle()
        let blockedLanes = Array(availableLanes.prefix(obstacleCount))
        let freeLanes = availableLanes.dropFirst(obstacleCount)
        // Mindestens eine Bahn bleibt frei

        for lane in blockedLanes {
            let type = randomObstacleType(forDifficulty: difficulty)
            spawnObstacle(type: type, lane: lane, in: scene)
        }

        // 60% chance auf Muschel in einer freien Bahn
        if Double.random(in: 0...1) < 0.6, let shellLane = freeLanes.first {
            spawnShell(lane: shellLane, in: scene)
        }
    }

    // Statische Hindernisse stehen am spawnY und werden vom Game-Loop gescrollt
    // Bewegliche (Hai/Anglerfisch) bekommen eine eigene SKAction nach unten
    private func spawnObstacle(type: ObstacleType, lane: Int, in scene: SKScene) {
        let obstacle = Obstacle(type: type, lane: lane)
        obstacle.position = CGPoint(x: lanePositions[lane], y: spawnY)
        obstacle.zPosition = 5

        // Hai/Anglerfisch: eigene Bewegung von oben nach unten
        if type.isMoving {
            let totalDistance = spawnY - bottomY
            let duration = Double.random(
                in: GameConfig.movingObstacleMinDuration ...
                    GameConfig.movingObstacleMaxDuration
            )
            let move = SKAction.moveBy(x: 0, y: -totalDistance, duration: duration)
            let remove = SKAction.removeFromParent()
            obstacle.run(SKAction.sequence([move, remove]))
        }

        scene.addChild(obstacle)
    }

    // Muschel in einer freien Bahn am oberen Rand spawnen
    private func spawnShell(lane: Int, in scene: SKScene) {
        let shell = Shell(lane: lane)
        shell.position = CGPoint(x: lanePositions[lane], y: spawnY)
        shell.zPosition = 5
        scene.addChild(shell)
    }

    // Hai erst ab schwierigkeit 2, Anglerfisch erst ab 4
    private func randomObstacleType(forDifficulty difficulty: CGFloat) -> ObstacleType {
        var pool: [ObstacleType] = [.felsen, .seeigel, .krabbe, .seegras, .koralle]
        if difficulty > 2.0 { pool.append(.hai) }
        if difficulty > 4.0 { pool.append(.anglerfisch) }
        return pool.randomElement() ?? .felsen
    }
}
