#import "GMTrackListViewController.h"
#import "GMApp.h"
#import "GMPlayer.h"
#import "GMTrack.h"
#import "GMTrackCell.h"
#import "GMCache.h"
#import "GMPlaylistStore.h"
#import "GMSubsonicID.h"
#import "GMSubsonicClient.h"
#import "GMTheme.h"
#import "GMArtView.h"
#import "GMIcons.h"

@implementation GMTrackListViewController {
    GMArtView *_headerArt;
    UILabel *_headerMeta;
}

- (instancetype)initWithTitle:(NSString *)title tracks:(NSArray<GMTrack *> *)tracks {
    if ((self = [super initWithStyle:UITableViewStylePlain])) {
        self.title = title; _tracks = tracks ?: @[];
    }
    return self;
}

- (void)setTracks:(NSArray<GMTrack *> *)tracks {
    _tracks = tracks ?: @[];
    if (self.isViewLoaded) {
        [_headerArt loadTrack:_tracks.firstObject];
        _headerMeta.text = [self metaText];
        [self.tableView reloadData];
    }
}

- (NSString *)metaText {
    return [NSString stringWithFormat:@"%lu songs", (unsigned long)_tracks.count];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.tableView registerClass:[GMTrackCell class] forCellReuseIdentifier:@"t"];
    self.tableView.rowHeight = 56;
    [GMTheme styleTable:self.tableView];
    self.view.tintColor = [GMTheme teal];
    self.tableView.tableHeaderView = [self buildHeader];
}

// Spotify playlist header: big cover, overline, big title, meta, green play + shuffle.
- (UIView *)buildHeader {
    CGFloat W = self.view.bounds.size.width;
    UIView *h = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 236)];
    h.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    _headerArt = [[GMArtView alloc] initWithFrame:CGRectMake(16, 16, 130, 130)];
    _headerArt.layer.cornerRadius = 6;
    [_headerArt loadTrack:_tracks.firstObject];
    [h addSubview:_headerArt];

    UILabel *over = [[UILabel alloc] initWithFrame:CGRectMake(160, 22, W - 176, 14)];
    over.text = @"PLAYLIST"; over.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
    over.textColor = [GMTheme mut]; over.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [h addSubview:over];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(160, 38, W - 176, 70)];
    title.text = self.title; title.numberOfLines = 2;
    title.font = [UIFont systemFontOfSize:30 weight:UIFontWeightHeavy];
    title.textColor = [GMTheme ink]; title.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [h addSubview:title];

    _headerMeta = [[UILabel alloc] initWithFrame:CGRectMake(160, 112, W - 176, 16)];
    _headerMeta.text = [self metaText]; _headerMeta.font = [UIFont systemFontOfSize:13];
    _headerMeta.textColor = [GMTheme mut]; _headerMeta.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [h addSubview:_headerMeta];

    UIButton *play = [UIButton buttonWithType:UIButtonTypeCustom];
    play.frame = CGRectMake(16, 164, 56, 56);
    play.backgroundColor = [GMTheme teal];
    play.layer.cornerRadius = 28;
    [play setImage:[GMIcons glyph:@"play" size:22 color:[UIColor blackColor]] forState:UIControlStateNormal];
    [play addTarget:self action:@selector(playAll) forControlEvents:UIControlEventTouchUpInside];
    [h addSubview:play];

    UIButton *shuf = [UIButton buttonWithType:UIButtonTypeCustom];
    shuf.frame = CGRectMake(86, 178, 30, 30);
    [shuf setImage:[GMIcons glyph:@"shuffle" size:22 color:[GMTheme mut]] forState:UIControlStateNormal];
    [shuf addTarget:self action:@selector(shuffleAll) forControlEvents:UIControlEventTouchUpInside];
    [h addSubview:shuf];

    return h;
}

- (void)playAll {
    if (_tracks.count) { [GMApp shared].player.shuffled = NO; [[GMApp shared].player playTracks:_tracks startAt:0]; }
}
- (void)shuffleAll {
    if (_tracks.count) { [GMApp shared].player.shuffled = YES;
        [[GMApp shared].player playTracks:_tracks startAt:arc4random_uniform((uint32_t)_tracks.count)]; }
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { return _tracks.count; }
- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)ip {
    GMTrackCell *c = [t dequeueReusableCellWithIdentifier:@"t" forIndexPath:ip];
    [c configureWithTrack:_tracks[ip.row]]; return c;
}
- (void)tableView:(UITableView *)t willDisplayCell:(UITableViewCell *)c forRowAtIndexPath:(NSIndexPath *)ip {
    [GMTheme styleCell:c];
}
- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [t deselectRowAtIndexPath:ip animated:YES];
    [GMApp shared].player.shuffled = NO;
    [[GMApp shared].player playTracks:_tracks startAt:ip.row];
}

- (BOOL)tableView:(UITableView *)t canEditRowAtIndexPath:(NSIndexPath *)ip { return YES; }

- (NSArray<UITableViewRowAction *> *)tableView:(UITableView *)t editActionsForRowAtIndexPath:(NSIndexPath *)ip {
    GMTrack *track = _tracks[ip.row];
    BOOL dl = [[GMCache shared] isDownloaded:track];
    UITableViewRowAction *save = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleNormal
        title:(dl ? @"Remove" : @"Save") handler:^(UITableViewRowAction *a, NSIndexPath *p) {
        if (dl) [[GMCache shared] removeDownload:track];
        else [[GMCache shared] downloadTrack:track client:[GMApp shared].client];
        [t setEditing:NO animated:YES];
    }];
    BOOL liked = [[GMApp shared].playlists isLiked:track];
    UITableViewRowAction *like = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleNormal
        title:(liked ? @"Unlike" : @"Like") handler:^(UITableViewRowAction *a, NSIndexPath *p) {
        [[GMApp shared].playlists setLiked:!liked forTrack:track];
        if (track.isRemote && [GMApp shared].client)
            [[GMApp shared].client star:[GMSubsonicID serverIDFor:track.trackId] starred:!liked];
        [t setEditing:NO animated:YES];
    }];
    like.backgroundColor = [GMTheme teal];
    return @[save, like];
}

@end
