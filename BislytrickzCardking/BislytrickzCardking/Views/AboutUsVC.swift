import UIKit

final class AboutUsVC: AppViewController {
    private let viewModel = InfoPageViewModel.about
    override func viewDidLoad() {
        super.viewDidLoad()
        let header = installHeader(title: viewModel.title)
        TextPanel.install(in: self, below: header, body: viewModel.body, logo: viewModel.showsLogo)
    }
}
