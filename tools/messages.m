// Holds messages.txt against the real classes: does each one exist, know the message, and take and
// return what clottr thinks? Sends nothing but `alloc`. This runs while linking and isn't part of clottr.
#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <objc/runtime.h>

// One letter for how a value travels: w 8-byte word, d, f, B, i, s, R rectangle, P point or size, v nothing.
static char kind(const char *t) {
    while (strchr("rnNoORVA", *t) && *t) t++;
    if (!strncmp(t, "{CGRect", 7)) return 'R';
    if (!strncmp(t, "{CGPoint", 8) || !strncmp(t, "{CGSize", 7)) return 'P';
    switch (*t) {
        case 'q': case 'Q': case 'l': case 'L': case '@': case '#': case ':': case '^': case '*': return 'w';
        case 'B': case 'c': case 'C': return 'B';
        case 'i': case 'I': return 'i';
        case 's': case 'S': return 's';
        default: return *t;
    }
}

int main(int argc, char **argv) {
    @autoreleasepool {
        int bad = 0, all = 0;
        NSString *text = [NSString stringWithContentsOfFile:@(argv[1]) encoding:NSUTF8StringEncoding error:nil];
        for (NSString *line in [text componentsSeparatedByString:@"\n"]) {
            NSArray<NSString *> *p = [line componentsSeparatedByString:@" "];
            if (p.count != 4) continue;
            all++;
            Class cls = objc_getClass(p[1].UTF8String);
            SEL sel = sel_registerName(p[2].UTF8String);
            Method m = !cls ? NULL : [p[0] isEqual:@"+"] ? class_getClassMethod(cls, sel) : class_getInstanceMethod(cls, sel);
            // Some classes, like NSString and NSTask, hand out an object of another class that does the work.
            if (cls && !m && [p[0] isEqual:@"-"]) {
                id one = ((id (*)(id, SEL))objc_msgSend)((id)cls, @selector(alloc));
                m = class_getInstanceMethod(object_getClass(one), sel);
            }
            if (!m) { bad++; printf("FAIL  %s%s has no %s\n", p[0].UTF8String, p[1].UTF8String, cls ? p[2].UTF8String : "class here"); continue; }
            NSMutableString *real = [NSMutableString string];
            char *back = method_copyReturnType(m);
            [real appendFormat:@"%c", kind(back)]; free(back);
            for (unsigned i = 2; i < method_getNumberOfArguments(m); i++) {
                char *a = method_copyArgumentType(m, i);
                [real appendFormat:@"%c", kind(a)]; free(a);
            }
            // A result nobody reads may be declared as nothing.
            BOOL same = [real isEqual:p[3]] || ([p[3] hasPrefix:@"v"] && [[real substringFromIndex:1] isEqual:[p[3] substringFromIndex:1]]);
            if (!same) { bad++; printf("FAIL  %s%s %s is %s, clottr has %s\n", p[0].UTF8String, p[1].UTF8String, p[2].UTF8String, real.UTF8String, p[3].UTF8String); }
        }
        printf("%d messages held against the real classes, %d wrong\n", all, bad);
        return bad || !all;
    }
}
