import UIKit
import WeiboSDK

@objc(EVNWeiboManager)
final class EVNWeiboManager: NSObject, WeiboSDKDelegate {
    private static let shared = EVNWeiboManager()

    private(set) var redirectUrl: String?
    weak var authDelegate: WeiboSDKDelegate?
    weak var messageDelegate: WeiboSDKDelegate?

    private var reqQueue: [WBBaseRequest] = []

    @objc(defaultManager)
    static func defaultManager() -> EVNWeiboManager {
        return shared
    }

    @objc(registerApp:redirectUrl:)
    @discardableResult
    func registerApp(_ appid: String, redirectUrl: String?) -> Bool {
        self.redirectUrl = redirectUrl
        return WeiboSDK.registerApp(appid)
    }

    @objc(sendRequest:)
    func sendRequest(_ request: WBBaseRequest) -> Bool {
        let result = WeiboSDK.sendRequest(request)
        if result {
            NSObject.cancelPreviousPerformRequests(
                withTarget: self,
                selector: #selector(delayCheckAlipaySDKCallbacks),
                object: nil
            )
            reqQueue.append(request)
        }
        return result
    }

    @objc(application:openURL:)
    func application(_ application: UIApplication, openURL url: URL) -> Bool {
        let isSuccess = WeiboSDK.handleOpenURL(url, delegate: self)
        if isSuccess {
            NSObject.cancelPreviousPerformRequests(
                withTarget: self,
                selector: #selector(delayCheckAlipaySDKCallbacks),
                object: nil
            )
        }
        return isSuccess
    }

    @objc func applicationWillEnterForeground(_ application: UIApplication) {
        NSObject.cancelPreviousPerformRequests(
            withTarget: self,
            selector: #selector(delayCheckAlipaySDKCallbacks),
            object: nil
        )
        perform(#selector(delayCheckAlipaySDKCallbacks), with: nil, afterDelay: 2)
    }

    @objc private func delayCheckAlipaySDKCallbacks() {
        for req in reqQueue {
            if req is WBSendMessageToWeiboRequest {
                let resp = WBSendMessageToWeiboResponse()
                resp.statusCode = WeiboSDKResponseStatusCodeSentFail
                messageDelegate?.didReceiveWeiboResponse(resp)
            } else if req is WBAuthorizeRequest {
                let resp = WBAuthorizeResponse()
                resp.statusCode = WeiboSDKResponseStatusCodeSentFail
                messageDelegate?.didReceiveWeiboResponse(resp)
            }
        }
        reqQueue.removeAll()
    }

    func didReceiveWeiboRequest(_ request: WBBaseRequest!) {
    }

    func didReceiveWeiboResponse(_ response: WBBaseResponse!) {
        if response is WBSendMessageToWeiboResponse {
            messageDelegate?.didReceiveWeiboResponse(response)
        } else if response is WBAuthorizeResponse {
            authDelegate?.didReceiveWeiboResponse(response)
        }
    }
}
