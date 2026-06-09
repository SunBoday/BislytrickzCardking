import UIKit

class BisleyViewController: UIViewController {

    private let viewModel = BisleyViewModel()
    private var engine: BisleyEngine { viewModel.engine }

    private let placeholderContainer = UIView()
    private let cardContainer = BisleyPassthrough()

    private var placeholders: [BisleyPile: BisleyPileView] = [:]
    private var cardViews: [Int: CardView] = [:]
    private var selected: BisleyPile?

    private var cardSize: CGSize = .zero
    private var fanOffset: CGFloat = 20
    private var aceFrames: [CGRect] = []
    private var kingFrames: [CGRect] = []
    private var columnTops: [CGPoint] = []
    private var columnHeight: CGFloat = 0

    private let movesLabel = UILabel()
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
        movesLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        movesLabel.textColor = UIColor(white: 1, alpha: 0.85)
        movesLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(movesLabel)

        let title = UILabel()
        title.text = "Bisley"
        title.font = .systemFont(ofSize: 18, weight: .heavy)
        title.textColor = UIColor(white: 1, alpha: 0.92)
        title.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(title)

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
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -12),
            stack.heightAnchor.constraint(equalToConstant: 38),
            stack.widthAnchor.constraint(equalToConstant: 430),
            title.leadingAnchor.constraint(equalTo: stack.leadingAnchor),
            title.bottomAnchor.constraint(equalTo: stack.topAnchor, constant: -8),
            movesLabel.trailingAnchor.constraint(equalTo: stack.trailingAnchor),
            movesLabel.centerYAnchor.constraint(equalTo: title.centerYAnchor),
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
        var piles: [BisleyPile] = []
        for i in 0..<4 { piles.append(.ace(i)) }
        for i in 0..<4 { piles.append(.king(i)) }
        for i in 0..<13 { piles.append(.column(i)) }
        for pile in piles {
            let pv = BisleyPileView(pile: pile)
            pv.label.text = caption(pile)
            let tap = UITapGestureRecognizer(target: self, action: #selector(pileTapped(_:)))
            pv.addGestureRecognizer(tap)
            placeholderContainer.addSubview(pv)
            placeholders[pile] = pv
        }
    }

    private func caption(_ pile: BisleyPile) -> String {
        switch pile {
        case .ace: return "A↑"
        case .king: return "K↓"
        case .column: return ""
        }
    }

    private func computeMetrics() {
        let area = view.bounds.inset(by: view.safeAreaInsets)
        let margin: CGFloat = 8
        let availW = area.width - 2 * margin

        let cardW = min(availW / 14.4, 92)
        let gap = cardW * 0.1
        let cardH = cardW / 0.66
        cardSize = CGSize(width: cardW, height: cardH)
        fanOffset = cardH * 0.26
        columnHeight = cardH + 3 * fanOffset

        let x0 = area.minX + margin
        let y0 = area.minY + margin

        aceFrames = (0..<4).map { CGRect(x: x0 + CGFloat($0) * (cardW + gap), y: y0, width: cardW, height: cardH) }
        let kingBlockW = 4 * cardW + 3 * gap
        let kingX0 = area.maxX - margin - kingBlockW
        kingFrames = (0..<4).map { CGRect(x: kingX0 + CGFloat($0) * (cardW + gap), y: y0, width: cardW, height: cardH) }

        let colY = y0 + cardH + cardH * 0.34
        let totalColsW = 13 * cardW + 12 * gap
        let colStartX = area.minX + (area.width - totalColsW) / 2
        columnTops = (0..<13).map { CGPoint(x: colStartX + CGFloat($0) * (cardW + gap), y: colY) }
    }

    private func layoutPlaceholders() {
        let pad: CGFloat = 3
        func slot(_ r: CGRect) -> CGRect { r.insetBy(dx: -pad, dy: -pad) }
        for i in 0..<4 { placeholders[.ace(i)]?.frame = slot(aceFrames[i]) }
        for i in 0..<4 { placeholders[.king(i)]?.frame = slot(kingFrames[i]) }
        for i in 0..<13 {
            let r = CGRect(x: columnTops[i].x, y: columnTops[i].y, width: cardSize.width, height: columnHeight)
            placeholders[.column(i)]?.frame = slot(r)
        }
        placeholders.values.forEach { $0.applyMetrics(cornerRadius: cardSize.width * 0.09) }
    }

    private func cardKey(_ c: Card) -> Int { c.suit.rawValue * 100 + c.rank.rawValue }
    private func cardView(for card: Card) -> CardView? { cardViews[cardKey(card)] }

    private func createCardViewsIfNeeded() {
        guard cardViews.isEmpty else { return }
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                let card = Card(suit: suit, rank: rank)
                let cv = CardView(frame: CGRect(origin: .zero, size: cardSize))
                cv.card = card
                cv.highlightsTens = false
                cv.isUserInteractionEnabled = true
                cv.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(cardTapped(_:))))
                cardContainer.addSubview(cv)
                cardViews[cardKey(card)] = cv
            }
        }
    }

    private func render(animated: Bool) {
        let s = engine.state
        let legal = selected.map { engine.legalDestinations(from: $0) } ?? []

        func place(_ card: Card, frame: CGRect, lifted: Bool, sel: Bool) {
            guard let cv = cardView(for: card) else { return }
            cv.isFaceUp = true
            cv.isSelected = sel
            var f = frame
            if lifted { f.origin.y -= cardSize.height * 0.12 }
            let work = { cv.bounds = CGRect(origin: .zero, size: f.size); cv.center = CGPoint(x: f.midX, y: f.midY) }
            if animated { UIView.animate(withDuration: 0.24, delay: 0, options: .curveEaseInOut, animations: work) }
            else { work() }
        }

        for i in 0..<4 { for c in s.ace[i] { place(c, frame: aceFrames[i], lifted: false, sel: false) } }
        for i in 0..<4 { for c in s.king[i] { place(c, frame: kingFrames[i], lifted: false, sel: false) } }
        for i in 0..<13 {
            let n = s.columns[i].count
            for (j, c) in s.columns[i].enumerated() {
                let f = CGRect(x: columnTops[i].x, y: columnTops[i].y + CGFloat(j) * fanOffset,
                               width: cardSize.width, height: cardSize.height)
                let isTop = j == n - 1
                place(c, frame: f, lifted: isTop && selected == .column(i), sel: isTop && selected == .column(i))
            }
        }

        updateZOrder()
        for (pile, pv) in placeholders { pv.setHighlighted(legal.contains(pile)) }
        movesLabel.text = "Moves: \(s.moves)   Foundation: \(s.foundationCount)/52"
    }

    private func updateZOrder() {
        let s = engine.state
        func bring(_ cards: [Card]) { for c in cards { cardView(for: c).map { cardContainer.bringSubviewToFront($0) } } }
        for i in 0..<4 { bring(s.ace[i]) }
        for i in 0..<4 { bring(s.king[i]) }
        for i in 0..<13 { bring(s.columns[i]) }
        if let sel = selected, let top = engine.topCard(sel) { cardView(for: top).map { cardContainer.bringSubviewToFront($0) } }
    }

    @objc private func pileTapped(_ g: UITapGestureRecognizer) {
        guard let pv = g.view as? BisleyPileView else { return }
        handleTap(on: pv.pile)
    }

    @objc private func cardTapped(_ g: UITapGestureRecognizer) {
        guard let cv = g.view as? CardView, let card = cv.card, let pile = pileContaining(card) else { return }
        handleTap(on: pile)
    }

    private func handleTap(on pile: BisleyPile) {
        if let src = selected {
            if src == pile {
                if engine.sendToFoundation(from: src) != nil { selected = nil; render(animated: true); checkWin() }
                else { selected = nil; render(animated: true) }
                return
            }
            if let card = engine.topCard(src), engine.isMovableSource(src), engine.canPlace(card, on: pile) {
                engine.move(from: src, to: pile); selected = nil; render(animated: true); checkWin(); return
            }
        }
        if engine.isMovableSource(pile) { selected = pile; render(animated: true) }
        else { selected = nil; render(animated: true) }
    }

    private func pileContaining(_ card: Card) -> BisleyPile? {
        let s = engine.state
        for i in 0..<4 where s.ace[i].contains(card) { return .ace(i) }
        for i in 0..<4 where s.king[i].contains(card) { return .king(i) }
        for i in 0..<13 where s.columns[i].contains(card) { return .column(i) }
        return nil
    }

    private func checkWin() { if engine.state.isWon { showWin() } }

    @objc private func newGameTapped() {
        winOverlay?.removeFromSuperview(); winOverlay = nil
        selected = nil
        engine.newGame()
        render(animated: false)
    }

    @objc private func undoTapped() {
        guard engine.canUndo else { return }
        engine.undo(); selected = nil; render(animated: true)
    }

    @objc private func autoTapped() {
        var moved = false, pass = true
        while pass {
            pass = false
            for i in 0..<13 where engine.sendToFoundation(from: .column(i)) != nil { pass = true; moved = true }
        }
        if moved { selected = nil; render(animated: true); checkWin() }
    }

    @objc private func menuTapped() { navigationController?.popViewController(animated: true) }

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
        title.text = "🎉 Bisley Solved!"
        title.font = .systemFont(ofSize: 28, weight: .heavy)
        title.textColor = UIColor(red: 1, green: 0.85, blue: 0.35, alpha: 1)
        title.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(title)

        let sub = UILabel()
        sub.text = "All 52 cards home in \(engine.state.moves) moves."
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
            panel.widthAnchor.constraint(equalToConstant: 360),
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

private class BisleyPileView: UIView {
    let pile: BisleyPile
    let label = UILabel()
    init(pile: BisleyPile) {
        self.pile = pile
        super.init(frame: .zero)
        backgroundColor = UIColor(white: 1, alpha: 0.04)
        layer.borderWidth = 1.5
        layer.borderColor = UIColor(white: 1, alpha: 0.22).cgColor
        label.font = .systemFont(ofSize: 11, weight: .semibold)
        label.textColor = UIColor(white: 1, alpha: 0.3)
        label.textAlignment = .center
        addSubview(label)
    }
    required init?(coder: NSCoder) { fatalError() }
    func applyMetrics(cornerRadius: CGFloat) {
        layer.cornerRadius = cornerRadius
        label.frame = CGRect(x: 0, y: 0, width: bounds.width, height: min(bounds.height, 22))
    }
    func setHighlighted(_ on: Bool) {
        layer.borderColor = on ? UIColor(red: 0.3, green: 0.95, blue: 0.5, alpha: 1).cgColor
                               : UIColor(white: 1, alpha: 0.22).cgColor
        layer.borderWidth = on ? 3 : 1.5
        backgroundColor = on ? UIColor(red: 0.3, green: 0.95, blue: 0.5, alpha: 0.12)
                             : UIColor(white: 1, alpha: 0.04)
    }
}

private class BisleyPassthrough: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}
