import UIKit
import Photos
import FirebaseCore
import FirebaseMessaging
@preconcurrency import WebKit

func bislytrickzStatusBarHeight() -> CGFloat {
    let statusBarHeight = UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .first?.statusBarManager?.statusBarFrame.height ?? 0
    return statusBarHeight
}

class BislytrickzPrivacyVC: UIViewController, WKUIDelegate, WKNavigationDelegate, WKScriptMessageHandler {

    private lazy var backBtn: UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage(named: "back"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(clickBtnBack), for: .touchUpInside)
        return btn
    }()

    private lazy var activity: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    private lazy var bgView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "bg"))
        iv.contentMode = .scaleAspectFill
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    var webView: WKWebView!
    @objc var url: String?
    private var allowLandscape = false
    let privacyDatas: [String] = UserDefaults.standard.value(forKey: "launchDataEmitter") as? [String] ?? []

    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidEnterBackground),
                                               name: UIApplication.didEnterBackgroundNotification, object: nil)
        initSubviews()
        BislytrickzAdjustManager.shared.trackEvent(BislytrickzAdjustManager.eventTokenPrivacyOpen)
        BislytrickzAdjustManager.shared.trackEventOnce(BislytrickzAdjustManager.eventTokenPrivacyFirstOpen, key: "BislytrickzPrivacyVC_firstOpen")
        initWebRequest()
    }

    @objc private func clickBtnBack() {
        navigationController?.popViewController(animated: true)
    }

    @objc func appDidBecomeActive() { sendNativeEventToWeb("appDidBecomeActive") }
    @objc func appDidEnterBackground() { sendNativeEventToWeb("appOnPause") }

    func sendNativeEventToWeb(_ event: String) {
        let js = "window.onNativeEvent('\(event)');"
        self.webView?.evaluateJavaScript(js, completionHandler: nil)
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return allowLandscape ? [.landscapeLeft, .landscapeRight] : .portrait
    }
    override var shouldAutorotate: Bool { return true }

    func switchToLandscape(ore: Int) {
        allowLandscape = ore == 1
        UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
    }

    private func initSubviews() {
        view.backgroundColor = .black
        webView = setupWebView()
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        view.addSubview(bgView)
        view.addSubview(activity)
        view.addSubview(backBtn)
        backBtn.isHidden = (url != nil)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bgView.topAnchor.constraint(equalTo: view.topAnchor),
            bgView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bgView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bgView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            activity.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activity.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            backBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backBtn.widthAnchor.constraint(equalToConstant: 44),
            backBtn.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    func setupWebView() -> WKWebView {
        let config = WKWebViewConfiguration()
        guard privacyDatas.count > 0 else {
            return WKWebView(frame: .zero, configuration: config)
        }
        let contentController = WKUserContentController()
        let privacyColorHeightJS = privacyDatas[1]
        let userScript = WKUserScript(source: privacyColorHeightJS, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        contentController.addUserScript(userScript)
        contentController.add(self, name: privacyDatas[2])
        config.userContentController = contentController
        return WKWebView(frame: .zero, configuration: config)
    }

    private func initWebRequest() {
        activity.startAnimating()
        let urlString = url ?? "https://www.termsfeed.com/live/dba44dd6-2fb4-4929-b2c7-4b063c9b4b82"
        guard let requestURL = URL(string: urlString) else { return }
        let request = URLRequest(url: requestURL)
        webView.load(request)
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.async {
            self.activity.stopAnimating()
            self.bgView.isHidden = true
            self.sendAttributionToWebView()
        }
    }

    func sendAttributionToWebView() {
        BislytrickzAdjustManager.shared.getAttribution { attr in
            if var dict = attr?.dictionary() {
                dict["appToken"] = BislytrickzAdjustManager.shared.getAppToken()
                if let jsonData = try? JSONSerialization.data(withJSONObject: dict, options: []),
                   let jsonString = String(data: jsonData, encoding: .utf8) {
                    let js = """
                        window.adjustAttribution = \(jsonString);
                        if (window.onAdjustAttribution) {
                            window.onAdjustAttribution(window.adjustAttribution);
                        }
                        """
                    self.webView.evaluateJavaScript(js, completionHandler: nil)
                }
            }
        }
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        print("\(error.localizedDescription)")
        DispatchQueue.main.async {
            self.activity.stopAnimating()
            self.bgView.isHidden = true
        }
    }

    // MARK: - WKScriptMessageHandler

    func userContentController(_ userContentController: WKUserContentController,
                               didReceive message: WKScriptMessage) {
        guard message.name == privacyDatas[2], let body = message.body as? [String: Any],
              let name = body["name"] as? String else { return }
        let value = body["value"]
        switch name {
        case privacyDatas[4]:
            BislytrickzAdjustManager.shared.getAdid { adidTm in
                if let adid = adidTm { self.sendRawToJS(funName: name, rawValue: adid) }
            }
        case privacyDatas[14]:
            BislytrickzHelper.shared.fetchIDFA { idfa in
                if let idfa = idfa { self.sendRawToJS(funName: name, rawValue: idfa) }
            }
        case privacyDatas[5]:
            Messaging.messaging().token { token, error in
                if let token = token { self.sendRawToJS(funName: name, rawValue: token) }
            }
        case privacyDatas[6]:
            let lang = Locale.preferredLanguages.first ?? "en"
            self.sendRawToJS(funName: name, rawValue: lang)
        case privacyDatas[7]:
            if let urlStr = value as? String, let url = URL(string: urlStr) {
                UIApplication.shared.open(url)
            }
        case privacyDatas[8]:
            if let base64Str = body["value"] as? String,
               let filename = body["filename"] as? String {
                saveBase64ImageToAlbum(base64String: base64Str, filename: filename)
            }
        case privacyDatas[9]:
            let info: [String: String] = [
                "versionName": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "",
                "versionCode": Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "",
                "applicationId": Bundle.main.bundleIdentifier ?? ""
            ]
            sendToJS(funName: name, data: info)
        case privacyDatas[10]:
            if let orientation = value as? Int { switchToLandscape(ore: orientation) }
        case privacyDatas[11]:
            sendRawToJS(funName: name, rawValue: "\(bislytrickzStatusBarHeight())")
        case privacyDatas[12]:
            let navH = bislytrickzStatusBarHeight() + 44.0
            sendRawToJS(funName: name, rawValue: "\(navH)")
        default: break
        }
    }

    func saveBase64ImageToAlbum(base64String: String, filename: String, completion: ((Bool) -> Void)? = nil) {
        let cleanBase64: String
        if let commaIndex = base64String.firstIndex(of: ",") {
            cleanBase64 = String(base64String[base64String.index(after: commaIndex)...])
        } else { cleanBase64 = base64String }
        guard let imageData = Data(base64Encoded: cleanBase64),
              let image = UIImage(data: imageData) else { completion?(false); return }
        func save() {
            DispatchQueue.main.async {
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }) { success, error in
                    DispatchQueue.main.async { completion?(success && error == nil) }
                }
            }
        }
        PHPhotoLibrary.requestAuthorization { status in
            if #available(iOS 14, *) {
                if status == .authorized || status == .limited { save() } else { completion?(false) }
            } else {
                if status == .authorized { save() } else { completion?(false) }
            }
        }
    }

    private func sendRawToJS(funName: String, rawValue: String) {
        let js = "\(privacyDatas[13])('\(funName)', '\(rawValue)');"
        self.webView.evaluateJavaScript(js) { _, error in
            if error == nil { print("\(funName) successful") }
        }
    }

    private func sendToJS(funName: String, data: [String: Any]) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: data),
              let jsonString = String(data: jsonData, encoding: .utf8) else { return }
        let js = "\(privacyDatas[13])('\(funName)', \(jsonString));"
        self.webView.evaluateJavaScript(js, completionHandler: nil)
    }

    // MARK: - WKUIDelegate

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            if let url = navigationAction.request.url {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
        return nil
    }
}
