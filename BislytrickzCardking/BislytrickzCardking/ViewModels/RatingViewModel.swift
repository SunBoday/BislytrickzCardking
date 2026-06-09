import Foundation

final class RatingViewModel {

    let title = K.Title.rating
    let subtitle = K.Subtitle.rating
    let prompt = K.Rating.prompt
    let submitTitle = K.Button.submitRating
    let invalidMessage = K.Rating.pickFirst
    let thanksTitle = K.Rating.thanksTitle

    private(set) var rating = 0

    func setRating(_ value: Int) {
        rating = max(0, min(5, value))
    }

    var caption: String { K.Rating.captions[rating] }
    var isValid: Bool { rating > 0 }
    var thanksBody: String { K.Rating.thanksBody(rating) }
}
