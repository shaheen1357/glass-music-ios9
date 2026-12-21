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

// pages: 0 Home · 1 Library · 2 Radio · 3 Search · 4 Settings
@interface GMShellViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UIView *topBar;
@property (nonatomic, strong) UIView *sidebar;       // "Your Library"
@property (nonatomic, strong) UITableView *plTable;
@property (nonatomic, strong) UIView *mainBox;
@property (nonatomic, strong) NSArray<UINavigationController *> *navs;
@property (nonatomic) NSInteger page;

@property (nonatomic, strong) UIButton *homeBtn, *radioBtn, *searchPill, *profileBtn, *libHeaderBtn;

@property (nonatomic, strong) UIControl *player;
@property (nonatomic, strong) GMArtView *chipArt;
@property (nonatomic, strong) UILabel *chipTitle, *chipArtist, *tElapsed, *tRemain;
@property (nonatomic, strong) UIButton *pShuffle, *pPrev, *pPlay, *pNext, *pRepeat;
@property (nonatomic, strong) UIView *miniTrack, *miniFill;

@property (nonatomic, strong) NSArray<NSDictionary *> *playlists;
@end

@implementation GMShellViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [GMTheme bg];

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

    [self buildTopBar];
    [self buildSidebar];
    self.mainBox = [[UIView alloc] init];
    self.mainBox.backgroundColor = [GMTheme bg];
    self.mainBox.clipsToBounds = YES;
    self.mainBox.layer.cornerRadius = 10;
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
    n.navigationBar.barTintColor = [GMTheme bg];
    n.navigationBar.translucent = NO;
    n.navigationBar.tintColor = [GMTheme teal];
    n.navigationBar.titleTextAttributes = @{ NSForegroundColorAttributeName: [GMTheme ink] };
    n.navigationBar.barStyle = UIBarStyleBlack;
    return n;
}

#pragma mark - top bar

- (void)buildTopBar {
    self.topBar = [[UIView alloc] init];
    self.topBar.backgroundColor = [GMTheme bg];
    [self.view addSubview:self.topBar];

    self.homeBtn = [self roundButton:@"home" action:@selector(goHome)];
    [self.topBar addSubview:self.homeBtn];

    self.searchPill = [UIButton buttonWithType:UIButtonTypeCustom];
    self.searchPill.backgroundColor = [GMTheme panel2];
    self.searchPill.layer.cornerRadius = 20;
    self.searchPill.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    [self.searchPill setImage:[GMIcons glyph:@"search" size:18 color:[GMTheme mut]] forState:UIControlStateNormal];
    [self.searchPill setTitle:@"  What do you want to play?" forState:UIControlStateNormal];
    [self.searchPill setTitleColor:[GMTheme mut] forState:UIControlStateNormal];
    self.searchPill.titleLabel.font = [UIFont systemFontOfSize:14];
    self.searchPill.contentEdgeInsets = UIEdgeInsetsMake(0, 14, 0, 14);
    [self.searchPill addTarget:self action:@selector(goSearch) forControlEvents:UIControlEventTouchUpInside];
    [self.topBar addSubview:self.searchPill];

    self.radioBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.radioBtn setImage:[GMIcons glyph:@"radio" size:22 color:[GMTheme mut]] forState:UIControlStateNormal];
    [self.radioBtn addTarget:self action:@selector(goRadio) forControlEvents:UIControlEventTouchUpInside];
    [self.topBar addSubview:self.radioBtn];

    self.profileBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.profileBtn.backgroundColor = [GMTheme panel2];
    self.profileBtn.layer.cornerRadius = 17;
    [self.profileBtn setImage:[GMIcons glyph:@"person" size:18 color:[GMTheme ink]] forState:UIControlStateNormal];
    [self.profileBtn addTarget:self action:@selector(goSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.topBar addSubview:self.profileBtn];
}

- (UIButton *)roundButton:(NSString *)glyph action:(SEL)sel {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.backgroundColor = [GMTheme panel];
    b.layer.cornerRadius = 20;
    [b setImage:[GMIcons glyph:glyph size:22 color:[GMTheme ink]] forState:UIControlStateNormal];
    [b addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (void)buildSidebar {
    self.sidebar = [[UIView alloc] init];
    [GMTheme frost:self.sidebar radius:10];
    [self.view addSubview:self.sidebar];

    self.libHeaderBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.libHeaderBtn.tag = 11;
    self.libHeaderBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    [self.libHeaderBtn setTitle:@"Your Library" forState:UIControlStateNormal];
    [self.libHeaderBtn setTitleColor:[GMTheme mut] forState:UIControlStateNormal];
    [self.libHeaderBtn setTitleColor:[GMTheme ink] forState:UIControlStateSelected];
    self.libHeaderBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    [self.libHeaderBtn addTarget:self action:@selector(goLibrary) forControlEvents:UIControlEventTouchUpInside];
    [self.sidebar addSubview:self.libHeaderBtn];

    self.plTable = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.plTable.backgroundColor = [UIColor clearColor];
    self.plTable.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.plTable.dataSource = self;
    self.plTable.delegate = self;
    self.plTable.rowHeight = 56;
    self.plTable.showsVerticalScrollIndicator = NO;
    [self.sidebar addSubview:self.plTable];
}

- (void)buildPlayer {
    self.player = [[UIControl alloc] init];
    self.player.backgroundColor = [GMTheme bg];
    UIView *hair = [[UIView alloc] init]; hair.tag = 91; hair.backgroundColor = [GMTheme line];
    [self.player addSubview:hair];
    [self.view addSubview:self.player];

    self.chipArt = [[GMArtView alloc] init];
    self.chipArt.layer.cornerRadius = 6;
    [self.player addSubview:self.chipArt];
    self.chipTitle = [self plabel:13 color:[GMTheme ink] weight:UIFontWeightSemibold];
    self.chipArtist = [self plabel:11 color:[GMTheme mut] weight:UIFontWeightRegular];
    [self.player addSubview:self.chipTitle];
    [self.player addSubview:self.chipArtist];

    self.pShuffle = [self ctlIcon:@"shuffle" size:18 color:[GMTheme mut] action:@selector(shuffle)];
    self.pPrev    = [self ctlIcon:@"prev" size:20 color:[GMTheme ink] action:@selector(prev)];
    self.pNext    = [self ctlIcon:@"next" size:20 color:[GMTheme ink] action:@selector(next)];
    self.pRepeat  = [self ctlIcon:@"repeat" size:18 color:[GMTheme mut] action:@selector(repeatCycle)];
    // green round play button
    self.pPlay = [UIButton buttonWithType:UIButtonTypeCustom];
    self.pPlay.backgroundColor = [GMTheme teal];
    self.pPlay.layer.cornerRadius = 17;
    [self.pPlay setImage:[GMIcons glyph:@"play" size:18 color:[UIColor blackColor]] forState:UIControlStateNormal];
    [self.pPlay addTarget:self action:@selector(togglePlay) forControlEvents:UIControlEventTouchUpInside];
    [self.player addSubview:self.pShuffle]; [self.player addSubview:self.pPrev];
    [self.player addSubview:self.pPlay]; [self.player addSubview:self.pNext];
    [self.player addSubview:self.pRepeat];

    self.tElapsed = [self plabel:10 color:[GMTheme mut] weight:UIFontWeightRegular];
    self.tRemain  = [self plabel:10 color:[GMTheme mut] weight:UIFontWeightRegular];
    self.tRemain.textAlignment = NSTextAlignmentRight;
    [self.player addSubview:self.tElapsed]; [self.player addSubview:self.tRemain];
    self.miniTrack = [[UIView alloc] init];
    self.miniTrack.backgroundColor = [UIColor colorWithWhite:1 alpha:0.2];
    self.miniTrack.layer.cornerRadius = 2;
    [self.player addSubview:self.miniTrack];
    self.miniFill = [[UIView alloc] init];
    self.miniFill.backgroundColor = [GMTheme ink];   // Spotify: white, greens on hover
    self.miniFill.layer.cornerRadius = 2;
    [self.miniTrack addSubview:self.miniFill];

    [self.player addTarget:self action:@selector(openNowPlaying) forControlEvents:UIControlEventTouchUpInside];
}

- (UIButton *)ctlIcon:(NSString *)glyph size:(CGFloat)sz color:(UIColor *)c action:(SEL)sel {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setImage:[GMIcons glyph:glyph size:sz color:c] forState:UIControlStateNormal];
    [b addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return b;
}
- (UILabel *)plabel:(CGFloat)sz color:(UIColor *)c weight:(UIFontWeight)w {
    UILabel *l = [[UILabel alloc] init];
    l.font = [UIFont systemFontOfSize:sz weight:w]; l.textColor = c; return l;
}

#pragma mark - layout

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    CGFloat top = [UIApplication sharedApplication].statusBarFrame.size.height; if (top < 1) top = 20;
    CGFloat pad = 8, gap = 8, topH = 56, playerH = 76;

    self.topBar.frame = CGRectMake(0, top, W, topH);
    CGFloat ty = (topH - 40) / 2.0;
    self.homeBtn.frame = CGRectMake(pad + 8, ty, 40, 40);
    self.searchPill.frame = CGRectMake(pad + 56, ty, MIN(360, W * 0.38), 40);
    self.radioBtn.frame = CGRectMake(CGRectGetMaxX(self.searchPill.frame) + 8, ty, 40, 40);
    self.profileBtn.frame = CGRectMake(W - pad - 42, (topH - 34) / 2.0, 34, 34);

    CGFloat bodyTop = top + topH;
    CGFloat bodyBot = H - playerH;
    CGFloat sideW = MIN(300, W * 0.28);
    self.sidebar.frame = CGRectMake(pad, bodyTop, sideW, bodyBot - bodyTop - gap);
    CGFloat mainX = pad + sideW + gap;
    self.mainBox.frame = CGRectMake(mainX, bodyTop, W - pad - mainX, bodyBot - bodyTop - gap);

    self.libHeaderBtn.frame = CGRectMake(14, 10, sideW - 28, 30);
    self.plTable.frame = CGRectMake(6, 46, sideW - 12, self.sidebar.bounds.size.height - 52);

    UINavigationController *n = self.navs[self.page];
    n.view.frame = self.mainBox.bounds;

    // player bar
    self.player.frame = CGRectMake(0, H - playerH, W, playerH);
    [self.player viewWithTag:91].frame = CGRectMake(0, 0, W, 0.5);
    CGFloat midY = playerH / 2.0;
    self.chipArt.frame = CGRectMake(14, midY - 24, 48, 48);
    self.chipTitle.frame = CGRectMake(70, midY - 18, 190, 18);
    self.chipArtist.frame = CGRectMake(70, midY + 1, 190, 16);

    // centre transport cluster
    CGFloat cx = W / 2.0;
    self.pPlay.frame = CGRectMake(cx - 17, 12, 34, 34);
    self.pPrev.frame = CGRectMake(cx - 17 - 44, 14, 30, 30);
    self.pShuffle.frame = CGRectMake(cx - 17 - 44 - 42, 14, 30, 30);
    self.pNext.frame = CGRectMake(cx + 17 + 14, 14, 30, 30);
    self.pRepeat.frame = CGRectMake(cx + 17 + 14 + 42, 14, 30, 30);

    CGFloat barW = MIN(420, W * 0.44);
    CGFloat barX = cx - barW / 2.0, barY = 54;
    self.tElapsed.frame = CGRectMake(barX, barY - 4, 34, 12);
    self.miniTrack.frame = CGRectMake(barX + 38, barY, barW - 76, 4);
    self.tRemain.frame = CGRectMake(barX + barW - 34, barY - 4, 34, 12);
    [self layoutMiniFill];
}

- (void)layoutMiniFill {
    GMPlayer *p = [GMApp shared].player;
    double frac = (p.duration > 0) ? (p.currentTime / p.duration) : 0;
    CGRect t = self.miniTrack.bounds;
    self.miniFill.frame = CGRectMake(0, 0, t.size.width * MAX(0, MIN(1, frac)), t.size.height);
}

#pragma mark - nav

- (void)goHome { [self selectPage:0]; }
- (void)goLibrary { [self selectPage:1]; }
- (void)goRadio { [self selectPage:2]; }
- (void)goSearch { [self selectPage:3]; }
- (void)goSettings { [self selectPage:4]; }

- (void)selectPage:(NSInteger)i {
    if (i < 0 || i >= (NSInteger)self.navs.count) return;
    UINavigationController *old = (self.page < (NSInteger)self.navs.count) ? self.navs[self.page] : nil;
    if (old && old.view.superview == self.mainBox) [old.view removeFromSuperview];
    self.page = i;
    UINavigationController *n = self.navs[i];
    n.view.frame = self.mainBox.bounds;
    n.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.mainBox addSubview:n.view];
    self.libHeaderBtn.selected = (i == 1);
    self.homeBtn.backgroundColor = (i == 0) ? [GMTheme panel2] : [GMTheme panel];
}

#pragma mark - sidebar playlists

- (void)reloadPlaylists {
    self.playlists = [GMApp shared].playlists.playlists;
    [self.plTable reloadData];
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return self.playlists.count; }

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    static NSString *rid = @"pl";
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:rid];
    if (!c) {
        c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:rid];
        c.backgroundColor = [UIColor clearColor];
        c.textLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
        c.textLabel.textColor = [GMTheme ink];
        c.detailTextLabel.font = [UIFont systemFontOfSize:12];
        c.detailTextLabel.textColor = [GMTheme mut];
        UIView *sel = [[UIView alloc] init]; sel.backgroundColor = [GMTheme panel2];
        sel.layer.cornerRadius = 6; c.selectedBackgroundView = sel;
        GMArtView *art = [[GMArtView alloc] initWithFrame:CGRectMake(8, 8, 40, 40)];
        art.tag = 71; art.layer.cornerRadius = 4;
        [c.contentView addSubview:art];
    }
    NSDictionary *pl = self.playlists[ip.row];
    c.textLabel.text = pl[@"name"];
    c.detailTextLabel.text = [NSString stringWithFormat:@"Playlist · %@ songs", pl[@"count"] ?: @"?"];
    GMArtView *art = [c.contentView viewWithTag:71];
    [art loadCoverId:nil];   // playlist dict carries no cover id; note-glyph placeholder
    return c;
}

- (void)tableView:(UITableView *)t willDisplayCell:(UITableViewCell *)c forRowAtIndexPath:(NSIndexPath *)ip {
    GMArtView *art = [c.contentView viewWithTag:71];
    art.frame = CGRectMake(8, 8, 40, 40);
    CGFloat x = 56;
    c.textLabel.frame = CGRectMake(x, 10, c.contentView.bounds.size.width - x - 8, 18);
    c.detailTextLabel.frame = CGRectMake(x, 30, c.contentView.bounds.size.width - x - 8, 16);
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    NSDictionary *pl = self.playlists[ip.row];
    [self selectPage:1];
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

#pragma mark - player

- (void)prev { [[GMApp shared].player previous]; }
- (void)next { [[GMApp shared].player next]; }
- (void)togglePlay { [[GMApp shared].player togglePlayPause]; }
- (void)shuffle { [[GMApp shared].player toggleShuffle]; }
- (void)repeatCycle { [[GMApp shared].player cycleRepeat]; }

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
    [self.pPlay setImage:[GMIcons glyph:(p.isPlaying ? @"pause" : @"play") size:18 color:[UIColor blackColor]]
               forState:UIControlStateNormal];
    self.pShuffle.tintColor = p.shuffled ? [GMTheme teal] : [GMTheme mut];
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
