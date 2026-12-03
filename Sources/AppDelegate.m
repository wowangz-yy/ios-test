#import <UIKit/UIKit.h>
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <PAGAdSDK/PAGAdSDK.h>

#import "AppDelegate.h"
#import "Config.h"
#import "ViewController.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[ViewController alloc] init];
    [self.window makeKeyAndVisible];

    [self requestTrackingAuthorization];
    [self setupPangleSDK];

    return YES;
}

- (void)requestTrackingAuthorization {
    if (@available(iOS 14, *)) {
        [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
            NSLog(@"[pgltest] ATT status = %ld", (long)status);
        }];
    }
}

- (void)setupPangleSDK {
    PAGConfig *config = [PAGConfig shareConfig];
    config.appID = PAG_APP_ID;
    config.debugLog = YES;
    config.PAConsent = PAGPAConsentTypeConsent;

    NSLog(@"[pgltest] Pangle SDK version = %@", [PAGSdk SDKVersion]);
    NSLog(@"[pgltest] starting SDK with appID = %@", PAG_APP_ID);

    [PAGSdk startWithConfig:config completionHandler:^(BOOL success, NSError * _Nullable error) {
        if (success) {
            NSLog(@"[pgltest] SDK init OK, version = %@", [PAGSdk SDKVersion]);
        } else {
            NSLog(@"[pgltest] SDK init FAILED: %@", error);
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:@"PGLSDKInitFinished" object:nil];
        });
    }];
}

@end
