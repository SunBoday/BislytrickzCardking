import AdSupport
import AppTrackingTransparency

final class BislytrickzHelper {

    static let shared = BislytrickzHelper()
    private init() {}

    typealias IDFACallback = (String?) -> Void

    func fetchIDFA(completion: @escaping IDFACallback) {
        if #available(iOS 14, *) {
            let status = ATTrackingManager.trackingAuthorizationStatus
            switch status {
            case .notDetermined:
                ATTrackingManager.requestTrackingAuthorization { _ in
                    DispatchQueue.main.async {
                        completion(self.getValidIDFA())
                    }
                }
            case .authorized, .denied, .restricted:
                completion(getValidIDFA())
            @unknown default:
                completion(nil)
            }
        } else {
            completion(getValidIDFA())
        }
    }

    private func getValidIDFA() -> String? {
        return ASIdentifierManager.shared().advertisingIdentifier.uuidString
    }
}
