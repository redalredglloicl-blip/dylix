#import "TFAIToolRegistryUI.h"
#import "TFAIToolRegistry.h"
#import "../UI/TFAIUIHelpers.h"

@interface TFAIToolRegistrySettings : UITableViewController
@end

@implementation TFAIToolRegistrySettings
- (void)viewDidLoad {
 [super viewDidLoad];
 self.title=@"وكيل Enable Switches";
 self.tableView.rowHeight=UITableViewAutomaticDimension;
 self.tableView.estimatedRowHeight=68;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
 return 1+([TFAIToolRegistry enabled:@"remote"]||[TFAIToolRegistry enabled:@"isolation"]?1:0);
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
 if(section==0)return 6;
 return [TFAIToolRegistry enabled:@"remote"]+[TFAIToolRegistry enabled:@"isolation"];
}
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
 return section==0?@"الجلسة":@"التمديدات المفتوحة";
}
- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
 return section==0?@"لا توجد أداة تطابق للمبادرة بعد إغلاقها؛ المهارات المحفوظة، الذاكرة والخادم لن يتم حذفها.":@"ولن تُفتح هذه التمديدات تلقائياً هنا.؛ وستحذف الأداة المقابلة من الدورة المقبلة بعد اختتامها.";
}
- (UITableViewCell *)cell:(NSString *)module title:(NSString *)title detail:(NSString *)detail icon:(NSString *)icon {
 UITableViewCell *cell=AICell(title,detail,icon);
 UISwitch *toggle=[UISwitch new];
 toggle.on=[TFAIToolRegistry enabled:module];
 toggle.accessibilityLabel=title;
 [toggle addAction:[UIAction actionWithHandler:^(UIAction *action){[TFAIToolRegistry setEnabled:toggle.on module:module];[self.tableView reloadData];}] forControlEvents:UIControlEventValueChanged];
 cell.accessoryView=toggle;
 cell.selectionStyle=UITableViewCellSelectionStyleNone;
 return cell;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
 if(indexPath.section==0){
  NSArray *modules=@[@"skills",@"memory",@"browser",@"mcp",@"build_queue",@"sandbox"];
  NSArray *titles=@[@"المهارات",@"الذاكرة",@"Browser",@"خدمات برنامج المقارنات الدولية",@"مهمة البناء",@"Linux Sandbox"];
  NSArray *details=@[@"مهارات المشاريع المتلقاة حسب الطلب",@"اقرأ ذاكرتك الخاصة بالطلب",@"Let AI read the current public page",@"البند الميسر حسب البند، تأكيد الاتصال التفاعلي",@"View build queues and progress",@"تنفيذ أمر لينكس في الدورة، تأكيده بالتسلسل"];
  NSArray *icons=@[@"text.book.closed",@"brain",@"globe",@"network",@"hammer",@"terminal"];
  NSInteger row=indexPath.row;
  return [self cell:modules[row] title:titles[row] detail:details[row] icon:icons[row]];
 }
 if([TFAIToolRegistry enabled:@"remote"]&&indexPath.row==0)return [self cell:@"remote" title:@"مكان العمل عن بعد" detail:@"رجوع فقط تدير الولاية" icon:@"wifi"];
 return [self cell:@"isolation" title:@"Insist read-only queries" detail:@"ملف متزامن؛ لا تقدم الاستفسارات عن الأهداف بعد إغلاقها" icon:@"lock.shield"];
}
@end

UIViewController *TFAIToolRegistrySettingsController(void){return [[TFAIToolRegistrySettings alloc]initWithStyle:UITableViewStyleInsetGrouped];}

@interface TFAIWorkspaceToolSettings : UITableViewController
@property NSString *root;
@property NSArray *names;
@end
@implementation TFAIWorkspaceToolSettings
- (void)viewDidLoad{[super viewDidLoad];self.title=@"المشروع الحالي";self.names=TFAIToolRegistry.toolNames;self.tableView.rowHeight=UITableViewAutomaticDimension;self.tableView.estimatedRowHeight=76;}
- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s{return self.names.count;}
- (NSString *)tableView:(UITableView *)t titleForFooterInSection:(NSInteger)s{return @"قيد البند الحالي هنا فقط. هذا لا يعني أنه مكلف؛ القدرة على المعدات، لا تزال مفاتيح الجلسات والموافقة اليدوية سارية المفعول. وسيُحذف قريباً من قائمة الأدوات النموذجية ويُدعى أو يُرفض قبل التنفيذ.";}
- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)i{NSString *name=self.names[i.row];NSDictionary *d=[TFAIToolRegistry descriptor:name];NSDictionary *titles=@{@"read_file":@"قراءة ملفات المشاريع",@"list_files":@"Browse Project Files",@"search_text":@"البحث الشفرة المصدرية",@"list_symbols":@"اعثروا على الرمز",@"read_context":@"اقرأ التاريخ",@"propose_patch":@"التغييرات المقترحة",@"apply_approved_patch":@"التغييرات المتحقق منها",@"build_project":@"البند الحالي",@"clean_builds":@"بناء نظيف",@"cancel_build":@"إلغاء البناء",@"list_artifacts":@"منتجات البناء",@"binary_inspect":@"تحليل ثنائي",@"binary_obfuscation_scan":@"دقائق فوزي",@"classdump_export":@"الجهة المصدرة",@"classdump_headers":@"ملفات عناوين الصحف",@"agent_skill_read":@"مهارات التعلم عند الطلب",@"agent_memory_read":@"استعادة الذاكرة المنزلية",@"agent_build_tasks":@"Query build progress",@"subtask_task":@"التشييد/العمليات التحليلية",@"web_browse":@"الجلسة",@"web_search":@"التفتيش المباشر",@"web_read":@"اقرأوا الجسد",@"read_attachment":@"قراءة الملاحق المختارة",@"sandbox_execute":@"اديروا قيادة Linux",@"sandbox_files":@"Browse Linux files",@"sandbox_process_start":@"بدء عملية Linux",@"sandbox_process_read":@"اقرأ نواتج عملية Linux",@"sandbox_process_write":@"أدخل في عملية Linux",@"sandbox_process_stop":@"أوقف عملية لينكس",@"sandbox_import_attachment":@"ملحق نسخة إلى Linux",@"sandbox_export_file":@"مراجعة ملفات Linux Write back",@"sandbox_reverse":@"Linux Reverse Tool",@"flex_live_read":@"موقع كويري فليكس",@"flex_sensitive_read":@"قراءة FLEX",@"flex_control":@"العملية المختلطة"};NSString *effect=@{@"read":@"القراءة فقط",@"write":@"قابلة للتعديل",@"mixed":@"يشمل القراءة والتشغيل"}[d[@"effect"]]?:@"العمليات المحدودة";NSString *tier=@{@"A":@"تطبيق القدرات الداخلية",@"B":@"التمديد المطلوب",@"C":@"القدرة على العزل إيقاف الفشل"}[d[@"tier"]]?:@"التمديد";NSString *approval=[d[@"requiresUserApproval"] boolValue]?@"السلطة/التأكيدات الحالية لا تزال مطلوبة":@"لا تمنح الإذن";UITableViewCell *cell=AICell(titles[name]?:name,[NSString stringWithFormat:@"%@ · %@ · %@\n%@",tier,effect,approval,name],@"wrench.and.screwdriver");UISwitch *toggle=[UISwitch new];toggle.on=![[TFAIToolRegistry disabledTools:self.root] containsObject:name];toggle.accessibilityLabel=[@"السماح باستخدام البند الحالي" stringByAppendingString:name];[toggle addAction:[UIAction actionWithHandler:^(UIAction *a){[TFAIToolRegistry setTool:name enabled:toggle.on root:self.root];}] forControlEvents:UIControlEventValueChanged];cell.accessoryView=toggle;return cell;}
@end
UIViewController *TFAIWorkspaceToolSettingsController(NSString *root){TFAIWorkspaceToolSettings *page=[[TFAIWorkspaceToolSettings alloc]initWithStyle:UITableViewStyleInsetGrouped];page.root=root;return page;}
