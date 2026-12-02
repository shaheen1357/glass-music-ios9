#import "GMArtView.h"
#import "GMTrack.h"
#import "GMApp.h"
#import "GMSubsonicClient.h"
#import "GMSubsonicID.h"
#import "GMIcons.h"
#import "GMTheme.h"

static NSCache *GMTileArtCache(void) {
    static NSCache *c; static dispatch_once_t once;
    dispatch_once(&once, ^{ c = [[NSCache alloc] init]; c.countLimit = 240; });
    return c;
}

@implementation GMArtView {
    NSString *_key;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.clipsToBounds = YES;
        self.layer.cornerRadius = 9;
        self.backgroundColor = [GMTheme panel2];
        self.contentMode = UIViewContentModeCenter;
    }
    return self;
}

- (void)loadTrack:(GMTrack *)track {
    NSString *cover = track.coverArtId;
    if (!cover.length && track.trackId.length) cover = [GMSubsonicID serverIDFor:track.trackId];
    [self loadCoverId:cover];
}

- (void)loadCoverId:(NSString *)coverId {
    _key = coverId;
    self.image = [GMIcons glyph:@"note" size:26 color:[GMTheme faint]];
    self.contentMode = UIViewContentModeCenter;
    if (!coverId.length) return;

    UIImage *cached = [GMTileArtCache() objectForKey:coverId];
    if (cached) {
        self.image = cached;
        self.contentMode = UIViewContentModeScaleAspectFill;
        return;
    }
    GMSubsonicClient *client = [GMApp shared].client;
    if (!client) return;
    __weak typeof(self) ws = self;
    [client coverArtForId:coverId size:240 done:^(NSData *data, NSError *error) {
        if (!data) return;
        UIImage *img = [UIImage imageWithData:data];
        if (!img) return;
        [GMTileArtCache() setObject:img forKey:coverId];
        __strong typeof(ws) ss = ws;
        if (ss && [ss->_key isEqualToString:coverId]) {
            ss.image = img;
            ss.contentMode = UIViewContentModeScaleAspectFill;
        }
    }];
}

@end
