#if __has_include("RCTBridgeModule.h")
#import "RCTBridgeModule.h"
#else
#import <React/RCTBridgeModule.h>
#endif

@interface RCT_EXTERN_MODULE(RNSnsSocial, NSObject)

RCT_EXTERN_METHOD(registerApp:(NSDictionary *)appIds
                  redirectUrls:(NSDictionary *)redirectUrls
                  universalLink:(NSString *)universalLink)

@end
