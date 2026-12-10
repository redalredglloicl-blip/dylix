#import "TFAIModelConfiguration.h"
#import "TFAIUIHelpers.h"
#import "TFAITestDetail.h"
#import "../Providers/TFAIProtocol.h"
#import "../Providers/TFAIRegistry.h"
static NSDictionary *WireNames(void){return @{@"reasoning_effort":@"OpenAI · reasoning_effort",@"reasoning":@"Responses / OpenRouter · reasoning.effort",@"thinking":@"DeepSeek / GLM · thinking.type",@"enable_thinking":@"Silicon flow / Qwen enable thinking",@"thinking_budget":@"(كوين) الميزانية العادية",@"chat_template_kwargs":@"vLLM · chat_template_kwargs",@"anthropic_budget":@"ميزانية التفكير",@"anthropic_adaptive":@"Claude · adaptive + effort",@"gemini_budget":@"Gemini · thinkingBudget",@"gemini_level":@"Gemini · thinkingLevel",@"disabled":@"لا ترسل معلومات"};}
@interface TFAIModelConfiguration : UITableViewController
@property NSMutableDictionary *connection;
@property(copy) void(^changed)(NSDictionary *);
@property TFAITransport *transport;
@property BOOL testing;
@end
@implementation TFAIModelConfiguration
- (void)viewDidLoad{[super viewDidLoad];self.title=@"قدرات النمذجة وتطابق التفكير";self.tableView.rowHeight=UITableViewAutomaticDimension;self.tableView.estimatedRowHeight=60;self.navigationItem.rightBarButtonItem=AIBar(@"xmark",@"تم",self,@selector(close));}
- (void)close{[self dismissViewControllerAnimated:YES completion:nil];}
- (NSArray *)levelIDs{return TFAIThinkingLevelsForWire(self.override[@"wire"]?:TFAIThinkingConfiguration(self.connection)[@"wire"]);}
- (NSDictionary *)override{return self.connection[@"thinkingOverrides"][TFAIThinkingScope(self.connection)]?:@{};}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)t{return 4;}
- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s{return s==0?2:s==1?(self.override.count&&![self.override[@"wire"] isEqual:@"disabled"]?1+self.levelIDs.count:1):s==2?5:2;}
- (NSString *)tableView:(UITableView *)t titleForHeaderInSection:(NSInteger)s{return @[@"الصور والأدوات",@"واجهة فكرية",@"تحديد المصادر",@"التقييم والتجديد"][s];}
- (NSString *)tableView:(UITableView *)t titleForFooterInSection:(NSInteger)s{
 if(s==0)return @"لا يجب أن يتم فحصه أولاً. نقرة لتغيير الاعتراف التلقائي/التمكين اليدوي/غير قابل للنشر؛ القدرة غير المعروفة تسمح بمحاولة مباشرة. ولا يسمح تشغيلها يدويا إلا بتجربة القدرة، ولا يعني أن الخدمة مدعومة فعلا، ولا يمنح الإذن لهذه الأداة..";
 if(s==1)return @"النظير الآلي، الاتفاقات، بيان الخدمات ونموذج التكيف المجتمعي. التحديد اليدوي عند تغيير الأسماء المستعارة أو المعايير الخاصة؛ الفشل لا يرسل معلومات إضافية. الواجهة المُختارة تسمح لك بتدغدغ المكان الذي تدعمه فعلاً وتُشكله فقط من أجل هذا الإتصال، النقاط والنماذج.";
 if(s==2)return @"بيانات الخدمة، تقديم توصيات مجتمعية نموذجية والتحقق من الاستجابة الفعلية. دعم التفكير لا يعني دعم قوة التنظيم؛ الوصلات البينية المُتبدلة فقط توفر التبديل.";
 return @"والاختبارات هي تشخيص اختياري لا يؤثر على الأداء الوظيفي.؛ إرسال العناوين الداخلية فقط، التي قد تولد استخداماً صغيراً من طراز API. البارامترات المقبولة دون موجز للتأملات أو إظهار عدم التحقق وعدم الدعم عند استخدامها.";
}
- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)i{
 if(i.section==0){NSString *key=@[@"image",@"tools"][i.row],*mode=self.connection[@"capabilityOverrides"][TFAICapabilityScope(self.connection)][key];NSDictionary *resolved=TFAIResolvedCapability(self.connection,key);NSString *state=@{@"supported":@"الدعم",@"unsupported":@"تعطيل",@"unknown":@"غير معلن، حاول"}[resolved[@"state"]];return AICell(i.row?@"مكالمة هاتفية":@"فهم الصور",[NSString stringWithFormat:@"%@ · %@\n%@",mode?([mode isEqual:@"supported"]?@"مكنت يدويا":@"المعاقون يدويا"):@"الاعتراف الآلي",state,resolved[@"source"]],i.row?@"wrench.and.screwdriver":@"photo");}
 if(i.section==1){if(!i.row){NSString *wire=TFAIThinkingConfiguration(self.connection)[@"wire"];return AICell(@"التفكير بين الوجوه",[NSString stringWithFormat:@"%@ · %@",self.override.count?@"الدليل":@"الآلية",WireNames()[wire]?:wire],@"slider.horizontal.3");}NSString *level=self.levelIDs[i.row-1];UITableViewCell *cell=AICell(level,@{@"none":@"قريب جداً، فقط للوصلات البينية الداعمة للقيم المغلقة",@"enabled":@"فقط ابدأ بالتفكير لا إلتزام"}[level],@"brain");cell.accessoryType=[self.override[@"levels"] containsObject:level]?UITableViewCellAccessoryCheckmark:UITableViewCellAccessoryNone;return cell;}
 if(i.section==2){NSString *key=@[@"text",@"stream",@"image",@"tools",@"thinking"][i.row];NSDictionary *resolved=TFAIResolvedCapability(self.connection,key);NSString *title=@[@"الرد على النص",@"Fluid Response",@"فهم الصور",@"مكالمة هاتفية",@"تفكير عميق"][i.row];NSString *detail=[NSString stringWithFormat:@"%@ · %@",@{@"supported":@"الدعم",@"unsupported":@"غير مدعمة/صعبة",@"unknown":@"غير معلن، حاول"}[resolved[@"state"]],resolved[@"source"]];if([key isEqual:@"thinking"])detail=[detail stringByAppendingFormat:@"\n%@",TFAIThinkingConfiguration(self.connection)[@"source"]];return AICell(title,detail,@"info.circle");}
 return AICell(i.row?@"أعد هذا النموذج تلقائياً":self.testing?@"اختبار بارامترات الانعكاس":@"معيار التفكير الحالي",i.row?@"نظف هذا، تنظيم النماذج":@"لا ترسل ملفات المشاريع ومحتويات الدورة",i.row?@"arrow.counterclockwise":@"checkmark.shield");
}
- (void)persist{
 NSMutableDictionary *saved=nil;for(NSDictionary *c in TFAIConnections.all)if([c[@"id"] isEqual:self.connection[@"id"]])saved=[c mutableCopy];
 if(!saved)saved=[self.connection mutableCopy];for(NSString *key in @[@"thinkingOverrides",@"capabilityOverrides"])saved[key]=self.connection[key]?:@{};
 NSError *error=nil;if(![TFAIConnections save:saved secret:nil error:&error]){AIAlert(self,@"الإتحاد غير المثقف",error.localizedDescription);return;}
 if(self.changed)self.changed(self.connection);[self.tableView reloadData];
}
- (void)chooseWire:(NSIndexPath *)index{
 UIAlertController *sheet=[UIAlertController alertControllerWithTitle:@"الفكر المشترك" message:@"يُختار وفقاً للبارامترات التي قبلتها فعلاً الخدمة الحالية ويظل تلقائياً عند عدم اليقين." preferredStyle:UIAlertControllerStyleActionSheet];
 for(NSString *wire in [@[@"automatic"] arrayByAddingObjectsFromArray:TFAIThinkingWires(self.connection[@"protocol"]?:@"chat")]){
  [sheet addAction:[UIAlertAction actionWithTitle:WireNames()[wire]?:@"الاعتراف الآلي" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action){NSMutableDictionary *map=[self.connection[@"thinkingOverrides"] mutableCopy]?:[NSMutableDictionary new];NSString *scope=TFAIThinkingScope(self.connection);if([wire isEqual:@"automatic"])[map removeObjectForKey:scope];else{NSArray *levels=[wire isEqual:@"disabled"]?@[]:[@[@"enable_thinking",@"chat_template_kwargs",@"thinking"] containsObject:wire]?@[@"enabled"]:@[@"low",@"medium",@"high"];map[scope]=@{@"wire":wire,@"levels":levels};}self.connection[@"thinkingOverrides"]=map;[self persist];}]];
 }
 [sheet addAction:[UIAlertAction actionWithTitle:@"إلغاء" style:UIAlertActionStyleCancel handler:nil]];sheet.popoverPresentationController.sourceView=[self.tableView cellForRowAtIndexPath:index];sheet.popoverPresentationController.sourceRect=sheet.popoverPresentationController.sourceView.bounds;[self presentViewController:sheet animated:YES completion:nil];
}
- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)i{
 [t deselectRowAtIndexPath:i animated:YES];if(self.testing)return;
 if(i.section==0){NSString *scope=TFAICapabilityScope(self.connection),*key=@[@"image",@"tools"][i.row];NSMutableDictionary *map=[self.connection[@"capabilityOverrides"] mutableCopy]?:[NSMutableDictionary new],*row=[map[scope] mutableCopy]?:[NSMutableDictionary new];NSString *value=row[key];if(!value)row[key]=@"supported";else if([value isEqual:@"supported"])row[key]=@"unsupported";else[row removeObjectForKey:key];map[scope]=row;self.connection[@"capabilityOverrides"]=map;[self persist];}
 else if(i.section==1){if(!i.row){[self chooseWire:i];return;}NSMutableDictionary *map=[self.connection[@"thinkingOverrides"] mutableCopy]?:[NSMutableDictionary new],*entry=[self.override mutableCopy];NSMutableArray *levels=[entry[@"levels"] mutableCopy]?:[NSMutableArray new];NSString *level=self.levelIDs[i.row-1];if([levels containsObject:level])[levels removeObject:level];else[levels addObject:level];entry[@"levels"]=levels;map[TFAIThinkingScope(self.connection)]=entry;self.connection[@"thinkingOverrides"]=map;[self persist];}
 else if(i.section==3&&i.row==1){for(NSString *key in @[@"thinkingOverrides",@"capabilityOverrides"]){NSMutableDictionary *map=[self.connection[key] mutableCopy]?:[NSMutableDictionary new];[map removeObjectForKey:[key isEqual:@"thinkingOverrides"]?TFAIThinkingScope(self.connection):TFAICapabilityScope(self.connection)];self.connection[key]=map;}[self persist];}
 else if(i.section==3){self.testing=YES;[t reloadData];self.transport=[TFAITransport new];__weak typeof(self) weak=self;[self.transport probe:self.connection capability:@"thinking" completion:^(NSDictionary *result,NSError *error){if(!weak)return;weak.testing=NO;[weak.tableView reloadData];NSDictionary *record=TFAIRecordProbeResult(weak.connection,@"thinking",result,error);if(weak.changed)weak.changed([weak.connection copy]);[weak.navigationController pushViewController:TFAITestDetailController(weak.connection,@"thinking",record,NO) animated:YES];}];}
}
- (void)dealloc{[_transport cancel];}
@end
UIViewController *TFAIModelConfigurationController(NSDictionary *connection,void(^changed)(NSDictionary *)){TFAIModelConfiguration *page=[[TFAIModelConfiguration alloc]initWithStyle:UITableViewStyleInsetGrouped];page.connection=[connection mutableCopy];page.changed=changed;return page;}
