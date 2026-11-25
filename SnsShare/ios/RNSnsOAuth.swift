import Foundation
import React

@objc(RNSnsOAuth)
final class RNSnsOAuth: NSObject {
    @objc func methodQueue() -> DispatchQueue {
        return DispatchQueue.main
    }

    @objc(auth:params:resolver:rejecter:)
    func auth(
        _ type: Int,
        params: NSDictionary,
        resolver resolve: @escaping RCTPromiseResolveBlock,
        rejecter reject: @escaping RCTPromiseRejectBlock
    ) {
        EVNSnsOAuthManager.defaultManager().auth(type, params: params) { code, error in
            if let error = error {
                reject(code, "授权失败", error)
            } else {
                resolve(code)
            }
        }
    }
}
