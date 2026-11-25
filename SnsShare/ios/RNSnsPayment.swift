import Foundation
import React

@objc(RNSnsPayment)
final class RNSnsPayment: NSObject {
    @objc func methodQueue() -> DispatchQueue {
        return DispatchQueue.main
    }

    @objc(pay:params:resolver:rejecter:)
    func pay(
        _ type: Int,
        params: NSDictionary,
        resolver resolve: @escaping RCTPromiseResolveBlock,
        rejecter reject: @escaping RCTPromiseRejectBlock
    ) {
        EVNPaymentManager.defaultManager().pay(type, params: params) { code, error in
            if let error = error {
                reject(code, "支付失败", error)
            } else {
                resolve(code)
            }
        }
    }
}
