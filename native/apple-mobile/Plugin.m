#import "SurfaceApplePlugin.h"
#import <BackgroundTasks/BackgroundTasks.h>
#import <UserNotifications/UserNotifications.h>

static NSString *identifier;
static NSString *const jobsKey = @"SurfacePendingJobs";
static NSString *const resultsKey = @"SurfaceCompletedJobs";

// One app refresh services every due ID. The OS chooses the actual launch time.
static NSError *schedule(NSDictionary *jobs) {
    BGTaskScheduler *scheduler = BGTaskScheduler.sharedScheduler;
    if (!jobs.count) {
        [scheduler cancelTaskRequestWithIdentifier:identifier];
        return nil;
    }
    NSDate *first = NSDate.distantFuture;
    for (NSDictionary *job in jobs.allValues) first = [first earlierDate:job[@"date"]];
    BGAppRefreshTaskRequest *request = [[BGAppRefreshTaskRequest alloc] initWithIdentifier:identifier];
    request.earliestBeginDate = first;
    NSError *error = nil;
    [scheduler submitTaskRequest:request error:&error];
    return error;
}

void surface_background_start(void) {
    identifier = [NSBundle.mainBundle.bundleIdentifier stringByAppendingString:@".refresh"];
    [BGTaskScheduler.sharedScheduler registerForTaskWithIdentifier:identifier usingQueue:dispatch_get_main_queue()
        launchHandler:^(BGTask *task) {
            NSUserDefaults *store = NSUserDefaults.standardUserDefaults;
            NSMutableDictionary *jobs = [[store dictionaryForKey:jobsKey] mutableCopy] ?: [NSMutableDictionary new];
            NSMutableOrderedSet *results = [NSMutableOrderedSet orderedSetWithArray:[store arrayForKey:resultsKey] ?: @[]];
            for (NSString *key in jobs.allKeys) {
                NSDictionary *job = jobs[key];
                if ([job[@"date"] timeIntervalSinceNow] > 0) continue;
                [results addObject:@(key.integerValue)];
                [jobs removeObjectForKey:key];
                if ([job[@"title"] length]) {
                    UNMutableNotificationContent *content = [UNMutableNotificationContent new];
                    content.title = job[@"title"];
                    content.body = job[@"body"];
                    UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:
                        [identifier stringByAppendingString:key] content:content trigger:nil];
                    [UNUserNotificationCenter.currentNotificationCenter addNotificationRequest:request withCompletionHandler:nil];
                }
            }
            [store setObject:results.array forKey:resultsKey];
            [store setObject:jobs forKey:jobsKey];
            [task setTaskCompletedWithSuccess:schedule(jobs) == nil];
        }];
}

SURFACE_APPLE_PLUGIN(background_tasks, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
    NSUserDefaults *store = NSUserDefaults.standardUserDefaults;
    if ([op isEqualToString:@"drain"]) {
        NSArray *results = [store arrayForKey:resultsKey] ?: @[];
        [store removeObjectForKey:resultsKey];
        done(results, nil); return;
    }
    NSNumber *job = args[@"id"];
    if (![job isKindOfClass:NSNumber.class] || job.integerValue < 1 || job.integerValue > INT32_MAX) {
        done(nil, @"Invalid job ID"); return;
    }
    NSMutableDictionary *jobs = [[store dictionaryForKey:jobsKey] mutableCopy] ?: [NSMutableDictionary new];
    if ([op isEqualToString:@"cancel"]) {
        [jobs removeObjectForKey:job.stringValue];
    } else if ([op isEqualToString:@"schedule"] && [args[@"delaySeconds"] isKindOfClass:NSNumber.class] &&
               [args[@"delaySeconds"] doubleValue] >= 0 && [args[@"title"] isKindOfClass:NSString.class] &&
               [args[@"body"] isKindOfClass:NSString.class]) {
        jobs[job.stringValue] = @{@"date":[NSDate dateWithTimeIntervalSinceNow:[args[@"delaySeconds"] doubleValue]],
                                  @"title":args[@"title"], @"body":args[@"body"]};
    } else { done(nil, @"Invalid job"); return; }
    NSError *error = schedule(jobs);
    if (!error) [store setObject:jobs forKey:jobsKey];
    done(@YES, error.localizedDescription);
})
