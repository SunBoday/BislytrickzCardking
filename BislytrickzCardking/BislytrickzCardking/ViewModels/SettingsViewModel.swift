import Foundation

struct SettingsViewModel {

    struct Row {
        let title: String
        let asset: String
        let destination: SettingsDestination
    }

    let title = K.Title.settings
    let subtitle = K.Subtitle.settings

    let rows: [Row] = [
        Row(title: K.Button.dashboard, asset: K.Asset.dashboard, destination: .dashboard),
        Row(title: K.Button.history,   asset: K.Asset.history,   destination: .history),
        Row(title: K.Button.about,     asset: K.Asset.about,     destination: .about),
        Row(title: K.Button.privacy,   asset: K.Asset.privacy,   destination: .privacy),
        Row(title: K.Button.rate,      asset: K.Asset.rating,    destination: .rating),
    ]
}
