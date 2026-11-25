import UIKit
import TencentOpenAPI

@objc(EVNQQDelegate)
protocol EVNQQDelegate: NSObjectProtocol {
    func onQQReq(_ req: QQBaseReq)
    func onQQResp(_ resp: QQBaseResp)
}

@objc(EVNQQManager)
final class EVNQQManager: NSObject, QQApiInterfaceDelegate, TencentSessionDelegate {
    private static let shared = EVNQQManager()

    weak var shareDelegate: EVNQQDelegate?
    weak var authDelegate: EVNQQDelegate?

    private var reqQueue: [QQBaseReq] = []
    private var auth: TencentOAuth?
    private let permissions = ["get_user_info", "get_simple_userinfo", "add_t"]
    private var request: QQBaseReq?

    @objc(defaultManager)
    static func defaultManager() -> EVNQQManager {
        return shared
    }

    @objc(registerApp:)
    func registerApp(_ appid: String) {
        auth = TencentOAuth(appId: appid, andDelegate: self)
    }

    @objc(sendReq:)
    func sendReq(_ req: QQBaseReq) {
        if let auth = auth, auth.isSessionValid {
            request = req
            auth.authorize(permissions, inSafari: false)
        } else {
            let code = QQApiInterface.sendReq(req)
            if code == EQQAPISENDSUCESS {
                NSObject.cancelPreviousPerformRequests(
                    withTarget: self,
                    selector: #selector(delayCheckAlipaySDKCallbacks),
                    object: nil
                )
                reqQueue.append(req)
            }
        }
    }

    @objc func authorize() {
        auth?.authorize(permissions, inSafari: false)
    }

    @objc(application:openURL:)
    func application(_ application: UIApplication, openURL url: URL) -> Bool {
        return QQApiInterface.handleOpenURL(url, delegate: self) || TencentOAuth.HandleOpenURL(url)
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
            if req is SendMessageToQQReq {
                let resp = SendMessageToQQResp.resp(
                    withResult: nil,
                    errorDescription: "分享失败",
                    extendInfo: nil
                )
                if let resp = resp {
                    shareDelegate?.onQQResp(resp)
                }
            } else if req is GetMessageFromQQReq {
                let resp = GetMessageFromQQResp.resp(withContent: nil)
                if let resp = resp {
                    shareDelegate?.onQQResp(resp)
                }
            } else if req is ShowMessageFromQQReq {
                let resp = ShowMessageFromQQResp.resp(withResult: nil, errorDescription: "分享失败")
                if let resp = resp {
                    shareDelegate?.onQQResp(resp)
                }
            }
        }
        reqQueue.removeAll()
    }

    func tencentDidLogin() {
        guard let accessToken = auth?.accessToken, !accessToken.isEmpty else {
            if request != nil {
                let resp = SendMessageToQQResp.resp(
                    withResult: nil,
                    errorDescription: "授权失败",
                    extendInfo: nil
                )
                if let resp = resp {
                    shareDelegate?.onQQResp(resp)
                }
            }
            return
        }

        if let request = request {
            sendReq(request)
            return
        }

        let expiration = NSNumber(value: auth?.expirationDate.timeIntervalSince1970 ?? 0)
        let result = String(
            format: "open_id=%@&access_token=%@&expiration_date=%@",
            objcDescription(auth?.openId),
            accessToken,
            expiration
        )
        let resp = SendMessageToQQResp.resp(withResult: result, errorDescription: nil, extendInfo: nil)
        if let resp = resp {
            authDelegate?.onQQResp(resp)
        }
    }

    func tencentDidNotLogin(_ cancelled: Bool) {
        let resp = SendMessageToQQResp.resp(withResult: nil, errorDescription: "授权失败", extendInfo: nil)
        guard let resp = resp else {
            return
        }
        if request != nil {
            shareDelegate?.onQQResp(resp)
        } else {
            authDelegate?.onQQResp(resp)
        }
    }

    func tencentDidNotNetWork() {
        let resp = SendMessageToQQResp.resp(withResult: nil, errorDescription: "授权失败", extendInfo: nil)
        guard let resp = resp else {
            return
        }
        if request != nil {
            shareDelegate?.onQQResp(resp)
        } else {
            authDelegate?.onQQResp(resp)
        }
    }

    func onResp(_ resp: QQBaseResp!) {
        if resp is SendMessageToQQResp || resp is GetMessageFromQQResp || resp is ShowMessageFromQQResp {
            if let resp = resp {
                shareDelegate?.onQQResp(resp)
            }
        }
        if !reqQueue.isEmpty {
            reqQueue.removeLast()
        }
    }

    func onReq(_ req: QQBaseReq!) {
    }

    func isOnlineResponse(_ response: [AnyHashable: Any]!) {
    }
}

private func objcDescription(_ value: Any?) -> String {
    return (value as AnyObject?)?.description ?? "(null)"
}
