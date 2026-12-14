import Cocoa
import SpriteKit

// MARK: - Seasonal events, desktop snow globe and quick mini-games
extension SnowScene {
    func applySnowProfile(_ index: Int) {
        let profiles: [(flakes: Int, wind: CGFloat, depth: CGFloat)] = [
            (120, -0.08, 14),   // Hafif kar
            (340, 0.00, 24),    // Normal
            (620, 0.14, 32),    // Yoğun
            (900, 0.78, 42)     // Tipi
        ]
        let safeIndex = max(0, min(profiles.count - 1, index))
        let profile = profiles[safeIndex]
        Cfg.snowfallProfile = safeIndex
        Cfg.targetFlakes = profile.flakes
        Cfg.windBias = profile.wind
        Cfg.driftDepth = profile.depth
        syncDriftDepth()

        let targetCount = Cfg.effectiveTargetFlakes
        while flakes.count < targetCount { spawnFlake() }
        while flakes.count > targetCount { recycle(at: flakes.count - 1) }
    }

    func setHolidayNightMode(_ enabled: Bool) {
        Cfg.holidayNightMode = enabled
        if enabled {
            Cfg.garlandsEnabled = true
            Cfg.christmasTreesEnabled = true
            Cfg.dockBuddyEnabled = true
            Cfg.santaWithReindeer = true
            Cfg.jingle = true
            Cfg.garlandTwinkle = 0.88
            applySnowProfile(2)
            rebuildGarlands()
            rebuildTrees()
            setupBuddiesIfNeeded()
            if !HolidayPlayer.shared.isPlaying { HolidayPlayer.shared.togglePlay() }
            snowBurst()
            startReindeer(forceWithSanta: true)
            for i in 0..<3 {
                let x = size.width * (CGFloat(i) + 1) / 4
                spawnFireworkBurst(at: CGPoint(x: x, y: size.height * 0.62))
            }
        } else {
            Cfg.jingle = false
            Cfg.holidayNightMode = false
        }
    }

    func toggleSnowGlobe() {
        if snowGlobeRoot == nil { createSnowGlobe() }
        snowGlobeVisible.toggle()
        snowGlobeRoot?.isHidden = !snowGlobeVisible
        if snowGlobeVisible { shakeSnowGlobe() }
    }

    private func createSnowGlobe() {
        let root = SKNode()
        root.name = "desktop-snow-globe"
        root.position = CGPoint(x: max(92, size.width - 124), y: 154)
        root.zPosition = 28

        let glass = SKShapeNode(circleOfRadius: 72)
        glass.fillColor = NSColor(calibratedRed: 0.64, green: 0.83, blue: 1.0, alpha: 0.13)
        glass.strokeColor = NSColor(calibratedRed: 0.78, green: 0.91, blue: 1.0, alpha: 0.88)
        glass.lineWidth = 2.2
        glass.glowWidth = 4
        root.addChild(glass)

        let ground = SKShapeNode(ellipseOf: CGSize(width: 90, height: 17))
        ground.position = CGPoint(x: 0, y: -40)
        ground.fillColor = NSColor(calibratedRed: 0.86, green: 0.94, blue: 1.0, alpha: 0.92)
        ground.strokeColor = .clear
        root.addChild(ground)

        let treePath = CGMutablePath()
        treePath.move(to: CGPoint(x: 0, y: 43))
        treePath.addLine(to: CGPoint(x: -25, y: -34))
        treePath.addLine(to: CGPoint(x: 25, y: -34))
        treePath.closeSubpath()
        let tree = SKShapeNode(path: treePath)
        tree.fillColor = NSColor(calibratedRed: 0.10, green: 0.42, blue: 0.30, alpha: 1)
        tree.strokeColor = NSColor(calibratedRed: 0.75, green: 0.93, blue: 0.83, alpha: 0.9)
        tree.lineWidth = 1
        root.addChild(tree)

        let star = SKLabelNode(text: "✦")
        star.fontSize = 18
        star.fontColor = NSColor(calibratedRed: 1, green: 0.84, blue: 0.35, alpha: 1)
        star.position = CGPoint(x: 0, y: 42)
        root.addChild(star)

        let base = SKShapeNode(rectOf: CGSize(width: 82, height: 19), cornerRadius: 7)
        base.position = CGPoint(x: 0, y: -83)
        base.fillColor = NSColor(calibratedRed: 0.48, green: 0.25, blue: 0.13, alpha: 1)
        base.strokeColor = NSColor(calibratedRed: 0.88, green: 0.68, blue: 0.42, alpha: 1)
        base.lineWidth = 1.2
        root.addChild(base)

        let hint = SKLabelNode(text: "DOKUN VE SALLA")
        hint.fontName = "HelveticaNeue-Bold"
        hint.fontSize = 7
        hint.fontColor = NSColor(calibratedWhite: 1, alpha: 0.9)
        hint.position = CGPoint(x: 0, y: -86)
        root.addChild(hint)

        holidayRoot.addChild(root)
        snowGlobeRoot = root
        root.isHidden = true
    }

    func holidayGlobeContains(_ point: CGPoint) -> Bool {
        guard snowGlobeVisible, let root = snowGlobeRoot else { return false }
        return hypot(point.x - root.position.x, point.y - root.position.y) <= 76
    }

    func shakeSnowGlobe() {
        guard let root = snowGlobeRoot else { return }
        root.removeAction(forKey: "globe-shake")
        let shake = SKAction.sequence([
            .rotate(toAngle: 0.13, duration: 0.08),
            .rotate(toAngle: -0.13, duration: 0.08),
            .rotate(toAngle: 0.08, duration: 0.08),
            .rotate(toAngle: 0, duration: 0.12)
        ])
        root.run(shake, withKey: "globe-shake")

        for _ in 0..<24 {
            let flake = SKShapeNode(circleOfRadius: rnd(1.2, 2.6))
            flake.fillColor = .white
            flake.strokeColor = .clear
            flake.glowWidth = 2
            flake.position = CGPoint(x: rnd(-48, 48), y: rnd(-20, 48))
            root.addChild(flake)
            let fall = SKAction.moveBy(x: rnd(-18, 18), y: -rnd(28, 74), duration: Double(rnd(1.0, 2.0)))
            flake.run(.sequence([
                .group([fall, .fadeOut(withDuration: 1.8)]),
                .removeFromParent()
            ]))
        }
    }

    func startHolidayMiniGame(kind: Int) {
        holidayGameKind = kind
        holidayGameScore = 0
        holidayGameRemaining = 30
        holidayGameSpawnAcc = 0.8
        holidayGameActive = true
        for target in holidayTargets { target.removeFromParent() }
        holidayTargets.removeAll()
        holidayHUD?.removeFromParent()

        let hud = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        hud.fontSize = 19
        hud.fontColor = NSColor(calibratedRed: 1, green: 0.88, blue: 0.48, alpha: 1)
        hud.horizontalAlignmentMode = .center
        hud.verticalAlignmentMode = .center
        hud.position = CGPoint(x: size.width * 0.5, y: size.height - 62)
        hud.zPosition = 45
        holidayRoot.addChild(hud)
        holidayHUD = hud
        updateHolidayHUD()
    }

    func startGiftHunt() { startHolidayMiniGame(kind: 0) }
    func startSnowballChallenge() { startHolidayMiniGame(kind: 1) }

    private func updateHolidayHUD() {
        holidayHUD?.text = holidayGameKind == 0
            ? "🎁 Hediye Avı  •  \(Int(ceil(holidayGameRemaining))) sn  •  Skor: \(holidayGameScore)"
            : "❄️ Kartopu Kapışması  •  \(Int(ceil(holidayGameRemaining))) sn  •  Skor: \(holidayGameScore)"
    }

    private func spawnHolidayTarget() {
        let label = SKLabelNode(fontNamed: "Apple Color Emoji")
        label.text = holidayGameKind == 0 ? "🎁" : "❄️"
        label.fontSize = holidayGameKind == 0 ? 34 : 38
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.position = CGPoint(x: rnd(38, max(39, size.width - 38)),
                                 y: rnd(max(100, size.height * 0.40), max(120, size.height - 105)))
        label.zPosition = 42
        label.name = "holiday-mini-game-target"
        holidayRoot.addChild(label)
        holidayTargets.append(label)
        let duration = Double(rnd(3.0, 5.2))
        let drift = rnd(-45, 45)
        label.run(.sequence([
            .group([
                .moveBy(x: drift, y: -size.height * 0.55, duration: duration),
                .sequence([.scale(to: 1.18, duration: 0.22), .scale(to: 0.88, duration: 0.22)])
            ]),
            .removeFromParent()
        ]))
    }

    func holidayGameTargetAt(_ point: CGPoint) -> Bool {
        holidayGameActive && holidayTargets.contains { $0.parent != nil && $0.frame.insetBy(dx: -10, dy: -10).contains(point) }
    }

    func handleHolidayTap(at point: CGPoint) -> Bool {
        if holidayGlobeContains(point) {
            shakeSnowGlobe()
            return true
        }
        guard holidayGameActive,
              let index = holidayTargets.firstIndex(where: {
                  $0.parent != nil && $0.frame.insetBy(dx: -10, dy: -10).contains(point)
              }) else { return false }

        let target = holidayTargets.remove(at: index)
        target.removeAllActions()
        target.removeFromParent()
        holidayGameScore += 1
        spawnBurstParticles(at: point, hearts: holidayGameKind == 0)
        updateHolidayHUD()
        return true
    }

    func stepHolidayExtras(_ dt: CGFloat) {
        guard holidayGameActive else { return }
        holidayGameRemaining -= dt
        holidayGameSpawnAcc -= dt
        if holidayGameSpawnAcc <= 0 {
            holidayGameSpawnAcc = holidayGameKind == 0 ? 0.82 : 0.68
            spawnHolidayTarget()
        }
        holidayTargets.removeAll { $0.parent == nil }
        updateHolidayHUD()
        if holidayGameRemaining <= 0 { finishHolidayMiniGame() }
    }

    private func finishHolidayMiniGame() {
        holidayGameActive = false
        for target in holidayTargets { target.removeFromParent() }
        holidayTargets.removeAll()
        holidayHUD?.text = "🎉 Süre bitti! Toplam skor: \(holidayGameScore)"
        spawnFireworkBurst(at: CGPoint(x: size.width * 0.5, y: size.height * 0.58))
        holidayHUD?.run(.sequence([
            .wait(forDuration: 3.0),
            .fadeOut(withDuration: 0.6),
            .removeFromParent()
        ])) { [weak self] in self?.holidayHUD = nil }
    }

    func startWinterFestival() {
        setHolidayNightMode(true)
        applySnowProfile(3)
        summonHolidayHelper()
        for index in 0..<6 {
            let x = size.width * (CGFloat(index) + 1) / 7
            spawnFireworkBurst(at: CGPoint(x: x, y: rnd(size.height * 0.38, size.height * 0.78)))
        }
        startHolidayMiniGame(kind: 0)
    }

    func summonHolidayHelper() {
        let helper = SKLabelNode(fontNamed: "Apple Color Emoji")
        helper.text = "🧝"
        helper.fontSize = 43
        helper.position = CGPoint(x: -40, y: 88)
        helper.zPosition = 30
        holidayRoot.addChild(helper)
        helper.run(.sequence([
            .group([
                .moveTo(x: size.width + 60, y: 88, duration: 12),
                .sequence([
                    .scale(to: 1.12, duration: 0.45),
                    .scale(to: 0.94, duration: 0.45)
                ])
            ]),
            .removeFromParent()
        ]))
    }
}

@MainActor extension AppDelegate {
    func applySnowProfile(_ index: Int) {
        guard !scene.isPaused else { return }
        scene.applySnowProfile(index)
        snowfallSlider?.doubleValue = Double(Cfg.targetFlakes)
        snowfallBadge?.stringValue = " \(snowfallLabel(Cfg.targetFlakes)) "
        for (idx, pill) in snowProfilePills.enumerated() { pill.isSelectedState = idx == Cfg.snowfallProfile }
        windSlider?.doubleValue = Double(Cfg.windBias)
        windBadge?.stringValue = " \(windLabel(Cfg.windBias)) "
        driftSlider?.doubleValue = Double(Cfg.driftDepth)
        driftBadge?.stringValue = " \(Int(round(Cfg.driftDepth))) pt "
    }

    func cycleTreeSize() {
        let sizes: [CGFloat] = [0.75, 1.0, 1.25]
        let next = sizes.firstIndex(where: { abs($0 - Cfg.treeSizeScale) < 0.01 }).map { ($0 + 1) % sizes.count } ?? 1
        Cfg.treeSizeScale = sizes[next]
        scene.rebuildTrees()
    }

    func cycleTreeLights() {
        Cfg.treeLightPalette = (Cfg.treeLightPalette + 1) % 4
        scene.rebuildTrees()
    }

    func cycleTreeOrnaments() {
        Cfg.treeOrnamentStyle = (Cfg.treeOrnamentStyle + 1) % 3
        scene.rebuildTrees()
    }

    func cycleTreeStar() {
        Cfg.treeStarStyle = (Cfg.treeStarStyle + 1) % 4
        scene.rebuildTrees()
    }

    func toggleHolidayNight() {
        guard !scene.isPaused else { return }
        scene.setHolidayNightMode(!Cfg.holidayNightMode)
    }

    func toggleSnowGlobe() {
        guard !scene.isPaused else { return }
        scene.toggleSnowGlobe()
    }

    func startGiftHunt() {
        guard !scene.isPaused else { return }
        scene.startGiftHunt()
    }

    func startSnowballChallenge() {
        guard !scene.isPaused else { return }
        scene.startSnowballChallenge()
    }

    func startWinterFestival() {
        guard !scene.isPaused else { return }
        scene.startWinterFestival()
    }

    func summonHolidayHelper() {
        guard !scene.isPaused else { return }
        scene.summonHolidayHelper()
    }
}
