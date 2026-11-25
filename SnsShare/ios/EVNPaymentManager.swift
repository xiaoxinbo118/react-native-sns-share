import Foundation
import WechatOpenSDK

@objc(EVNSnsPaymentType)
enum EVNSnsPaymentType: Int {
    case weChat = 0
    case alipay = 1
}

@objc(EVNPaymentManager)
final class EVNPaymentManager: NSObject, WXApiDelegate {
    private static let shared = EVNPaymentManager()

    private var completion: EVNSnsCompletion?

    @objc(defaultManager)
    static func defaultManager() -> EVNPaymentManager {
        return shared
    }

    func pay(_ rawType: Int, params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        guard let type = EVNSnsPaymentType(rawValue: rawType) else {
            return
        }

        switch type {
        case .weChat:
            payWX(params, block: completion)
        case .alipay:
            payAli(params, block: completion)
        }
    }

    private func payAli(_ params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        let orderStr = params["order"] as? String ?? ""
        let scheme = params["scheme"] as? String ?? ""

        EVNAliManager.defaultManager().payOrder(orderStr, scheme: scheme) { [weak self] resultDic in
            let resultStatus = integerValue(resultDic?["resultStatus"])
            if resultStatus == 9000 {
                completion("0", nil)
            } else {
                let error = NSError(domain: "alipay", code: resultStatus, userInfo: nil)
                completion("\(resultStatus)", error)
                self?.completion = nil
            }
        }
    }

    private func payWX(_ params: NSDictionary, block completion: @escaping EVNSnsCompletion) {
        self.completion = completion
        let request = PayReq()
        request.partnerId = params["partnerId"] as? String
        request.prepayId = params["prepayId"] as? String
        request.package = params["package"] as? String
        request.nonceStr = params["nonceStr"] as? String
        request.timeStamp = UInt32(truncatingIfNeeded: int64Value(params["timeStamp"]))
        request.sign = params["sign"] as? String

        EVNWXManager.defaultManager().sendReq(request) { [weak self] success in
            if !success {
                let error = NSError(
                    domain: "snsShare",
                    code: -3,
                    userInfo: [NSLocalizedDescriptionKey: "check params and sign"]
                )
                completion("-3", error)
                self?.completion = nil
            }
        }
    }

    func onResp(_ resp: BaseResp!) {
        guard let completion = completion, let payResp = resp as? PayResp else {
            return
        }

        let code = "\(payResp.errCode)"
        if payResp.errCode == 0 {
            completion("0", nil)
        } else {
            completion(code, NSError(domain: "share", code: Int(payResp.errCode), userInfo: nil))
        }
        self.completion = nil
    }
}

private func integerValue(_ value: Any?) -> Int {
    if let number = value as? NSNumber {
        return number.intValue
    }
    if let string = value as? String {
        return Int(string) ?? 0
    }
    return 0
}

private func int64Value(_ value: Any?) -> Int64 {
    if let number = value as? NSNumber {
        return number.int64Value
    }
    if let string = value as? String {
        return Int64(string) ?? 0
    }
    return 0
}
