import Foundation

struct InfoPageViewModel {
    let title: String
    let body: String
    let showsLogo: Bool

    static let about   = InfoPageViewModel(title: K.Title.about,   body: K.Text.aboutBody,   showsLogo: true)
    static let privacy = InfoPageViewModel(title: K.Title.privacy, body: K.Text.privacyBody, showsLogo: false)
}
