#import "DXFlexPluginInfo.h"

@interface DXFlexPluginInfo : UITableViewController
@property NSDictionary *manifest;
@end

@implementation DXFlexPluginInfo
- (void)viewDidLoad {
 [super viewDidLoad];self.title=@"FLEX plugin";self.tableView.rowHeight=UITableViewAutomaticDimension;self.tableView.estimatedRowHeight=72;
 NSString *path=[NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:@"FLEXPlugin/manifest.json"];
 id value=[NSJSONSerialization JSONObjectWithData:[NSData dataWithContentsOfFile:path]?:NSData.data options:0 error:nil];
 self.manifest=[value isKindOfClass:NSDictionary.class]?value:@{};
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 3; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return section==0?1:section==1?4:2; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return @[@"Plugin Profile",@"القدرة المتاحة",@"حزمة المرشدين"][section]; }
- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
 if(section==0)return @"FLEX ++ يركض في التمثال حيث تختار هدف الحقن؛ Dylix Receives on-site data and tool results via coupleed الشبكة المحلية or local connection. نفس الجهاز يمكن أن يُستخدم في شكل آلي فقط، بدون (واي فاي).";
 if(section==1)return @"تخضع عملية القراء الحساسة ومراقبة الفييض للانبعاثات من طراز FLEX Tool. Dylix does not auto-injected target by sharing installed packages..";
 if(section==2)return @"استخدام التركيب الملائم بيئيا على المعدات المستهدفة. deb for rootless environments؛ dylib for working streams that require separate plugin files.";
 return nil;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
 UITableViewCell *cell=[[UITableViewCell alloc]initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];cell.textLabel.font=[UIFont preferredFontForTextStyle:UIFontTextStyleBody];cell.detailTextLabel.font=[UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];cell.detailTextLabel.textColor=UIColor.secondaryLabelColor;cell.detailTextLabel.numberOfLines=0;
 if(indexPath.section==0){cell.textLabel.text=[NSString stringWithFormat:@"FLEX++ %@",self.manifest[@"version"]?:@""];cell.detailTextLabel.text=@"ثلاث أو أربعة أزياء طويلة 0.5 ثانية لدعوة FLEX. View View in Target App، الفئة، الشبكة live with Sandboxes and call controlled realtime tools via Dylix محادثة الذكاء الاصطناعي.";cell.imageView.image=[UIImage systemImageNamed:@"puzzlepiece.extension"];cell.selectionStyle=UITableViewCellSelectionStyleNone;}
 if(indexPath.section==1){cell.textLabel.text=@[@"الحياة والاعتراض",@"محادثة الذكاء الاصطناعي",@"الانبعاثات",@"الصفحات الموسَّعة"][indexPath.row];cell.detailTextLabel.text=@[@"أهداف مختارة، View Tree، معلومات من الدرجة الأولى ومرآة الزمن",@"أبقِ الجلسةَ تَعْملُ بعد إغلاقِ،FLEXMenuDylix AI رجوعالدورة نفسها",@"إذن عام لهذه الدورة، وحساسية الوصول والسيطرة، ولا حد زمني؛ يمكن إلغاؤه في أي وقت",@"فتح النظام، النقر المزدوج، طويل، Drag، Scale، المعدل؛ مدخلات نصوص الدعم، الرقابة الوطنية، xx.h and Anticompilation Navigation. Touch Reach Reference KIF/ EarlGrey (Apache-2.0) with permission."][indexPath.row];cell.imageView.image=[UIImage systemImageNamed:@[@"viewfinder",@"bubble.left.and.text.bubble.right",@"lock.shield",@"hand.tap"][indexPath.row]];cell.selectionStyle=UITableViewCellSelectionStyleNone;}
 if(indexPath.section==2){NSString *kind=indexPath.row==0?@"deb":@"dylib";NSDictionary *file=self.manifest[@"files"][kind];NSString *name=file[@"name"];NSString *path=[NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:[@"FLEXPlugin" stringByAppendingPathComponent:name?:@""]];NSDictionary *attrs=[NSFileManager.defaultManager attributesOfItemAtPath:path error:nil];BOOL available=[attrs[NSFileType] isEqual:NSFileTypeRegular];cell.textLabel.text=indexPath.row==0?@"Share rootless deb":@"Share Independent dylib";cell.detailTextLabel.text=available?[NSString stringWithFormat:@"%@ · %@",name,[NSByteCountFormatter stringFromByteCount:[attrs[NSFileSize] longLongValue] countStyle:NSByteCountFormatterCountStyleFile]]:@"حزمة تركيب مفقودة";cell.imageView.image=[UIImage systemImageNamed:@"square.and.arrow.up"];cell.accessoryType=available?UITableViewCellAccessoryDisclosureIndicator:UITableViewCellAccessoryNone;cell.userInteractionEnabled=available;cell.textLabel.enabled=available;}
 return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
 [tableView deselectRowAtIndexPath:indexPath animated:YES];if(indexPath.section!=2)return;
 NSString *kind=indexPath.row==0?@"deb":@"dylib";NSString *name=self.manifest[@"files"][kind][@"name"];
 if(![name isKindOfClass:NSString.class]||![name isEqual:name.lastPathComponent])return;
 NSString *path=[NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:[@"FLEXPlugin" stringByAppendingPathComponent:name]];
 NSDictionary *attrs=[NSFileManager.defaultManager attributesOfItemAtPath:path error:nil];if(![attrs[NSFileType] isEqual:NSFileTypeRegular])return;
 UIActivityViewController *share=[[UIActivityViewController alloc]initWithActivityItems:@[[NSURL fileURLWithPath:path]] applicationActivities:nil];
 UITableViewCell *cell=[tableView cellForRowAtIndexPath:indexPath];share.popoverPresentationController.sourceView=cell;share.popoverPresentationController.sourceRect=cell.bounds;[self presentViewController:share animated:YES completion:nil];
}
@end

UIViewController *DXFlexPluginInfoController(void) { return [[DXFlexPluginInfo alloc]initWithStyle:UITableViewStyleInsetGrouped]; }
