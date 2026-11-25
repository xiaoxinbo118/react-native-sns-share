import UIKit
import SDWebImage
import WechatOpenSDK
import WeiboSDK
import TencentOpenAPI

@objc(EVNShareManager)
final class EVNShareManager: NSObject, WXApiDelegate, WeiboSDKDelegate, EVNQQDelegate {
    private static let shared = EVNShareManager()

    private var downloaders: [UIImageView] = []
    private var completion: EVNSnsCompletion?

    @objc(defaultManager)
    static func defaultManager() -> EVNShareManager {
        return shared
    }

    @objc(share:block:)
    func share(_ shareModel: EVNShareModel, block completion: @escaping EVNSnsCompletion) {
        switch shareModel.type {
        case .weChatMini:
            break
        case .weChatSession, .weChatTimeline:
            shareWX(shareModel, block: completion)
        case .weibo:
            shareWeibo(shareModel, block: completion)
        case .qqSession:
            shareQQ(shareModel, block: completion)
        }
    }

    private func shareWeibo(_ shareModel: EVNShareModel, block completion: @escaping EVNSnsCompletion) {
        self.completion = completion
        guard let thumb = shareModel.thumb, !thumb.isEmpty else {
            return
        }

        let downloader = UIImageView()
        downloaders.append(downloader)
        downloader.sd_setImage(with: URL(string: thumb)) { [weak self] image, error, _, _ in
            guard let self = self else {
                return
            }

            if error == nil, let image = image {
                let message = WBMessageObject.message()
                message.text = "\(shareModel.title ?? "(null)") \(shareModel.webPageUrl ?? "(null)")"
                let imageObject = WBImageObject.object()
                imageObject.imageData = image.pngData()
                message.imageObject = imageObject

                let request = WBSendMessageToWeiboRequest.request(withMessage: message)
                let success = EVNWeiboManager.defaultManager().sendRequest(request)
                if !success {
                    completion(
                        "-3",
                        NSError(
                            domain: "snsShare",
                            code: -3,
                            userInfo: [NSLocalizedDescriptionKey: "check image size or other params"]
                        )
                    )
                    self.completion = nil
                }
            } else {
                let nsError = error as NSError?
                completion("\(nsError?.code ?? 0)", nsError)
            }

            self.downloaders.removeAll { $0 === downloader }
        }
    }

    private func shareQQ(_ shareModel: EVNShareModel, block completion: @escaping EVNSnsCompletion) {
        self.completion = completion
        guard let thumb = shareModel.thumb, !thumb.isEmpty else {
            return
        }

        let downloader = UIImageView()
        downloaders.append(downloader)
        downloader.sd_setImage(with: URL(string: thumb)) { [weak self] image, error, _, _ in
            guard let self = self else {
                return
            }

            if error == nil, let image = image {
                let object = QQApiURLObject(
                    url: URL(string: shareModel.webPageUrl ?? ""),
                    title: shareModel.title,
                    description: shareModel.desc,
                    previewImageData: image.pngData(),
                    targetContentType: QQApiURLTargetTypeNews
                )
                let request = SendMessageToQQReq.req(withContent: object)
                EVNQQManager.defaultManager().sendReq(request)
            } else {
                let nsError = error as NSError?
                completion("\(nsError?.code ?? 0)", nsError)
            }

            self.downloaders.removeAll { $0 === downloader }
        }
    }

    private func shareWX(_ shareModel: EVNShareModel, block completion: @escaping EVNSnsCompletion) {
        self.completion = completion
        guard let thumb = shareModel.thumb, !thumb.isEmpty else {
            return
        }

        let downloader = UIImageView()
        downloaders.append(downloader)
        downloader.sd_setImage(with: URL(string: thumb)) { [weak self] image, error, _, _ in
            guard let self = self else {
                return
            }

            if error == nil, let image = image {
                let request = SendMessageToWXReq()
                request.scene = shareModel.type == .weChatSession ? 0 : 1

                let message = WXMediaMessage.message()
                message.title = shareModel.title
                message.description = shareModel.desc

                let webpage = WXWebpageObject.object()
                webpage.webpageUrl = shareModel.webPageUrl
                message.mediaObject = webpage
                message.setThumbImage(image)
                request.message = message

                EVNWXManager.defaultManager().sendReq(request) { [weak self] success in
                    if !success {
                        completion(
                            "-3",
                            NSError(
                                domain: "snsShare",
                                code: -3,
                                userInfo: [NSLocalizedDescriptionKey: "check image size or other params"]
                            )
                        )
                        self?.completion = nil
                    }
                }
            } else {
                let nsError = error as NSError?
                completion("\(nsError?.code ?? 0)", nsError)
            }

            self.downloaders.removeAll { $0 === downloader }
        }
    }

    func onResp(_ resp: BaseResp!) {
        guard let completion = completion, let wxResp = resp as? SendMessageToWXResp else {
            return
        }

        let code = "\(wxResp.errCode)"
        if wxResp.errCode == 0 {
            completion("0", nil)
        } else {
            completion(code, NSError(domain: "share", code: Int(wxResp.errCode), userInfo: nil))
        }
        self.completion = nil
    }

    func onQQReq(_ req: QQBaseReq) {
    }

    func onQQResp(_ resp: QQBaseResp) {
        guard let completion = completion else {
            return
        }

        if let qqResp = resp as? SendMessageToQQResp {
            if qqResp.errorDescription == nil {
                completion("0", nil)
            } else {
                completion(nil, NSError(domain: "share", code: -10, userInfo: nil))
            }
        }
        self.completion = nil
    }

    func didReceiveWeiboResponse(_ response: WBBaseResponse!) {
        guard let response = response, response is WBSendMessageToWeiboResponse else {
            return
        }

        let statusCode = Int(response.statusCode.rawValue)
        if response.statusCode == WeiboSDKResponseStatusCodeSuccess {
            completion?("0", nil)
        } else {
            completion?("\(statusCode)", NSError(domain: "share", code: statusCode, userInfo: nil))
        }
        completion = nil
    }

    func didReceiveWeiboRequest(_ request: WBBaseRequest!) {
    }
}
