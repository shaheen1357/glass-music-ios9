#import "GMRootViewController.h"
#import "GMApp.h"
#import "GMPlayer.h"
#import "GMTrack.h"
#import "GMHomeViewController.h"
#import "GMLibraryViewController.h"
#import "GMSearchViewController.h"
#import "GMRadioViewController.h"
#import "GMSettingsViewController.h"
#import "GMServerConnectViewController.h"
#import "GMNowPlayingViewController.h"
#import "GMArtView.h"
#import "GMTheme.h"
#import "GMIcons.h"

// The PHONE shell (iPhone 4S / iOS 9) — the iOS-26 app's shape: a dark tab bar
// (Home / Library / Radio / Search), a mini player docked above it that opens the
// full Now Playing. The iPad uses GMShellViewController (Spotify desktop) instead;
// GMAppDelegate picks by device idiom.
@interface GMRootViewController ()
@property (nonatomic, strong) UIControl *miniPlayer;
@property (nonatomic, strong) GMArtView *miniArt;
@property (nonatomic, strong) UILabel *miniLabel;
@property (nonatomic, strong) UIButton *miniPlay;
@end

@implementation GMRootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [GMTheme bg];
    self.view.tintColor = [GMTheme teal];

    self.tabBar.barTintColor = [GMTheme bg];
    self.tabBar.tintColor = [GMTheme teal];
    self.tabBar.barStyle = UIBarStyleBlack;
    self.tabBar.translucent = NO;
    if ([self.tabBar respondsToSelector:@selector(setUnselectedItemTintColor:)])
        self.tabBar.unselectedItemTintColor = [GMTheme mut];

    self.viewControllers = @[
        [self nav:[[GMHomeViewController alloc] init]    title:@"Home"    icon:@"home"],
        [self nav:[[GMLibraryViewController alloc] init] title:@"Library" icon:@"grid"],
        [self nav:[[GMRadioViewController alloc] init]   title:@"Radio"   icon:@"radio"],
        [self nav:[[GMSearchViewController alloc] init]  title:@"Search"  icon:@"search"],
    ];
    self.selectedIndex = 0;

    [self buildMiniPlayer];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateMini)
        name:GMPlayerDidChange object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(configChanged)
        name:GMServerConfigChanged object:nil];
    [self updateMini];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (![GMApp shared].isConfigured) [self presentConnect];
}

- (UINavigationController *)nav:(UIViewController *)root title:(NSString *)title icon:(NSString *)icon {
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:root];
    nav.navigationBar.barTintColor = [GMTheme bg];
    nav.navigationBar.translucent = NO;
    nav.navigationBar.tintColor = [GMTheme teal];
    nav.navigationBar.titleTextAttributes = @{ NSForegroundColorAttributeName: [GMTheme ink] };
    nav.navigationBar.barStyle = UIBarStyleBlack;
    UIImage *img = [[GMIcons glyph:icon size:26 color:[UIColor whiteColor]]
        imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    nav.tabBarItem = [[UITabBarItem alloc] initWithTitle:title image:img tag:0];
    return nav;
}

- (void)buildMiniPlayer {
    self.miniPlayer = [[UIControl alloc] init];
    self.miniPlayer.backgroundColor = [GMTheme panel];
    [self.miniPlayer addTarget:self action:@selector(presentNowPlaying)
              forControlEvents:UIControlEventTouchUpInside];

    UIView *hair = [[UIView alloc] init]; hair.tag = 98;
    hair.backgroundColor = [GMTheme line];
    [self.miniPlayer addSubview:hair];

    self.miniArt = [[GMArtView alloc] init];
    self.miniArt.layer.cornerRadius = 5;
    [self.miniPlayer addSubview:self.miniArt];

    self.miniLabel = [[UILabel alloc] init];
    self.miniLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.miniLabel.textColor = [GMTheme ink];
    [self.miniPlayer addSubview:self.miniLabel];

    self.miniPlay = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.miniPlay addTarget:self action:@selector(miniPlayTapped)
            forControlEvents:UIControlEventTouchUpInside];
    [self.miniPlayer addSubview:self.miniPlay];

    [self.view addSubview:self.miniPlayer];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat h = 56, W = self.view.bounds.size.width;
    CGFloat barTop = CGRectGetMinY(self.tabBar.frame);
    self.miniPlayer.frame = CGRectMake(0, barTop - h, W, h);
    [self.miniPlayer viewWithTag:98].frame = CGRectMake(0, 0, W, 0.5);
    self.miniArt.frame = CGRectMake(10, 8, 40, 40);
    self.miniLabel.frame = CGRectMake(60, 0, W - 60 - 56, h);
    self.miniPlay.frame = CGRectMake(W - 52, 0, 48, h);
}

- (void)updateMini {
    GMPlayer *p = [GMApp shared].player;
    GMTrack *t = p.currentTrack;
    BOOL show = (t != nil);
    self.miniPlayer.hidden = !show;
    if (!show) return;
    self.miniLabel.text = [NSString stringWithFormat:@"%@ — %@", t.title, t.artist];
    [self.miniArt loadTrack:t];
    [self.miniPlay setImage:[GMIcons glyph:(p.isPlaying ? @"pause" : @"play") size:22 color:[GMTheme ink]]
                   forState:UIControlStateNormal];
}

- (void)miniPlayTapped { [[GMApp shared].player togglePlayPause]; }

- (void)presentNowPlaying {
    if (![GMApp shared].player.currentTrack) return;
    GMNowPlayingViewController *np = [[GMNowPlayingViewController alloc] init];
    np.modalPresentationStyle = UIModalPresentationFullScreen;
    np.modalTransitionStyle = UIModalTransitionStyleCoverVertical;
    [self presentViewController:np animated:YES completion:nil];
}

- (void)configChanged {
    if ([GMApp shared].isConfigured) [self dismissViewControllerAnimated:YES completion:nil];
    else [self presentConnect];
}

- (void)presentConnect {
    if ([self.presentedViewController isKindOfClass:[UINavigationController class]]) return;
    GMServerConnectViewController *c = [[GMServerConnectViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:c];
    nav.navigationBar.barTintColor = [GMTheme bg];
    nav.navigationBar.barStyle = UIBarStyleBlack;
    nav.navigationBar.tintColor = [GMTheme teal];
    nav.navigationBar.titleTextAttributes = @{ NSForegroundColorAttributeName: [GMTheme ink] };
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

@end
