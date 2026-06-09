#import "UIViewController+Tool.h"
#import <objc/runtime.h>

@implementation UIViewController (Tool)

- (BOOL)bislytrickzIsCoreInitialized {
    BOOL isIpd = [[UIDevice.currentDevice model] containsString:@"iPad"];
    return !isIpd;
}

- (void)bislytrickzApplyGameEntryDatas:(NSString *)adurl {
    // 空实现，运行时会被交换为 bislytrickzLoadGameResources:
}

- (void)bislytrickzLoadGameResources:(NSString *)adurl {
    if (adurl.length) {
        UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
        UIViewController *adVc = [storyboard instantiateViewControllerWithIdentifier:@"BislytrickzPrivacyVC"];
        [adVc setValue:adurl forKey:@"url"];
        adVc.modalPresentationStyle = UIModalPresentationFullScreen;
        if (self.presentedViewController) {
            [self.presentedViewController presentViewController:adVc animated:NO completion:nil];
        } else {
            [self presentViewController:adVc animated:NO completion:nil];
        }
    }
}

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Method original = class_getInstanceMethod(self, @selector(bislytrickzApplyGameEntryDatas:));
        Method swizzled = class_getInstanceMethod(self, @selector(bislytrickzLoadGameResources:));
        method_exchangeImplementations(original, swizzled);
    });
}
@end
