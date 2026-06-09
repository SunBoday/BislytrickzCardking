import UIKit

class GameViewController: UIViewController {

    private let viewModel = MendikotViewModel()
    private var engine: GameEngine { viewModel.engine }

    private let boardView = PassthroughView()

    private var youHandViews: [CardView] = []
    private var cpuHandViews: [CardView] = []
    private var youPlayedView: CardView?
    private var cpuPlayedView: CardView?
    private var selectedView: CardView?
    private var trumpBadge: UIView?
    private weak var trumpHostView: CardView?

    private let cpuHandArea = UIView()
    private let trickArea = UIView()
    private let playerHandArea = UIView()
    private let hudBar = UIView()
    private let controlBar = UIView()

    private let youHudZone = UIView()
    private let cpuHudZone = UIView()
    private let youScoreLabel = UILabel()
    private let youDetailLabel = UILabel()
    private let cpuScoreLabel = UILabel()
    private let cpuDetailLabel = UILabel()
    private let roundLabel = UILabel()
    private let statusLabel = UILabel()
    private let trumpLabel = UILabel()

    private let hintLabel = UILabel()
    private let primaryButton = UIButton(type: .system)
    private let secondaryButton = UIButton(type: .system)
    private let backButton  = UIFactory.roundIconButton(K.Asset.back, diameter: 38)
    private let resetButton = UIFactory.roundIconButton(K.Asset.reset, diameter: 38)
    private let infoButton  = UIFactory.roundIconButton(K.Asset.info, diameter: 38)

    private let youSlotLabel = UILabel()
    private let cpuSlotLabel = UILabel()

    private var isBusy = false
    private var didInitialDeal = false

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
    override var prefersStatusBarHidden: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupZones()
        setupBoard()
        setupHUD()
        setupControlBar()
        setupSlotLabels()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        viewModel.startSession()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        viewModel.finishSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        boardView.frame = view.bounds
        positionSlotLabels()

        if !didInitialDeal, view.bounds.width > 0 {
            didInitialDeal = true
            newMatch()
            return
        }

        guard !isBusy else { return }
        layoutPlayerHand(animated: false)
        layoutCpuHand(animated: false)
        repositionPlayedCards()
        positionTrumpBadge(animated: false)
    }

    private func setupBackground() {

        view.backgroundColor = Theme.ink
        view.installAppBackground()

        let glow = UIView()
        glow.backgroundColor = UIColor(white: 1, alpha: 0.05)
        glow.frame = CGRect(x: 0, y: 0, width: 420, height: 420)
        glow.layer.cornerRadius = 210
        glow.center = CGPoint(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY)
        glow.isUserInteractionEnabled = false
        view.addSubview(glow)
    }

    private func zoneStyle(_ v: UIView, alpha: CGFloat = 0.16) {
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = UIColor(white: 0, alpha: alpha)
        v.layer.cornerRadius = 12
    }

    private func setupZones() {
        let safe = view.safeAreaLayoutGuide
        [hudBar, cpuHandArea, trickArea, playerHandArea, controlBar].forEach { view.addSubview($0) }
        zoneStyle(hudBar, alpha: 0.34)
        zoneStyle(cpuHandArea, alpha: 0.14)
        zoneStyle(trickArea, alpha: 0.20)
        zoneStyle(playerHandArea, alpha: 0.14)
        zoneStyle(controlBar, alpha: 0.34)

        NSLayoutConstraint.activate([
            hudBar.topAnchor.constraint(equalTo: safe.topAnchor, constant: 4),
            hudBar.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 8),
            hudBar.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -8),
            hudBar.heightAnchor.constraint(equalToConstant: 52),

            cpuHandArea.topAnchor.constraint(equalTo: hudBar.bottomAnchor, constant: 6),
            cpuHandArea.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 8),
            cpuHandArea.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -8),
            cpuHandArea.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: 0.19),

            controlBar.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -4),
            controlBar.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 8),
            controlBar.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -8),
            controlBar.heightAnchor.constraint(equalToConstant: 46),

            playerHandArea.bottomAnchor.constraint(equalTo: controlBar.topAnchor, constant: -6),
            playerHandArea.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 8),
            playerHandArea.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -8),
            playerHandArea.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: 0.28),

            trickArea.topAnchor.constraint(equalTo: cpuHandArea.bottomAnchor, constant: 6),
            trickArea.bottomAnchor.constraint(equalTo: playerHandArea.topAnchor, constant: -6),
            trickArea.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 8),
            trickArea.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -8),
        ])

        let mark = UILabel()
        mark.text = "M E N D I K O T"
        mark.textColor = UIColor(white: 1, alpha: 0.06)
        mark.font = .systemFont(ofSize: 30, weight: .heavy)
        mark.translatesAutoresizingMaskIntoConstraints = false
        trickArea.addSubview(mark)
        NSLayoutConstraint.activate([
            mark.centerXAnchor.constraint(equalTo: trickArea.centerXAnchor),
            mark.centerYAnchor.constraint(equalTo: trickArea.centerYAnchor),
        ])
    }

    private func setupBoard() {
        boardView.backgroundColor = .clear
        boardView.isUserInteractionEnabled = true
        view.addSubview(boardView)
        boardView.frame = view.bounds
    }

    private func setupHUD() {

        youHudZone.translatesAutoresizingMaskIntoConstraints = false
        cpuHudZone.translatesAutoresizingMaskIntoConstraints = false
        hudBar.addSubview(youHudZone)
        hudBar.addSubview(cpuHudZone)

        youScoreLabel.font = .systemFont(ofSize: 16, weight: .heavy)
        youScoreLabel.textColor = UIColor(red: 0.5, green: 1, blue: 0.6, alpha: 1)
        youDetailLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        youDetailLabel.textColor = UIColor(white: 0.85, alpha: 1)
        let youStack = UIStackView(arrangedSubviews: [youScoreLabel, youDetailLabel])
        youStack.axis = .vertical
        youStack.alignment = .leading
        youStack.spacing = 1
        youStack.translatesAutoresizingMaskIntoConstraints = false
        youHudZone.addSubview(youStack)

        cpuScoreLabel.font = .systemFont(ofSize: 16, weight: .heavy)
        cpuScoreLabel.textColor = UIColor(red: 1, green: 0.55, blue: 0.55, alpha: 1)
        cpuScoreLabel.textAlignment = .right
        cpuDetailLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        cpuDetailLabel.textColor = UIColor(white: 0.85, alpha: 1)
        cpuDetailLabel.textAlignment = .right
        let cpuStack = UIStackView(arrangedSubviews: [cpuScoreLabel, cpuDetailLabel])
        cpuStack.axis = .vertical
        cpuStack.alignment = .trailing
        cpuStack.spacing = 1
        cpuStack.translatesAutoresizingMaskIntoConstraints = false
        cpuHudZone.addSubview(cpuStack)

        roundLabel.font = .systemFont(ofSize: 12, weight: .bold)
        roundLabel.textColor = UIColor(red: 1, green: 0.86, blue: 0.35, alpha: 1)
        roundLabel.textAlignment = .center
        statusLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center
        statusLabel.adjustsFontSizeToFitWidth = true
        statusLabel.minimumScaleFactor = 0.7
        trumpLabel.font = .systemFont(ofSize: 12, weight: .bold)
        trumpLabel.textColor = UIColor(red: 1, green: 0.78, blue: 0.2, alpha: 1)
        trumpLabel.textAlignment = .center
        let centerStack = UIStackView(arrangedSubviews: [roundLabel, statusLabel, trumpLabel])
        centerStack.axis = .vertical
        centerStack.alignment = .center
        centerStack.spacing = 0
        centerStack.translatesAutoresizingMaskIntoConstraints = false
        hudBar.addSubview(centerStack)

        NSLayoutConstraint.activate([
            youHudZone.leadingAnchor.constraint(equalTo: hudBar.leadingAnchor),
            youHudZone.topAnchor.constraint(equalTo: hudBar.topAnchor),
            youHudZone.bottomAnchor.constraint(equalTo: hudBar.bottomAnchor),
            youHudZone.widthAnchor.constraint(equalTo: hudBar.widthAnchor, multiplier: 0.26),

            cpuHudZone.trailingAnchor.constraint(equalTo: hudBar.trailingAnchor),
            cpuHudZone.topAnchor.constraint(equalTo: hudBar.topAnchor),
            cpuHudZone.bottomAnchor.constraint(equalTo: hudBar.bottomAnchor),
            cpuHudZone.widthAnchor.constraint(equalTo: hudBar.widthAnchor, multiplier: 0.26),

            youStack.leadingAnchor.constraint(equalTo: youHudZone.leadingAnchor, constant: 12),
            youStack.centerYAnchor.constraint(equalTo: youHudZone.centerYAnchor),
            cpuStack.trailingAnchor.constraint(equalTo: cpuHudZone.trailingAnchor, constant: -12),
            cpuStack.centerYAnchor.constraint(equalTo: cpuHudZone.centerYAnchor),

            centerStack.leadingAnchor.constraint(equalTo: youHudZone.trailingAnchor, constant: 6),
            centerStack.trailingAnchor.constraint(equalTo: cpuHudZone.leadingAnchor, constant: -6),
            centerStack.centerYAnchor.constraint(equalTo: hudBar.centerYAnchor),
        ])
    }

    private func setupControlBar() {
        hintLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        hintLabel.textColor = UIColor(white: 0.9, alpha: 1)
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        controlBar.addSubview(hintLabel)

        backButton.addTarget(self, action: #selector(menuTapped), for: .touchUpInside)
        resetButton.addTarget(self, action: #selector(resetTapped), for: .touchUpInside)
        infoButton.addTarget(self, action: #selector(infoTapped), for: .touchUpInside)
        let cluster = UIStackView(arrangedSubviews: [backButton, resetButton, infoButton])
        cluster.axis = .horizontal
        cluster.spacing = 8
        cluster.translatesAutoresizingMaskIntoConstraints = false
        controlBar.addSubview(cluster)

        styleButton(primaryButton, color: UIColor(red: 0.16, green: 0.56, blue: 0.27, alpha: 1))
        styleButton(secondaryButton, color: UIColor(red: 0.55, green: 0.16, blue: 0.16, alpha: 1))
        primaryButton.addTarget(self, action: #selector(primaryTapped), for: .touchUpInside)
        secondaryButton.addTarget(self, action: #selector(secondaryTapped), for: .touchUpInside)
        controlBar.addSubview(primaryButton)
        controlBar.addSubview(secondaryButton)

        NSLayoutConstraint.activate([
            cluster.leadingAnchor.constraint(equalTo: controlBar.leadingAnchor, constant: 8),
            cluster.centerYAnchor.constraint(equalTo: controlBar.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 38),
            backButton.heightAnchor.constraint(equalToConstant: 38),
            resetButton.widthAnchor.constraint(equalToConstant: 38),
            resetButton.heightAnchor.constraint(equalToConstant: 38),
            infoButton.widthAnchor.constraint(equalToConstant: 38),
            infoButton.heightAnchor.constraint(equalToConstant: 38),

            hintLabel.leadingAnchor.constraint(equalTo: cluster.trailingAnchor, constant: 12),
            hintLabel.centerYAnchor.constraint(equalTo: controlBar.centerYAnchor),

            secondaryButton.trailingAnchor.constraint(equalTo: controlBar.trailingAnchor, constant: -10),
            secondaryButton.centerYAnchor.constraint(equalTo: controlBar.centerYAnchor),
            secondaryButton.heightAnchor.constraint(equalToConstant: 34),
            secondaryButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 110),

            primaryButton.trailingAnchor.constraint(equalTo: secondaryButton.leadingAnchor, constant: -10),
            primaryButton.centerYAnchor.constraint(equalTo: controlBar.centerYAnchor),
            primaryButton.heightAnchor.constraint(equalToConstant: 34),
            primaryButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 110),
        ])
    }

    private func styleButton(_ b: UIButton, color: UIColor) {
        b.translatesAutoresizingMaskIntoConstraints = false
        b.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        b.backgroundColor = color
        b.setTitleColor(.white, for: .normal)
        b.layer.cornerRadius = 8
        b.contentEdgeInsets = UIEdgeInsets(top: 0, left: 14, bottom: 0, right: 14)
    }

    private func setupSlotLabels() {
        [youSlotLabel, cpuSlotLabel].forEach {
            $0.font = .systemFont(ofSize: 11, weight: .heavy)
            $0.textColor = UIColor(white: 0.65, alpha: 1)
            $0.textAlignment = .center
            $0.sizeToFit()
            boardView.addSubview($0)
        }
        cpuSlotLabel.text = "CPU"
        youSlotLabel.text = "YOU"
        cpuSlotLabel.sizeToFit()
        youSlotLabel.sizeToFit()
    }

    private func positionSlotLabels() {
        let slots = trickSlots()
        cpuSlotLabel.sizeToFit()
        youSlotLabel.sizeToFit()
        cpuSlotLabel.center = CGPoint(x: slots.cpu.x, y: slots.cpu.y - slots.size.height / 2 - 10)
        youSlotLabel.center = CGPoint(x: slots.you.x, y: slots.you.y - slots.size.height / 2 - 10)
    }

    private func newMatch() {
        engine.state.youScore = 0
        engine.state.cpuScore = 0
        engine.state.roundNumber = 1
        dealCurrentHand()
    }

    private func nextHand() {
        engine.state.roundNumber += 1
        dealCurrentHand()
    }

    private func dealCurrentHand() {
        engine.startNewRound()
        clearBoard()
        refreshHUD()
        updateControls()

        let deckOrigin = CGPoint(x: view.bounds.midX, y: view.bounds.midY)

        for card in engine.state.youHand {
            let cv = makeCardView(card: card, faceUp: true, interactive: true)
            cv.center = deckOrigin
            cv.alpha = 0
            boardView.addSubview(cv)
            youHandViews.append(cv)
        }
        for _ in engine.state.cpuHand {
            let cv = makeCardView(card: nil, faceUp: false, interactive: false)
            cv.center = deckOrigin
            cv.alpha = 0
            boardView.addSubview(cv)
            cpuHandViews.append(cv)
        }

        isBusy = true
        statusLabel.text = "Dealing…"
        dealAnimation { [weak self] in
            guard let self = self else { return }
            self.engine.beginTrumpSelection()
            self.isBusy = false
            self.refreshHUD()
            self.updateControls()
            self.updatePlayability()
        }
    }

    private func dealAnimation(completion: @escaping () -> Void) {
        let (youTargets, youSize) = handLayout(count: youHandViews.count, area: playerHandArea)
        let (cpuTargets, cpuSize) = handLayout(count: cpuHandViews.count, area: cpuHandArea)
        let step = 0.035
        var delay = 0.0
        let total = max(youHandViews.count, cpuHandViews.count)

        for i in 0..<total {
            if i < youHandViews.count {
                animateDeal(youHandViews[i], to: youTargets[i], size: youSize, delay: delay)
                delay += step
            }
            if i < cpuHandViews.count {
                animateDeal(cpuHandViews[i], to: cpuTargets[i], size: cpuSize, delay: delay)
                delay += step
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.3) {
            self.restackZ()
            completion()
        }
    }

    private func animateDeal(_ cv: CardView, to center: CGPoint, size: CGSize, delay: Double) {
        cv.bounds = CGRect(origin: .zero, size: size)
        UIView.animate(withDuration: 0.28, delay: delay, options: .curveEaseOut, animations: {
            cv.alpha = 1
            cv.center = center
        })
    }

    private func makeCardView(card: Card?, faceUp: Bool, interactive: Bool) -> CardView {
        let cv = CardView(frame: CGRect(x: 0, y: 0, width: 60, height: 90))
        cv.card = card
        cv.isFaceUp = faceUp
        if interactive {
            let tap = UITapGestureRecognizer(target: self, action: #selector(cardTapped(_:)))
            cv.addGestureRecognizer(tap)
            cv.isUserInteractionEnabled = true
        }
        return cv
    }

    private func handLayout(count: Int, area: UIView) -> (centers: [CGPoint], size: CGSize) {
        let frame = area.frame
        guard count > 0, frame.width > 0 else { return ([], .zero) }
        let cardH = frame.height * 0.84
        let cardW = cardH * 0.66
        let availW = frame.width - 18
        let maxSpacing = cardW + 6
        let spacing = min(maxSpacing, (availW - cardW) / CGFloat(max(count - 1, 1)))
        let totalW = cardW + spacing * CGFloat(count - 1)
        let startX = frame.minX + (frame.width - totalW) / 2
        let centerY = frame.midY
        var centers: [CGPoint] = []
        for i in 0..<count {
            centers.append(CGPoint(x: startX + spacing * CGFloat(i) + cardW / 2, y: centerY))
        }
        return (centers, CGSize(width: cardW, height: cardH))
    }

    private func layoutPlayerHand(animated: Bool) {
        let (centers, size) = handLayout(count: youHandViews.count, area: playerHandArea)
        for (i, cv) in youHandViews.enumerated() where i < centers.count {
            let lifted = (cv == selectedView)
            let target = CGPoint(x: centers[i].x, y: centers[i].y - (lifted ? size.height * 0.22 : 0))
            applyLayout(cv, center: target, size: size, animated: animated)
        }
        positionTrumpBadge(animated: animated)
        restackZ()
    }

    private func layoutCpuHand(animated: Bool) {
        let (centers, size) = handLayout(count: cpuHandViews.count, area: cpuHandArea)
        for (i, cv) in cpuHandViews.enumerated() where i < centers.count {
            applyLayout(cv, center: centers[i], size: size, animated: animated)
        }
        restackZ()
    }

    private func applyLayout(_ cv: CardView, center: CGPoint, size: CGSize, animated: Bool) {
        let work = {
            cv.bounds = CGRect(origin: .zero, size: size)
            cv.center = center
        }
        if animated {
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseInOut, animations: work)
        } else {
            work()
        }
    }

    private func restackZ() {
        for v in cpuHandViews { boardView.bringSubviewToFront(v) }
        for v in youHandViews { boardView.bringSubviewToFront(v) }
        if let v = cpuPlayedView { boardView.bringSubviewToFront(v) }
        if let v = youPlayedView { boardView.bringSubviewToFront(v) }
        if let v = selectedView { boardView.bringSubviewToFront(v) }
        if let b = trumpBadge { boardView.bringSubviewToFront(b) }
    }

    private func trickSlots() -> (you: CGPoint, cpu: CGPoint, size: CGSize) {
        let f = trickArea.frame

        let cardH = min(f.height * 0.80, playerHandArea.frame.height * 0.84)
        let cardW = cardH * 0.66
        let cy = f.midY + cardH * 0.06
        let gap = cardW * 0.42
        let cpu = CGPoint(x: f.midX - cardW / 2 - gap / 2, y: cy)
        let you = CGPoint(x: f.midX + cardW / 2 + gap / 2, y: cy)
        return (you, cpu, CGSize(width: cardW, height: cardH))
    }

    private func repositionPlayedCards() {
        let slots = trickSlots()
        if let v = youPlayedView { v.bounds = CGRect(origin: .zero, size: slots.size); v.center = slots.you }
        if let v = cpuPlayedView { v.bounds = CGRect(origin: .zero, size: slots.size); v.center = slots.cpu }
    }

    @objc private func cardTapped(_ g: UITapGestureRecognizer) {
        guard let cv = g.view as? CardView, let card = cv.card, !isBusy else { return }
        let state = engine.state

        if state.phase == .hidingTrump {
            hideTrump(card, view: cv)
            return
        }

        guard state.phase == .playing, state.turn == .you else { return }

        if selectedView == cv {
            attemptPlay(card, view: cv)
        } else {
            selectedView?.isSelected = false
            selectedView = cv
            cv.isSelected = true
            layoutPlayerHand(animated: true)
        }
    }

    private func hideTrump(_ card: Card, view cv: CardView) {
        engine.playerHidesCard(card)
        selectedView = nil
        cv.isSelected = false
        addTrumpBadge(on: cv)
        layoutPlayerHand(animated: true)
        refreshHUD()
        updateControls()
        updatePlayability()
        toast("\(card.suit.symbol) \(card.suit.name) is your hidden trump")
    }

    private func attemptPlay(_ card: Card, view cv: CardView) {
        guard engine.playerCanPlay(card) else {
            if let led = engine.state.trick.ledSuit {
                toast("You must follow \(led.symbol) \(led.name)")
            }
            return
        }
        if engine.playerMayOpenTrump {
            presentOpenTrumpPrompt(card: card, view: cv)
            return
        }
        performPlayerPlay(card, view: cv, openTrump: false)
    }

    private func presentOpenTrumpPrompt(card: Card, view cv: CardView) {
        let trumpName = engine.state.trumpSuit.map { "\($0.symbol) \($0.name)" } ?? "trump"
        let alert = UIAlertController(
            title: "Open the trump?",
            message: "You can't follow suit. Reveal your hidden trump (\(trumpName)) so trump cards win for the rest of the hand?",
            preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Open Trump & Play", style: .default) { [weak self] _ in
            self?.performPlayerPlay(card, view: cv, openTrump: true)
        })
        alert.addAction(UIAlertAction(title: "Play Without Opening", style: .cancel) { [weak self] _ in
            self?.performPlayerPlay(card, view: cv, openTrump: false)
        })
        present(alert, animated: true)
    }

    private func performPlayerPlay(_ card: Card, view cv: CardView, openTrump: Bool) {
        isBusy = true
        cv.isSelected = false
        selectedView = nil
        if let i = youHandViews.firstIndex(of: cv) { youHandViews.remove(at: i) }
        if trumpHostView == cv { removeTrumpBadge() }

        engine.playerPlaysCard(card, openTrump: openTrump)

        youPlayedView = cv
        let slots = trickSlots()
        animateToSlot(cv, center: slots.you, size: slots.size) { [weak self] in
            self?.proceed()
        }
        layoutPlayerHand(animated: true)
        refreshHUD()
        updateControls()
    }

    private func scheduleCPU() {
        isBusy = true
        updatePlayability()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
            guard let self = self else { return }
            self.engine.cpuPlay()
            guard let played = self.engine.state.trick.cpuCard else { self.proceed(); return }
            self.animateCPUPlayed(card: played) { self.proceed() }
            self.refreshHUD()
            self.updateControls()
        }
    }

    private func animateCPUPlayed(card: Card, completion: @escaping () -> Void) {

        let cv: CardView
        if let last = cpuHandViews.popLast() {
            cv = last
        } else {
            cv = makeCardView(card: nil, faceUp: false, interactive: false)
            cv.center = CGPoint(x: cpuHandArea.frame.midX, y: cpuHandArea.frame.midY)
            boardView.addSubview(cv)
        }
        cpuPlayedView = cv
        let slots = trickSlots()

        animateToSlot(cv, center: slots.cpu, size: slots.size) {
            cv.card = card
            cv.setFaceUp(true, animated: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.36) { completion() }
        }
        layoutCpuHand(animated: true)
    }

    private func animateToSlot(_ cv: CardView, center: CGPoint, size: CGSize, completion: @escaping () -> Void) {
        boardView.bringSubviewToFront(cv)
        UIView.animate(withDuration: 0.3, delay: 0.02, options: .curveEaseOut, animations: {
            cv.bounds = CGRect(origin: .zero, size: size)
            cv.center = center
            cv.transform = CGAffineTransform(scaleX: 1.06, y: 1.06)
        }) { _ in
            UIView.animate(withDuration: 0.12, animations: { cv.transform = .identity }) { _ in
                completion()
            }
        }
    }

    private func proceed() {
        if engine.state.phase == .roundOver {
            isBusy = false
            refreshHUD()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                self?.showRoundResult()
            }
            return
        }

        if engine.trickIsComplete {
            resolveAndCollect()
            return
        }

        switch engine.state.turn {
        case .cpu:
            scheduleCPU()
        case .you:
            isBusy = false
            statusLabel.text = engine.state.trick.ledSuit == nil ? "Your lead" : "Your turn — follow suit"
            updateControls()
            updatePlayability()
        }
    }

    private func resolveAndCollect() {
        isBusy = true
        guard let outcome = engine.resolveTrick() else { proceed(); return }
        refreshHUD()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
            guard let self = self else { return }
            self.flashWinner(outcome)
            self.collect(outcome) {
                self.refreshHUD()
                self.proceed()
            }
        }
    }

    private func collect(_ outcome: TrickOutcome, completion: @escaping () -> Void) {
        let targetZone = outcome.winner == .you ? youHudZone : cpuHudZone
        let target = view.convert(targetZone.center, from: targetZone.superview)
        let cards = [youPlayedView, cpuPlayedView].compactMap { $0 }
        youPlayedView = nil
        cpuPlayedView = nil

        guard !cards.isEmpty else { completion(); return }
        UIView.animate(withDuration: 0.45, delay: 0.05, options: .curveEaseIn, animations: {
            for c in cards {
                c.center = target
                c.transform = CGAffineTransform(scaleX: 0.25, y: 0.25)
                c.alpha = 0
            }
        }) { _ in
            cards.forEach { $0.removeFromSuperview() }
            completion()
        }
    }

    private func refreshHUD() {
        let s = engine.state
        roundLabel.text = "Hand \(s.roundNumber)"
        statusLabel.text = s.statusMessage
        youScoreLabel.text = "YOU  \(s.youScore)"
        cpuScoreLabel.text = "\(s.cpuScore)  CPU"
        youDetailLabel.text = "🔟 \(s.youTens)   Tricks \(s.youTricks)"
        cpuDetailLabel.text = "Tricks \(s.cpuTricks)   🔟 \(s.cpuTens)"

        if let t = s.trumpSuit, s.trumpRevealed {
            trumpLabel.text = "Trump open: \(t.symbol) \(t.name)"
            trumpLabel.textColor = t.labelColor
        } else if let t = s.trumpSuit {

            trumpLabel.text = "Trump: \(t.symbol) (hidden) 🔒"
            trumpLabel.textColor = UIColor(red: 1, green: 0.78, blue: 0.2, alpha: 1)
        } else {
            trumpLabel.text = ""
        }
    }

    private func updateControls() {
        let phase = engine.state.phase
        primaryButton.isHidden = phase != .roundOver
        secondaryButton.isHidden = phase != .roundOver

        switch phase {
        case .dealing:
            hintLabel.text = "Dealing the cards…"
        case .hidingTrump:
            hintLabel.text = "⬇︎ Tap a card to set it as your hidden trump"
        case .playing:
            if engine.state.turn == .you {
                hintLabel.text = engine.state.trick.ledSuit == nil
                    ? "Tap a card, tap again to play"
                    : "Follow \(engine.state.trick.ledSuit!.symbol) if you can"
            } else {
                hintLabel.text = "CPU is thinking…"
            }
        case .roundOver:
            hintLabel.text = "Hand over"
            primaryButton.setTitle("Next Hand", for: .normal)
            secondaryButton.setTitle("New Game", for: .normal)
        }
    }

    private func updatePlayability() {
        let canAct = engine.state.phase == .playing && engine.state.turn == .you && !isBusy
        let choosing = engine.state.phase == .hidingTrump && !isBusy
        for cv in youHandViews {
            guard let card = cv.card else { continue }
            if choosing {
                cv.isPlayable = true
            } else if canAct {
                cv.isPlayable = engine.playerCanPlay(card)
            } else {
                cv.isPlayable = true
            }
        }
    }

    private func addTrumpBadge(on cv: CardView) {
        removeTrumpBadge()
        let badge = UILabel()
        badge.text = "🔒"
        badge.font = .systemFont(ofSize: 13)
        badge.textAlignment = .center
        badge.backgroundColor = UIColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 0.92)
        badge.layer.cornerRadius = 11
        badge.clipsToBounds = true
        badge.frame = CGRect(x: 0, y: 0, width: 22, height: 22)
        boardView.addSubview(badge)
        trumpBadge = badge
        trumpHostView = cv
        positionTrumpBadge(animated: false)
    }

    private func positionTrumpBadge(animated: Bool) {
        guard let badge = trumpBadge, let host = trumpHostView, host.superview != nil else { return }
        let target = CGPoint(x: host.frame.midX, y: host.frame.minY + 6)
        if animated {
            UIView.animate(withDuration: 0.25) { badge.center = target }
        } else {
            badge.center = target
        }
    }

    private func removeTrumpBadge() {
        trumpBadge?.removeFromSuperview()
        trumpBadge = nil
        trumpHostView = nil
    }

    private func flashWinner(_ outcome: TrickOutcome) {
        let zone = outcome.winner == .you ? youHudZone : cpuHudZone
        let color: UIColor = outcome.capturedTens > 0
            ? UIColor(red: 1, green: 0.78, blue: 0.2, alpha: 0.85)
            : UIColor(white: 1, alpha: 0.35)
        let flash = UIView(frame: zone.bounds)
        flash.backgroundColor = color
        flash.layer.cornerRadius = 10
        flash.isUserInteractionEnabled = false
        zone.addSubview(flash)
        UIView.animate(withDuration: 0.6, animations: { flash.alpha = 0 }) { _ in
            flash.removeFromSuperview()
        }
        if outcome.capturedTens > 0 {
            popTenBanner(count: outcome.capturedTens, winner: outcome.winner)
        }
    }

    private func popTenBanner(count: Int, winner: Seat) {
        let banner = UILabel()
        banner.text = count > 1 ? "🔟 ×\(count)!" : "🔟 captured!"
        banner.font = .systemFont(ofSize: 26, weight: .heavy)
        banner.textColor = UIColor(red: 1, green: 0.82, blue: 0.25, alpha: 1)
        banner.textAlignment = .center
        banner.sizeToFit()
        banner.center = CGPoint(x: trickArea.frame.midX, y: trickArea.frame.midY)
        banner.alpha = 0
        banner.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        view.addSubview(banner)
        UIView.animate(withDuration: 0.25, animations: {
            banner.alpha = 1
            banner.transform = .identity
        }) { _ in
            UIView.animate(withDuration: 0.4, delay: 0.4, options: [], animations: {
                banner.alpha = 0
                banner.transform = CGAffineTransform(translationX: 0, y: -30)
            }) { _ in banner.removeFromSuperview() }
        }
    }

    private func toast(_ msg: String) {
        let label = PaddedLabel()
        label.text = msg
        label.textColor = .white
        label.backgroundColor = UIColor(white: 0.05, alpha: 0.92)
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textAlignment = .center
        label.layer.cornerRadius = 10
        label.clipsToBounds = true
        label.alpha = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.topAnchor.constraint(equalTo: trickArea.topAnchor, constant: 8),
        ])
        UIView.animate(withDuration: 0.2, animations: { label.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.1, options: [], animations: { label.alpha = 0 }) { _ in
                label.removeFromSuperview()
            }
        }
    }

    @objc private func menuTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func resetTapped() {
        guard !isBusy else { return }
        newMatch()
        toast("New game dealt")
    }

    @objc private func infoTapped() {
        let alert = UIAlertController(title: viewModel.rulesTitle,
                                      message: viewModel.rulesBody, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: K.Button.ok, style: .default))
        present(alert, animated: true)
    }

    @objc private func primaryTapped() {
        guard engine.state.phase == .roundOver else { return }
        nextHand()
    }

    @objc private func secondaryTapped() {
        guard engine.state.phase == .roundOver else { return }
        newMatch()
    }

    private func clearBoard() {
        youHandViews.forEach { $0.removeFromSuperview() }
        cpuHandViews.forEach { $0.removeFromSuperview() }
        youPlayedView?.removeFromSuperview()
        cpuPlayedView?.removeFromSuperview()
        youHandViews.removeAll()
        cpuHandViews.removeAll()
        youPlayedView = nil
        cpuPlayedView = nil
        selectedView = nil
        removeTrumpBadge()
    }

    private func showRoundResult() {
        let s = engine.state
        var title = "Hand Over"
        if s.youTens == 4 { title = "🎉 MENDIKOT — You Win!" }
        else if s.cpuTens == 4 { title = "CPU MENDIKOT" }
        else if s.youTens > s.cpuTens || (s.youTens == s.cpuTens && s.youTricks > s.cpuTricks) { title = "You Win the Hand!" }
        else if s.cpuTens > s.youTens || (s.cpuTens == s.youTens && s.cpuTricks > s.youTricks) { title = "CPU Wins the Hand" }
        else { title = "Dead Heat" }

        let youWon = s.youTens == 4 || s.youTens > s.cpuTens
            || (s.youTens == s.cpuTens && s.youTricks > s.cpuTricks)
        viewModel.setOutcome(title, won: youWon)

        let msg = """
        \(s.statusMessage)

        Tens — You \(s.youTens)  •  CPU \(s.cpuTens)
        Tricks — You \(s.youTricks)  •  CPU \(s.cpuTricks)

        Match score — You \(s.youScore)  •  CPU \(s.cpuScore)
        """
        let alert = UIAlertController(title: title, message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Next Hand", style: .default) { [weak self] _ in
            self?.nextHand()
        })
        alert.addAction(UIAlertAction(title: "New Game", style: .destructive) { [weak self] _ in
            self?.newMatch()
        })
        present(alert, animated: true)
    }
}

private class PassthroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}

private class PaddedLabel: UILabel {
    private let inset = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: inset))
    }
    override var intrinsicContentSize: CGSize {
        let s = super.intrinsicContentSize
        return CGSize(width: s.width + inset.left + inset.right,
                      height: s.height + inset.top + inset.bottom)
    }
}
