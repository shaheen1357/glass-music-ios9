#import "GMIcons.h"

@implementation GMIcons

+ (UIImage *)glyph:(NSString *)name size:(CGFloat)size color:(UIColor *)color {
    return [self glyph:name size:size color:color lineWidth:1.7];
}

+ (UIImage *)glyph:(NSString *)name size:(CGFloat)size color:(UIColor *)color lineWidth:(CGFloat)lw {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(size, size), NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextScaleCTM(ctx, size / 24.0, size / 24.0);   // draw in a 24x24 space
    [color setStroke]; [color setFill];

    UIBezierPath *p = [UIBezierPath bezierPath];
    p.lineWidth = lw; p.lineCapStyle = kCGLineCapRound; p.lineJoinStyle = kCGLineJoinRound;

    if ([name isEqualToString:@"play"]) {                       // hollow triangle
        [p moveToPoint:CGPointMake(8, 5)];
        [p addLineToPoint:CGPointMake(19.5, 12)];
        [p addLineToPoint:CGPointMake(8, 19)];
        [p closePath]; [p stroke];
    } else if ([name isEqualToString:@"pause"]) {               // two bars
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(7.5, 5, 3.2, 14) cornerRadius:1.4] fill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(13.3, 5, 3.2, 14) cornerRadius:1.4] fill];
    } else if ([name isEqualToString:@"prev"] || [name isEqualToString:@"next"]) {
        BOOL fwd = [name isEqualToString:@"next"];
        void (^tri)(CGFloat,CGFloat) = ^(CGFloat ax, CGFloat bx) {
            UIBezierPath *t = [UIBezierPath bezierPath];
            [t moveToPoint:CGPointMake(ax, 6)]; [t addLineToPoint:CGPointMake(bx, 12)];
            [t addLineToPoint:CGPointMake(ax, 18)]; [t closePath]; [t fill];
        };
        if (fwd) { tri(5, 11.5); tri(12.5, 19); } else { tri(19, 12.5); tri(11.5, 5); }
    } else if ([name isEqualToString:@"shuffle"]) {             // two parallel arrows
        [p moveToPoint:CGPointMake(17, 3)]; [p addLineToPoint:CGPointMake(21, 7)]; [p addLineToPoint:CGPointMake(17, 11)];
        [p moveToPoint:CGPointMake(21, 7)]; [p addLineToPoint:CGPointMake(7, 7)];
        [p moveToPoint:CGPointMake(7, 21)]; [p addLineToPoint:CGPointMake(3, 17)]; [p addLineToPoint:CGPointMake(7, 13)];
        [p moveToPoint:CGPointMake(3, 17)]; [p addLineToPoint:CGPointMake(17, 17)];
        [p stroke];
    } else if ([name isEqualToString:@"repeat"] || [name isEqualToString:@"repeatOne"]) {
        UIBezierPath *r = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(4.5, 6.5, 15, 11) cornerRadius:5.5];
        r.lineWidth = lw; [r stroke];
        UIBezierPath *a = [UIBezierPath bezierPath];               // arrowhead top-right
        [a moveToPoint:CGPointMake(15, 3.5)]; [a addLineToPoint:CGPointMake(18.5, 6.6)];
        [a addLineToPoint:CGPointMake(15, 9.5)]; a.lineWidth = lw;
        a.lineCapStyle = kCGLineCapRound; a.lineJoinStyle = kCGLineJoinRound; [a stroke];
        if ([name isEqualToString:@"repeatOne"]) {
            UIBezierPath *one = [UIBezierPath bezierPath];
            [one moveToPoint:CGPointMake(12, 9.5)]; [one addLineToPoint:CGPointMake(12, 14.5)];
            one.lineWidth = lw * 1.3; one.lineCapStyle = kCGLineCapRound; [one stroke];
        }
    } else if ([name isEqualToString:@"heart"] || [name isEqualToString:@"heartFill"]) {
        [p moveToPoint:CGPointMake(12, 20.5)];
        [p addCurveToPoint:CGPointMake(3, 9) controlPoint1:CGPointMake(5.5, 16) controlPoint2:CGPointMake(3, 12.4)];
        [p addCurveToPoint:CGPointMake(12, 7.5) controlPoint1:CGPointMake(3, 6) controlPoint2:CGPointMake(9.5, 5)];
        [p addCurveToPoint:CGPointMake(21, 9) controlPoint1:CGPointMake(14.5, 5) controlPoint2:CGPointMake(21, 6)];
        [p addCurveToPoint:CGPointMake(12, 20.5) controlPoint1:CGPointMake(21, 12.4) controlPoint2:CGPointMake(18.5, 16)];
        [p closePath];
        if ([name isEqualToString:@"heartFill"]) [p fill]; else [p stroke];
    } else if ([name isEqualToString:@"download"]) {
        [p moveToPoint:CGPointMake(12, 4)]; [p addLineToPoint:CGPointMake(12, 15)];
        [p moveToPoint:CGPointMake(8, 11)]; [p addLineToPoint:CGPointMake(12, 15)]; [p addLineToPoint:CGPointMake(16, 11)];
        [p moveToPoint:CGPointMake(5, 19.5)]; [p addLineToPoint:CGPointMake(19, 19.5)];
        [p stroke];
    } else if ([name isEqualToString:@"check"]) {
        [p moveToPoint:CGPointMake(5, 13)]; [p addLineToPoint:CGPointMake(10, 18)]; [p addLineToPoint:CGPointMake(19, 6)];
        [p stroke];
    } else if ([name isEqualToString:@"chevronDown"]) {
        [p moveToPoint:CGPointMake(6, 9)]; [p addLineToPoint:CGPointMake(12, 15)]; [p addLineToPoint:CGPointMake(18, 9)];
        [p stroke];
    } else if ([name isEqualToString:@"queue"]) {
        [p moveToPoint:CGPointMake(4, 7)]; [p addLineToPoint:CGPointMake(15, 7)];
        [p moveToPoint:CGPointMake(4, 12)]; [p addLineToPoint:CGPointMake(15, 12)];
        [p moveToPoint:CGPointMake(4, 17)]; [p addLineToPoint:CGPointMake(11, 17)];
        [p moveToPoint:CGPointMake(18, 9)]; [p addLineToPoint:CGPointMake(18, 18)];
        [p moveToPoint:CGPointMake(15, 15)]; [p addLineToPoint:CGPointMake(18, 18)]; [p addLineToPoint:CGPointMake(21, 15)];
        [p stroke];
    } else if ([name isEqualToString:@"dot"]) {
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(7, 7, 10, 10)] fill];
    } else if ([name isEqualToString:@"home"]) {
        [p moveToPoint:CGPointMake(4, 11)]; [p addLineToPoint:CGPointMake(12, 4)]; [p addLineToPoint:CGPointMake(20, 11)];
        [p moveToPoint:CGPointMake(6, 10)]; [p addLineToPoint:CGPointMake(6, 20)];
        [p addLineToPoint:CGPointMake(18, 20)]; [p addLineToPoint:CGPointMake(18, 10)];
        [p stroke];
    } else if ([name isEqualToString:@"grid"]) {
        CGFloat xs[2] = {4.5, 13}, ys[2] = {4.5, 13}, s = 6.5;
        for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) {
            UIBezierPath *r = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(xs[i], ys[j], s, s) cornerRadius:1.6];
            r.lineWidth = lw; [r stroke];
        }
    } else if ([name isEqualToString:@"radio"]) {
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(10.5, 10.5, 3, 3)] fill];
        CGFloat rads[2] = {5, 8}, sp[2] = {0.9, 0.7};
        for (int i = 0; i < 2; i++) {
            UIBezierPath *l = [UIBezierPath bezierPathWithArcCenter:CGPointMake(12, 12) radius:rads[i]
                startAngle:-sp[i] endAngle:sp[i] clockwise:YES]; l.lineWidth = lw; [l stroke];
            UIBezierPath *r = [UIBezierPath bezierPathWithArcCenter:CGPointMake(12, 12) radius:rads[i]
                startAngle:M_PI - sp[i] endAngle:M_PI + sp[i] clockwise:YES]; r.lineWidth = lw; [r stroke];
        }
    } else if ([name isEqualToString:@"search"]) {
        UIBezierPath *c = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(5, 5, 10, 10)];
        c.lineWidth = lw; [c stroke];
        [p moveToPoint:CGPointMake(14.5, 14.5)]; [p addLineToPoint:CGPointMake(20, 20)]; [p stroke];
    } else if ([name isEqualToString:@"gear"]) {
        UIBezierPath *c = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(8, 8, 8, 8)];
        c.lineWidth = lw; [c stroke];
        for (int i = 0; i < 8; i++) {
            CGFloat a = i * M_PI / 4.0;
            UIBezierPath *t = [UIBezierPath bezierPath];
            [t moveToPoint:CGPointMake(12 + cos(a) * 8, 12 + sin(a) * 8)];
            [t addLineToPoint:CGPointMake(12 + cos(a) * 10.5, 12 + sin(a) * 10.5)];
            t.lineWidth = lw; t.lineCapStyle = kCGLineCapRound; [t stroke];
        }
    } else if ([name isEqualToString:@"clock"]) {
        UIBezierPath *c = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(3.5, 3.5, 17, 17)];
        c.lineWidth = lw; [c stroke];
        [p moveToPoint:CGPointMake(12, 7)]; [p addLineToPoint:CGPointMake(12, 12)];
        [p addLineToPoint:CGPointMake(15.5, 14)]; [p stroke];
    } else if ([name isEqualToString:@"disc"]) {
        UIBezierPath *c = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(3.5, 3.5, 17, 17)];
        c.lineWidth = lw; [c stroke];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(10.5, 10.5, 3, 3)] fill];
    } else if ([name isEqualToString:@"note"]) {
        [p moveToPoint:CGPointMake(9, 18)]; [p addLineToPoint:CGPointMake(9, 6)];
        [p addLineToPoint:CGPointMake(19, 4)]; [p addLineToPoint:CGPointMake(19, 16)]; [p stroke];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(5.5, 16, 3.6, 3.6)] fill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(15.5, 14, 3.6, 3.6)] fill];
    } else if ([name isEqualToString:@"chevronLeft"]) {
        [p moveToPoint:CGPointMake(15, 6)]; [p addLineToPoint:CGPointMake(9, 12)];
        [p addLineToPoint:CGPointMake(15, 18)]; [p stroke];
    } else if ([name isEqualToString:@"ellipsis"]) {
        for (int i = 0; i < 3; i++)
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(4.5 + i * 6.5, 10.5, 3, 3)] fill];
    } else if ([name isEqualToString:@"person"]) {
        UIBezierPath *head = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(8.5, 3.5, 7, 7)];
        head.lineWidth = lw; [head stroke];
        UIBezierPath *body = [UIBezierPath bezierPath];
        [body addArcWithCenter:CGPointMake(12, 20) radius:7 startAngle:M_PI endAngle:0 clockwise:YES];
        body.lineWidth = lw; body.lineCapStyle = kCGLineCapRound; [body stroke];
    }

    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

@end
