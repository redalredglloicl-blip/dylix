#import "TFAITestDetail.h"
#import "TFAIUIHelpers.h"
#import "../Providers/TFAIProtocol.h"
#import "../Providers/TFAIRegistry.h"
static NSString *TFProbeTitle(NSString *key){return @{@"text":@"الرد على النص",@"stream":@"Fluid Response",@"image":@"فهم الصور",@"tools":@"مكالمة هاتفية",@"thinking":@"تفكير عميق"}[key]?:@"اختبار الكفاءة";}
static NSString *TFProbeState(NSString *state){return @{@"pass":@"هذا مؤكد",@"fail":@"هذا الطلب فشل",@"unknown":@"هذا غير مؤكد",@"running":@"الاختبار",@"pending":@"لم يختبر بعد"}[state]?:@"لم يختبر بعد";}
NSDictionary *TFAIRecordProbeResult(NSMutableDictionary *connection,NSString *capability,NSDictionary *result,NSError *error){
 BOOL pass=!error&&[result[@"status"] isEqual:@"supported"];NSString *detail=error.localizedDescription?:result[@"detail"]?:@"ردت الخدمات، ولكن هذا الرد لم يقدم أدلة كافية على القدرة.";
 NSDictionary *diagnostics=[result[@"diagnostics"] isKindOfClass:NSDictionary.class]?result[@"diagnostics"]:[error.userInfo[@"diagnostics"] isKindOfClass:NSDictionary.class]?error.userInfo[@"diagnostics"]:@{};
 NSString *secret=[TFAIConnections secret:connection[@"id"]?:@""];diagnostics=TFAISanitizeProbeDiagnostics(diagnostics,secret);detail=TFAISanitizeProbeDiagnostics(@{@"reason":detail},secret)[@"reason"]?:@"اكتمل الاختبار";
 NSMutableDictionary *record=[@{@"state":pass?@"pass":error?@"fail":@"unknown",@"detail":detail,@"diagnostics":diagnostics} mutableCopy];
 BOOL sameScope=!connection[@"capabilitiesScope"]||[connection[@"capabilitiesScope"] isEqual:TFAICapabilityScope(connection)];
 NSMutableDictionary *caps=sameScope?[connection[@"capabilities"] mutableCopy]:nil;caps=caps?:[NSMutableDictionary new];if(pass||![caps[capability] isEqual:@"supported"])caps[capability]=pass?@"supported":@"unknown";connection[@"capabilities"]=caps;connection[@"capabilitiesScope"]=TFAICapabilityScope(connection);
 NSMutableDictionary *results=sameScope?[connection[@"testResults"] mutableCopy]:nil;results=results?:[NSMutableDictionary new];results[capability]=record;connection[@"testResults"]=results;connection[@"testedAt"]=@(NSDate.date.timeIntervalSince1970);
 NSError *saveError=nil;if(![TFAIConnections save:connection secret:nil error:&saveError])record[@"saveWarning"]=saveError.localizedDescription?:@"فشل حفظ سجلات الاختبار";
 [NSNotificationCenter.defaultCenter postNotificationName:@"TFAIProbeResultChanged" object:connection[@"id"] userInfo:@{@"capability":capability,@"record":record}];
 return record;
}
static NSString *TFValue(id obj){if([obj isKindOfClass:NSString.class])return obj;if([NSJSONSerialization isValidJSONObject:obj])return [[NSString alloc]initWithData:[NSJSONSerialization dataWithJSONObject:obj options:NSJSONWritingPrettyPrinted error:nil] encoding:NSUTF8StringEncoding];return obj?[obj description]:@"غير مسجل";}
NSString *TFAIProbeReport(NSDictionary *record,NSString *capability){
 NSDictionary *d=[record[@"diagnostics"] isKindOfClass:NSDictionary.class]?record[@"diagnostics"]:@{};NSMutableString *report=[NSMutableString stringWithFormat:@"Dylix · %@\n%@\n%@\n",TFProbeTitle(capability),TFProbeState(record[@"state"]),record[@"detail"]?:@"لا سجلات اختبار بعد"];
 NSArray *fields=@[@[@"timestamp",@"الاختبار"],@[@"duration",@"استهلاك الوقت (الثانيات)"],@[@"protocol",@"الاتفاقات"],@[@"model",@"النموذج"],@[@"endpoint",@"عنوان الطلب"],@[@"httpStatus",@"HTTP Status"],@[@"requestSummary",@"المحتويات"],@[@"expected",@"النتائج المتوقعة"],@[@"reason",@"أسباب التحديد"],@[@"responseText",@"الردود النموذجية"],@[@"responseBody",@"الرد على مصدر الخدمات (الطريقة وعدم الحساسية)"],@[@"reasoningSummary",@"مؤشرات التفكير الفعلية المرسلة"]];
 for(NSArray *f in fields)if(d[f[0]])[report appendFormat:@"\n%@\n%@\n",f[1],TFValue(d[f[0]])];
 if(record[@"saveWarning"])[report appendFormat:@"\n Save Hint: %@\n",record[@"saveWarning"]];
 [report appendString:@"اختبار \n فقط بالعينة الداخلية؛ No items sent، الجلسة أو حجز المستخدمين. الاختبار هو تشخيص اختياري، وليس شرطاً للتكليف.؛ الفشل في الاختبار لا يعطل الأداء الوظيفي. \n"];
 return report;
}
@interface TFAITestDetail : UITableViewController
@property NSMutableDictionary *connection;
@property NSString *capability;
@property NSDictionary *record;
@property NSArray<NSArray<NSDictionary *> *> *sections;
@property TFAITransport *transport;
@property BOOL busy,allowRetest;
@end
@implementation TFAITestDetail
- (void)viewDidLoad{[super viewDidLoad];self.title=TFProbeTitle(self.capability);self.tableView.rowHeight=UITableViewAutomaticDimension;self.tableView.estimatedRowHeight=90;self.navigationItem.rightBarButtonItems=@[AIBar(@"doc.on.doc",@"نتائج الاختبار الكامل",self,@selector(copyReport)),AIBar(@"arrow.clockwise",@"أعد هذا",self,@selector(retest))];self.navigationItem.rightBarButtonItems.lastObject.enabled=self.allowRetest;[NSNotificationCenter.defaultCenter addObserver:self selector:@selector(probeChanged:) name:@"TFAIProbeResultChanged" object:nil];[self rebuild];}
- (void)dealloc{[NSNotificationCenter.defaultCenter removeObserver:self];}
- (void)probeChanged:(NSNotification *)note{if([note.object isEqual:self.connection[@"id"]]&&[note.userInfo[@"capability"] isEqual:self.capability]){self.record=note.userInfo[@"record"];[self rebuild];}}
- (void)rebuild{
 NSDictionary *d=[self.record[@"diagnostics"] isKindOfClass:NSDictionary.class]?self.record[@"diagnostics"]:@{};
 NSMutableArray *summary=[NSMutableArray arrayWithObject:@{@"title":TFProbeState(self.record[@"state"]),@"text":self.record[@"detail"]?:@"لم يختبر بعد. اضغط على الركن الأيمن لمحاولة وضع علامة على هذا."}];
 for(NSArray *f in @[@[@"protocol",@"الاتفاقات"],@[@"model",@"النموذج"],@[@"endpoint",@"عنوان الطلب الفعلي"],@[@"httpStatus",@"HTTP Status"],@[@"timestamp",@"الاختبار"],@[@"duration",@"الوقت المستغرق"]])if(d[f[0]]){NSString *value=TFValue(d[f[0]]);if([f[0] isEqual:@"timestamp"]&&[d[f[0]] isKindOfClass:NSNumber.class]){NSDateFormatter *format=[NSDateFormatter new];format.dateFormat=@"Yyyy/MMM/ddH:mm:s";value=[format stringFromDate:[NSDate dateWithTimeIntervalSince1970:[d[f[0]] doubleValue]]];}if([f[0] isEqual:@"duration"])value=[NSString stringWithFormat:@"%.2f sec",[d[f[0]] doubleValue]];[summary addObject:@{@"title":f[1],@"text":value}];}
 NSMutableArray *request=[NSMutableArray new];if(d[@"testImage"])[request addObject:@{@"title":@"هذه الصورة",@"image":d[@"testImage"]}];[request addObject:@{@"title":@"تلميح الاختبار وإرسال المحتوى",@"text":TFValue(d[@"requestSummary"]?:@"النسخة التاريخية لا تُسجل الإختبار، يرجى إعادة اختبار هذا."),@"mono":@YES}];if(d[@"reasoningSummary"])[request addObject:@{@"title":@"مؤشرات التفكير الفعلية المرسلة",@"text":TFValue(d[@"reasoningSummary"]),@"mono":@YES}];if(d[@"expected"])[request addObject:@{@"title":@"النتائج المتوقعة",@"text":TFValue(d[@"expected"])}];
 NSMutableArray *response=[NSMutableArray new];for(NSArray *f in @[@[@"reason",@"أسباب التحديد"],@[@"responseText",@"الردود النموذجية"],@[@"responseBody",@"الخدمة"]])if(d[f[0]])[response addObject:@{@"title":f[1],@"text":TFValue(d[f[0]]),@"mono":@(![f[0] isEqual:@"reason"])}];if(!response.count)[response addObject:@{@"title":@"لا رد مفصل.",@"text":@"الصيغة التاريخية لا توفر سوى الاستنتاجات. إعادة النظر في الطلب، HTTP status and model physical answer."}];
 self.sections=@[summary,request,response];[self.tableView reloadData];
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)t{return self.sections.count;}
- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s{return self.sections[s].count;}
- (NSString *)tableView:(UITableView *)t titleForHeaderInSection:(NSInteger)s{return @[@"نتائج الاختبار",@"عينات الاختبار الداخلي",@"الاستجابة والتصميم"][s];}
- (NSString *)tableView:(UITableView *)t titleForFooterInSection:(NSInteger)s{return s==2?@"ولا تعكس النتيجة سوى هذا الطلب.. مسار الخدمات، الصورة، ويؤثر كل من التلميحات والناتج الفعلي للنموذج على النتيجة.. النصوص الطويلة المختارة عُلم، ويمكنك نسخ النتيجة كاملة مع الركن الأيمن الأعلى.":nil;}
- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)i{
 NSDictionary *row=self.sections[i.section][i.row];UITableViewCell *c=[[UITableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];c.selectionStyle=UITableViewCellSelectionStyleNone;
 UIStackView *stack=[UIStackView new];stack.axis=UILayoutConstraintAxisVertical;stack.spacing=8;stack.translatesAutoresizingMaskIntoConstraints=NO;[c.contentView addSubview:stack];UILabel *title=[UILabel new];title.text=row[@"title"];title.font=[UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];title.textColor=UIColor.secondaryLabelColor;title.numberOfLines=0;[stack addArrangedSubview:title];
 if(row[@"image"]){NSString *encoded=[row[@"image"] isKindOfClass:NSString.class]?row[@"image"]:nil;if([encoded hasPrefix:@"data:"])encoded=[encoded componentsSeparatedByString:@","].lastObject;NSData *data=[[NSData alloc]initWithBase64EncodedString:encoded?:@"" options:0];UIImageView *image=[[UIImageView alloc]initWithImage:[UIImage imageWithData:data]];image.contentMode=UIViewContentModeScaleAspectFit;[image.heightAnchor constraintEqualToConstant:170].active=YES;image.accessibilityLabel=@"إرسال صور الاختبار الداخلي إلى النموذج";[stack addArrangedSubview:image];}
 else {UITextView *text=[UITextView new];text.editable=NO;text.scrollEnabled=NO;text.backgroundColor=UIColor.clearColor;text.textContainerInset=UIEdgeInsetsZero;text.textContainer.lineFragmentPadding=0;text.text=row[@"text"];text.font=[row[@"mono"] boolValue]?[UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular]:[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];text.textColor=UIColor.labelColor;[stack addArrangedSubview:text];}
 [NSLayoutConstraint activateConstraints:@[[stack.topAnchor constraintEqualToAnchor:c.contentView.topAnchor constant:12],[stack.bottomAnchor constraintEqualToAnchor:c.contentView.bottomAnchor constant:-12],[stack.leadingAnchor constraintEqualToAnchor:c.contentView.leadingAnchor constant:16],[stack.trailingAnchor constraintEqualToAnchor:c.contentView.trailingAnchor constant:-16]]];return c;
}
- (void)copyReport{UIPasteboard.generalPasteboard.string=TFAIProbeReport(self.record,self.capability);UIBarButtonItem *copy=self.navigationItem.rightBarButtonItems.firstObject;copy.image=[UIImage systemImageNamed:@"checkmark"];dispatch_after(dispatch_time(DISPATCH_TIME_NOW,1.5*NSEC_PER_SEC),dispatch_get_main_queue(),^{copy.image=[UIImage systemImageNamed:@"doc.on.doc"];});}
- (void)retest{if(self.busy||!self.allowRetest)return;if(![self.connection[@"model"] length]){AIAlert(self,@"يرجى الاختيار Model",@"اختيار النموذج قبل اختبار هذا.");return;}self.busy=YES;self.navigationItem.rightBarButtonItems.lastObject.enabled=NO;self.record=@{@"state":@"running",@"detail":@"إرسال عينة اختبار داخلية..."};[self rebuild];self.transport=[TFAITransport new];__weak typeof(self) weak=self;[self.transport probe:[self.connection copy] capability:self.capability completion:^(NSDictionary *result,NSError *error){TFAITestDetail *s=weak;if(!s)return;s.busy=NO;s.navigationItem.rightBarButtonItems.lastObject.enabled=YES;s.record=TFAIRecordProbeResult(s.connection,s.capability,result,error);[s rebuild];}];}
- (void)viewDidDisappear:(BOOL)animated{[super viewDidDisappear:animated];if(self.isMovingFromParentViewController){[self.transport cancel];}}
@end
UIViewController *TFAITestDetailController(NSMutableDictionary *connection,NSString *capability,NSDictionary *record,BOOL allowRetest){TFAITestDetail *v=[[TFAITestDetail alloc]initWithStyle:UITableViewStyleInsetGrouped];v.connection=connection;v.capability=capability;v.record=record?:@{};v.allowRetest=allowRetest;return v;}
