#import "GMTheme.h"
#import <QuartzCore/QuartzCore.h>

@implementation GMTheme

+ (UIColor *)bg      { return [UIColor colorWithRed:0.047 green:0.063 blue:0.094 alpha:1]; }  // #0c1018
+ (UIColor *)navyTop { return [UIColor colorWithRed:0.169 green:0.216 blue:0.333 alpha:1]; }  // #2b3755
+ (UIColor *)navyBot { return [UIColor colorWithRed:0.102 green:0.141 blue:0.224 alpha:1]; }  // #1a2439
+ (UIColor *)panel   { return [UIColor colorWithWhite:1 alpha:0.055]; }
+ (UIColor *)panel2  { return [UIColor colorWithWhite:1 alpha:0.085]; }
+ (UIColor *)line    { return [UIColor colorWithWhite:1 alpha:0.09]; }
+ (UIColor *)ink     { return [UIColor colorWithRed:0.933 green:0.945 blue:0.965 alpha:1]; }  // #eef1f6
+ (UIColor *)mut     { return [UIColor colorWithRed:0.604 green:0.639 blue:0.714 alpha:1]; }  // #9aa3b6
+ (UIColor *)faint   { return [UIColor colorWithRed:0.443 green:0.478 blue:0.565 alpha:1]; }  // #717a90
+ (UIColor *)teal    { return [UIColor colorWithRed:0.525 green:0.690 blue:0.631 alpha:1]; }  // #86b0a1
+ (UIColor *)ctrl    { return [UIColor colorWithRed:0.77 green:0.78 blue:0.83 alpha:1]; }
+ (UIColor *)danger  { return [UIColor colorWithRed:0.851 green:0.541 blue:0.541 alpha:1]; }  // #d98a8a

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
