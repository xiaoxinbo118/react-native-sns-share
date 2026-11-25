import UIKit
import React

@objc(RNSnsSocial)
public final class RNSnsSocial: NSObject {
    @objc func methodQueue() -> DispatchQueue {
        return DispatchQueue.main
    }

    @objc(registerApp:redirectUrls:universalLink:)
    func registerApp(_ appIds: NSDictionary, redirectUrls: NSDictionary, universalLink: String) {
        if let wxAppId = appIds["wechart"] as? String {
            let wxManager = EVNWXManager.defaultManager()
            wxManager.registerApp(wxAppId, universalLink: universalLink)
            wxManager.messageDelegate = EVNShareManager.defaultManager()
            wxManager.paymentDelegate = EVNPaymentManager.defaultManager()
            wxManager.authDelegate = EVNSnsOAuthManager.defaultManager()
        }

        let wbAppId = appIds["weibo"] as? String
        let redirectUrl = redirectUrls["weibo"] as? String
        if let wbAppId = wbAppId {
            let weiboManager = EVNWeiboManager.defaultManager()
            weiboManager.registerApp(wbAppId, redirectUrl: redirectUrl)
            weiboManager.messageDelegate = EVNShareManager.defaultManager()
            weiboManager.authDelegate = EVNSnsOAuthManager.defaultManager()
        }

        if let qqAppId = appIds["qq"] as? String {
            let qqManager = EVNQQManager.defaultManager()
            qqManager.registerApp(qqAppId)
            qqManager.shareDelegate = EVNShareManager.defaultManager()
            qqManager.authDelegate = EVNSnsOAuthManager.defaultManager()
        }
    }

    public static func handleOpenURL(_ url: URL) -> Bool {
        let application = UIApplication.shared
        if EVNWeiboManager.defaultManager().application(application, openURL: url) {
            return true
        }
        if EVNAliManager.defaultManager().application(application, openURL: url) {
            return true
        }
        if EVNWXManager.defaultManager().application(application, openURL: url) {
            return true
        }
        return EVNQQManager.defaultManager().application(application, openURL: url)
    }

    public static func handleWillEnterForeground() {
        let application = UIApplication.shared
        EVNWeiboManager.defaultManager().applicationWillEnterForeground(application)
        EVNWXManager.defaultManager().applicationWillEnterForeground(application)
        EVNAliManager.defaultManager().applicationWillEnterForeground(application)
        EVNQQManager.defaultManager().applicationWillEnterForeground(application)
    }
}
