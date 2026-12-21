#import "GMHomeViewController.h"
#import "GMApp.h"
#import "GMLibraryStore.h"
#import "GMPlaylistStore.h"
#import "GMCache.h"
#import "GMPlayer.h"
#import "GMTrack.h"
#import "GMSubsonicClient.h"
#import "GMTrackListViewController.h"
#import "GMMixBuilder.h"
#import "GMArtView.h"
#import "GMTheme.h"

@implementation GMHomeViewController {
    UIScrollView *_scroll;
    NSArray<NSDictionary *> *_playlists;
    NSArray<GMMix *> *_mixes;
    NSArray<GMTrack *> *_downloaded;
    CGFloat _laidWidth;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Home";
    self.view.backgroundColor = [GMTheme bg];
    _scroll = [[UIScrollView alloc] init];
    _scroll.alwaysBounceVertical = YES;
    _scroll.showsVerticalScrollIndicator = NO;
    [self.view addSubview:_scroll];

    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(reload) name:GMPlaylistsDidChange object:nil];
    [nc addObserver:self selector:@selector(reload) name:GMLibraryDidChange object:nil];
    [nc addObserver:self selector:@selector(reload) name:GMDownloadsChanged object:nil];
    [self reload];
}

- (void)reload {
    GMApp *app = [GMApp shared];
    _playlists = app.playlists.playlists;
    _mixes = [GMMixBuilder mixesFromTracks:app.library.tracks];
    _downloaded = [[GMCache shared] downloadedTracks];
    _laidWidth = 0;                 // force a rebuild
    if (self.isViewLoaded) [self.view setNeedsLayout];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _scroll.frame = self.view.bounds;
    CGFloat W = self.view.bounds.size.width;
    if (W > 0 && W != _laidWidth) { _laidWidth = W; [self rebuild]; }
}

#pragma mark - build

- (void)rebuild {
    for (UIView *v in [_scroll.subviews copy]) [v removeFromSuperview];
    CGFloat W = _scroll.bounds.size.width, pad = 16, gap = 14;
    CGFloat y = 16;

    // greeting
    UILabel *hi = [self sectionLabel:@"Good evening" size:24 at:CGRectMake(pad, y, W - 2 * pad, 30)];
    [_scroll addSubview:hi]; y += 42;

    // quick grid of playlists (2 columns, up to 8)
    NSInteger n = MIN((NSInteger)_playlists.count, 8);
    CGFloat tileW = (W - 2 * pad - gap) / 2.0, tileH = 56;
    for (NSInteger i = 0; i < n; i++) {
        NSInteger col = i % 2, row = i / 2;
        CGRect f = CGRectMake(pad + col * (tileW + gap), y + row * (tileH + gap), tileW, tileH);
        [_scroll addSubview:[self quickTile:_playlists[i] frame:f index:i]];
    }
    if (n > 0) y += ((n + 1) / 2) * (tileH + gap) + 8;

    // Made for You shelf
    if (_mixes.count) {
        [_scroll addSubview:[self sectionLabel:@"Made for You" size:20 at:CGRectMake(pad, y, W - 2 * pad, 26)]];
        y += 34;
        y += [self shelfAt:y kind:1 count:_mixes.count];
        y += 12;
    }

    // Downloaded shelf
    if (_downloaded.count) {
        [_scroll addSubview:[self sectionLabel:@"Downloaded" size:20 at:CGRectMake(pad, y, W - 2 * pad, 26)]];
        y += 34;
        y += [self shelfAt:y kind:2 count:_downloaded.count];
        y += 12;
    }

    _scroll.contentSize = CGSizeMake(W, y + 20);
}

- (UILabel *)sectionLabel:(NSString *)text size:(CGFloat)sz at:(CGRect)f {
    UILabel *l = [[UILabel alloc] initWithFrame:f];
    l.text = text; l.textColor = [GMTheme ink];
    l.font = [UIFont systemFontOfSize:sz weight:UIFontWeightBold];
    return l;
}

- (UIControl *)quickTile:(NSDictionary *)pl frame:(CGRect)f index:(NSInteger)i {
    UIControl *c = [[UIControl alloc] initWithFrame:f];
    c.backgroundColor = [GMTheme panel2];
    c.layer.cornerRadius = 6; c.clipsToBounds = YES;
    c.tag = i;
    [c addTarget:self action:@selector(tapPlaylist:) forControlEvents:UIControlEventTouchUpInside];
    GMArtView *art = [[GMArtView alloc] initWithFrame:CGRectMake(0, 0, f.size.height, f.size.height)];
    art.layer.cornerRadius = 0; [art loadCoverId:nil];
    [c addSubview:art];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(f.size.height + 10, 0, f.size.width - f.size.height - 16, f.size.height)];
    l.text = pl[@"name"]; l.textColor = [GMTheme ink];
    l.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightSemibold]; l.numberOfLines = 2;
    [c addSubview:l];
    return c;
}

// A horizontal shelf of square cards. kind 1 = mixes, 2 = downloaded.
- (CGFloat)shelfAt:(CGFloat)y kind:(NSInteger)kind count:(NSInteger)count {
    CGFloat W = _scroll.bounds.size.width, pad = 16, cardW = 128, gap = 14, cardH = cardW + 42;
    UIScrollView *shelf = [[UIScrollView alloc] initWithFrame:CGRectMake(0, y, W, cardH)];
    shelf.showsHorizontalScrollIndicator = NO;
    for (NSInteger i = 0; i < count; i++) {
        CGRect f = CGRectMake(pad + i * (cardW + gap), 0, cardW, cardH);
        [shelf addSubview:[self card:kind index:i frame:f]];
    }
    shelf.contentSize = CGSizeMake(pad * 2 + count * (cardW + gap), cardH);
    [_scroll addSubview:shelf];
    return cardH;
}

- (UIControl *)card:(NSInteger)kind index:(NSInteger)i frame:(CGRect)f {
    UIControl *c = [[UIControl alloc] initWithFrame:f];
    c.tag = (kind * 10000) + i;
    [c addTarget:self action:@selector(tapCard:) forControlEvents:UIControlEventTouchUpInside];
    GMArtView *art = [[GMArtView alloc] initWithFrame:CGRectMake(0, 0, f.size.width, f.size.width)];
    art.layer.cornerRadius = 6;
    UILabel *t = [[UILabel alloc] initWithFrame:CGRectMake(0, f.size.width + 6, f.size.width, 16)];
    t.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]; t.textColor = [GMTheme ink];
    UILabel *s = [[UILabel alloc] initWithFrame:CGRectMake(0, f.size.width + 23, f.size.width, 15)];
    s.font = [UIFont systemFontOfSize:11]; s.textColor = [GMTheme mut];
    if (kind == 1) {
        GMMix *m = _mixes[i]; t.text = m.title; s.text = m.subtitle; [art loadTrack:m.tracks.firstObject];
    } else {
        GMTrack *tr = _downloaded[i]; t.text = tr.title; s.text = tr.artist; [art loadTrack:tr];
    }
    [c addSubview:art]; [c addSubview:t]; [c addSubview:s];
    return c;
}

#pragma mark - taps

- (void)tapPlaylist:(UIControl *)c {
    if (c.tag >= (NSInteger)_playlists.count) return;
    NSDictionary *pl = _playlists[c.tag];
    NSString *name = pl[@"name"];
    GMSubsonicClient *client = [GMApp shared].client; if (!client) return;
    GMTrackListViewController *vc = [[GMTrackListViewController alloc] initWithTitle:name tracks:@[]];
    [self.navigationController pushViewController:vc animated:YES];
    [[GMApp shared].playlists songsForPlaylist:pl[@"id"] client:client done:^(NSArray *tracks) {
        vc.tracks = tracks;
    }];
}

- (void)tapCard:(UIControl *)c {
    NSInteger kind = c.tag / 10000, i = c.tag % 10000;
    if (kind == 1) {
        if (i >= (NSInteger)_mixes.count) return;
        GMMix *m = _mixes[i];
        [self.navigationController pushViewController:
            [[GMTrackListViewController alloc] initWithTitle:m.title tracks:m.tracks] animated:YES];
    } else {
        if (i >= (NSInteger)_downloaded.count) return;
        [GMApp shared].player.shuffled = NO;
        [[GMApp shared].player playTracks:_downloaded startAt:i];
    }
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

@end
