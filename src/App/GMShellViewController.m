#import "GMShellViewController.h"
#import "GMApp.h"
#import "GMPlayer.h"
#import "GMTrack.h"
#import "GMPlaylistStore.h"
#import "GMSubsonicClient.h"
#import "GMTheme.h"
#import "GMIcons.h"
#import "GMArtView.h"
#import "GMHomeViewController.h"
#import "GMLibraryViewController.h"
#import "GMRadioViewController.h"
#import "GMSearchViewController.h"
#import "GMSettingsViewController.h"
#import "GMServerConnectViewController.h"
#import "GMNowPlayingViewController.h"
#import "GMTrackListViewController.h"
#import <QuartzCore/QuartzCore.h>

@interface GMShellViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) CAGradientLayer *grad;
@property (nonatomic, strong) UIView *rail;
@property (nonatomic, strong) UIView *sidebar;
@property (nonatomic, strong) UITableView *plTable;
@property (nonatomic, strong) UIView *mainBox;
@property (nonatomic, strong) NSArray<UINavigationController *> *navs;
@property (nonatomic, strong) NSArray<UIButton *> *railButtons;
@property (nonatomic) NSInteger page;

@property (nonatomic, strong) UIControl *player;
@property (nonatomic, strong) GMArtView *chipArt;
@property (nonatomic, strong) UILabel *chipTitle, *chipArtist, *tElapsed, *tRemain;
@property (nonatomic, strong) UIButton *pPrev, *pPlay, *pNext;
@property (nonatomic, strong) UIView *miniTrack, *miniFill;

@property (nonatomic, strong) NSArray<NSDictionary *> *playlists;
@end

@implementation GMShellViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [GMTheme bg];
    self.grad = [GMTheme shellGradient];
    [self.view.layer insertSublayer:self.grad atIndex:0];

    // page nav stacks
    GMHomeViewController *home = [[GMHomeViewController alloc] init];
    GMLibraryViewController *lib = [[GMLibraryViewController alloc] init];
    GMRadioViewController *radio = [[GMRadioViewController alloc] init];
    GMSearchViewController *search = [[GMSearchViewController alloc] init];
    GMSettingsViewController *settings = [[GMSettingsViewController alloc] init];
    self.navs = @[[self nav:home], [self nav:lib], [self nav:radio],
                  [self nav:search], [self nav:settings]];
    for (UINavigationController *n in self.navs) {
        [self addChildViewController:n];
        [n didMoveToParentViewController:self];
    }

    [self buildRail];
    [self buildSidebar];
    self.mainBox = [[UIView alloc] init];
    [GMTheme frost:self.mainBox radius:20];
    self.mainBox.clipsToBounds = YES;
    [self.view addSubview:self.mainBox];
    [self buildPlayer];

    [self selectPage:0];

    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(updatePlayer) name:GMPlayerDidChange object:nil];
    [nc addObserver:self selector:@selector(reloadPlaylists) name:GMPlaylistsDidChange object:nil];
    [nc addObserver:self selector:@selector(configChanged) name:GMServerConfigChanged object:nil];
    [self reloadPlaylists];
    [self updatePlayer];
}

- (UINavigationController *)nav:(UIViewController *)root {
    UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:root];
    n.navigationBar.barTintColor = [GMTheme navyBot];
    n.navigationBar.translucent = NO;
    n.navigationBar.tintColor = [GMTheme teal];
    n.navigationBar.titleTextAttributes = @{ NSForegroundColorAttributeName: [GMTheme ink] };
    n.navigationBar.barStyle = UIBarStyleBlack;
    return n;
}

#pragma mark - chrome

- (void)buildRail {
    self.rail = [[UIView alloc] init];
    [GMTheme frost:self.rail radius:20];
    [self.view addSubview:self.rail];

    NSArray *glyphs = @[@"home", @"grid", @"radio", @"search", @"gear"];
    NSMutableArray *btns = [NSMutableArray array];
    for (NSInteger i = 0; i < glyphs.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        b.layer.cornerRadius = 12;
        [b setImage:[GMIcons glyph:glyphs[i] size:22 color:[GMTheme mut]] forState:UIControlStateNormal];
        [b setImage:[GMIcons glyph:glyphs[i] size:22 color:[UIColor whiteColor]] forState:UIControlStateSelected];
        [b addTarget:self action:@selector(railTap:) forControlEvents:UIControlEventTouchUpInside];
        [self.rail addSubview:b];
        [btns addObject:b];
    }
    self.railButtons = btns;
}

- (void)buildSidebar {
    self.sidebar = [[UIView alloc] init];
    [GMTheme frost:self.sidebar radius:20];
    [self.view addSubview:self.sidebar];

    UILabel *title = [[UILabel alloc] init];
    title.tag = 11;
    title.text = @"music";
    title.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
    title.textColor = [GMTheme ink];
    [self.sidebar addSubview:title];

    UILabel *all = [[UILabel alloc] init];
    all.tag = 12;
    all.text = @"All Music";
    all.font = [UIFont systemFontOfSize:12];
    all.textColor = [GMTheme mut];
    [self.sidebar addSubview:all];

    UILabel *cap = [[UILabel alloc] init];
    cap.tag = 13;
    cap.text = @"Playlists";
    cap.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    cap.textColor = [GMTheme mut];
    [self.sidebar addSubview:cap];

    self.plTable = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.plTable.backgroundColor = [UIColor clearColor];
    self.plTable.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.plTable.dataSource = self;
    self.plTable.delegate = self;
    self.plTable.rowHeight = 40;
    self.plTable.showsVerticalScrollIndicator = NO;
    [self.sidebar addSubview:self.plTable];
}

- (void)buildPlayer {
    self.player = [[UIControl alloc] init];
    [GMTheme frost:self.player radius:18];
    [self.view addSubview:self.player];

    self.pPrev = [self barIcon:@"prev" action:@selector(prev)];
    self.pPlay = [self barIcon:@"play" action:@selector(togglePlay)];
    self.pNext = [self barIcon:@"next" action:@selector(next)];
    [self.player addSubview:self.pPrev];
    [self.player addSubview:self.pPlay];
    [self.player addSubview:self.pNext];

    self.chipArt = [[GMArtView alloc] init];
    self.chipArt.layer.cornerRadius = 8;
    [self.player addSubview:self.chipArt];
    self.chipTitle = [self plabel:13 color:[GMTheme ink] weight:UIFontWeightSemibold];
    self.chipArtist = [self plabel:11 color:[GMTheme mut] weight:UIFontWeightRegular];
    [self.player addSubview:self.chipTitle];
    [self.player addSubview:self.chipArtist];

    self.tElapsed = [self plabel:10 color:[GMTheme mut] weight:UIFontWeightRegular];
    self.tRemain = [self plabel:10 color:[GMTheme mut] weight:UIFontWeightRegular];
    self.tRemain.textAlignment = NSTextAlignmentRight;
    [self.player addSubview:self.tElapsed];
    [self.player addSubview:self.tRemain];
    self.miniTrack = [[UIView alloc] init];
    self.miniTrack.backgroundColor = [UIColor colorWithWhite:1 alpha:0.14];
    self.miniTrack.layer.cornerRadius = 1.5;
    [self.player addSubview:self.miniTrack];
    self.miniFill = [[UIView alloc] init];
    self.miniFill.backgroundColor = [GMTheme teal];
    self.miniFill.layer.cornerRadius = 1.5;
    [self.miniTrack addSubview:self.miniFill];

    [self.player addTarget:self action:@selector(openNowPlaying) forControlEvents:UIControlEventTouchUpInside];
}

- (UIButton *)barIcon:(NSString *)glyph action:(SEL)sel {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setImage:[GMIcons glyph:glyph size:(([glyph isEqualToString:@"play"]) ? 20 : 18) color:[GMTheme ink]]
       forState:UIControlStateNormal];
    [b addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return b;
}
- (UILabel *)plabel:(CGFloat)sz color:(UIColor *)c weight:(UIFontWeight)w {
    UILabel *l = [[UILabel alloc] init];
    l.font = [UIFont systemFontOfSize:sz weight:w];
    l.textColor = c;
    return l;
}

#pragma mark - layout

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.grad.frame = self.view.bounds;
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    CGFloat top = [UIApplication sharedApplication].statusBarFrame.size.height; if (top < 1) top = 20;
    CGFloat pad = 14, gap = 12, playerH = 62;

    CGFloat cTop = top + pad;
    CGFloat playerY = H - pad - playerH;
    CGFloat cBot = playerY - gap;
    CGFloat railW = 56, sideW = MIN(230, (W - pad * 2 - railW - gap * 2) * 0.42);

    self.rail.frame = CGRectMake(pad, cTop, railW, cBot - cTop);
    self.sidebar.frame = CGRectMake(pad + railW + gap, cTop, sideW, cBot - cTop);
    CGFloat mainX = CGRectGetMaxX(self.sidebar.frame) + gap;
    self.mainBox.frame = CGRectMake(mainX, cTop, W - pad - mainX, cBot - cTop);

    // rail buttons: four at top, gear pinned to bottom
    CGFloat bx = (railW - 38) / 2.0, by = 12;
    for (NSInteger i = 0; i < (NSInteger)self.railButtons.count; i++) {
        UIButton *b = self.railButtons[i];
        if (i == 4) b.frame = CGRectMake(bx, self.rail.bounds.size.height - 50, 38, 38);
        else { b.frame = CGRectMake(bx, by, 38, 38); by += 46; }
    }

    // sidebar
    [self.sidebar viewWithTag:11].frame = CGRectMake(16, 18, sideW - 32, 24);
    [self.sidebar viewWithTag:12].frame = CGRectMake(16, 44, sideW - 32, 16);
    [self.sidebar viewWithTag:13].frame = CGRectMake(16, 72, sideW - 32, 16);
    self.plTable.frame = CGRectMake(6, 94, sideW - 12, self.sidebar.bounds.size.height - 104);

    // selected page fills mainBox
    UINavigationController *n = self.navs[self.page];
    n.view.frame = self.mainBox.bounds;

    // player bar
    self.player.frame = CGRectMake(pad, playerY, W - pad * 2, playerH);
    CGFloat pw = self.player.bounds.size.width;
    self.pPrev.frame = CGRectMake(14, 11, 40, 40);
    self.pPlay.frame = CGRectMake(54, 11, 44, 40);
    self.pNext.frame = CGRectMake(98, 11, 40, 40);
    self.chipArt.frame = CGRectMake(150, 11, 40, 40);
    self.chipTitle.frame = CGRectMake(198, 12, 150, 18);
    self.chipArtist.frame = CGRectMake(198, 31, 150, 16);
    CGFloat miniX = 370, miniR = pw - 60;
    self.tElapsed.frame = CGRectMake(miniX, 26, 32, 12);
    self.miniTrack.frame = CGRectMake(miniX + 38, 30, miniR - miniX - 76, 3);
    self.tRemain.frame = CGRectMake(miniR - 34, 26, 32, 12);
    [self layoutMiniFill];
}

- (void)layoutMiniFill {
    GMPlayer *p = [GMApp shared].player;
    double frac = (p.duration > 0) ? (p.currentTime / p.duration) : 0;
    CGRect t = self.miniTrack.bounds;
    self.miniFill.frame = CGRectMake(0, 0, t.size.width * MAX(0, MIN(1, frac)), t.size.height);
}

#pragma mark - page switching

- (void)railTap:(UIButton *)b { [self selectPage:b.tag]; }

- (void)selectPage:(NSInteger)i {
    if (i < 0 || i >= (NSInteger)self.navs.count) return;
    UINavigationController *old = (self.page < (NSInteger)self.navs.count) ? self.navs[self.page] : nil;
    if (old && old.view.superview == self.mainBox) [old.view removeFromSuperview];
    self.page = i;
    UINavigationController *n = self.navs[i];
    n.view.frame = self.mainBox.bounds;
    n.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.mainBox addSubview:n.view];
    for (NSInteger k = 0; k < (NSInteger)self.railButtons.count; k++)
        [self railSelect:self.railButtons[k] on:(k == i)];
}

- (void)railSelect:(UIButton *)b on:(BOOL)on {
    b.selected = on;
    b.backgroundColor = on ? [GMTheme panel2] : [UIColor clearColor];
    b.layer.borderWidth = on ? 0.5 : 0;
    b.layer.borderColor = [UIColor colorWithRed:0.525 green:0.690 blue:0.631 alpha:0.5].CGColor;
}

#pragma mark - sidebar playlists

- (void)reloadPlaylists {
    self.playlists = [GMApp shared].playlists.playlists;
    [self.plTable reloadData];
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return self.playlists.count; }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:@"pl"];
    if (!c) {
        c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"pl"];
        c.backgroundColor = [UIColor clearColor];
        c.textLabel.font = [UIFont systemFontOfSize:14];
        c.textLabel.textColor = [UIColor colorWithRed:0.81 green:0.83 blue:0.88 alpha:1];
        UIView *sel = [[UIView alloc] init]; sel.backgroundColor = [GMTheme panel2];
        sel.layer.cornerRadius = 8; c.selectedBackgroundView = sel;
    }
    NSDictionary *pl = self.playlists[ip.row];
    c.textLabel.text = pl[@"name"];
    return c;
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    NSDictionary *pl = self.playlists[ip.row];
    [self selectPage:1];   // Library
    GMSubsonicClient *client = [GMApp shared].client;
    if (!client) return;
    NSString *plid = pl[@"id"], *name = pl[@"name"];
    UINavigationController *libNav = self.navs[1];
    [[GMApp shared].playlists songsForPlaylist:plid client:client done:^(NSArray *tracks) {
        if (!tracks.count) return;
        GMTrackListViewController *vc = [[GMTrackListViewController alloc] initWithTitle:name tracks:tracks];
        [libNav pushViewController:vc animated:YES];
    }];
}

#pragma mark - player bar

- (void)prev { [[GMApp shared].player previous]; }
- (void)next { [[GMApp shared].player next]; }
- (void)togglePlay { [[GMApp shared].player togglePlayPause]; }

- (void)openNowPlaying {
    if (![GMApp shared].player.currentTrack) return;
    GMNowPlayingViewController *np = [[GMNowPlayingViewController alloc] init];
    np.modalPresentationStyle = UIModalPresentationFullScreen;
    np.modalTransitionStyle = UIModalTransitionStyleCoverVertical;
    [self presentViewController:np animated:YES completion:nil];
}

- (void)updatePlayer {
    GMPlayer *p = [GMApp shared].player;
    GMTrack *t = p.currentTrack;
    BOOL show = (t != nil);
    self.player.hidden = !show;
    if (!show) return;
    self.chipTitle.text = t.title;
    self.chipArtist.text = t.artist;
    [self.chipArt loadTrack:t];
    [self.pPlay setImage:[GMIcons glyph:(p.isPlaying ? @"pause" : @"play") size:20 color:[GMTheme ink]]
               forState:UIControlStateNormal];
    self.tElapsed.text = [self fmt:p.currentTime];
    self.tRemain.text = [self fmt:p.duration];
    [self layoutMiniFill];
}

- (NSString *)fmt:(NSTimeInterval)s {
    if (!(s > 0) || s != s) s = 0;
    int v = (int)s; return [NSString stringWithFormat:@"%d:%02d", v / 60, v % 60];
}

#pragma mark - connect

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (![GMApp shared].isConfigured) [self presentConnect];
}

- (void)configChanged {
    if ([GMApp shared].isConfigured) {
        [self dismissViewControllerAnimated:YES completion:nil];
        [self reloadPlaylists];
    } else {
        [self presentConnect];
    }
}

- (void)presentConnect {
    if ([self.presentedViewController isKindOfClass:[UINavigationController class]]) return;
    GMServerConnectViewController *c = [[GMServerConnectViewController alloc] init];
    UINavigationController *nav = [self nav:c];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

@end
