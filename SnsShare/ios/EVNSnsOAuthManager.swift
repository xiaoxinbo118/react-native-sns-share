import Foundation
import WechatOpenSDK
import WeiboSDK
import TencentOpenAPI

@objc(EVNSnsOAuthType)
enum EVNSnsOAuthType: Int {
    case weChat = 0
    case alipay = 1
    case qq = 2
    case weibo = 3
}

@objc(EVNSnsOAuthManager)
final class EVNSnsOAuthManager: NSObject, WXApiDelegate, WeiboSDKDelegate, EVNQQDelegate {
    private static let shared = EVNSnsOAuthManager()

    private var completion: EVNSnsCompletion?

    @objc(defaultManager)
    static func defaultManager() -> EVNSnsOAuthManager {
        return shared
    }

    func auth(_ rawType: Int, params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        guard let type = EVNSnsOAuthType(rawValue: rawType) else {
            return
        }

        switch type {
        case .weChat:
            wxAuth(params, block: completion)
        case .alipay:
            aliAuth(params, block: completion)
        case .qq:
            qqAuth(params, block: completion)
        case .weibo:
            weiboAuth(params, block: completion)
        }
    }

    private func qqAuth(_ params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        self.completion = completion
        EVNQQManager.defaultManager().authorize()
    }

    private func wxAuth(_ params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        self.completion = completion
        let request = SendAuthReq()
        request.scope = "snsapi_userinfo"
        request.state = String(format: "wechat.oauth.%03lu", UInt(Date().timeIntervalSince1970))

        EVNWXManager.defaultManager().sendReq(request) { [weak self] success in
            if !success {
                completion(
                    "-3",
                    NSError(
                        domain: "snsOAuth",
                        code: -3,
                        userInfo: [NSLocalizedDescriptionKey: "check image size or other params"]
                    )
                )
                self?.completion = nil
            }
        }
    }

    private func weiboAuth(_ params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        self.completion = completion
        let request = WBAuthorizeRequest.request()
        request.redirectURI = EVNWeiboManager.defaultManager().redirectUrl
        request.scope = "all"

        let success = EVNWeiboManager.defaultManager().sendRequest(request)
        if !success {
            completion(
                "-3",
                NSError(
                    domain: "snsOAuth",
                    code: -3,
                    userInfo: [NSLocalizedDescriptionKey: "check image size or other params"]
                )
            )
            self.completion = nil
        }
    }

    private func aliAuth(_ params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        let alipayBlock: ([AnyHashable: Any]?) -> Void = { resultDic in
            let resultStr = resultDic?["result"] as? String
            guard let result = resultStr, !result.isEmpty else {
                let resultStatus = authIntegerValue(resultDic?["resultStatus"])
                let message: String
                switch resultStatus {
                case 4000:
                    message = "系统异常"
                case 0, 6001:
                    message = "用户中途取消"
                case 6002:
                    message = "网络连接出错"
                default:
                    message = "支付宝异常"
                }
                completion(
                    "-1",
                    NSError(
                        domain: "snsOAuth",
                        code: -1,
                        userInfo: [NSLocalizedFailureReasonErrorKey: message]
                    )
                )
                return
            }

            autoreleasepool {
                var values: [String: String] = [:]
                for fragment in result.components(separatedBy: "&") {
                    let components = fragment.components(separatedBy: "=")
                    guard components.count == 2 else {
                        continue
                    }
                    values[components[0]] = components[1]
                }

                if let authCode = values["auth_code"]?.trimmingCharacters(in: CharacterSet(charactersIn: "\"")) {
                    completion(authCode, nil)
                    return
                }

                let resultCode = Int(values["result_code"] ?? "") ?? 0
                let message: String
                switch resultCode {
                case 1005:
                    message = "账户已冻结,如有疑问,请联系支付宝技术支持"
                case 713:
                    message = "userId 不能转换为 openId,请联系支付宝技术支持"
                case 202:
                    message = "系统异常,请联系支付宝技术支持"
                default:
                    message = "支付宝异常"
                }
                completion(
                    nil,
                    NSError(
                        domain: "snsOAuth",
                        code: -1,
                        userInfo: [NSLocalizedFailureReasonErrorKey: message]
                    )
                )
            }
        }

        let loginAuthLink = params["authLink"] as? String ?? ""
        let scheme = params["scheme"] as? String ?? ""
        EVNAliManager.defaultManager().authWithInfo(loginAuthLink, scheme: scheme, callback: alipayBlock)
    }

    func onReq(_ req: BaseReq!) {
        if let authReq = req as? SendAuthReq {
            NSLog("微信登录请求已经发出[%@]", authReq.state ?? "")
        }
    }

    func onResp(_ resp: BaseResp!) {
        guard let completion = completion, let authResp = resp as? SendAuthResp else {
            return
        }

        if let code = authResp.code, !code.isEmpty {
            completion(code, nil)
        } else {
            completion(
                nil,
                NSError(
                    domain: "snsOAuth",
                    code: -1,
                    userInfo: [NSLocalizedFailureReasonErrorKey: "用户取消授权"]
                )
            )
        }
        self.completion = nil
    }

    func didReceiveWeiboResponse(_ response: WBBaseResponse!) {
        guard let authResponse = response as? WBAuthorizeResponse else {
            return
        }

        let statusCode = Int(authResponse.statusCode.rawValue)
        let result = "user_id=\(objcDescription(authResponse.userID))&access_token=\(objcDescription(authResponse.accessToken))&expiration_date=\(objcDescription(authResponse.expirationDate))&refresh_token=\(objcDescription(authResponse.refreshToken))"
        if authResponse.statusCode == WeiboSDKResponseStatusCodeSuccess {
            completion?(result, nil)
        } else {
            completion?("\(statusCode)", NSError(domain: "snsOAuth", code: statusCode, userInfo: nil))
        }
        completion = nil
    }

    func didReceiveWeiboRequest(_ request: WBBaseRequest!) {
    }

    func onQQReq(_ req: QQBaseReq) {
    }

    func onQQResp(_ resp: QQBaseResp) {
        guard let completion = completion else {
            return
        }

        if let qqResp = resp as? SendMessageToQQResp {
            if qqResp.errorDescription == nil {
                completion(qqResp.result, nil)
            } else {
                completion(nil, NSError(domain: "share", code: -10, userInfo: nil))
            }
        }
        self.completion = nil
    }
}

private func authIntegerValue(_ value: Any?) -> Int {
    if let number = value as? NSNumber {
        return number.intValue
    }
    if let string = value as? String {
        return Int(string) ?? 0
    }
    return 0
}

private func objcDescription(_ value: Any?) -> String {
    return (value as AnyObject?)?.description ?? "(null)"
}
