#import <React/RCTBridgeModule.h>

// Synthetic input for the Input DevTools panel and its agent tools. Debug builds only, unless the app defines
// ROZENITE_INPUT_IN_RELEASE for this pod: it drives UIKit through private API.
@interface InputInjector : NSObject <RCTBridgeModule>
@end
