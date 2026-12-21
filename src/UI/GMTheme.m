#import "GMTheme.h"
#import <QuartzCore/QuartzCore.h>

@implementation GMTheme

// Spotify desktop palette: near-black base, solid dark cards, white text, one green.
+ (UIColor *)bg      { return [UIColor colorWithRed:0.071 green:0.071 blue:0.071 alpha:1]; }  // #121212
+ (UIColor *)navyTop { return [UIColor colorWithRed:0.106 green:0.106 blue:0.106 alpha:1]; }  // #1b1b1b (barely a gradient)
+ (UIColor *)navyBot { return [UIColor colorWithRed:0.071 green:0.071 blue:0.071 alpha:1]; }  // #121212
+ (UIColor *)panel   { return [UIColor colorWithRed:0.094 green:0.094 blue:0.094 alpha:1]; }  // #181818 card (solid)
+ (UIColor *)panel2  { return [UIColor colorWithRed:0.141 green:0.141 blue:0.141 alpha:1]; }  // #242424 elevated/hover
+ (UIColor *)line    { return [UIColor colorWithWhite:1 alpha:0.08]; }
+ (UIColor *)ink     { return [UIColor whiteColor]; }                                          // #ffffff
+ (UIColor *)mut     { return [UIColor colorWithRed:0.702 green:0.702 blue:0.702 alpha:1]; }  // #b3b3b3
+ (UIColor *)faint   { return [UIColor colorWithRed:0.447 green:0.447 blue:0.447 alpha:1]; }  // #727272
+ (UIColor *)teal    { return [UIColor colorWithRed:0.114 green:0.725 blue:0.329 alpha:1]; }  // #1DB954 Spotify green (the accent)
+ (UIColor *)ctrl    { return [UIColor whiteColor]; }
+ (UIColor *)danger  { return [UIColor colorWithRed:0.898 green:0.286 blue:0.286 alpha:1]; }  // #e54949

+ (void)frost:(UIView *)v radius:(CGFloat)r { [self frost:v radius:r raised:NO]; }

+ (void)frost:(UIView *)v radius:(CGFloat)r raised:(BOOL)raised {
    v.backgroundColor = raised ? [self panel2] : [self panel];
    v.layer.cornerRadius = r;
    v.layer.borderWidth = 0.5;
    v.layer.borderColor = [self line].CGColor;
}

+ (CAGradientLayer *)shellGradient {
    CAGradientLayer *g = [CAGradientLayer layer];
    g.colors = @[(id)[self navyTop].CGColor, (id)[self navyBot].CGColor];
    g.startPoint = CGPointMake(0.1, 0);
    g.endPoint = CGPointMake(0.9, 1);
    return g;
}

+ (void)styleTable:(UITableView *)t {
    t.backgroundColor = [UIColor clearColor];
    t.separatorColor = [self line];
    t.indicatorStyle = UIScrollViewIndicatorStyleWhite;
    t.tintColor = [self teal];
}

+ (void)styleCell:(UITableViewCell *)c {
    c.backgroundColor = [UIColor clearColor];
    c.textLabel.textColor = [self ink];
    c.detailTextLabel.textColor = [self mut];
    if (c.selectedBackgroundView.tag != 777) {
        UIView *s = [[UIView alloc] init]; s.tag = 777; s.backgroundColor = [self panel2];
        c.selectedBackgroundView = s;
    }
}

+ (void)styleHeader:(UIView *)v {
    if ([v isKindOfClass:[UITableViewHeaderFooterView class]])
        ((UITableViewHeaderFooterView *)v).textLabel.textColor = [self mut];
}

@end
