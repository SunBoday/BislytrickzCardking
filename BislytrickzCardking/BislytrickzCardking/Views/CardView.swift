import UIKit

class CardView: UIView {

    var card: Card? { didSet { rebuild() } }
    var isFaceUp: Bool = true { didSet { rebuild() } }

    var isSelected: Bool = false { didSet { updateSelectionChrome() } }
    var isPlayable: Bool = true { didSet { updateDim() } }

    var highlightsTens: Bool = true { didSet { if let c = card { highlightTenIfNeeded(c) } } }

    private let faceView = UIView()
    private let backView = UIView()
    private let topIndex = UILabel()
    private let bottomIndex = UILabel()
    private let courtLabel = UILabel()
    private let aceLabel = UILabel()

    private var pipLabels: [UILabel] = []
    private var pipSpecs: [(x: CGFloat, y: CGFloat, flip: Bool)] = []

    private let backEmblem = UILabel()
    private let backInner = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.35
        clipsToBounds = false

        faceView.backgroundColor = UIColor(red: 0.99, green: 0.985, blue: 0.96, alpha: 1)
        faceView.layer.borderWidth = 1
        faceView.layer.borderColor = UIColor(white: 0.78, alpha: 1).cgColor
        faceView.clipsToBounds = true
        addSubview(faceView)

        topIndex.numberOfLines = 2
        topIndex.textAlignment = .center
        bottomIndex.numberOfLines = 2
        bottomIndex.textAlignment = .center
        bottomIndex.transform = CGAffineTransform(rotationAngle: .pi)
        courtLabel.textAlignment = .center
        aceLabel.textAlignment = .center
        [topIndex, bottomIndex, courtLabel, aceLabel].forEach { faceView.addSubview($0) }

        backView.backgroundColor = UIColor(red: 0.09, green: 0.20, blue: 0.45, alpha: 1)
        backView.clipsToBounds = true
        addSubview(backView)

        backInner.backgroundColor = .clear
        backInner.layer.borderColor = UIColor(red: 0.85, green: 0.78, blue: 0.45, alpha: 0.85).cgColor
        backInner.layer.borderWidth = 1.5
        backView.addSubview(backInner)

        backEmblem.text = "❖"
        backEmblem.textAlignment = .center
        backEmblem.textColor = UIColor(red: 0.85, green: 0.78, blue: 0.45, alpha: 0.9)
        backView.addSubview(backEmblem)

        rebuild()
    }

    private func rebuild() {
        let radius = max(4, bounds.width * 0.09)
        layer.cornerRadius = radius
        faceView.layer.cornerRadius = radius
        backView.layer.cornerRadius = radius

        backView.isHidden = isFaceUp
        faceView.isHidden = !isFaceUp

        guard let card = card else { return }

        if isFaceUp {
            let color = card.suit.color
            let idx = NSMutableAttributedString()
            idx.append(NSAttributedString(string: card.rank.display + "\n"))
            idx.append(NSAttributedString(string: card.suit.symbol))
            topIndex.attributedText = idx
            bottomIndex.attributedText = idx
            topIndex.textColor = color
            bottomIndex.textColor = color

            configureCenter(for: card, color: color)
            highlightTenIfNeeded(card)
        }
        setNeedsLayout()
    }

    private func configureCenter(for card: Card, color: UIColor) {

        pipLabels.forEach { $0.removeFromSuperview() }
        pipLabels.removeAll()
        pipSpecs.removeAll()
        courtLabel.isHidden = true
        aceLabel.isHidden = true

        switch card.rank {
        case .ace:
            aceLabel.isHidden = false
            aceLabel.text = card.suit.symbol
            aceLabel.textColor = color
        case .jack, .queen, .king:
            courtLabel.isHidden = false
            courtLabel.text = card.rank.display
            courtLabel.textColor = color
        default:
            pipSpecs = CardView.pipLayout(for: card.rank)
            for spec in pipSpecs {
                let l = UILabel()
                l.text = card.suit.symbol
                l.textAlignment = .center
                l.textColor = color
                if spec.flip { l.transform = CGAffineTransform(rotationAngle: .pi) }
                faceView.addSubview(l)
                pipLabels.append(l)
            }
        }
    }

    private func highlightTenIfNeeded(_ card: Card) {
        if card.isTen && highlightsTens {
            faceView.layer.borderColor = UIColor(red: 0.95, green: 0.72, blue: 0.12, alpha: 1).cgColor
            faceView.layer.borderWidth = 2
            faceView.backgroundColor = UIColor(red: 1.0, green: 0.98, blue: 0.90, alpha: 1)
        } else {
            faceView.layer.borderColor = UIColor(white: 0.78, alpha: 1).cgColor
            faceView.layer.borderWidth = 1
            faceView.backgroundColor = UIColor(red: 0.99, green: 0.985, blue: 0.96, alpha: 1)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let radius = max(4, bounds.width * 0.09)
        layer.cornerRadius = radius
        faceView.frame = bounds
        backView.frame = bounds
        faceView.layer.cornerRadius = radius
        backView.layer.cornerRadius = radius
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: radius).cgPath

        let w = bounds.width
        let h = bounds.height

        let idxW = w * 0.30
        let idxH = h * 0.34
        topIndex.font = .systemFont(ofSize: w * 0.15, weight: .bold)
        bottomIndex.font = topIndex.font
        topIndex.frame = CGRect(x: w * 0.06, y: h * 0.04, width: idxW, height: idxH)
        bottomIndex.frame = CGRect(x: w - w * 0.06 - idxW, y: h - h * 0.04 - idxH, width: idxW, height: idxH)

        courtLabel.font = .systemFont(ofSize: w * 0.35, weight: .semibold)
        courtLabel.frame = CGRect(x: w * 0.18, y: h * 0.28, width: w * 0.64, height: h * 0.44)
        aceLabel.font = .systemFont(ofSize: w * 0.62)
        aceLabel.frame = CGRect(x: w * 0.18, y: h * 0.22, width: w * 0.64, height: h * 0.56)

        let pipSize = w * 0.26
        let pipFont = UIFont.systemFont(ofSize: w * 0.15)
        for (i, l) in pipLabels.enumerated() where i < pipSpecs.count {
            let spec = pipSpecs[i]
            l.font = pipFont
            l.frame = CGRect(x: spec.x * w - pipSize / 2,
                             y: spec.y * h - pipSize / 2,
                             width: pipSize, height: pipSize)
        }

        let inset = w * 0.12
        backInner.frame = backView.bounds.insetBy(dx: inset, dy: inset)
        backInner.layer.cornerRadius = radius * 0.6
        backEmblem.font = .systemFont(ofSize: w * 0.42)
        backEmblem.frame = backView.bounds
    }

    private func updateSelectionChrome() {
        if isSelected {
            layer.shadowColor = UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1).cgColor
            layer.shadowOpacity = 0.9
            layer.shadowRadius = 8
            faceView.layer.borderColor = UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1).cgColor
            faceView.layer.borderWidth = 2.5
        } else {
            layer.shadowColor = UIColor.black.cgColor
            layer.shadowOpacity = 0.35
            layer.shadowRadius = 4
            if let c = card { highlightTenIfNeeded(c) }
        }
    }

    private func updateDim() {
        UIView.animate(withDuration: 0.15) {
            self.faceView.alpha = self.isPlayable ? 1.0 : 0.55
        }
    }

    func setFaceUp(_ faceUp: Bool, animated: Bool) {
        guard animated else { isFaceUp = faceUp; return }
        let direction: UIView.AnimationOptions = .transitionFlipFromRight
        UIView.transition(with: self, duration: 0.35, options: [direction], animations: {
            self.isFaceUp = faceUp
        })
    }

    private static func pipLayout(for rank: Rank) -> [(x: CGFloat, y: CGFloat, flip: Bool)] {
        let L: CGFloat = 0.30, C: CGFloat = 0.5, R: CGFloat = 0.70
        let yT: CGFloat = 0.18, yC: CGFloat = 0.5, yB: CGFloat = 0.82
        let yU: CGFloat = 0.385, yLo: CGFloat = 0.615
        func p(_ x: CGFloat, _ y: CGFloat) -> (x: CGFloat, y: CGFloat, flip: Bool) { (x, y, y > 0.5) }

        switch rank {
        case .two:
            return [p(C, yT), p(C, yB)]
        case .three:
            return [p(C, yT), p(C, yC), p(C, yB)]
        case .four:
            return [p(L, yT), p(R, yT), p(L, yB), p(R, yB)]
        case .five:
            return [p(L, yT), p(R, yT), p(C, yC), p(L, yB), p(R, yB)]
        case .six:
            return [p(L, yT), p(R, yT), p(L, yC), p(R, yC), p(L, yB), p(R, yB)]
        case .seven:
            return [p(L, yT), p(R, yT), p(C, 0.34),
                    p(L, yC), p(R, yC), p(L, yB), p(R, yB)]
        case .eight:
            return [p(L, yT), p(R, yT), p(C, 0.34),
                    p(L, yC), p(R, yC), p(C, 0.66),
                    p(L, yB), p(R, yB)]
        case .nine:
            return [p(L, yT), p(R, yT), p(L, yU), p(R, yU), p(C, yC),
                    p(L, yLo), p(R, yLo), p(L, yB), p(R, yB)]
        case .ten:
            return [p(L, yT), p(R, yT), p(C, 0.30),
                    p(L, yU), p(R, yU), p(L, yLo), p(R, yLo),
                    p(C, 0.70), p(L, yB), p(R, yB)]
        default:
            return []
        }
    }
}
