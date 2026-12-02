#import <UIKit/UIKit.h>
@class CAGradientLayer;

// The "quiet" navy palette — one dark theme, one sage-teal accent — lifted from
// the Now Playing redesign and the iPad mockup (music-prototype.html) so every
// screen draws the same colours instead of each inventing its own.
@interface GMTheme : NSObject

+ (UIColor *)bg;        // base navy (window)
+ (UIColor *)navyTop;   // shell gradient top
+ (UIColor *)navyBot;   // shell gradient bottom
+ (UIColor *)panel;     // frosted surface (rgba white .055)
+ (UIColor *)panel2;    // raised frosted surface (.085)
+ (UIColor *)line;      // hairline (rgba white .09)
+ (UIColor *)ink;       // primary text
+ (UIColor *)mut;       // secondary text
+ (UIColor *)faint;     // tertiary text
+ (UIColor *)teal;      // the one accent
+ (UIColor *)ctrl;      // light control glyphs
+ (UIColor *)danger;    // destructive

// A rounded frosted panel (fill + inset hairline border) at the given radius.
+ (void)frost:(UIView *)v radius:(CGFloat)r;
+ (void)frost:(UIView *)v radius:(CGFloat)r raised:(BOOL)raised;
// The shell's top-to-bottom navy gradient, inserted at the back of a layer.
+ (CAGradientLayer *)shellGradient;

// Coerce a UIKit table page into the navy look: call styleTable in viewDidLoad,
// styleCell from willDisplayCell:, styleHeader from willDisplayHeaderView:.
+ (void)styleTable:(UITableView *)t;
+ (void)styleCell:(UITableViewCell *)c;
+ (void)styleHeader:(UIView *)v;

@end
