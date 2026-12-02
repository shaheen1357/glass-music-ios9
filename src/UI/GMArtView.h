#import <UIKit/UIKit.h>
@class GMTrack;

// A rounded artwork tile that loads a cover from the server asynchronously,
// caches the decoded image, and is safe against cell/tile reuse. Shows a quiet
// note-glyph placeholder on a frosted panel until (or unless) art arrives.
@interface GMArtView : UIImageView
- (void)loadCoverId:(NSString *)coverId;   // a server cover-art id, or nil
- (void)loadTrack:(GMTrack *)track;        // uses the track's cover id
@end
