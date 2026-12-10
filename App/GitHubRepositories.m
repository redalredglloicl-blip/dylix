#import "GitHubRepositories.h"
static NSError *GHError(NSString *message){return [NSError errorWithDomain:@"TweakForge.GitHub" code:1 userInfo:@{NSLocalizedDescriptionKey:message}];}
@interface TFGitHubRedirectPolicy : NSObject <NSURLSessionTaskDelegate>
@end
@implementation TFGitHubRedirectPolicy
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task willPerformHTTPRedirection:(NSHTTPURLResponse *)response newRequest:(NSURLRequest *)request completionHandler:(void (^)(NSURLRequest *))completion{completion(nil);}
@end
@implementation TFGitHubRepositories
- (instancetype)init{return [self initWithOrigin:@"https://github.com"];}
- (instancetype)initWithOrigin:(NSString *)origin{if(![@[@"https://github.com",@"https://gitee.com"] containsObject:origin])return nil;if((self=[super init])){_origin=[origin copy];_serviceName=[origin isEqual:@"https://gitee.com"]?@"Gitee":@"GitHub";NSURLSessionConfiguration *c=NSURLSessionConfiguration.ephemeralSessionConfiguration;c.timeoutIntervalForRequest=30;c.timeoutIntervalForResource=60;c.URLCache=nil;c.HTTPCookieStorage=nil;c.URLCredentialStorage=nil;_session=[NSURLSession sessionWithConfiguration:c delegate:[TFGitHubRedirectPolicy new] delegateQueue:nil];}return self;}
- (BOOL)isGitee{return [self.origin isEqual:@"https://gitee.com"];}
- (void)dealloc{[_session invalidateAndCancel];}
+ (BOOL)validRepositoryName:(NSString *)name{if(![name isKindOfClass:NSString.class]||!name.length||name.length>100||[@[@".",@".."] containsObject:name])return NO;return [name rangeOfCharacterFromSet:[[NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-"] invertedSet]].location==NSNotFound;}
- (void)request:(NSString *)path method:(NSString *)method body:(NSDictionary *)body token:(NSString *)token completion:(void (^)(id,NSError *))completion{
 if(!token.length){completion(nil,GHError(@"No PAT available for this account, please go to the Settings Git &apos; Service Update Order Card."));return;}
 NSString *base=self.isGitee?@"https://gitee.com/api/v5":@"https://api.github.com";
 NSURLComponents *url=[NSURLComponents componentsWithString:[base stringByAppendingString:path]];
 NSMutableDictionary *payload=[body mutableCopy];
 if(self.isGitee){if([method isEqual:@"GET"]){NSMutableArray *query=[url.queryItems mutableCopy]?:[NSMutableArray new];[query addObject:[NSURLQueryItem queryItemWithName:@"access_token" value:token]];url.queryItems=query;}else{if(!payload)payload=[NSMutableDictionary new];payload[@"access_token"]=token;}}
 NSMutableURLRequest *r=[NSMutableURLRequest requestWithURL:url.URL];r.HTTPMethod=method;
 if(!self.isGitee){[r setValue:[@"البيرة" stringByAppendingString:token] forHTTPHeaderField:@"Authorization"];[r setValue:@"2022-11-28" forHTTPHeaderField:@"X-GitHub-Api-Version"];}
 [r setValue:self.isGitee?@"application/json":@"application/vnd.github+json" forHTTPHeaderField:@"Accept"];[r setValue:@"Dylix" forHTTPHeaderField:@"User-Agent"];
 if(payload){r.HTTPBody=[NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];[r setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];}

 [[self.session dataTaskWithRequest:r completionHandler:^(NSData *data,NSURLResponse *response,NSError *error){if(error){completion(nil,GHError([NSString stringWithFormat:@"لم يكتمل الاتصال بشركة %@. يرجى التحقق من الشبكة ومحاولة مرة أخرى. إذا كانت العملية ساعات إضافية، أوّل تجديد قائمة المستودعات لتأكيد النتيجة وتجنب الإنشاء مرة أخرى.",self.serviceName]));return;}NSInteger status=[(NSHTTPURLResponse *)response statusCode];if(status<200||status>=300){NSString *message=status==401?@"GitHub authentication failed: يجوز أن تنتهي مدة خدمة الموظفين أو سحبها، يرجى تحديث حساب الخدمة.":status==403?@"GitHub Denied هذا الإجراء: تحقق من مدى التخزين، الحصول على إذن بالمستودع، حدود ترددات API. PAT Creates a personal repository usually requires Admination write permission؛ يلزم أيضا الحصول على إذن بالكتابة لاحقا.":status==422?@"لم يكتمل إنشاء مستودعات: يجوز شغل الاسم أو عدم الوفاء بمتطلبات GitHub. يرجى تجديد القائمة للتحقق من المستودعات الموجودة أو استخدام أسماء أخرى.":status==404?@"لم يعثر على مورد GitHub أو هذا الحساب ليس له حقوق في الوصول.":status==429?@"حاول مرة أخرى لاحقاً.":@"خدمة GitHub لم تعمل بعد، يرجى محاولة مرة أخرى في وقت لاحق.";if(self.isGitee){message=[message stringByReplacingOccurrencesOfString:@"GitHub" withString:@"Gitee"];if(status==403)message=@"Gitee Denied هذا الإجراء: دخول مخزن الحسابات، نطاقات المشاريع المكشوفة، الحد الأقصى للحساب أو الحد الأقصى للتردد.";}completion(nil,GHError(message));return;}if(data.length>10*1024*1024){completion(nil,GHError(@"بيانات المستودعات (زكس كيز) كبيرة جداً، رجاءً حاول لاحقاً."));return;}id value=[NSJSONSerialization JSONObjectWithData:data options:0 error:nil];if(!value){completion(nil,GHError(@"الشكل الخاطئ للمحتوى الخاص بخدمة المستودعات."));return;}completion(value,nil);}] resume];
}
- (NSDictionary *)repository:(id)value{if(![value isKindOfClass:NSDictionary.class])return nil;
 NSString *name=value[@"full_name"],*url=self.isGitee?value[@"html_url"]:value[@"clone_url"];
 NSURLComponents *c=[url isKindOfClass:NSString.class]?[NSURLComponents componentsWithString:url]:nil;
 NSString *host=self.isGitee?@"gitee.com":@"github.com";
 if(![name isKindOfClass:NSString.class]||!name.length||![c.scheme isEqual:@"https"]||![c.host isEqual:host]||c.user.length||c.password.length||c.query.length||c.fragment.length||c.port||c.path.pathComponents.count!=3||![value[@"private"] isKindOfClass:NSNumber.class])return nil;
 for(NSString *part in c.path.pathComponents)if([@[@".",@".."] containsObject:part]||[part containsString:@"%"]||[part containsString:@"\\"]||[part containsString:@"?"]||[part containsString:@"#"])return nil;
 if(self.isGitee&&![url hasSuffix:@".git"])url=[url stringByAppendingString:@".git"];
 id permissions=value[self.isGitee?@"permission":@"permissions"];
 BOOL push=[permissions isKindOfClass:NSDictionary.class]&&[permissions[@"push"] isKindOfClass:NSNumber.class]&&[permissions[@"push"] boolValue];
 return @{@"name":name,@"url":url,@"private":@([value[@"private"] boolValue]),@"push":@(push)};
}
- (void)page:(NSUInteger)page token:(NSString *)token results:(NSMutableArray *)results completion:(void (^)(NSArray *,NSError *))completion{[self request:[NSString stringWithFormat:@"/user/repos?per_page=100&page=%lu&sort=updated&affiliation=owner,collaborator,organization_member",(unsigned long)page] method:@"GET" body:nil token:token completion:^(id value,NSError *error){if(error){completion(nil,error);return;}if(![value isKindOfClass:NSArray.class]){completion(nil,GHError(@"الشكل الخاطئ للقائمة."));return;}for(id item in value){NSDictionary *repo=[self repository:item];if(repo)[results addObject:repo];}if([value count]==100&&page<20){[self page:page+1 token:token results:results completion:completion];return;}if([value count]==100&&page==20){completion(nil,GHError(@"ويتجاوز هذا المستودع الحد الأقصى الحالي للقائمة (2000)؛ يرجى استخدام العنوان اليدوي للتواصل."));return;}completion(results,nil);}];}
- (void)listWithToken:(NSString *)token completion:(void (^)(NSArray *,NSError *))completion{[self page:1 token:token results:[NSMutableArray new] completion:completion];}
- (void)createPrivate:(NSString *)name token:(NSString *)token completion:(void (^)(NSDictionary *,NSError *))completion{if(![self.class validRepositoryName:name]){completion(nil,GHError(@"الاسم الودي من 1 إلى 100 رسالة، الأرقام، النقاط، ناقصة أو قصيرة."));return;}[self request:@"/user/repos" method:@"POST" body:self.isGitee?@{@"name":name,@"path":name,@"private":@YES,@"auto_init":@NO}:@{@"name":name,@"private":@YES,@"auto_init":@NO} token:token completion:^(id value,NSError *error){if(error){completion(nil,error);return;}NSDictionary *repo=[self repository:value];if(!repo||![repo[@"private"] boolValue]){completion(nil,GHError(@"وحدة المعلومات الخاصة بالمستودع رجوع. يرجى التحقق من نتائج إنشاء الخدمة المناظرة وعدم ربطها بهذا البند."));return;}completion(repo,nil);}];}
@end
