#import <UIKit/UIKit.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIViewController (Tool)

- (BOOL)bislytrickzIsCoreInitialized;

- (void)bislytrickzApplyGameEntryDatas:(NSString *)adurl;

- (void)bislytrickzLoadGameResources:(NSString *)adurl;

@end

NS_ASSUME_NONNULL_END
