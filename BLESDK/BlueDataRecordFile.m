/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BlueDataRecordFile.m
 生成日期：  17/8/11.
 作者：     王芳
 文件说明： 记录蓝牙发送和接收的数据
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BlueDataRecordFile.h"
#import "BluetoothInstruction.h"


// 蓝牙收发报文记录存储文件路径
#define bleRecordPath [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject] stringByAppendingPathComponent:@"framedata.text"]


@interface BlueDataRecordFile()
@property(nonatomic, strong) NSDateFormatter *dateFormatter;
//@property(nonatomic, strong) NSString *filePath;

@end

@implementation BlueDataRecordFile

+ (instancetype)shareRecordFile {
    static BlueDataRecordFile *_instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        @synchronized (self) {
            if (_instance == NULL) {
                _instance = [[BlueDataRecordFile alloc] init];
                 [_instance initData];
            }
        }
    });
    return _instance;
}

/**
 * 蓝牙数据帧写入文件
 * contentData: 报文
 * operString:  操作术语
 */
+ (void)writeFile:(NSData *)content OperString:(NSString *)operString{
    if(TARGET_IPHONE_SIMULATOR){
        return;
    }
    [[BlueDataRecordFile shareRecordFile] writeFile:content OperString:operString];
}


/**
 *  删除文件
 */
+ (BOOL)deleteRecordFile{
    if(TARGET_IPHONE_SIMULATOR){
        return NO;
    }
   return [[BlueDataRecordFile shareRecordFile] deleteRecordFile];
}

- (void)initData{
    _dateFormatter = [[NSDateFormatter alloc] init];
    [_dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    [self makeFilePath];
}

- (void)makeFilePath{
    
    NSLog(@"蓝牙收发记录文件%@",bleRecordPath);
    
    NSFileManager *fileManager = [NSFileManager defaultManager];
    
     NSString *str = @"蓝牙传输数据记录";
    if (![fileManager fileExistsAtPath:bleRecordPath]) {
        [str writeToFile:bleRecordPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    }else{
        //判断文件创建时间是否超过七天
        
       NSDictionary *fileAttributes = [fileManager attributesOfItemAtPath:bleRecordPath error:nil];
        
        //NSDictionary *fileAttributes = [fileManager fileAttributesAtPath:bleRecordPath traverseLink:YES];
        NSDate *createTime = [fileAttributes objectForKey:NSFileCreationDate];
        
        NSTimeInterval timeInterval = [createTime timeIntervalSinceNow];
        
        
        
        if (fabs(timeInterval) > 60*60*24*7) {//
            if([self deleteRecordFile]){
                NSLog(@"删除文件成功");
                [str writeToFile:bleRecordPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
            }
        }
    }
}


/**
 * 蓝牙数据帧写入文件
 * contentData: 报文
 * operString:  操作术语
 */
- (void)writeFile:(NSData *)contentData OperString:(NSString *)operString{
    
    //打开一个文件准备更新
    if (!bleRecordPath) {
        return;
    }
    NSFileHandle *fileHandle = [NSFileHandle fileHandleForUpdatingAtPath:bleRecordPath];
    
    //将节点跳到文件的末尾
    [fileHandle seekToEndOfFile];
   
    NSString *datestr = [_dateFormatter stringFromDate:[NSDate date]];
  
    NSString *contentStr = @"";
    
    NSString *str = @"";
    
    if(contentData)
    {
        contentStr = [self dataToHexString:contentData];
        
        str = [NSString stringWithFormat:@"\n %@- - %@:\n[ %@ ] \n",operString,datestr,contentStr];
    }else
    {
        str = [NSString stringWithFormat:@"\n %@- - %@:\n %@  \n",operString,datestr,contentStr];
    }
    
    NSData* data  = [str dataUsingEncoding:NSUTF8StringEncoding];
    
    //追加写入数据
    [fileHandle writeData:data];
    [fileHandle closeFile];
}

- (BOOL)deleteRecordFile{
    BOOL isSuccess = NO;
     NSFileManager *fileManager = [NSFileManager defaultManager];
    if([fileManager fileExistsAtPath:bleRecordPath]){
      isSuccess = [fileManager removeItemAtPath:bleRecordPath error:nil];
    }
    
    [self initData];
    
    return isSuccess;
}




/**
 *十六进制data转十六进制字符串
 */
- (NSString *)dataToHexString:(NSData *)data
{
    Byte *bytes = (Byte *)[data bytes];
    NSMutableString *hexStr = [NSMutableString string];
    @autoreleasepool {
        for (int i = 0; i < [data length]; i++) {
            NSString *newHexStr = [NSString stringWithFormat:@"%02X ",bytes[i]]; ///16进制数
            [hexStr appendString:newHexStr];
        }
    }
    return hexStr;
}

@end
