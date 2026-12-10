#import "GitPATGuide.h"
#import "HelpArticle.h"
UIViewController *TMCGitPATGuideController(void){
 NSString *path=[NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:@"GitHelp/PATGuide.json"];
 NSData *data=[NSData dataWithContentsOfFile:path];NSDictionary *guide=data?[NSJSONSerialization JSONObjectWithData:data options:0 error:nil]:nil;
 NSArray *chapters=[guide[@"sections"] isKindOfClass:NSArray.class]?guide[@"sections"]:@[@{@"title":@"التعليم يفشل",@"text":@"يرجى إعادة تركيب حزمة التركيب الكاملة أو النظر في الوثيقة الرسمية PAT GitHub/ Gitee/ GitLab."}];
 return TMCHelpArticle(@"كيفية الحصول على أفضل التقنيات",@"اتصل بمستودعك. الإذن بالاختيار حسب الخطوة، اختلقوا، ثم العودة إلى Dylix لإضافة رقم الحساب.",@"key.horizontal",chapters);
}
