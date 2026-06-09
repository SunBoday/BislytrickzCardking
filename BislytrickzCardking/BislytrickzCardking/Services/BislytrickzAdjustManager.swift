import UIKit
import AdjustSdk

class BislytrickzAdjustManager: NSObject, AdjustDelegate {
    
    static let shared = BislytrickzAdjustManager()
    
    // MARK: - Token 汇总
    
    /// Adjust App Token
    private static let appToken = "lfylxct9p62o"
    /// App 启动事件
    static let eventTokenAppLaunch = "yyc5lj"
    /// 打开隐私协议页面
    static let eventTokenPrivacyOpen = "nbe99u"
    /// 第一次打开隐私协议页面
    static let eventTokenPrivacyFirstOpen = "xcimvt"
    
    private override init() {
        super.init()
    }
    
    // MARK: - SDK 初始化
    
    func initializeSDK() {
        let environment = ADJEnvironmentProduction
        let config = ADJConfig(appToken: BislytrickzAdjustManager.appToken, environment: environment)
        config?.delegate = self
        config?.logLevel = ADJLogLevel.verbose
        Adjust.initSdk(config)
    }
    
    // MARK: - 事件上报
    
    func trackEvent(_ eventToken: String) {
        let event = ADJEvent(eventToken: eventToken)
        Adjust.trackEvent(event)
    }
    
    /// 仅首次触发的事件（通过 UserDefaults 记录）
    func trackEventOnce(_ eventToken: String, key: String) {
        if !UserDefaults.standard.bool(forKey: key) {
            UserDefaults.standard.set(true, forKey: key)
            trackEvent(eventToken)
        }
    }
    
    // MARK: - 子会话管理
    
    func trackSubsessionStart() {
        Adjust.trackSubsessionStart()
    }
    
    func trackSubsessionEnd() {
        Adjust.trackSubsessionEnd()
    }
    
    // MARK: - 数据获取
    
    func getAdid(completion: @escaping (String?) -> Void) {
        Adjust.adid { adid in
            completion(adid)
        }
    }
    
    func getAttribution(completion: @escaping (ADJAttribution?) -> Void) {
        Adjust.attribution { attr in
            completion(attr)
        }
    }
    
    func getAppToken() -> String {
        return BislytrickzAdjustManager.appToken
    }
    
    // MARK: - AdjustDelegate
    
    func adjustAttributionChanged(_ attribution: ADJAttribution?) {
        print("adjustAttributionChanged:")
    }
    
    func adjustEventTrackingFailed(_ eventFailureResponse: ADJEventFailure?) {
        let msg = eventFailureResponse?.message
        print("adjustEventTrackingFailed:\(msg ?? "")")
    }
    
    func adjustEventTrackingSucceeded(_ eventSuccessResponse: ADJEventSuccess?) {
        print("adjustEventTrackingSucceeded:")
    }
}
