import UIKit

class SolitaireViewController: UIViewController {

    private let viewModel = SolitaireViewModel()
    private var engine: SolitaireEngine { viewModel.engine }

    private let placeholderContainer = UIView()
    private let cardContainer = SolitairePassthrough()
    private let controlBar = UIView()

    private var placeholders: [SolitairePile: PileView] = [:]
    private var cardViews: [Int: CardView] = [:]

    private var selected: SolitairePile?

    private var cardSize: CGSize = .zero
    private var fanOffset: CGFloat = 18
    private var stockFrame = CGRect.zero
    private var wasteFrame = CGRect.zero
    private var aceFrames: [CGRect] = []
    private var kingFrames: [CGRect] = []
    private var reserveOrigins: [CGPoint] = []
    private var tableauFrames: [CGRect] = []

    private let movesLabel = UILabel()
    private let titleLabel = UILabel()
    private var winOverlay: UIView?

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
    override var prefersStatusBarHidden: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.ink
        view.installAppBackground()

        placeholderContainer.frame = view.bounds
        placeholderContainer.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(placeholderContainer)

        cardContainer.frame = view.bounds
        cardContainer.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(cardContainer)

        setupControls()
        buildPlaceholders()
        engine.newGame()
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
        computeMetrics()
        layoutPlaceholders()
        createCardViewsIfNeeded()
        render(animated: false)
    }

    private func setupControls() {
        titleLabel.text = "Aces & Kings"
        titleLabel.font = .systemFont(ofSize: 20, weight: .heavy)
        titleLabel.textColor = UIColor(white: 1, alpha: 0.92)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        movesLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        movesLabel.textColor = UIColor(white: 1, alpha: 0.8)
        movesLabel.textAlignment = .right
        movesLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(movesLabel)

        let backB  = barButton(asset: K.Asset.back,  UIColor(red: 0.5, green: 0.2, blue: 0.25, alpha: 1), #selector(menuTapped))
        let resetB = barButton(asset: K.Asset.reset, UIColor(red: 0.15, green: 0.5, blue: 0.8, alpha: 1), #selector(newGameTapped))
        let infoB  = barButton(asset: K.Asset.info,  UIColor(red: 0.3, green: 0.35, blue: 0.42, alpha: 1), #selector(infoTapped))
        let undoB  = barButton(title: K.Button.undo, UIColor(red: 0.45, green: 0.4, blue: 0.5, alpha: 1), #selector(undoTapped))
        let autoB  = barButton(title: K.Button.auto, UIColor(red: 0.2, green: 0.55, blue: 0.3, alpha: 1), #selector(autoTapped))

        let stack = UIStackView(arrangedSubviews: [backB, resetB, infoB, undoB, autoB])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -14),
            stack.heightAnchor.constraint(equalToConstant: 38),
            stack.widthAnchor.constraint(equalToConstant: 430),

            movesLabel.trailingAnchor.constraint(equalTo: stack.trailingAnchor),
            movesLabel.bottomAnchor.constraint(equalTo: stack.topAnchor, constant: -8),

            titleLabel.leadingAnchor.constraint(equalTo: stack.leadingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: movesLabel.bottomAnchor),
        ])
    }

    private func barButton(title: String? = nil, asset: String? = nil, _ color: UIColor, _ action: Selector) -> UIButton {
        let b = UIFactory.barButton(title: title, asset: asset, color: color)
        b.addTarget(self, action: action, for: .touchUpInside)
        return b
    }

    @objc private func infoTapped() {
        let alert = UIAlertController(title: viewModel.rulesTitle,
                                      message: viewModel.rulesBody, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: K.Button.ok, style: .default))
        present(alert, animated: true)
    }

    private func buildPlaceholders() {
        var piles: [SolitairePile] = [.stock, .waste]
        for i in 0..<4 { piles.append(.ace(i)) }
        for i in 0..<4 { piles.append(.king(i)) }
        for i in 0..<2 { piles.append(.reserve(i)) }
        for i in 0..<4 { piles.append(.tableau(i)) }

        for pile in piles {
            let pv = PileView(pile: pile)
            pv.label.text = placeholderCaption(pile)
            let tap = UITapGestureRecognizer(target: self, action: #selector(pileTapped(_:)))
            pv.addGestureRecognizer(tap)
            placeholderContainer.addSubview(pv)
            placeholders[pile] = pv
        }
    }

    private func placeholderCaption(_ pile: SolitairePile) -> String {
        switch pile {
        case .stock: return "STOCK"
        case .waste: return "WASTE"
        case .ace: return "A↑"
        case .king: return "K↓"
        case .reserve: return "RESERVE"
        case .tableau: return ""
        }
    }

    private func computeMetrics() {
        let safe = view.safeAreaInsets
        let area = view.bounds.inset(by: safe)
        let margin: CGFloat = 10
        let availW = area.width - 2 * margin
        let availH = area.height - 2 * margin

        let wByWidth = availW / 11.8
        let wByHeight = (availH / 6.5)
        let cardW = min(min(wByWidth, wByHeight), 84)
        let cardH = cardW / 0.66
        cardSize = CGSize(width: cardW, height: cardH)

        let gap = cardW * 0.14
        let groupGap = cardW * 0.42
        fanOffset = max(12, min(cardH * 0.17, (availH - cardH - (cardH * 1.12)) / 12))

        let x0 = area.minX + margin
        let y0 = area.minY + margin

        stockFrame = CGRect(x: x0, y: y0, width: cardW, height: cardH)
        wasteFrame = CGRect(x: x0 + cardW + gap, y: y0, width: cardW, height: cardH)

        let aceX = x0 + 2 * cardW + gap + groupGap
        aceFrames = (0..<4).map { CGRect(x: aceX + CGFloat($0) * (cardW + gap), y: y0, width: cardW, height: cardH) }
        let kingX = aceX + 4 * cardW + 3 * gap + groupGap
        kingFrames = (0..<4).map { CGRect(x: kingX + CGFloat($0) * (cardW + gap), y: y0, width: cardW, height: cardH) }

        let ry = y0 + cardH + cardH * 0.12
        reserveOrigins = [CGPoint(x: x0, y: ry), CGPoint(x: x0 + cardW + gap, y: ry)]

        let foundLeft = aceX
        let foundRight = kingX + 4 * cardW + 3 * gap
        let center = (foundLeft + foundRight) / 2
        let tabBlockW = 4 * cardW + 3 * gap
        let tabX = center - tabBlockW / 2
        let tabY = y0 + cardH + cardH * 0.55
        tableauFrames = (0..<4).map { CGRect(x: tabX + CGFloat($0) * (cardW + gap), y: tabY, width: cardW, height: cardH) }
    }

    private func layoutPlaceholders() {
        placeholders[.stock]?.frame = stockFrame
        placeholders[.waste]?.frame = wasteFrame
        for i in 0..<4 { placeholders[.ace(i)]?.frame = aceFrames[i] }
        for i in 0..<4 { placeholders[.king(i)]?.frame = kingFrames[i] }
        for i in 0..<2 {
            placeholders[.reserve(i)]?.frame = CGRect(origin: reserveOrigins[i], size: cardSize)
        }
        for i in 0..<4 { placeholders[.tableau(i)]?.frame = tableauFrames[i] }
        placeholders.values.forEach { $0.applyMetrics(cornerRadius: cardSize.width * 0.09) }
    }

    private func cardKey(_ c: Card) -> Int { c.suit.rawValue * 100 + c.rank.rawValue }

    private func createCardViewsIfNeeded() {
        guard cardViews.isEmpty else { return }
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                let card = Card(suit: suit, rank: rank)
                let cv = CardView(frame: CGRect(origin: .zero, size: cardSize))
                cv.card = card
                cv.highlightsTens = false
                cv.isUserInteractionEnabled = true
                let tap = UITapGestureRecognizer(target: self, action: #selector(cardTapped(_:)))
                cv.addGestureRecognizer(tap)
                cardContainer.addSubview(cv)
                cardViews[cardKey(card)] = cv
            }
        }
    }

    private func cardView(for card: Card) -> CardView? { cardViews[cardKey(card)] }

    private func render(animated: Bool) {
        let s = engine.state
        let legalDests = selected.map { engine.legalDestinations(from: $0) } ?? []

        func place(_ card: Card, frame: CGRect, faceUp: Bool, lifted: Bool, selectedCard: Bool) {
            guard let cv = cardView(for: card) else { return }
            cv.isFaceUp = faceUp
            cv.isSelected = selectedCard
            var f = frame
            if lifted { f.origin.y -= cardSize.height * 0.12 }
            let work = { cv.bounds = CGRect(origin: .zero, size: f.size); cv.center = CGPoint(x: f.midX, y: f.midY) }
            if animated {
                UIView.animate(withDuration: 0.26, delay: 0, options: .curveEaseInOut, animations: work)
            } else { work() }
        }

        let selTop: Card? = selected.flatMap { engine.topCard($0) }

        for c in s.stock { place(c, frame: stockFrame, faceUp: false, lifted: false, selectedCard: false) }

        let wasteCount = s.waste.count
        for (i, c) in s.waste.enumerated() {
            let fromTop = wasteCount - 1 - i
            let off = CGFloat(max(0, 2 - fromTop)) * cardSize.width * 0.22
            var f = wasteFrame; f.origin.x += off
            let wasteSel = c == selTop && selected == .waste
            place(c, frame: f, faceUp: true, lifted: wasteSel, selectedCard: wasteSel)
        }

        for i in 0..<4 { for c in s.ace[i] { place(c, frame: aceFrames[i], faceUp: true, lifted: false, selectedCard: false) } }
        for i in 0..<4 { for c in s.king[i] { place(c, frame: kingFrames[i], faceUp: true, lifted: false, selectedCard: false) } }

        for i in 0..<2 {
            let n = s.reserve[i].count
            for (j, c) in s.reserve[i].enumerated() {
                let f = CGRect(x: reserveOrigins[i].x, y: reserveOrigins[i].y + CGFloat(j) * fanOffset,
                               width: cardSize.width, height: cardSize.height)
                let isTop = j == n - 1
                place(c, frame: f, faceUp: true, lifted: isTop && selected == .reserve(i), selectedCard: isTop && selected == .reserve(i))
            }
        }

        for i in 0..<4 {
            for c in s.tableau[i] {
                place(c, frame: tableauFrames[i], faceUp: true, lifted: selected == .tableau(i),
                      selectedCard: selected == .tableau(i))
            }
        }

        updateZOrder()
        updateHighlights(legalDests: legalDests)
        movesLabel.text = "Moves: \(s.moves)   Foundation: \(s.foundationCount)/52"
    }

    private func updateZOrder() {
        let s = engine.state
        func bring(_ cards: [Card]) { for c in cards { cardView(for: c).map { cardContainer.bringSubviewToFront($0) } } }
        bring(s.stock)
        for i in 0..<2 { bring(s.reserve[i]) }
        for i in 0..<4 { bring(s.ace[i]) }
        for i in 0..<4 { bring(s.king[i]) }
        for i in 0..<4 { bring(s.tableau[i]) }
        bring(s.waste)
        if let sel = selected, let top = engine.topCard(sel) { cardView(for: top).map { cardContainer.bringSubviewToFront($0) } }
    }

    private func updateHighlights(legalDests: [SolitairePile]) {
        for (pile, pv) in placeholders {
            pv.setHighlighted(legalDests.contains(pile))
        }
    }

    @objc private func pileTapped(_ g: UITapGestureRecognizer) {
        guard let pv = g.view as? PileView else { return }
        handleTap(on: pv.pile)
    }

    @objc private func cardTapped(_ g: UITapGestureRecognizer) {
        guard let cv = g.view as? CardView, let card = cv.card,
              let pile = pileContaining(card) else { return }
        handleTap(on: pile)
    }

    private func handleTap(on pile: SolitairePile) {
        if case .stock = pile {
            engine.dealStock()
            selected = nil
            render(animated: true)
            return
        }

        if let src = selected {
            if src == pile {

                if engine.sendToFoundation(from: src) != nil {
                    selected = nil; render(animated: true); checkWin()
                } else {
                    selected = nil; render(animated: true)
                }
                return
            }

            if let card = engine.topCard(src), engine.isMovableSource(src), engine.canPlace(card, on: pile) {
                engine.move(from: src, to: pile)
                selected = nil
                render(animated: true)
                checkWin()
                return
            }

        }

        if engine.isMovableSource(pile) {
            selected = pile
            render(animated: true)
        } else {
            selected = nil
            render(animated: true)
        }
    }

    private func pileContaining(_ card: Card) -> SolitairePile? {
        let s = engine.state
        if s.stock.contains(card) { return .stock }
        if s.waste.contains(card) { return .waste }
        for i in 0..<4 where s.ace[i].contains(card) { return .ace(i) }
        for i in 0..<4 where s.king[i].contains(card) { return .king(i) }
        for i in 0..<2 where s.reserve[i].contains(card) { return .reserve(i) }
        for i in 0..<4 where s.tableau[i].contains(card) { return .tableau(i) }
        return nil
    }

    private func checkWin() {
        guard engine.state.isWon else { return }
        showWin()
    }

    @objc private func newGameTapped() {
        winOverlay?.removeFromSuperview(); winOverlay = nil
        selected = nil
        engine.newGame()
        render(animated: false)
    }

    @objc private func undoTapped() {
        guard engine.canUndo else { return }
        engine.undo()
        selected = nil
        render(animated: true)
    }

    @objc private func autoTapped() {
        var moved = false
        var pass = true
        let sources: [SolitairePile] = [.waste, .reserve(0), .reserve(1),
                                        .tableau(0), .tableau(1), .tableau(2), .tableau(3)]
        while pass {
            pass = false
            for src in sources where engine.sendToFoundation(from: src) != nil {
                pass = true; moved = true
            }
        }
        if moved {
            selected = nil
            render(animated: true)
            checkWin()
        }
    }

    @objc private func menuTapped() {
        navigationController?.popViewController(animated: true)
    }

    private func showWin() {
        viewModel.setOutcome("Solved in \(engine.state.moves) moves", won: true)
        let overlay = UIView(frame: view.bounds)
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlay.backgroundColor = UIColor(white: 0, alpha: 0.55)

        let panel = UIView()
        panel.backgroundColor = UIColor(red: 0.1, green: 0.3, blue: 0.16, alpha: 1)
        panel.layer.cornerRadius = 16
        panel.layer.borderColor = UIColor(red: 0.95, green: 0.82, blue: 0.3, alpha: 1).cgColor
        panel.layer.borderWidth = 2
        panel.translatesAutoresizingMaskIntoConstraints = false
        overlay.addSubview(panel)

        let title = UILabel()
        title.text = "🎉 You Win!"
        title.font = .systemFont(ofSize: 30, weight: .heavy)
        title.textColor = UIColor(red: 1, green: 0.85, blue: 0.35, alpha: 1)
        title.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(title)

        let sub = UILabel()
        sub.text = "All 52 cards on the foundations in \(engine.state.moves) moves."
        sub.font = .systemFont(ofSize: 15, weight: .medium)
        sub.textColor = .white
        sub.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(sub)

        let again = barButton(title: K.Button.newGame, UIColor(red: 0.15, green: 0.5, blue: 0.8, alpha: 1), #selector(newGameTapped))
        again.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(again)

        NSLayoutConstraint.activate([
            panel.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            panel.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            panel.widthAnchor.constraint(equalToConstant: 380),
            panel.heightAnchor.constraint(equalToConstant: 180),

            title.topAnchor.constraint(equalTo: panel.topAnchor, constant: 24),
            title.centerXAnchor.constraint(equalTo: panel.centerXAnchor),
            sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 12),
            sub.centerXAnchor.constraint(equalTo: panel.centerXAnchor),
            again.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -22),
            again.centerXAnchor.constraint(equalTo: panel.centerXAnchor),
            again.widthAnchor.constraint(equalToConstant: 160),
            again.heightAnchor.constraint(equalToConstant: 40),
        ])

        view.addSubview(overlay)
        winOverlay = overlay
        overlay.alpha = 0
        UIView.animate(withDuration: 0.3) { overlay.alpha = 1 }
    }
}

private class PileView: UIView {
    let pile: SolitairePile
    let label = UILabel()

    init(pile: SolitairePile) {
        self.pile = pile
        super.init(frame: .zero)
        backgroundColor = UIColor(white: 1, alpha: 0.04)
        layer.borderWidth = 1.5
        layer.borderColor = UIColor(white: 1, alpha: 0.22).cgColor
        label.font = .systemFont(ofSize: 11, weight: .semibold)
        label.textColor = UIColor(white: 1, alpha: 0.3)
        label.textAlignment = .center
        label.numberOfLines = 1
        label.adjustsFontSizeToFitWidth = true
        addSubview(label)
    }

    required init?(coder: NSCoder) { fatalError() }

    func applyMetrics(cornerRadius: CGFloat) {
        layer.cornerRadius = cornerRadius
        label.frame = bounds
    }

    func setHighlighted(_ on: Bool) {
        layer.borderColor = on
            ? UIColor(red: 0.3, green: 0.95, blue: 0.5, alpha: 1).cgColor
            : UIColor(white: 1, alpha: 0.22).cgColor
        layer.borderWidth = on ? 3 : 1.5
        backgroundColor = on ? UIColor(red: 0.3, green: 0.95, blue: 0.5, alpha: 0.12)
                             : UIColor(white: 1, alpha: 0.04)
    }
}

private class SolitairePassthrough: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}
