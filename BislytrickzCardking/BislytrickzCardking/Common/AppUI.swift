import UIKit

enum Theme {
    static let gold    = UIColor(red: 1.00, green: 0.82, blue: 0.35, alpha: 1)
    static let cream   = UIColor(red: 0.98, green: 0.97, blue: 0.92, alpha: 1)
    static let ink     = UIColor(red: 0.04, green: 0.08, blue: 0.14, alpha: 1)

    static let teal    = UIColor(red: 0.10, green: 0.52, blue: 0.62, alpha: 1)
    static let tealLo  = UIColor(red: 0.05, green: 0.30, blue: 0.42, alpha: 1)
    static let purple  = UIColor(red: 0.42, green: 0.30, blue: 0.66, alpha: 1)
    static let purpLo  = UIColor(red: 0.24, green: 0.16, blue: 0.44, alpha: 1)
    static let green   = UIColor(red: 0.16, green: 0.52, blue: 0.34, alpha: 1)
    static let greenLo = UIColor(red: 0.07, green: 0.34, blue: 0.20, alpha: 1)

    static func panel(_ alpha: CGFloat = 0.42) -> UIColor { UIColor(white: 0.04, alpha: alpha) }
    static let hairline = UIColor(white: 1, alpha: 0.18)
}

extension UIImage {

    func scaledToHeight(_ height: CGFloat) -> UIImage {
        guard size.height > 0 else { return self }
        let scale = height / size.height
        let newSize = CGSize(width: size.width * scale, height: height)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in draw(in: CGRect(origin: .zero, size: newSize)) }
    }
}

extension UIView {

    @discardableResult
    func installAppBackground() -> UIVisualEffectView {
        let image = UIImageView(image: UIImage(named: K.Asset.bg))
        image.contentMode = .scaleAspectFill
        image.frame = bounds
        image.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        image.clipsToBounds = true
        insertSubview(image, at: 0)

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.frame = bounds
        blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blur.alpha = 0.5
        insertSubview(blur, at: 1)
        return blur
    }
}

class AppViewController: UIViewController {

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
    override var prefersStatusBarHidden: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.ink
        view.installAppBackground()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    @discardableResult
    func installHeader(title: String, subtitle: String? = nil) -> UIView {
        let header = UIView()
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        let back = UIFactory.roundIconButton(K.Asset.back)
        back.addTarget(self, action: #selector(popBack), for: .touchUpInside)
        back.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(back)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 26, weight: .heavy)
        titleLabel.textColor = Theme.gold
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(titleLabel)

        let sub = UILabel()
        sub.text = subtitle
        sub.font = .systemFont(ofSize: 13, weight: .semibold)
        sub.textColor = UIColor(white: 1, alpha: 0.75)
        sub.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(sub)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: safe.topAnchor, constant: 10),
            header.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 18),
            header.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -18),
            header.heightAnchor.constraint(equalToConstant: 50),

            back.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            back.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            back.widthAnchor.constraint(equalToConstant: 46),
            back.heightAnchor.constraint(equalToConstant: 46),

            titleLabel.leadingAnchor.constraint(equalTo: back.trailingAnchor, constant: 14),
            titleLabel.topAnchor.constraint(equalTo: header.topAnchor, constant: subtitle == nil ? 10 : 2),

            sub.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            sub.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 0),
        ])
        return header
    }

    @objc func popBack() {
        navigationController?.popViewController(animated: true)
    }
}

final class LandscapeNavigationController: UINavigationController {
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        topViewController?.supportedInterfaceOrientations ?? .landscape
    }
    override var prefersStatusBarHidden: Bool {
        topViewController?.prefersStatusBarHidden ?? true
    }
}

enum UIFactory {

    static func roundIconButton(_ asset: String, tint: UIColor = Theme.cream, diameter: CGFloat = 46) -> UIButton {
        let b = UIButton(type: .system)
        b.backgroundColor = UIColor(white: 0.05, alpha: 0.5)
        b.layer.cornerRadius = diameter / 2
        b.layer.borderWidth = 1
        b.layer.borderColor = Theme.hairline.cgColor
        b.tintColor = tint
        if let img = UIImage(named: asset)?.withRenderingMode(.alwaysOriginal) {
            b.setImage(img, for: .normal)
        }
        b.imageView?.contentMode = .scaleAspectFit
        b.contentEdgeInsets = UIEdgeInsets(top: diameter * 0.24, left: diameter * 0.24,
                                           bottom: diameter * 0.24, right: diameter * 0.24)
        return b
    }

    static func pillButton(_ title: String, colors: [UIColor], icon: String? = nil) -> GradientButton {
        let b = GradientButton(type: .custom)
        b.setColors(colors)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 18, weight: .heavy)
        b.setTitleColor(.white, for: .normal)
        b.layer.cornerRadius = 16
        b.tintColor = .white
        if let icon = icon, let img = UIImage(named: icon)?.scaledToHeight(22).withRenderingMode(.alwaysOriginal) {
            b.setImage(img, for: .normal)
            b.imageView?.contentMode = .scaleAspectFit
            b.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 8)
        }
        b.contentEdgeInsets = UIEdgeInsets(top: 12, left: 26, bottom: 12, right: 26)
        return b
    }

    static func barButton(title: String? = nil, asset: String? = nil, color: UIColor) -> UIButton {
        let b = UIButton(type: .system)
        b.backgroundColor = color
        b.layer.cornerRadius = 8
        b.tintColor = .white
        b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        if let title = title { b.setTitle(title, for: .normal) }
        if let asset = asset, let img = UIImage(named: asset)?.scaledToHeight(20).withRenderingMode(.alwaysOriginal) {
            b.setImage(img, for: .normal)
            b.imageView?.contentMode = .scaleAspectFit
        }
        return b
    }

    static func menuRow(title: String, asset: String, accent: UIColor) -> UIControl {
        let row = TappableContainer()
        row.backgroundColor = Theme.panel(0.5)
        row.layer.cornerRadius = 14
        row.layer.borderWidth = 1
        row.layer.borderColor = Theme.hairline.cgColor

        let chip = UIView()
        chip.backgroundColor = accent.withAlphaComponent(0.9)
        chip.layer.cornerRadius = 11
        chip.translatesAutoresizingMaskIntoConstraints = false
        chip.isUserInteractionEnabled = false
        row.addSubview(chip)

        let icon = UIImageView(image: UIImage(named: asset)?.withRenderingMode(.alwaysOriginal))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        chip.addSubview(icon)

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = Theme.cream
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isUserInteractionEnabled = false
        row.addSubview(label)

        let chevron = UILabel()
        chevron.text = "›"
        chevron.font = .systemFont(ofSize: 26, weight: .bold)
        chevron.textColor = UIColor(white: 1, alpha: 0.6)
        chevron.translatesAutoresizingMaskIntoConstraints = false
        chevron.isUserInteractionEnabled = false
        row.addSubview(chevron)

        NSLayoutConstraint.activate([
            chip.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 12),
            chip.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            chip.widthAnchor.constraint(equalToConstant: 42),
            chip.heightAnchor.constraint(equalToConstant: 42),

            icon.centerXAnchor.constraint(equalTo: chip.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: chip.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 24),
            icon.heightAnchor.constraint(equalToConstant: 24),

            label.leadingAnchor.constraint(equalTo: chip.trailingAnchor, constant: 14),
            label.centerYAnchor.constraint(equalTo: row.centerYAnchor),

            chevron.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
            chevron.centerYAnchor.constraint(equalTo: row.centerYAnchor),
        ])
        return row
    }

    static func panel() -> UIView {
        let v = UIView()
        v.backgroundColor = Theme.panel(0.5)
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 1
        v.layer.borderColor = Theme.hairline.cgColor
        return v
    }
}

class TappableContainer: UIControl {
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.12) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
                self.alpha = self.isHighlighted ? 0.85 : 1
            }
        }
    }
}

class GradientButton: UIButton {
    private let gradient = CAGradientLayer()

    override init(frame: CGRect) { super.init(frame: frame); setup() }
    required init?(coder: NSCoder) { super.init(coder: coder); setup() }

    private func setup() {
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        layer.insertSublayer(gradient, at: 0)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.4
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 4)
    }

    func setColors(_ colors: [UIColor]) {
        gradient.colors = colors.map { $0.cgColor }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
        gradient.cornerRadius = layer.cornerRadius
        if let t = titleLabel { bringSubviewToFront(t) }
        if let i = imageView { bringSubviewToFront(i) }
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
            }
        }
    }
}

final class GameMenuButton: UIControl {

    var kind: GameKind?

    private let face = UIView()
    private let gradient = CAGradientLayer()
    private let glow = CAGradientLayer()

    init(title: String, tag: String, rank: Rank, suit: Suit, colors: [UIColor]) {
        super.init(frame: .zero)

        face.translatesAutoresizingMaskIntoConstraints = false
        face.clipsToBounds = true
        face.isUserInteractionEnabled = false
        face.layer.borderColor = Theme.gold.withAlphaComponent(0.95).cgColor
        face.layer.borderWidth = 2.5
        addSubview(face)
        NSLayoutConstraint.activate([
            face.topAnchor.constraint(equalTo: topAnchor),
            face.bottomAnchor.constraint(equalTo: bottomAnchor),
            face.leadingAnchor.constraint(equalTo: leadingAnchor),
            face.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])

        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0.1, y: 0)
        gradient.endPoint = CGPoint(x: 0.95, y: 1)
        face.layer.addSublayer(gradient)

        glow.colors = [UIColor(white: 1, alpha: 0.16).cgColor, UIColor(white: 1, alpha: 0).cgColor]
        glow.startPoint = CGPoint(x: 0.5, y: 0)
        glow.endPoint = CGPoint(x: 0.5, y: 0.55)
        face.layer.addSublayer(glow)

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.45
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 7)

        let watermark = UILabel()
        watermark.text = suit.symbol
        watermark.font = .systemFont(ofSize: 150, weight: .bold)
        watermark.textColor = UIColor(white: 1, alpha: 0.08)
        watermark.translatesAutoresizingMaskIntoConstraints = false
        face.addSubview(watermark)

        let cornerTL = cornerIndex(rank: rank, suit: suit)
        let cornerBR = cornerIndex(rank: rank, suit: suit)
        cornerBR.transform = CGAffineTransform(rotationAngle: .pi)
        [cornerTL, cornerBR].forEach { face.addSubview($0) }

        let badge = UIView()
        badge.backgroundColor = UIColor(white: 1, alpha: 0.16)
        badge.layer.cornerRadius = 33
        badge.translatesAutoresizingMaskIntoConstraints = false
        badge.widthAnchor.constraint(equalToConstant: 66).isActive = true
        badge.heightAnchor.constraint(equalToConstant: 66).isActive = true
        let emblem = UILabel()
        emblem.text = suit.symbol
        emblem.font = .systemFont(ofSize: 38)
        emblem.textColor = .white
        emblem.translatesAutoresizingMaskIntoConstraints = false
        badge.addSubview(emblem)
        NSLayoutConstraint.activate([
            emblem.centerXAnchor.constraint(equalTo: badge.centerXAnchor),
            emblem.centerYAnchor.constraint(equalTo: badge.centerYAnchor),
        ])

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 23, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.6

        let tagLabel = UILabel()
        tagLabel.text = tag
        tagLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        tagLabel.textColor = UIColor(white: 1, alpha: 0.88)
        tagLabel.textAlignment = .center
        tagLabel.numberOfLines = 2

        let play = InsetLabel()
        play.text = "▶  \(K.Button.play.uppercased())"
        play.font = .systemFont(ofSize: 14, weight: .heavy)
        play.textColor = Theme.ink
        play.backgroundColor = Theme.gold
        play.layer.cornerRadius = 16
        play.clipsToBounds = true

        let stack = UIStackView(arrangedSubviews: [badge, titleLabel, tagLabel, play])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        stack.setCustomSpacing(14, after: tagLabel)
        stack.isUserInteractionEnabled = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        face.addSubview(stack)

        NSLayoutConstraint.activate([
            watermark.centerXAnchor.constraint(equalTo: face.centerXAnchor),
            watermark.centerYAnchor.constraint(equalTo: face.centerYAnchor),

            cornerTL.topAnchor.constraint(equalTo: face.topAnchor, constant: 12),
            cornerTL.leadingAnchor.constraint(equalTo: face.leadingAnchor, constant: 14),
            cornerBR.bottomAnchor.constraint(equalTo: face.bottomAnchor, constant: -12),
            cornerBR.trailingAnchor.constraint(equalTo: face.trailingAnchor, constant: -14),

            stack.centerXAnchor.constraint(equalTo: face.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: face.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: face.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: face.trailingAnchor, constant: -16),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    private func cornerIndex(rank: Rank, suit: Suit) -> UILabel {
        let label = UILabel()
        label.numberOfLines = 2
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        let s = NSMutableAttributedString(
            string: rank.display + "\n",
            attributes: [.font: UIFont.systemFont(ofSize: 18, weight: .heavy),
                         .foregroundColor: Theme.gold])
        s.append(NSAttributedString(
            string: suit.symbol,
            attributes: [.font: UIFont.systemFont(ofSize: 15, weight: .bold),
                         .foregroundColor: Theme.gold]))
        label.attributedText = s
        return label
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let radius = bounds.width * 0.10
        face.layer.cornerRadius = radius
        gradient.frame = face.bounds
        glow.frame = face.bounds
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: radius).cgPath
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.12) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
            }
        }
    }
}

final class InsetLabel: UILabel {
    var insets = UIEdgeInsets(top: 7, left: 18, bottom: 7, right: 18)
    override func drawText(in rect: CGRect) { super.drawText(in: rect.inset(by: insets)) }
    override var intrinsicContentSize: CGSize {
        let s = super.intrinsicContentSize
        return CGSize(width: s.width + insets.left + insets.right,
                      height: s.height + insets.top + insets.bottom)
    }
}

final class StarRatingView: UIView {

    private(set) var rating: Int = 0
    var onChange: ((Int) -> Void)?

    private var buttons: [UIButton] = []

    init(starSize: CGFloat = 44) {
        super.init(frame: .zero)
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 10
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
        let cfg = UIImage.SymbolConfiguration(pointSize: starSize, weight: .regular)
        for i in 0..<5 {
            let b = UIButton(type: .custom)
            b.tag = i + 1
            b.setPreferredSymbolConfiguration(cfg, forImageIn: .normal)
            b.setImage(UIImage(systemName: "star"), for: .normal)
            b.setImage(UIImage(systemName: "star.fill"), for: .selected)
            b.tintColor = Theme.gold
            b.addTarget(self, action: #selector(tap(_:)), for: .touchUpInside)
            buttons.append(b)
            stack.addArrangedSubview(b)
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    @objc private func tap(_ sender: UIButton) {
        setRating(sender.tag)
        onChange?(rating)

        UIView.animate(withDuration: 0.12, animations: { sender.transform = CGAffineTransform(scaleX: 1.3, y: 1.3) }) { _ in
            UIView.animate(withDuration: 0.12) { sender.transform = .identity }
        }
    }

    func setRating(_ value: Int) {
        rating = max(0, min(5, value))
        for b in buttons { b.isSelected = b.tag <= rating }
    }
}

final class BarChartView: UIView {

    struct Bar { let label: String; let value: CGFloat; let color: UIColor }

    var bars: [Bar] = [] { didSet { setNeedsDisplay() } }
    var emptyText: String = K.Stats.empty

    override init(frame: CGRect) { super.init(frame: frame); backgroundColor = .clear }
    required init?(coder: NSCoder) { super.init(coder: coder); backgroundColor = .clear }

    override func draw(_ rect: CGRect) {
        let maxValue = bars.map { $0.value }.max() ?? 0
        guard !bars.isEmpty, maxValue > 0 else {
            drawText(emptyText, rect: rect.insetBy(dx: 16, dy: rect.height / 2 - 24),
                     font: .systemFont(ofSize: 14, weight: .semibold),
                     color: UIColor(white: 1, alpha: 0.7), align: .center, lines: 0)
            return
        }

        let topInset: CGFloat = 22
        let bottomInset: CGFloat = 30
        let plotH = rect.height - topInset - bottomInset
        let n = bars.count
        let slot = rect.width / CGFloat(n)
        let barW = min(slot * 0.5, 64)

        if let ctx = UIGraphicsGetCurrentContext() {
            ctx.setStrokeColor(UIColor(white: 1, alpha: 0.2).cgColor)
            ctx.setLineWidth(1)
            ctx.move(to: CGPoint(x: 0, y: topInset + plotH))
            ctx.addLine(to: CGPoint(x: rect.width, y: topInset + plotH))
            ctx.strokePath()
        }

        for (i, bar) in bars.enumerated() {
            let h = max(2, plotH * (bar.value / maxValue))
            let x = slot * CGFloat(i) + (slot - barW) / 2
            let y = topInset + (plotH - h)
            let barRect = CGRect(x: x, y: y, width: barW, height: h)
            let path = UIBezierPath(roundedRect: barRect, cornerRadius: 6)
            bar.color.setFill()
            path.fill()

            let valueRect = CGRect(x: slot * CGFloat(i), y: y - 20, width: slot, height: 18)
            drawText("\(Int(bar.value))", rect: valueRect,
                     font: .systemFont(ofSize: 13, weight: .heavy), color: Theme.gold, align: .center)

            let labelRect = CGRect(x: slot * CGFloat(i), y: topInset + plotH + 6, width: slot, height: 20)
            drawText(bar.label, rect: labelRect,
                     font: .systemFont(ofSize: 11, weight: .semibold),
                     color: UIColor(white: 1, alpha: 0.85), align: .center)
        }
    }

    private func drawText(_ text: String, rect: CGRect, font: UIFont, color: UIColor,
                          align: NSTextAlignment, lines: Int = 1) {
        let p = NSMutableParagraphStyle()
        p.alignment = align
        p.lineBreakMode = lines == 1 ? .byTruncatingTail : .byWordWrapping
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font, .foregroundColor: color, .paragraphStyle: p
        ]
        (text as NSString).draw(in: rect, withAttributes: attrs)
    }
}

final class StatTile: UIView {
    init(value: String, caption: String, accent: UIColor) {
        super.init(frame: .zero)
        backgroundColor = Theme.panel(0.5)
        layer.cornerRadius = 14
        layer.borderWidth = 1
        layer.borderColor = Theme.hairline.cgColor

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 30, weight: .heavy)
        valueLabel.textColor = accent
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.5
        valueLabel.textAlignment = .center

        let captionLabel = UILabel()
        captionLabel.text = caption
        captionLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        captionLabel.textColor = UIColor(white: 1, alpha: 0.75)
        captionLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [valueLabel, captionLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

enum TextPanel {

    static func install(in vc: UIViewController, below header: UIView, body: String, logo: Bool) {
        let panel = UIFactory.panel()
        panel.translatesAutoresizingMaskIntoConstraints = false
        vc.view.addSubview(panel)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(scroll)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        if logo {
            let logoView = UIImageView(image: UIImage(named: K.Asset.logo))
            logoView.contentMode = .scaleAspectFit
            logoView.translatesAutoresizingMaskIntoConstraints = false
            logoView.heightAnchor.constraint(equalToConstant: 64).isActive = true
            logoView.widthAnchor.constraint(equalToConstant: 64).isActive = true
            stack.addArrangedSubview(logoView)
        }

        let label = UILabel()
        label.text = body
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textColor = Theme.cream
        stack.addArrangedSubview(label)

        let safe = vc.view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            panel.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 14),
            panel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 60),
            panel.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -60),
            panel.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),

            scroll.topAnchor.constraint(equalTo: panel.topAnchor, constant: 16),
            scroll.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 22),
            scroll.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -22),
            scroll.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -16),

            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor),
        ])
    }
}

enum Decor {

    static func scatterSuits(in host: UIView, specs: [(suit: String, size: CGFloat, x: CGFloat, y: CGFloat, alpha: CGFloat, rotation: CGFloat)]) {
        for s in specs {
            let label = UILabel()
            label.text = s.suit
            label.font = .systemFont(ofSize: s.size, weight: .bold)
            let red = (s.suit == "♥" || s.suit == "♦")
            label.textColor = (red ? UIColor(red: 1, green: 0.5, blue: 0.5, alpha: 1)
                                   : UIColor.white).withAlphaComponent(s.alpha)
            label.sizeToFit()
            label.transform = CGAffineTransform(rotationAngle: s.rotation)
            label.isUserInteractionEnabled = false
            label.tag = 9911

            host.addSubview(label)

            label.layer.setValue(s.x, forKey: "fx")
            label.layer.setValue(s.y, forKey: "fy")
        }
    }

    static func layoutScatter(in host: UIView) {
        for v in host.subviews where v.tag == 9911 {
            guard let fx = v.layer.value(forKey: "fx") as? CGFloat,
                  let fy = v.layer.value(forKey: "fy") as? CGFloat else { continue }
            v.center = CGPoint(x: host.bounds.width * fx, y: host.bounds.height * fy)
        }
    }
}
