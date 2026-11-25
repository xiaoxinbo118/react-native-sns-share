import UIKit
import WechatOpenSDK

@objc(EVNWXManager)
final class EVNWXManager: NSObject, WXApiDelegate {
    private static let shared = EVNWXManager()

    weak var authDelegate: WXApiDelegate?
    weak var messageDelegate: WXApiDelegate?
    weak var paymentDelegate: WXApiDelegate?

    private var reqQueue: [BaseReq] = []

    @objc(defaultManager)
    static func defaultManager() -> EVNWXManager {
        return shared
    }

    @objc(registerApp:universalLink:)
    @discardableResult
    func registerApp(_ appid: String, universalLink: String) -> Bool {
        return WXApi.registerApp(appid, universalLink: universalLink)
    }

    @objc(isWXAppInstalled)
    func isWXAppInstalled() -> Bool {
        return WXApi.isWXAppInstalled()
    }

    @objc(isWXAppSupportApi)
    func isWXAppSupportApi() -> Bool {
        return WXApi.isWXAppSupportApi()
    }

    @objc(getWXAppInstallUrl)
    func getWXAppInstallUrl() -> String? {
        return WXApi.getWXAppInstallUrl()
    }

    @objc(getApiVersion)
    func getApiVersion() -> String? {
        return WXApi.getApiVersion()
    }

    @objc(openWXApp)
    func openWXApp() -> Bool {
        return WXApi.openWXApp()
    }

    @objc(sendReq:completion:)
    func sendReq(_ req: BaseReq, completion: ((Bool) -> Void)?) {
        WXApi.sendReq(req, completion: completion)
    }

    @objc(application:openURL:)
    func application(_ application: UIApplication, openURL url: URL) -> Bool {
        let isSuccess = WXApi.handleOpenURL(url, delegate: self)
        if isSuccess {
            NSObject.cancelPreviousPerformRequests(
                withTarget: self,
                selector: #selector(delayCheckCallbacks),
                object: nil
            )
        }
        return isSuccess
    }

    @objc func applicationWillEnterForeground(_ application: UIApplication) {
        NSObject.cancelPreviousPerformRequests(
            withTarget: self,
            selector: #selector(delayCheckCallbacks),
            object: nil
        )
        perform(#selector(delayCheckCallbacks), with: nil, afterDelay: 2)
    }

    @objc private func delayCheckCallbacks() {
        for req in reqQueue {
            if req is SendMessageToWXReq {
                let res = SendMessageToWXResp()
                res.errCode = -2
                messageDelegate?.onResp(res)
            } else if req is GetMessageFromWXReq {
                let res = GetMessageFromWXResp()
                res.errCode = -2
                messageDelegate?.onResp(res)
            } else if req is ShowMessageFromWXReq {
                let res = ShowMessageFromWXResp()
                res.errCode = -2
                messageDelegate?.onResp(res)
            } else if req is LaunchFromWXReq {
                messageDelegate?.onReq(req)
            } else if req is PayReq {
                let res = PayResp()
                res.errCode = -2
                paymentDelegate?.onResp(res)
            } else if let authReq = req as? SendAuthReq {
                let res = SendAuthResp()
                res.errCode = -2
                res.state = authReq.state
                authDelegate?.onResp(res)
            }
        }
        reqQueue.removeAll()
    }

    func onResp(_ resp: BaseResp!) {
        if resp is SendMessageToWXResp || resp is GetMessageFromWXResp || resp is ShowMessageFromWXResp {
            messageDelegate?.onResp(resp)
        } else if resp is PayResp {
            paymentDelegate?.onResp(resp)
        } else if resp is SendAuthResp {
            authDelegate?.onResp(resp)
        }

        if !reqQueue.isEmpty {
            reqQueue.removeLast()
        }
    }
}
