import SpriteKit

// Haupt Spielszene
class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Spielobjekte

    private var player: Player!
    private var spawner: ObstacleSpawner!

    // MARK: - HUD

    private let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let highscoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let shellLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let shellIcon = SKShapeNode(circleOfRadius: 12)

    // MARK: - Spielzustand

    private var score: Int = 0
    private var shellsCollectedThisRun: Int = 0
    private var lastUpdateTime: TimeInterval = 0
    private var elapsedTime: TimeInterval = 0
    private var isGameOver: Bool = false

    private var currentScrollSpeed: CGFloat = GameConfig.baseScrollSpeed
    // Schwierigkeit steigt mit der Zeit, alle 15s ein Punkt höher
    private var difficulty: CGFloat { CGFloat(elapsedTime / 15.0) }

    private var swipeStart: CGPoint?

    private var lanePositions: [CGFloat] = []
    private let playerYPosition: CGFloat = 180

    // MARK: - Setup

    override func didMove(to view: SKView) {
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        setupLanes()
        setupBackground()
        setupPlayer()
        setupHUD()
        setupSpawner()
        setupGestures(in: view)
    }

    // X-Positionen der drei Bahnen mittig berechnen
    private func setupLanes() {
        let laneWidth = size.width / CGFloat(GameConfig.laneCount)
        lanePositions = (0..<GameConfig.laneCount).map { i in
            laneWidth * CGFloat(i) + laneWidth / 2
        }
    }

    private func setupBackground() {
        // Blau als Hintergrund
        backgroundColor = SKColor(red: 0.10, green: 0.46, blue: 0.82, alpha: 1.0)

        // Linien zwischen den Bahnen helfen die Bahnen zu unterscheiden
        for i in 1..<GameConfig.laneCount {
            let x = size.width / CGFloat(GameConfig.laneCount) * CGFloat(i)
            let line = SKShapeNode(rectOf: CGSize(width: 2, height: size.height))
            line.fillColor = SKColor.white.withAlphaComponent(0.15)
            line.strokeColor = .clear
            line.position = CGPoint(x: x, y: size.height / 2)
            line.zPosition = -1
            addChild(line)
        }
    }

    private func setupPlayer() {
        // Den Fisch nehmen den der Spieler im Menü ausgewählt hat
        let character = CharacterInfo.allCharacters.first { $0.id == GameData.selectedCharacter }
            ?? CharacterInfo.allCharacters[0]
        player = Player(character: character, lanePositions: lanePositions, startLane: 1)
        player.position = CGPoint(x: lanePositions[1], y: playerYPosition)
        player.zPosition = 10
        addChild(player)
    }

    // HUD aufbauen — Score mittig oben, Highscore drunter, Muschelzähler rechts
    private func setupHUD() {
        // Großer Score in der Mitte oben
        scoreLabel.fontSize = 38
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 70)
        scoreLabel.zPosition = 100
        scoreLabel.text = "0"
        addChild(scoreLabel)

        // Highscore klein darunter
        highscoreLabel.fontSize = 16
        highscoreLabel.fontColor = SKColor.white.withAlphaComponent(0.8)
        highscoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 95)
        highscoreLabel.zPosition = 100
        highscoreLabel.text = "Highscore: \(GameData.highscore)"
        addChild(highscoreLabel)

        // kleiner Kreis rechts oben als Muschel Symbol
        shellIcon.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.6, alpha: 1.0)
        shellIcon.strokeColor = .white
        shellIcon.position = CGPoint(x: size.width - 80, y: size.height - 60)
        shellIcon.zPosition = 100
        addChild(shellIcon)

        // Zähler rechts neben dem Symbol
        shellLabel.fontSize = 24
        shellLabel.fontColor = .white
        shellLabel.horizontalAlignmentMode = .left
        shellLabel.verticalAlignmentMode = .center
        shellLabel.position = CGPoint(x: size.width - 60, y: size.height - 60)
        shellLabel.zPosition = 100
        shellLabel.text = "0"
        addChild(shellLabel)
    }

    private func setupSpawner() {
        spawner = ObstacleSpawner(
            lanePositions: lanePositions,
            spawnY: size.height + 100,
            bottomY: -100
        )
    }

    private func setupGestures(in view: SKView) {
        view.isMultipleTouchEnabled = false   // Nur ein Finger gleichzeitig
    }

    // MARK: - Game-Loop

    // Wird jeden Frame aufgerufen (60x pro Sekunde)
    override func update(_ currentTime: TimeInterval) {
        // Wie viel Zeit ist seit dem letzten Frame vergangen
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        // wird begrenzt, damit der Score nach AFK nicht hochspringt
        let dt = min(currentTime - lastUpdateTime, 0.05)
        lastUpdateTime = currentTime

        guard !isGameOver else { return }   // Im Game-Over nichts mehr machen

        elapsedTime += dt

        // Tempo steigt langsam an
        currentScrollSpeed = GameConfig.baseScrollSpeed
            + GameConfig.scrollSpeedIncrease * CGFloat(elapsedTime)

        // Nur halbes Tempo wenn slowed
        let effectiveSpeed = player.isSlowed
            ? currentScrollSpeed * GameConfig.slowdownFactor
            : currentScrollSpeed

        // Score immer komplett neu rechnen, nicht aufaddieren
        score = Int(elapsedTime * Double(GameConfig.pointsPerSecond))
        scoreLabel.text = "\(score)"

        // Alle Hindernisse und die Muscheln nach unten verschieben
        for node in children {
            if let obstacle = node as? Obstacle {
                // Hai/Anglerfisch haben eigene Bewegung → nicht zusätzlich scrollen
                if !obstacle.type.isMoving {
                    obstacle.position.y -= effectiveSpeed * CGFloat(dt)
                }
                // wegräumen wenn unten durch
                if obstacle.position.y < -150 {
                    obstacle.removeFromParent()
                }
            } else if let shell = node as? Shell {
                shell.position.y -= effectiveSpeed * CGFloat(dt)
                if shell.position.y < -50 {
                    shell.removeFromParent()
                }
            }
        }

        // Neue Hindernisse spawnen
        spawner.update(dt: dt, in: self, difficulty: difficulty)
    }

    // MARK: - Touch-Steuerung

    // Start-Position merken für den Swipe
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        swipeStart = touch.location(in: self)
    }

    // Beim loslassen die Wischdistanz bestimmen
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isGameOver,
              let start = swipeStart,
              let end = touches.first?.location(in: self) else { return }

        let dx = end.x - start.x
        let dy = end.y - start.y

        // Nur Horizontale Wische und nur wenn weit genug sind gültig
        if abs(dx) > abs(dy), abs(dx) > GameConfig.swipeThreshold {
            if dx < 0 { player.moveLeft() } else { player.moveRight() }
        }

        swipeStart = nil
    }

    // MARK: - Kollisionen

    // wird von SpriteKit aufgerufen wenn zwei Körper sich berühren
    func didBegin(_ contact: SKPhysicsContact) {
        let bodies = [contact.bodyA, contact.bodyB]
        let combinedMask = bodies[0].categoryBitMask | bodies[1].categoryBitMask

        // tödlich getroffen → Game Over
        if combinedMask & PhysicsCategory.deadly != 0
            && combinedMask & PhysicsCategory.player != 0 {
            triggerGameOver()
            return
        }

        // Seegras und Koralle → langsamer und Hindernis verschwindet
        if combinedMask & PhysicsCategory.slowing != 0
            && combinedMask & PhysicsCategory.player != 0 {
            player.applySlowdown()

            if let obstacle = (bodies.first { $0.categoryBitMask == PhysicsCategory.slowing })?.node {
                let fade = SKAction.fadeOut(withDuration: 0.2)
                obstacle.run(SKAction.sequence([fade, .removeFromParent()]))
            }
            return
        }

        // Muschel eingesammelt
        if combinedMask & PhysicsCategory.shell != 0
            && combinedMask & PhysicsCategory.player != 0 {
            if let shellNode = (bodies.first { $0.categoryBitMask == PhysicsCategory.shell })?.node {
                collectShell(shellNode)
            }
        }
    }

    // Muschel einsammeln: Zähler hoch -> kurze Sammeln-Animation -> dann weg
    private func collectShell(_ node: SKNode) {
        shellsCollectedThisRun += 1
        shellLabel.text = "\(shellsCollectedThisRun)"

        // Sammeln-Animation: gleichzeitig größer werden und ausblenden
        let scaleUp = SKAction.scale(to: 1.5, duration: 0.1)
        let fade = SKAction.fadeOut(withDuration: 0.15)
        let remove = SKAction.removeFromParent()
        node.run(SKAction.sequence([SKAction.group([scaleUp, fade]), remove]))
    }

    // MARK: - Game Over

    // Reihenfolge: speichern -> Fisch-Animation -> kurz warten -> Game-over-Szene
    private func triggerGameOver() {
        guard !isGameOver else { return }
        isGameOver = true

        // Highscore aktualisieren
        if score > GameData.highscore {
            GameData.highscore = score
        }

        // Kurz warten, dann zur Game-over-Szene
        let wait = SKAction.wait(forDuration: 0.5)
        let transition = SKAction.run {
            let gameOver = GameOverScene(size: self.size,
                                         finalScore: self.score,
                                         shellsCollected: self.shellsCollectedThisRun)
            gameOver.scaleMode = .resizeFill
            self.view?.presentScene(gameOver, transition: SKTransition.fade(withDuration: 0.5))
        }
        run(SKAction.sequence([wait, transition]))
    }
}
