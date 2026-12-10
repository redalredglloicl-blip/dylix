#import "TFShareFolderArchive.h"
#import "../Vendor/libarchive-headers/archive.h"
#import "../Vendor/libarchive-headers/archive_entry.h"
#import <sys/stat.h>
#import <fcntl.h>
#import <unistd.h>
#import <dirent.h>
#import <errno.h>
#import <string.h>

static BOOL Fail(NSError **error, NSString *message) {
    if(error)*error=[NSError errorWithDomain:@"Dylix.ShareFolder" code:1 userInfo:@{NSLocalizedDescriptionKey:message}];
    return NO;
}
static BOOL SafeName(NSString *s) {
    return s.length && ![s isEqual:@"."] && ![s isEqual:@".."] &&
        ![s containsString:@"/"] && ![s containsString:@"\\"] &&
        [s rangeOfCharacterFromSet:NSCharacterSet.controlCharacterSet].location==NSNotFound;
}
typedef struct { uint64_t bytes; NSUInteger entries; CFAbsoluteTime started; } Budget;
static BOOL Add(struct archive *a,int fd,NSString *path,struct stat st,Budget *budget,NSError **error) {
    if(path.pathComponents.count>128 || strlen(path.UTF8String)>4096)
        return Fail(error,@"\"النسب المئوية\".");
    if(++budget->entries>10000 || budget->bytes>512ULL*1024*1024 || CFAbsoluteTimeGetCurrent()-budget->started>90)
        return Fail(error,@"Folders exceeding 10000 / 512 MiB, or processed Long. الرجاء المشاركة في البطاطس..");
    if(!S_ISDIR(st.st_mode)&&!S_ISREG(st.st_mode))return Fail(error,@"الطائرات ذات الوصلات الرمزية أو الملفات الخاصة تزيل وتحاول مرة أخرى. لا تتبع روابط لقراءة أدلة أخرى.");
    if(S_ISREG(st.st_mode)) {
        if(st.st_size<0 || (uint64_t)st.st_size>512ULL*1024*1024-budget->bytes)
            return Fail(error,@"المحتوى الطائر الذي يتجاوز 512 ميغاباي، يرجى مشاركته في الخفافيش.");
        budget->bytes+=(uint64_t)st.st_size;
    }
    struct archive_entry *en=archive_entry_new();
    archive_entry_set_pathname(en,path.UTF8String);
    archive_entry_set_filetype(en,S_ISDIR(st.st_mode)?AE_IFDIR:AE_IFREG);
    archive_entry_set_perm(en,S_ISDIR(st.st_mode)?0700:0600);
    archive_entry_set_mtime(en,st.st_mtime,0);
    archive_entry_set_size(en,S_ISDIR(st.st_mode)?0:st.st_size);
    BOOL ok=archive_write_header(a,en)==ARCHIVE_OK;archive_entry_free(en);
    if(!ok)return Fail(error,@"أكتب (زكس كيز) لنسخة من ملف (زب) تحقق من الـ مساحة التخزين.");
    if(S_ISREG(st.st_mode)) {
        uint8_t buffer[65536];int64_t remaining=st.st_size;
        while(remaining>0) {
            if(CFAbsoluteTimeGetCurrent()-budget->started>90)return Fail(error,@"اقرأ الملفات لوقت طويل من فضلك قم بتحميلها واشاركها في الخفافيش.");
            ssize_t n=read(fd,buffer,(size_t)MIN((int64_t)sizeof(buffer),remaining));
            if(n<0&&errno==EINTR)continue;
            if(n<=0||archive_write_data(a,buffer,n)!=n)return Fail(error,@"فشل في قراءة الملفات أو كتابة ZIP، يرجى تأكيد أن الملف محمول ومتاح مساحة التخزين.");
            remaining-=n;
        }
        struct stat after;
        if(fstat(fd,&after)||after.st_size!=st.st_size||after.st_mtimespec.tv_sec!=st.st_mtimespec.tv_sec||after.st_mtimespec.tv_nsec!=st.st_mtimespec.tv_nsec)
            return Fail(error,@"التغييرات المالية خلال فترة التقاسم، يرجى المحاولة مرة أخرى بعد الانتهاء من التغييرات.");
        return YES;
    }
    int duplicate=dup(fd);DIR *dir=duplicate<0?NULL:fdopendir(duplicate);if(!dir){if(duplicate>=0)close(duplicate);return Fail(error,@"لا يمكن List Folder Contents.");}
    while(ok) {
        errno=0;struct dirent *item=readdir(dir);
        if(!item){if(errno)ok=Fail(error,@"لا يمكن.");break;}
        if(!strcmp(item->d_name,".")||!strcmp(item->d_name,".."))continue;
        NSError *childError=nil;
        @autoreleasepool {
            BOOL (^visit)(NSError **)=^BOOL(NSError **failure){
                NSString *name=[NSFileManager.defaultManager stringWithFileSystemRepresentation:item->d_name length:strlen(item->d_name)];
                struct stat child;
                if(!SafeName(name)||fstatat(fd,item->d_name,&child,AT_SYMLINK_NOFOLLOW))return Fail(failure,@"\"النسب المئوية\".");
                if(!S_ISDIR(child.st_mode)&&!S_ISREG(child.st_mode))return Fail(failure,@"الطائرات ذات الوصلات الرمزية أو الملفات الخاصة تزيل وتحاول مرة أخرى. لا تتبع روابط لقراءة أدلة أخرى.");
                int opened=openat(fd,item->d_name,O_RDONLY|O_NOFOLLOW|O_NONBLOCK|(S_ISDIR(child.st_mode)?O_DIRECTORY:0));
                struct stat actual;
                if(opened<0)return Fail(failure,@"لا يمكن اقرأوا المواد في الملفات، من فضلكم تأكدوا من تحميلها على هذه الآلة.");
                if(fstat(opened,&actual)||actual.st_dev!=child.st_dev||actual.st_ino!=child.st_ino){close(opened);return Fail(failure,@"تغير الملف أثناء التشارك، حاول مرة أخرى.");}
                BOOL result=Add(a,opened,[path stringByAppendingPathComponent:name],actual,budget,failure);close(opened);return result;
            };
            ok=visit(&childError);
        }
        if(!ok&&error)*error=childError;
    }
    closedir(dir);return ok;
}
NSURL *TFShareFolderArchive(NSURL *folder,NSString *name,NSError **error) {
    if(!SafeName(name))name=@"SharedFolder";
    int fd=open(folder.fileSystemRepresentation,O_RDONLY|O_DIRECTORY|O_NOFOLLOW);
    struct stat st;if(fd<0){Fail(error,@"لا يمكن اقرأ الملفات المشتركة، وحملها إلى منزلك.");return nil;}
    if(fstat(fd,&st)||!S_ISDIR(st.st_mode)){close(fd);Fail(error,@"مصدر الحصة لم يعد ملفاً.");return nil;}
    NSURL *temp=[[NSURL fileURLWithPath:NSTemporaryDirectory() isDirectory:YES] URLByAppendingPathComponent:[@"DylixFolder-" stringByAppendingString:NSUUID.UUID.UUIDString] isDirectory:YES];
    if(![NSFileManager.defaultManager createDirectoryAtURL:temp withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions:@0700} error:error]){close(fd);return nil;}
    NSURL *zip=[temp URLByAppendingPathComponent:[name stringByAppendingPathExtension:@"zip"]];
    struct archive *a=archive_write_new();archive_write_set_format_zip(a);
    BOOL ok=archive_write_open_filename(a,zip.fileSystemRepresentation)==ARCHIVE_OK;
    Budget budget={0,0,CFAbsoluteTimeGetCurrent()};
    if(ok)ok=Add(a,fd,name,st,&budget,error);else Fail(error,@"لا يمكن Create Folder ZIP copy.");
    close(fd);
    if(archive_write_close(a)!=ARCHIVE_OK){if(ok)Fail(error,@"لا يمكن complete folder ZIP, check مساحة التخزين.");ok=NO;}
    archive_write_free(a);
    if(!ok){[NSFileManager.defaultManager removeItemAtURL:temp error:nil];return nil;}
    return zip;
}
