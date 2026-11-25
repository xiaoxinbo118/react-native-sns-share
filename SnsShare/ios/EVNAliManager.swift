import UIKit
import AlipaySDK

private let alipayHost = "safepay"
typealias EVNAliResult = [AnyHashable: Any]
typealias EVNAliCallback = (EVNAliResult?) -> Void
private typealias EVNAliKeyedCallback = (EVNAliResult?, String) -> Void

@objc(EVNAliManager)
final class EVNAliManager: NSObject, UIApplicationDelegate {
    private static let shared = EVNAliManager()

    private var payCallbacks: [String: EVNAliKeyedCallback] = [:]
    private var authCallbacks: [String: EVNAliKeyedCallback] = [:]

    @objc(defaultManager)
    static func defaultManager() -> EVNAliManager {
        return shared
    }

    @objc(isLogined)
    func isLogined() -> Bool {
        return AlipaySDK.defaultService().isLogined()
    }

    @objc(currentVersion)
    func currentVersion() -> String? {
        return AlipaySDK.defaultService().currentVersion()
    }

    @objc(payOrder:scheme:callback:)
    func payOrder(_ orderStr: String, scheme: String, callback completionBlock: @escaping EVNAliCallback) {
        if orderStr.isEmpty {
            completionBlock(nil)
            return
        }

        let alisdkBlock: EVNAliCallback = { [weak self] resultDic in
            completionBlock(resultDic)
            self?.payCallbacks.removeValue(forKey: orderStr)
        }

        let innerBlock: EVNAliKeyedCallback = { resultDic, key in
            guard key == orderStr else {
                return
            }
            alisdkBlock(resultDic)
        }

        NSObject.cancelPreviousPerformRequests(
            withTarget: self,
            selector: #selector(delayCheckAlipaySDKCallbacks),
            object: nil
        )
        payCallbacks[orderStr] = innerBlock
        AlipaySDK.defaultService().payOrder(orderStr, fromScheme: scheme, callback: alisdkBlock)
    }

    @objc(authWithInfo:scheme:callback:)
    func authWithInfo(_ infoStr: String, scheme: String, callback completionBlock: @escaping EVNAliCallback) {
        if infoStr.isEmpty {
            completionBlock(nil)
            return
        }

        let alisdkBlock: EVNAliCallback = { [weak self] resultDic in
            completionBlock(resultDic)
            self?.authCallbacks.removeValue(forKey: infoStr)
        }

        let innerBlock: EVNAliKeyedCallback = { resultDic, key in
            guard key == infoStr else {
                return
            }
            alisdkBlock(resultDic)
        }

        NSObject.cancelPreviousPerformRequests(
            withTarget: self,
            selector: #selector(delayCheckAlipaySDKCallbacks),
            object: nil
        )
        authCallbacks[infoStr] = innerBlock
        AlipaySDK.defaultService().auth_V2(withInfo: infoStr, fromScheme: scheme, callback: alisdkBlock)
    }

    @objc(application:openURL:)
    func application(_ application: UIApplication, openURL url: URL) -> Bool {
        guard url.host == alipayHost else {
            return false
        }

        NSObject.cancelPreviousPerformRequests(
            withTarget: self,
            selector: #selector(delayCheckAlipaySDKCallbacks),
            object: nil
        )

        if !authCallbacks.isEmpty {
            let callbacks = authCallbacks
            let keys = Array(callbacks.keys)
            let callback: EVNAliCallback = { resultDic in
                for key in keys {
                    callbacks[key]?(resultDic, key)
                }
            }
            AlipaySDK.defaultService().processAuth_V2Result(url, standbyCallback: callback)
        }

        if !payCallbacks.isEmpty {
            let callbacks = payCallbacks
            let keys = Array(callbacks.keys)
            let callback: EVNAliCallback = { resultDic in
                for key in keys {
                    callbacks[key]?(resultDic, key)
                }
            }
            AlipaySDK.defaultService().processOrder(withPaymentResult: url, standbyCallback: callback)
        }

        return true
    }

    @objc private func delayCheckAlipaySDKCallbacks() {
        let currentAuthCallbacks = authCallbacks
        for (key, callback) in currentAuthCallbacks {
            callback(nil, key)
        }

        let currentPayCallbacks = payCallbacks
        for (key, callback) in currentPayCallbacks {
            callback(nil, key)
        }
    }

    @objc func applicationWillEnterForeground(_ application: UIApplication) {
        NSObject.cancelPreviousPerformRequests(
            withTarget: self,
            selector: #selector(delayCheckAlipaySDKCallbacks),
            object: nil
        )
        perform(#selector(delayCheckAlipaySDKCallbacks), with: nil, afterDelay: 2)
    }
}
