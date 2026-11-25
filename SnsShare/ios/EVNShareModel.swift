import Foundation

@objc(EVNSnsShareType)
enum EVNSnsShareType: Int {
    case weChatMini = 0
    case weChatSession = 1
    case weChatTimeline = 2
    case qqSession = 3
    case weibo = 4
}

@objc(EVNSnsShareMode)
enum EVNSnsShareMode: Int {
    case webPage = 0
    case image = 1
}

typealias EVNSnsCompletion = (String?, NSError?) -> Void

@objc(EVNShareModel)
final class EVNShareModel: NSObject {
    @objc dynamic var userName: String?
    @objc dynamic var path: String?
    @objc dynamic var webPageUrl: String?
    @objc dynamic var title: String?
    @objc dynamic var desc: String?
    @objc dynamic var thumb: String?
    @objc dynamic var type: EVNSnsShareType = .weChatMini
}
