#import <PAGAdSDK/PAGAdSDK.h>

#import "Config.h"
#import "ViewController.h"

@interface ViewController () <PAGLInterstitialAdDelegate, PAGRewardedAdDelegate>

@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *loadButton;
@property (nonatomic, strong) UIButton *rewardButton;
@property (nonatomic, strong) UIButton *networkButton;
@property (nonatomic, strong) PAGLInterstitialAd *interstitialAd;
@property (nonatomic, strong) PAGRewardedAd *rewardedAd;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"Pangle iOS Test";
    title.font = [UIFont boldSystemFontOfSize:22];
    title.textAlignment = NSTextAlignmentCenter;

    UILabel *info = [[UILabel alloc] init];
    info.text = [NSString stringWithFormat:@"appID: %@\ninterstitial: %@\nrewarded: %@\nSDK: %@",
                 PAG_APP_ID, PAG_SLOT_ID, PAG_SLOT_ID_REWARDED, [PAGSdk SDKVersion]];
    info.numberOfLines = 0;
    info.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    info.textAlignment = NSTextAlignmentCenter;

    self.loadButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.loadButton setTitle:@"Load Interstitial Ad" forState:UIControlStateNormal];
    self.loadButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [self.loadButton addTarget:self action:@selector(onLoadInterstitial:)
              forControlEvents:UIControlEventTouchUpInside];

    self.rewardButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.rewardButton setTitle:@"Load Rewarded Ad" forState:UIControlStateNormal];
    self.rewardButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [self.rewardButton addTarget:self action:@selector(onLoadRewarded:)
                forControlEvents:UIControlEventTouchUpInside];

    self.networkButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.networkButton setTitle:@"Test Network (Google)" forState:UIControlStateNormal];
    self.networkButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [self.networkButton addTarget:self action:@selector(onTestNetwork:)
                 forControlEvents:UIControlEventTouchUpInside];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"idle";
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.font = [UIFont systemFontOfSize:13];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[title, info,
                                                                        self.loadButton,
                                                                        self.rewardButton,
                                                                        self.networkButton,
                                                                        self.statusLabel]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 18;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.trailingAnchor constant:-20],
        [stack.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor]
    ]];
}

- (void)onLoadInterstitial:(UIButton *)sender {
    self.loadButton.enabled = NO;
    [self setStatus:@"requesting get_ads (interstitial) ..."];
    NSLog(@"[pgltest] load interstitial, slotID = %@", PAG_SLOT_ID);

    PAGInterstitialRequest *request = [PAGInterstitialRequest request];
    __weak typeof(self) weakSelf = self;

    [PAGLInterstitialAd loadAdWithSlotID:PAG_SLOT_ID
                                 request:request
                       completionHandler:^(PAGLInterstitialAd * _Nullable ad, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.loadButton.enabled = YES;

            if (error != nil) {
                [weakSelf setStatus:[NSString stringWithFormat:@"load failed: code=%ld\n%@",
                                     (long)error.code, error.localizedDescription]];
                NSLog(@"[pgltest] load failed: %@", error);
                return;
            }

            weakSelf.interstitialAd = ad;
            ad.delegate = weakSelf;
            [weakSelf setStatus:@"loaded, presenting"];
            [ad presentFromRootViewController:weakSelf];
        });
    }];
}

- (void)onLoadRewarded:(UIButton *)sender {
    self.rewardButton.enabled = NO;
    [self setStatus:@"requesting get_ads (rewarded) ..."];
    NSLog(@"[pgltest] load rewarded, slotID = %@", PAG_SLOT_ID_REWARDED);

    PAGRewardedRequest *request = [PAGRewardedRequest request];
    __weak typeof(self) weakSelf = self;

    [PAGRewardedAd loadAdWithSlotID:PAG_SLOT_ID_REWARDED
                            request:request
                  completionHandler:^(PAGRewardedAd * _Nullable ad, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.rewardButton.enabled = YES;

            if (error != nil) {
                [weakSelf setStatus:[NSString stringWithFormat:@"rewarded load failed: code=%ld\n%@",
                                     (long)error.code, error.localizedDescription]];
                NSLog(@"[pgltest] rewarded load failed: %@", error);
                return;
            }

            weakSelf.rewardedAd = ad;
            ad.delegate = weakSelf;
            [weakSelf setStatus:@"rewarded loaded, presenting"];
            [ad presentFromRootViewController:weakSelf];
        });
    }];
}

- (void)onTestNetwork:(UIButton *)sender {
    sender.enabled = NO;
    [self setStatus:@"network test: connecting google / pangle ..."];

    __weak typeof(self) weakSelf = self;
    dispatch_group_t group = dispatch_group_create();
    NSMutableArray<NSString *> *lines = [NSMutableArray array];

    void (^check)(NSString *, NSString *) = ^(NSString *label, NSString *urlString) {
        dispatch_group_enter(group);
        NSURL *url = [NSURL URLWithString:urlString];
        NSURLRequest *req = [NSURLRequest requestWithURL:url
                                             cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                         timeoutInterval:10];
        [[[NSURLSession sharedSession] dataTaskWithRequest:req
                                        completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSString *line;
            if (error != nil) {
                line = [NSString stringWithFormat:@"%@: FAIL %ld / %@",
                        label, (long)error.code, error.localizedDescription];
            } else {
                NSInteger code = [(NSHTTPURLResponse *)response statusCode];
                line = [NSString stringWithFormat:@"%@: OK HTTP %ld (%lu B)",
                        label, (long)code, (unsigned long)data.length];
            }
            @synchronized (lines) { [lines addObject:line]; }
            NSLog(@"[pgltest] net %@", line);
            dispatch_group_leave(group);
        }] resume];
    };

    check(@"google", @"https://www.google.com/generate_204");
    check(@"pangle", @"https://api16-access-ttp-b.tiktokpangle.us/api/ad/union/sdk/register_status/");

    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        sender.enabled = YES;
        [weakSelf setStatus:[lines componentsJoinedByString:@"\n"]];
    });
}

- (void)setStatus:(NSString *)text {
    self.statusLabel.text = text;
    NSLog(@"[pgltest] %@", text);
}

#pragma mark - PAGLInterstitialAdDelegate / PAGRewardedAdDelegate

- (void)adDidShow:(id<PAGAdProtocol>)ad {
    [self setStatus:[NSString stringWithFormat:@"ad shown (%@)", NSStringFromClass([ad class])]];
}

- (void)adDidClick:(id<PAGAdProtocol>)ad {
    [self setStatus:[NSString stringWithFormat:@"ad clicked (%@)", NSStringFromClass([ad class])]];
}

- (void)adDidDismiss:(id<PAGAdProtocol>)ad {
    [self setStatus:[NSString stringWithFormat:@"ad dismissed (%@)", NSStringFromClass([ad class])]];
    if ([ad isKindOfClass:[PAGLInterstitialAd class]]) {
        self.interstitialAd = nil;
    }
    if ([ad isKindOfClass:[PAGRewardedAd class]]) {
        self.rewardedAd = nil;
    }
}

- (void)ad:(id<PAGAdProtocol>)ad didShowFailWithError:(NSError *)error {
    [self setStatus:[NSString stringWithFormat:@"show failed: code=%ld\n%@",
                     (long)error.code, error.localizedDescription]];
    NSLog(@"[pgltest] show failed: %@", error);
}

#pragma mark - PAGRewardedAdDelegate (reward verify)

- (void)rewardedAd:(PAGRewardedAd *)rewardedAd userDidEarnReward:(PAGRewardModel *)reward {
    NSString *name = reward.rewardName ?: @"reward";
    self.statusLabel.text = [NSString stringWithFormat:@"reward earned: %@", name];
    NSLog(@"[pgltest] reward earned: %@", reward);
}

- (void)rewardedAd:(PAGRewardedAd *)rewardedAd userEarnRewardFailWithError:(NSError *)error {
    self.statusLabel.text = [NSString stringWithFormat:@"reward verify failed: code=%ld\n%@",
                             (long)error.code, error.localizedDescription];
    NSLog(@"[pgltest] reward verify failed: %@", error);
}

@end
