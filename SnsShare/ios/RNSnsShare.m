#if __has_include("RCTBridgeModule.h")
#import "RCTBridgeModule.h"
#else
#import <React/RCTBridgeModule.h>
#endif

@interface RCT_EXTERN_MODULE(RNSnsShare, NSObject)

RCT_EXTERN_METHOD(share:(NSInteger)shareType
                  webpageUrl:(NSString *)webpageUrl
                  title:(NSString *)title
                  description:(NSString *)description
                  imageUrl:(NSString *)imageUrl
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

@end
