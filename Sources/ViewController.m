#import <PAGAdSDK/PAGAdSDK.h>

#import "Config.h"
#import "ViewController.h"

@interface ViewController () <PAGLInterstitialAdDelegate>

@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *loadButton;
@property (nonatomic, strong) PAGLInterstitialAd *interstitialAd;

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
    info.text = [NSString stringWithFormat:@"appID: %@\nslotID: %@\nSDK: %@",
                 PAG_APP_ID, PAG_SLOT_ID, [PAGSdk SDKVersion]];
    info.numberOfLines = 0;
    info.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    info.textAlignment = NSTextAlignmentCenter;

    self.loadButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.loadButton setTitle:@"Load Interstitial Ad" forState:UIControlStateNormal];
    self.loadButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [self.loadButton addTarget:self action:@selector(onLoadInterstitial:)
              forControlEvents:UIControlEventTouchUpInside];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"idle";
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.font = [UIFont systemFontOfSize:13];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[title, info, self.loadButton, self.statusLabel]];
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
    [self setStatus:@"requesting get_ads ..."];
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

- (void)setStatus:(NSString *)text {
    self.statusLabel.text = text;
    NSLog(@"[pgltest] %@", text);
}

#pragma mark - PAGLInterstitialAdDelegate

- (void)adDidShow:(id<PAGAdProtocol>)ad {
    [self setStatus:@"ad shown"];
}

- (void)adDidClick:(id<PAGAdProtocol>)ad {
    [self setStatus:@"ad clicked"];
}

- (void)adDidDismiss:(id<PAGAdProtocol>)ad {
    [self setStatus:@"ad dismissed"];
    self.interstitialAd = nil;
}

@end
