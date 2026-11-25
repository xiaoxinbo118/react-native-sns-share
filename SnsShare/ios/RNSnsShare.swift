import Foundation
import React

@objc(RNSnsShare)
final class RNSnsShare: NSObject {
    @objc func methodQueue() -> DispatchQueue {
        return DispatchQueue.main
    }

    @objc(share:webpageUrl:title:description:imageUrl:resolver:rejecter:)
    func share(
        _ shareType: Int,
        webpageUrl: String,
        title: String,
        description: String,
        imageUrl: String,
        resolver resolve: @escaping RCTPromiseResolveBlock,
        rejecter reject: @escaping RCTPromiseRejectBlock
    ) {
        let model = EVNShareModel()
        model.desc = description
        model.thumb = imageUrl
        model.title = title
        model.type = EVNSnsShareType(rawValue: shareType) ?? .weChatMini
        model.webPageUrl = webpageUrl

        EVNShareManager.defaultManager().share(model) { code, error in
            if let error = error {
                reject(code, "分享失败", error)
            } else {
                resolve(code)
            }
        }
    }
}
