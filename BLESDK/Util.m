
/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   Util
 生成日期：  16/8/5.
 作者：     卢沛翰
 文件说明： 通用操作工具类
 修改人：
 修改日期：
 ****************************************************************************************/


#import "Util.h"
#import "DefineBase.h"
 
//#import "KeychainItemWrapper.h"
//#import "Reachability.h"
//#import "MDMenuInfo.h"
//#import <CommonCrypto/CommonDigest.h>

@interface Util()

/** 菜单权限列表*/
@property (nonatomic,strong) NSMutableArray *arrayMenuRights;

@end

@implementation Util

/**
 *  单例
 */
+ (Util *)share
{
    static Util *_shareInstance = nil;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate,^{
        _shareInstance = [[Util alloc] init];
        
    });
    return _shareInstance;
}


#pragma - mark MD5加密
/** md5加密*/
- (NSString *)md5HashToLower32Bit:(NSString *)str {
//    const char *input = [str UTF8String];
//    unsigned char result[CC_MD5_DIGEST_LENGTH];
//    CC_MD5(input, (CC_LONG)strlen(input), result);
//
//    NSMutableString *digest = [NSMutableString stringWithCapacity:CC_MD5_DIGEST_LENGTH * 2];
//    for (NSInteger i = 0; i < CC_MD5_DIGEST_LENGTH; i++) {
//        [digest appendFormat:@"%02x", result[i]];
//    }
//
//    return digest;
    return @"";
}


#pragma mark - 判断网络
/**
 * 判断是否有网络，有则返回YES，无则返回NO
 */
- (BOOL)netAvailable
{
//    NSInteger netState = [[Reachability reachabilityForInternetConnection] currentReachabilityStatus];
//    
//    if(netState == 0)
//    {
//        return NO;
//    }
    
    return YES;
}

#pragma mark - 系统信息 - - - - - - - - - - - - - - - - - - - -
/** 获取当前VC*/
- (UIViewController *)getCurrentVC
{
    UIViewController *resultVC;
    resultVC = [self _topViewController:[[UIApplication sharedApplication].keyWindow rootViewController]];
    while (resultVC.presentedViewController) {
        resultVC = [self _topViewController:resultVC.presentedViewController];
    }
    return resultVC;
}

- (UIViewController *)_topViewController:(UIViewController *)vc {
    if ([vc isKindOfClass:[UINavigationController class]]) {
        return [self _topViewController:[(UINavigationController *)vc topViewController]];
    } else if ([vc isKindOfClass:[UITabBarController class]]) {
        return [self _topViewController:[(UITabBarController *)vc selectedViewController]];
    } else {
        return vc;
    }
    return nil;
}
/** 获取APP版本号*/
- (NSString *)getAPPVersion
{
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    
    NSString *app_Version = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
    
    return app_Version;
}

/** 获取APP测试版本号*/
- (NSString *)getAPPBetaVersion
{
    NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
    
    NSString *app_Version = [infoDictionary objectForKey:@"CFBundleVersion"];
    
    return app_Version;
}

/** 密码：年+月*2+日*3 */
- (NSString *)getUTPassword
{
    NSDate *now = [NSDate date];
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSUInteger unitFlags = kCFCalendarUnitYear | kCFCalendarUnitMonth | kCFCalendarUnitDay | kCFCalendarUnitHour | kCFCalendarUnitMinute | kCFCalendarUnitSecond;
    NSDateComponents *dateComponent = [calendar components:unitFlags fromDate:now];
    
    NSInteger year = [dateComponent year];
    NSInteger month = [dateComponent month];
    NSInteger day = [dateComponent day];
    
    NSString *pwd = [NSString stringWithFormat:@"%ld",year+month*2+day*3];
    
    return pwd;
}

/** 校验动态密码
 *  规则：按照当前年月日8位数换算，每位乘以2，超过十位的留个位数拼接。
 *  例子1：20201014-------------》40402028
 *  例子2：20200928---------------》40400846
 */
- (BOOL)verityDynamicPassword:(NSString *)pwd
{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    NSTimeZone* timeZone = [NSTimeZone timeZoneWithName:@"Asia/Shanghai"];
    [dateFormatter setTimeZone:timeZone];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *strDate = [dateFormatter stringFromDate:[NSDate date]];
    
    // 计算密码生成所需的日期
    NSString *str =  [strDate stringByReplacingOccurrencesOfString:@"-"withString:@""];
    
    // 动态密码
    NSString *strNew = @"";
    for(NSInteger i=0; i< str.length ; i++)
    {
        NSString *p = [str substringWithRange:NSMakeRange(i, 1)];
        int p1 = [p intValue];
        NSString *p2 = [NSString stringWithFormat:@"%d", p1*2];
        if(p2.length >=2)
        {
            strNew = [NSString stringWithFormat:@"%@%@",strNew,[p2 substringFromIndex:1]];
        }else
        {
            strNew = [NSString stringWithFormat:@"%@%@",strNew,p2];
        }
    }
        
    if([strNew isEqualToString:pwd])
    {
        return YES;
    }
    return NO;
}

/*
 *  函数功能:      通过 keychain 获取用户UDID
 *  若之前未存过，则生成一个并进行保存
 *
 */
- (NSString *)selectUUID
{
    NSString *resultUDIDString = @"";
    
//    NSDictionary* infoDict = [[NSBundle mainBundle] infoDictionary];
//    NSString *accessGroup = [infoDict objectForKey:@"CFBundleIdentifier"];
//    KeychainItemWrapper *keychain = [[KeychainItemWrapper alloc] initWithIdentifier:accessGroup accessGroup:nil];
//    
//    NSString *UDID = [keychain objectForKey:(__bridge id)kSecValueData];
//    
//    if(UDID.length == 0)
//    {
//        CFUUIDRef puuid = CFUUIDCreate( nil );
//        CFStringRef uuidString = CFUUIDCreateString( nil, puuid );
//        NSString * result = (NSString *)CFBridgingRelease(CFStringCreateCopy( NULL, uuidString));
//        CFRelease(puuid);
//        CFRelease(uuidString);
//        
//        [keychain setObject:result forKey:(id)CFBridgingRelease(kSecValueData)];
//        resultUDIDString = result;
//        
//    }else
//    {
//        resultUDIDString = UDID;
//    }
//    return resultUDIDString;
    
    return resultUDIDString;
}

/**
 *  生成GUID
 */
- (NSString*)stringWithUUID {
    CFUUIDRef    uuidObj = CFUUIDCreate(nil);//create a new UUID
    //get the string representation of the UUID
    NSString    *uuidString = (NSString*)CFBridgingRelease(CFUUIDCreateString(nil, uuidObj));
    CFRelease(uuidObj);
    return uuidString ;
}

#pragma mark - 文件管理 - - - - - - - - - - - - - - - - - - - -
/** 创建文件夹*/
- (void)createFolder:(NSString *)path
{
    //建立文件夹
    BOOL isDir =NO;
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL existed = [fileManager fileExistsAtPath:path isDirectory:&isDir];
    if ( !(isDir ==YES && existed == YES) ){
        //如果没有文件夹则创建
        [fileManager createDirectoryAtPath:path withIntermediateDirectories:YES attributes:nil error:nil];
    }
}

#pragma mark SVG文件管理
/** 判断本地保存的SVG文件是否已有
 */
- (BOOL)isLocalHasLastSVGFile:(NSString *)svgFileName
{
    NSString *documentsDir = [self getSVGRealFilePath:svgFileName];
    NSLog(@"isLocalHasLastSVGFile:%@",documentsDir);
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL isExit = [fileManager fileExistsAtPath:documentsDir];
    //文件夹是否存在
    if (!isExit) {
        return NO;
    }else
    {
        return YES;
    }
    
}

/** 删除本地多余的SVG文件*/
- (void)deleteLocalSVGFile:(NSString *)svgFileName
{
    NSArray *arrLocalSVGPath = [self getSVGLocalFileList];
    
    for (NSInteger i=0; i<arrLocalSVGPath.count; i++) {

        NSString *path = arrLocalSVGPath[i];
        if([path containsString:svgFileName])
        {
            NSString *del_documentsDir = [self getSVGRealFilePath:path];
            [self deleFile:del_documentsDir]; // 删除
        }
    }
}

/** 删除本地所有的SVG文件*/
- (void)deleteAllLocalSVGFile
{
    NSArray *arrLocalSVGPath = [self getSVGLocalFileList];
    
    for (NSInteger i=0; i<arrLocalSVGPath.count; i++) {

        NSString *path = arrLocalSVGPath[i];
        
        NSString *del_documentsDir = [self getSVGRealFilePath:path];
        [self deleFile:del_documentsDir]; // 删除
    }
}


/** 删除本地SVG文件*/
- (void)deleteLocalSVGFileList:(NSArray *)arrList
{
    for (NSInteger i=0; i<arrList.count; i++) {

        NSString *path = arrList[i];
        NSString *del_documentsDir = [self getSVGRealFilePath:path];
        [self deleFile:del_documentsDir]; // 删除
    }
}


/** 保存SVG文件*/
- (NSString *)saveSVGFile:(NSString *)svgContent fileName:(NSString *)fileName
{
    NSString *documentsDir = [self getSVGRealFilePath:fileName];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL isExit = [fileManager fileExistsAtPath:documentsDir];
    //文件夹是否存在
    if (!isExit) {
        NSLog(@"svg文件不存在");
        [fileManager createFileAtPath:documentsDir contents:nil attributes:nil];
    }
    

      BOOL res = [svgContent writeToFile:documentsDir atomically:YES encoding:NSUTF8StringEncoding error:nil];
      if (res) {
          NSLog(@"svgContent写入成功");
      }else {
          NSLog(@"svgContent写入失败");
      }
    
    return  documentsDir;
}

/** 获取svg文件所在的物理路径*/
- (NSString *)getSVGRealFilePath:(NSString *)svgFileName
{
//    NSString *SVGRealFilePath = [NSString stringWithFormat:@"%@/%@/%@",PATH_Documents,PATH_SVG_FOLDERNAME,svgFileName];
//    return SVGRealFilePath;
    return @"";
}

/** 获取本地存储的SVG文件列表*/
- (NSArray *)getSVGLocalFileList
{
//    NSString *SVGFolderPath = [NSString stringWithFormat:@"%@/%@",PATH_Documents,PATH_SVG_FOLDERNAME];
//    
//    NSFileManager *mgr = [NSFileManager defaultManager];
//    NSArray *subpaths = [mgr subpathsAtPath:SVGFolderPath];
//    return subpaths;
    
    NSArray *arr = [NSArray new];
    return arr;
}


/** 删除文件*/
- (BOOL)deleFile:(NSString *)path
{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL isDelete = [fileManager removeItemAtPath:path error:nil];
    
    return isDelete;
}



#pragma mark - UI控件 - - - - - - - - - - - - - - - - - - -
/** 创建导航栏按钮 上图标+下文字*/
- (UIButton *)createNavigationItemButtonWithImage:(UIImage*)image Width:(float)width
{
    UIButton *btn = [[UIButton alloc] initWithFrame: CGRectMake(0, 0, width, 30)];
    btn.backgroundColor = [UIColor clearColor];
    [btn setImage:image forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    btn.contentMode = UIViewContentModeScaleAspectFit;
    btn.titleLabel.font = [UIFont systemFontOfSize:30];
    return btn;
}

/** UITableView section标题*/
- (UILabel *)tableViewSectionTitle:(NSString *)text
{
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, Main_Screen_Width - 10, 50)];
    lbl.text = text;
    lbl.font = [UIFont boldSystemFontOfSize:20.0f];
    return lbl;
}








#pragma mark - 计算数据、数据处理 - - - - - - - - - - - - - - - -
/**
 * 计算字符串宽度
 *
 * fontSize 字体大小
 * height   高度
 */
- (CGFloat)calculateRowWidth:(NSString *)string fontSize:(float)fontSize height:(float)height
{
    NSDictionary *dic = @{NSFontAttributeName:[UIFont systemFontOfSize:fontSize]};  //指定字号
    CGRect rect = [string boundingRectWithSize:CGSizeMake(0, height)/*计算宽度时要确定高度*/ options:NSStringDrawingUsesLineFragmentOrigin |
                   NSStringDrawingUsesFontLeading attributes:dic context:nil];
    return rect.size.width;
}




/** 数据处理，转为字典*/
- (NSDictionary *)AnalyDataWithJsonString:(NSString *)jsonString
{
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData
                                                        options:NSJSONReadingMutableContainers
                                                          error:&err];
    return dic;
}


/** 数据处理，转为数组*/
- (NSArray *)AnalyDataWithJSONString:(NSString *)jsonString
{
    if(jsonString.length < 1)
    {
        return @[];
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSArray *arr = [NSJSONSerialization JSONObjectWithData:jsonData
                                                   options:NSJSONReadingMutableContainers
                                                     error:&err];
    return arr;
}

/** 数据处理，转为数组+字典*/
- (NSMutableArray *)AnalyDataWithResponseString:(NSString *)responseString
{
    NSMutableArray *arrReturn = [[NSMutableArray alloc] init];
    
    NSString *jsonString = responseString;
    // 1.处理冗余字符
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"{" withString:@""];
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"[" withString:@""];
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"]" withString:@""];
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"\"" withString:@""];
    
    // 2.取数组，按照 “},” 分隔;获取每一张票的数据
    NSArray *arrString = [jsonString componentsSeparatedByString:@"},"];
    NSInteger count = arrString.count;
    
    // 3.遍历，逐个将票数据转为字典保存起来
    for(NSInteger i=0;i<count;i++)
    {
        NSMutableDictionary *dicData = [[NSMutableDictionary alloc] init];
        NSString *string = arrString[i];
        
        // 分解键值对字符串
        NSArray *arrKV = [string componentsSeparatedByString:@","];
        NSInteger KVCount = arrKV.count;
        // 分解字符串，设置键值对
        for(NSInteger j=0;j<KVCount;j++)
        {
            NSString *strKV_j = arrKV[j];
            
            if(!strKV_j || strKV_j.length < 1 || ![strKV_j containsString:@":"])
            {
                continue;
            }
            
            NSArray *arrK_V = [strKV_j componentsSeparatedByString:@":"];
            if(!arrK_V || arrK_V.count < 2)
            {
                continue;
            }
            
            // KEY:VALUE，截取KEY，以及KEY之后的数据作为VALUE
            // 不使用数组第一个为key，第二个为value。因为存在时间字符串的影响，2017-08-24 16:10:32
            NSString *KEY = [NSString stringWithFormat:@"%@",arrK_V[0]];
            //            NSString *VALUE = [NSString stringWithFormat:@"%@",arrK_V[1]];
            
            NSString *VALUE = [strKV_j substringWithRange:NSMakeRange(KEY.length + 1, strKV_j.length - KEY.length - 1)];
            [dicData setObject:VALUE forKey:KEY];
        }
        
        [arrReturn addObject:dicData];
    }
    
    
    return arrReturn;
}

/**
 * 数组转JSON字符串
 */
- (NSString *)arrayToJSONString:(NSArray *)array
{
    if (![array isKindOfClass:[NSArray class]] || ![NSJSONSerialization isValidJSONObject:array]) {
        
        return @"";
        
    }

    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:array options:0 error:nil];
    
    NSString *strJson = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    
    return strJson;
}

/**
 * 字典转JSON字符串
 */
- (NSString *)dicToJSONString:(NSDictionary *)dic
{
    if (![dic isKindOfClass:[NSDictionary class]] || ![NSJSONSerialization isValidJSONObject:dic]) {
        
        return @"";
        
    }

    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dic options:0 error:nil];
    
    NSString *strJson = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    
    return strJson;
}

/** model转化为字典*/
- (NSDictionary *)dicFromObject:(NSObject *)object {
//    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
//    unsigned int count;
//    objc_property_t *propertyList = class_copyPropertyList([object class], &count);
//    
//    for (int i = 0; i < count; i++) {
//        objc_property_t property = propertyList[i];
//        const char *cName = property_getName(property);
//        NSString *name = [NSString stringWithUTF8String:cName];
//        NSObject *value = [object valueForKey:name];//valueForKey返回的数字和字符串都是对象
//        
//        if ([value isKindOfClass:[NSString class]] || [value isKindOfClass:[NSNumber class]]) {
//            //string , bool, int ,NSinteger
//            [dic setObject:value forKey:name];
//            
//        } else if ([value isKindOfClass:[NSArray class]] || [value isKindOfClass:[NSDictionary class]]) {
//            //字典或字典
//            [dic setObject:[self arrayOrDicWithObject:(NSArray*)value] forKey:name];
//            
//        } else if (value == nil) {
//            //null
//            //[dic setObject:[NSNull null] forKey:name];//这行可以注释掉?????
//            
//        } else {
//            //model
//            [dic setObject:[self dicFromObject:value] forKey:name];
//        }
//    }
//    
//    return [dic copy];
    return nil;
}



//将可能存在model数组转化为普通数组
- (id)arrayOrDicWithObject:(id)origin {
    if ([origin isKindOfClass:[NSArray class]]) {
        //数组
        NSMutableArray *array = [NSMutableArray array];
        for (NSObject *object in origin) {
            if ([object isKindOfClass:[NSString class]] || [object isKindOfClass:[NSNumber class]]) {
                //string , bool, int ,NSinteger
                [array addObject:object];
                
            } else if ([object isKindOfClass:[NSArray class]] || [object isKindOfClass:[NSDictionary class]]) {
                //数组或字典
                [array addObject:[self arrayOrDicWithObject:(NSArray *)object]];
                
            } else {
                //model
                [array addObject:[self dicFromObject:object]];
            }
        }
        
        return [array copy];
        
    } else if ([origin isKindOfClass:[NSDictionary class]]) {
        //字典
        NSDictionary *originDic = (NSDictionary *)origin;
        NSMutableDictionary *dic = [NSMutableDictionary dictionary];
        for (NSString *key in originDic.allKeys) {
            id object = [originDic objectForKey:key];
            
            if ([object isKindOfClass:[NSString class]] || [object isKindOfClass:[NSNumber class]]) {
                //string , bool, int ,NSinteger
                [dic setObject:object forKey:key];
                
            } else if ([object isKindOfClass:[NSArray class]] || [object isKindOfClass:[NSDictionary class]]) {
                //数组或字典
                [dic setObject:[self arrayOrDicWithObject:object] forKey:key];
                
            } else {
                //model
                [dic setObject:[self dicFromObject:object] forKey:key];
            }
        }
        
        return [dic copy];
    }
    
    return [NSNull null];
}


/** model数组转字典数组*/
- (NSMutableArray *)arrayModel_Dictionary:(NSArray *)array
{
    NSMutableArray *arrayResult = [[NSMutableArray alloc] init];
    
    if(array.count < 1)
    {
        return arrayResult;
    }
    
    __weak typeof(self)weakSelf = self;
    [array enumerateObjectsUsingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        
        NSDictionary *dic = [weakSelf dicFromObject:obj];
        [arrayResult addObject:dic];
    }];
    
    return arrayResult.copy;
}



/** 转换字典为json字符串*/
- (NSString *)convertToJsonData:(NSDictionary *)dict
{
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dict options:NSJSONWritingPrettyPrinted error:&error];
    NSString *jsonString;
    if (!jsonData) {
        
        NSLog(@"%@",error);
    }else{
        jsonString = [[NSString alloc]initWithData:jsonData encoding:NSUTF8StringEncoding];
    }
    
    NSMutableString *mutStr = [NSMutableString stringWithString:jsonString];
//    NSRange range = {0,jsonString.length};
    //去掉字符串中的空格
//    [mutStr replaceOccurrencesOfString:@" " withString:@"" options:NSLiteralSearch range:range];
    NSRange range2 = {0,mutStr.length};
    //去掉字符串中的换行符
    [mutStr replaceOccurrencesOfString:@"\n" withString:@"" options:NSLiteralSearch range:range2];
    return mutStr;
}



#pragma - mark - HEX string 与 NSData 互转
/** HEX string 转data*/
- (NSData*)dataFormHexString:(NSString*)hexString{
    
    hexString=[hexString stringByReplacingOccurrencesOfString:@"\"" withString:@""];
    hexString=[hexString stringByReplacingOccurrencesOfString:@" " withString:@""];
    if (!(hexString && [hexString length] > 0 && [hexString length]%2 == 0)) {
        return nil;
    }
    Byte tempbyt[1]={0};
    NSMutableData* bytes=[NSMutableData data];
    for(int i=0;i<[hexString length];i++)
    {
        unichar hex_char1 = [hexString characterAtIndex:i]; ////两位16进制数中的第一位(高位*16)
        int int_ch1;
        if(hex_char1 >= '0' && hex_char1 <='9')
            int_ch1 = (hex_char1-48)*16;   //// 0 的Ascll - 48
        else if(hex_char1 >= 'A' && hex_char1 <='F')
            int_ch1 = (hex_char1-55)*16; //// A 的Ascll - 65
        else
            return nil;
        i++;
        
        unichar hex_char2 = [hexString characterAtIndex:i]; ///两位16进制数中的第二位(低位)
        int int_ch2;
        if(hex_char2 >= '0' && hex_char2 <='9')
            int_ch2 = (hex_char2-48); //// 0 的Ascll - 48
        else if(hex_char2 >= 'A' && hex_char2 <='F')
            int_ch2 = hex_char2-55; //// A 的Ascll - 65
        else
            return nil;
        
        tempbyt[0] = int_ch1+int_ch2;  ///将转化后的数放入Byte数组里
        [bytes appendBytes:tempbyt length:1];
    }
    return bytes;
}




/** data 转 hex string*/
- (NSString *)hexStringFromData:(NSData*)data{
    
    if(!data)
        return @"";
    
    return [[[[NSString stringWithFormat:@"%@",data]
              stringByReplacingOccurrencesOfString: @"<" withString: @""]
             stringByReplacingOccurrencesOfString: @">" withString: @""]
            stringByReplacingOccurrencesOfString: @" " withString: @""];
}




#pragma mark - 时间处理
/**
 *   返回   NSString  yyyy-MM-dd HH:mm:ss
 */
- (NSString *)stringTimeByDate:(NSDate *)date
{
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    NSString *str = [formatter stringFromDate:date];
    return  str;
}


/** 当前时间戳*/
- (NSString *)getNowTimeTimestamp{

    NSDate *datenow = [NSDate date];//现在时间,你可以输出来看下是什么格式

    NSString *timeSp = [NSString stringWithFormat:@"%ld", (long)[datenow timeIntervalSince1970]];

    return timeSp;

}
/** 当前时间*/
- (NSString*)getCurrentTimes{

    NSDate *datenow = [NSDate date];

//    NSDateFormatter *inputFormatter = [[NSDateFormatter alloc] init];
//    [inputFormatter setDateFormat:@"yyyy-MM-dd"];
//    NSString *currentTimeString = [inputFormatter stringFromDate:datenow];

    return [self stringTimeByDateY_M_D:datenow];

}


/** 当前时间（精确到时分秒） */
- (NSString*)getCurrentTimes2{

    NSDate *datenow = [NSDate date];

    NSDateFormatter *inputFormatter = [[NSDateFormatter alloc] init];
    [inputFormatter setDateFormat:@"YYYY-MM-dd HH:mm:ss"];
    NSString *currentTimeString = [inputFormatter stringFromDate:datenow];

    return currentTimeString;

}

/**
 *   返回   NSString XXXX年XX月XX日
 */
- (NSString *)stringTimeByDateY_M_D:(NSDate *)date
{
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    NSString *str = [formatter stringFromDate:date];
    return  str;
}


/**
 *  十年后时间：年-月-日 时:分:秒
 */
- (NSString *)currentDateAndTime_10Years_Str
{
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    
    // 时间增加十年
    NSDate *newdate = [[NSDate date] initWithTimeInterval:10 * 365 *24 *60 * 60 sinceDate:[NSDate date]];
    
    NSString *currentTime = [formatter stringFromDate:newdate];
    
    return currentTime;
}


/**
 * 比较2个时间 返回：YES，date1<=date2   NO，date1>date2
 */
- (BOOL)DateCompare:(NSString *)date1 date2:(NSString *)date2 WithFormat:(NSString *)Format
{
    NSDateFormatter *inputFormatter = [[NSDateFormatter alloc] init];
    [inputFormatter setDateFormat:Format];
    NSDate* Date1 = [inputFormatter dateFromString:date1];
    NSDate* Date2 = [inputFormatter dateFromString:date2];
    
    NSComparisonResult result = [Date1 compare:Date2];
    NSLog(@"date1 : %@, date2 : %@", Date1, Date2);
    if (result == NSOrderedDescending)
    {
        // Date1  is in the future
        return NO;
    }
    else
    {
        // Date1 is in the past/Both dates are the same
        return YES;
    }
}

/**
 * 比较2个时间 返回：YES，date1<=date2   NO，date1>date2
 */
- (BOOL)DateCompare:(NSString *)date1 date2:(NSString *)date2
{
    // 这里写中文年月日返回不正确，改为-
    return [self DateCompare:date1 date2:date2 WithFormat:@"yyyy-MM-dd"];
}


/** 判断传入时间是否未来时间*/
- (BOOL)isTimeInFuture:(NSString *)strData
{
    NSString *nowStr = [self currentDateAndTimeStr];

    return [self DateCompare:nowStr date2:strData WithFormat:@"yyyy-MM-dd HH:mm:ss"];;
}

/** 判断时间戳时间对比当前时间过期*/
- (BOOL)isTokenExpiry:(NSString *)tokenExpiryDate
{
    // 当前时间戳
    NSDate* date = [NSDate dateWithTimeIntervalSinceNow:0];//获取当前时间0秒后的时间
    NSTimeInterval time=[date timeIntervalSince1970]*1000;// *1000 是精确到毫秒，不乘就是精确到秒
    NSString *timeString = [NSString stringWithFormat:@"%.0f", time];
    
    NSInteger timeNow = [timeString integerValue];
    NSInteger timeExpir = [tokenExpiryDate integerValue];
    
    return timeNow > timeExpir;
}

/**
 * 比较2个时间，精确到时 返回：YES，date1<date2   NO，date1>=date2
 */
- (BOOL)DateFullCompare:(NSString *)date1 date2:(NSString *)date2
{
    NSDateFormatter *inputFormatter = [[NSDateFormatter alloc] init];
    [inputFormatter setDateFormat:@"yyyy-MM-dd"];
    NSDate* Date1 = [inputFormatter dateFromString:date1];
    NSDate* Date2 = [inputFormatter dateFromString:date2];
    
    NSComparisonResult result = [Date1 compare:Date2];
    NSLog(@"date1 : %@, date2 : %@", Date1, Date2);
    if (result == NSOrderedDescending)
    {
        // Date1  is in the future
        return NO;
    }
    else
    {
        // Date1 is in the past/Both dates are the same
        return YES;
    }
}

/**
 *   返回需要转换时间的   NSString
 */
- (NSString *)dateStringFromDate:(NSDate *)date WithFormat:(NSString *)format
{
    NSDateFormatter *formater = [[NSDateFormatter alloc] init];
    [formater setDateFormat:format];
    NSTimeZone* timeZone = [NSTimeZone timeZoneWithName:@"Asia/Shanghai"];
    [formater setTimeZone:timeZone];
    
    return [formater stringFromDate:date];
}



/**
 *   返回需要转换时间的   NSString
 */
- (NSString *)dateStringFromDate:(NSDate *)date
{
    NSTimeZone* timeZone = [NSTimeZone timeZoneWithName:@"UTC"];
    
    NSDateFormatter *formatter=[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    [formatter setTimeZone:timeZone];
    NSString * timeString = [formatter stringFromDate:date];
    
    return timeString;
}

/**
 *   返回需要转换时间的   NSString
 */
- (NSString *)dateStringFromDateMs:(NSDate *)date
{
    NSTimeZone* timeZone = [NSTimeZone timeZoneWithName:@"UTC"];
    
    NSDateFormatter *formatter=[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss.SSS"];
    [formatter setTimeZone:timeZone];
    NSString * timeString = [formatter stringFromDate:date];
    
    return timeString;
}


/**  将时间戳转换成时间*/
- (NSString *)getTimeFromTimestamp:(NSInteger)time
{
    NSString *strTime = [NSString stringWithFormat:@"%ld",time];
    NSInteger realTime ;
    if(strTime.length >= 13)
    {
        strTime = [strTime substringToIndex:10];
        realTime = [strTime integerValue];
    }else
    {
        realTime = time;
    }
    
    
    //将对象类型的时间转换为NSDate类型
    NSDate * myDate=[NSDate dateWithTimeIntervalSince1970:realTime];
    NSDateFormatter * formatter=[[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"YYYY-MM-dd"];
    //将时间转换为字符串
    NSString *timeStr=[formatter stringFromDate:myDate];
    return timeStr;
}

/**  将时间戳转换成时间  精确到时分秒*/
- (NSString *)getTimeFromTimestamp2:(NSInteger)time
{
    NSString *strTime = [NSString stringWithFormat:@"%ld",time];
    NSInteger realTime ;
    if(strTime.length >= 13)
    {
        strTime = [strTime substringToIndex:10];
        realTime = [strTime integerValue];
    }else
    {
        realTime = time;
    }

    //将对象类型的时间转换为NSDate类型
    NSDate * myDate=[NSDate dateWithTimeIntervalSince1970:realTime];
    NSDateFormatter * formatter=[[NSDateFormatter alloc]init];
    [formatter setDateFormat:@"YYYY-MM-dd HH:mm:ss"];
    //将时间转换为字符串
    NSString *timeStr=[formatter stringFromDate:myDate];
    return timeStr;
}

/** 时间转为时间戳*/
- (NSString *)getTimestampFromTime:(NSString *)timeString{

    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"YYYY-MM-dd HH:mm:ss"];
    //设置时区
    NSTimeZone* timeZone = [NSTimeZone timeZoneWithName:@"Asia/Shanghai"];
    [formatter setTimeZone:timeZone];

    NSDate *date=[formatter dateFromString:timeString];
    // 时间转时间戳的方法:
    NSString *timeSp = [NSString stringWithFormat:@"%ld", (long)[date timeIntervalSince1970]];

    return timeSp;
}

/** 处理请求的开始时间参数*/
- (NSString *)startTimeString:(NSString *)text
{
    return [NSString stringWithFormat:@"%@T00:00:00.000Z",text];
}

/** 处理请求的结束时间参数*/
- (NSString *)endTimeString:(NSString *)text
{
    return [NSString stringWithFormat:@"%@T23:59:59.000Z",text];
}


/**
 *  当前时间：年-月-日 时:分:秒
 */
- (NSDate *)currentDateAndTime
{
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    NSString *currentTime = [formatter stringFromDate:[NSDate date]];
    
    return [self dateByTimeString2:currentTime];
}


/**
 *  当前时间：年-月-日 时:分:秒
 */
- (NSDate *)currentDateAndTimeMs
{
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss.SSS"];
    NSString *currentTime = [formatter stringFromDate:[NSDate date]];
    
    return [self dateByTimeString2:currentTime];
}


/**
 *  当前时间：年-月-日 时:分:秒
 */
- (NSString *)currentDateAndTimeStr
{
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    NSString *currentTime = [formatter stringFromDate:[NSDate date]];
    
    return currentTime;
}


/**
 *  当前时间：年-月-日 时:分:秒.毫秒
 */
- (NSString *)currentDateAndTimeMsStr
{
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss.SSS"];
    NSString *currentTime = [formatter stringFromDate:[NSDate date]];
    
    return currentTime;
}


/**
 *  按照输入的格式 将字符串转成NSDate
 */
- (NSDate *)dateByTimeString:(NSString *)string WithFormat:(NSString *)format
{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:format];
    NSDate *date = [dateFormatter dateFromString:string];
    return date;
}




/**
 *  将年月日 时分秒 格式字符串转成NSDate
 */
- (NSDate *)dateByTimeString2:(NSString *)string
{
    return [self dateByTimeString2:string withSeparateStr:@" "];
}


/**
 *  将年月日 时分秒 格式字符串转成NSDate
 */
- (NSDate *)dateByTimeString2:(NSString *)string withSeparateStr:(NSString *)separateStr
{
    if (string.length < 1) {
        return nil;
    }
    
    NSArray *arrayOrign = [string componentsSeparatedByString:separateStr];
    
    // 只取年月日、时分秒
    NSString *stringOrign = [NSString stringWithFormat:@"%@ %@",arrayOrign[0],arrayOrign[1]];
    
    // 容错
    if(stringOrign.length < 17)
    {
        return nil;
    }
    
    NSString *stringPoint = [stringOrign substringWithRange:NSMakeRange(4, 1)];
    
    if([stringPoint isEqualToString:@"/"])
    {
        stringOrign = [stringOrign stringByReplacingOccurrencesOfString:@"/" withString:@"-"];
    }
    
    // 取时间
    NSString *timeStr = [stringOrign substringWithRange:NSMakeRange(stringOrign.length - 8, 8)];
    // 取日期
    NSString *dateStr = [stringOrign substringWithRange:NSMakeRange(0, stringOrign.length - 9)];
    
    NSArray *arrayDate = [dateStr componentsSeparatedByString:@"-"];
    
    NSMutableArray *arrayCompleteDate = [[NSMutableArray alloc] init];
    
    for(int i=0; i<arrayDate.count ;i++)
    {
        NSString *str = arrayDate[i];
        
        // 处理月份、日期仅为一位，在其前面补0
        if(str.length <2)
        {
            str = [NSString stringWithFormat:@"0%@",str];
        }
        
        [arrayCompleteDate addObject:str];
    }
    
    // 拼接成yyyy-MM-dd HH:mm:ss 格式字符串
    NSString *completeDateString = [NSString stringWithFormat:@"%@-%@-%@ %@",arrayCompleteDate[0],
                                    arrayCompleteDate[1],
                                    arrayCompleteDate[2],
                                    timeStr];
    
    
    
    
    // 容错
    if(completeDateString.length < 19)
    {
        return nil;
    }
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];

    [dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
 
    NSDate *date = [dateFormatter dateFromString:completeDateString];
   
    //将转换回来的对象手动加上8小时，回到北京时间
    NSDate *date2 = [date dateByAddingTimeInterval:8 * 60 * 60];
    
    return date2;
}





/**
校验身份证号码是否正确 返回BOOL值

@param idCardString 身份证号码
@return 返回BOOL值 YES or NO
*/
- (BOOL)verifyIDCardString:(NSString *)idCardString {
    NSString *regex = @"^[1-9]\\d{5}(18|19|([23]\\d))\\d{2}((0[1-9])|(10|11|12))(([0-2][1-9])|10|20|30|31)\\d{3}[0-9Xx]$";
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"SELF MATCHES %@",regex];
    BOOL isRe = [predicate evaluateWithObject:idCardString];
    if (!isRe) {
         //身份证号码格式不对
        return NO;
    }
    //加权因子 7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2
    NSArray *weightingArray = @[@"7", @"9", @"10", @"5", @"8", @"4", @"2", @"1", @"6", @"3", @"7", @"9", @"10", @"5", @"8", @"4", @"2"];
    //校验码 1, 0, 10, 9, 8, 7, 6, 5, 4, 3, 2
    NSArray *verificationArray = @[@"1", @"0", @"10", @"9", @"8", @"7", @"6", @"5", @"4", @"3", @"2"];
    
    NSInteger sum = 0;//保存前17位各自乖以加权因子后的总和
    for (int i = 0; i < weightingArray.count; i++) {//将前17位数字和加权因子相乘的结果相加
        NSString *subStr = [idCardString substringWithRange:NSMakeRange(i, 1)];
        sum += [subStr integerValue] * [weightingArray[i] integerValue];
    }
    
    NSInteger modNum = sum % 11;//总和除以11取余
    NSString *idCardMod = verificationArray[modNum]; //根据余数取出校验码
    NSString *idCardLast = [idCardString.uppercaseString substringFromIndex:17]; //获取身份证最后一位
    
    if (modNum == 2) {//等于2时 idCardMod为10  身份证最后一位用X表示10
        idCardMod = @"X";
    }
    if ([idCardLast isEqualToString:idCardMod]) { //身份证号码验证成功
        return YES;
    } else { //身份证号码验证失败
        return NO;
    }
}

/**
 验证码手机号

 @param mobileNum 手机号
 @return YES 通过 NO 不通过
 */
- (BOOL)validateContactNumber:(NSString *)mobileNum
{
    /**
     * 手机号码:
     * 13[0-9], 14[5,7], 15[0, 1, 2, 3, 5, 6, 7, 8, 9], 16[6], 17[5, 6, 7, 8], 18[0-9], 170[0-9], 19[89]
     * 移动号段: 134,135,136,137,138,139,150,151,152,157,158,159,182,183,184,187,188,147,178,1705,198
     * 联通号段: 130,131,132,155,156,185,186,145,175,176,1709,166
     * 电信号段: 133,153,180,181,189,177,1700,199
     */
    NSString *MOBILE = @"^1(3[0-9]|4[57]|5[0-35-9]|6[6]|7[05-8]|8[0-9]|9[89])\\d{8}$";

    NSString *CM = @"(^1(3[4-9]|4[7]|5[0-27-9]|7[8]|8[2-478]|9[8])\\d{8}$)|(^1705\\d{7}$)";
   
    NSString *CU = @"(^1(3[0-2]|4[5]|5[56]|66|7[56]|8[56])\\d{8}$)|(^1709\\d{7}$)";

    NSString *CT = @"(^1(33|53|77|8[019]|99)\\d{8}$)|(^1700\\d{7}$)";
    
    /**
     * 大陆地区固话及小灵通
     * 区号：010,020,021,022,023,024,025,027,028,029
     * 号码：七位或八位
     */
   // NSString * PHS = @"^0(10|2[0-5789]|\\d{3})\\d{7,8}$";
    
    NSPredicate *regextestmobile = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", MOBILE];
    NSPredicate *regextestcm = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", CM];
    NSPredicate *regextestcu = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", CU];
    NSPredicate *regextestct = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", CT];
   // NSPredicate *regextestPHS = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", PHS];
    
    if(([regextestmobile evaluateWithObject:mobileNum] == YES)
       || ([regextestcm evaluateWithObject:mobileNum] == YES)
       || ([regextestct evaluateWithObject:mobileNum] == YES)
       || ([regextestcu evaluateWithObject:mobileNum] == YES)) {
        return YES;
    } else {
        return NO;
    }
}

/**
通过图片Data数据第一个字节 来获取图片扩展名

@param data 图片数据
@return 返回NSString *字符串值
*/
- (NSString *)contentTypeForImageData:(NSData *)data {
    uint8_t c;
    [data getBytes:&c length:1];
    switch (c) {
        case 0xFF:
            return @"jpeg";
        case 0x89:
            return @"png";
        case 0x47:
            return @"gif";
        case 0x49:
        case 0x4D:
            return @"tiff";
        case 0x52:
            if ([data length] < 12) {
                return nil;
            }
            NSString *testString = [[NSString alloc] initWithData:[data subdataWithRange:NSMakeRange(0, 12)] encoding:NSASCIIStringEncoding];
            if ([testString hasPrefix:@"RIFF"] && [testString hasSuffix:@"WEBP"]) {
                return @"webp";
            }
            return nil;
    }
    return nil;
}

/**
UIImage转为NSString

@param image 图片数据
@return 返回NSString *字符串值
*/
- (NSString *)UIImageToBase64Str:(UIImage *) image{
    NSData *data = UIImageJPEGRepresentation(image, 1.0f);
    NSString *encodedImageStr = [data
                                 base64EncodedStringWithOptions:NSDataBase64Encoding64CharacterLineLength];
    return encodedImageStr;
}



/**
NSDictionary转为Json格式的NSString

@param dict 字典
@return 返回NSString *字符串
*/
- (NSString *)getJsonStringWithDic:(NSDictionary *)dict
{
    NSError*error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dict options:NSJSONWritingPrettyPrinted error:&error];
    NSString*jsonString;
    if(!jsonData) {
        NSLog(@"%@",error);
    }else{
        jsonString = [[NSString alloc]initWithData:jsonData encoding:NSUTF8StringEncoding];
    }
    NSMutableString *mutStr = [NSMutableString stringWithString:jsonString];
    NSRange range = {0,jsonString.length};
    //去掉字符串中的空格
    [mutStr replaceOccurrencesOfString:@" " withString:@"" options:NSLiteralSearch range:range];
    NSRange range2 = {0,mutStr.length};
    //去掉字符串中的换行符
    [mutStr replaceOccurrencesOfString:@"\n" withString:@"" options:NSLiteralSearch range:range2];
    return mutStr;
}



/** 去空格 处理传递给JS的字符串*/
- (NSString *)noWhiteSpaceString:(NSString *)newString {
  
  // 去除掉首尾的空白字符和换行字符
    newString = [newString stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    newString = [newString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    newString = [newString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
  // 去除掉首尾的空白字符和换行字符使用
    newString = [newString stringByReplacingOccurrencesOfString:@" " withString:@""];
  // 可以去掉空格，注意此时生成的strUrl是autorelease属性的，所以不必对strUrl进行release操作！
    return newString;
}


#pragma mark - 用户权限
/** 查询所有用户权限*/
- (void)updatePermissions
{
//    [self.arrayMenuRights removeAllObjects];
//    NSArray *arrMenu = [MDMenuInfo findAll];
//    if(arrMenu)
//    {
//        [self.arrayMenuRights addObjectsFromArray: [arrMenu valueForKey:@"resourcePath"] ];
//    }
}

/** 判断功能权限是否允许
 *  PWAPP_AdminSet:开启管理员设置
 *  PWAPP_DZ_TaskRecord：倒闸操作票记录
 *  PWAPP_DZ_Task_Offline：离线倒闸操作票
 *  PWAPP_DZ_Task_Online：在线倒闸操作票
 *  PWAPP_FW_GraphCreateTask：图形开票
 *  PWAPP_FW_GraphDesign：图形维护
 *  PWAPP_FW_GraphOper：图形操作
 *  PWAPP_FW_KeyOper：钥匙操作
 *  PWAPP_FW_Online：在线防误
 *  PWAPP_FW_UnlockRecord：防误操作记录
 *  PWAPP_KeyStudy 钥匙自学
 *  PWAPP_LockCheck 锁码检测
 *  PWAPP_RFIDCollect 锁码采集
 *  PWAPP_SK_Device 设备列表
 *  PWAPP_SK_Map 设备地图
 */
- (BOOL)IsPermissionsAllow:(NSString *)function
{
    
    if(self.arrayMenuRights.count < 1)
    {
        return NO;
    }
       
    if([self.arrayMenuRights containsObject:function])
    {
        return YES;
    }else
    {
        return NO;
    }
}

#pragma mark - 用户数据存取
/** 是否需要临时授权任务相关的设备，支持在线解锁（不需要开票）
 */
- (BOOL)IsJSQTask_OnlineUnlock
{
//    if( [USER_INFOR.isOnlineUnlock integerValue] == [JSQTask_OnlineUnlock_YES integerValue])
//    {
//        return YES;
//    }else
//    {
//        return NO;
//    }
    return YES;
}



#pragma mark - 蓝牙
/** 十进制字符串转十六进制字符串 字节数，不够字节数在前面补0*/
- (NSString *)string_10_to_string_16:(NSString *)strSource
                           byteCount:(NSInteger)byteCount
{
    NSInteger length = strSource.length;
    NSInteger decimal = [strSource integerValue];
    NSString *hex =@"";
    NSString *letter;
    NSInteger number;
    for (int i = 0; i<length; i++) {
        
        number = decimal % 16;
        decimal = decimal / 16;
        switch (number) {
                
            case 10:
                letter =@"A"; break;
            case 11:
                letter =@"B"; break;
            case 12:
                letter =@"C"; break;
            case 13:
                letter =@"D"; break;
            case 14:
                letter =@"E"; break;
            case 15:
                letter =@"F"; break;
            default:
                letter = [NSString stringWithFormat:@"%ld", (long)number];
        }
        hex = [letter stringByAppendingString:hex];
        if (decimal == 0) {
            
            break;
        }
    }
    
    
    if(hex.length < byteCount)
    {
        NSInteger countFill_0 = byteCount - hex.length;
        
        for(NSInteger j=0;j< countFill_0;j++)
        {
            hex = [NSString stringWithFormat:@"0%@",hex];
        }
    }
    
    return hex;
}

- (NSString *)dataToString:(NSData *)data {
    Byte *bytes = (Byte *)[data bytes];
    NSMutableString *hexStr = [NSMutableString string];
    @autoreleasepool {
        for (int i = 0; i < [data length]; i++) {
            NSString *newHexStr = [NSString stringWithFormat:@"%02X",bytes[i]]; ///16进制数
            [hexStr appendString:newHexStr];
        }
    }
    return hexStr;
}


#pragma mark - 计算 - - - - - - - - - - - - - - - - - - -
/**
 * 计算UILabel高度
 */
- (CGFloat)calLabelHeight:(UIFont *)fontSize andStr:(NSString *)str floatWidth:(float)floatWidth{
    
    NSDictionary *attribute = @{NSFontAttributeName: fontSize};
    
    CGSize retSize = [str boundingRectWithSize:CGSizeMake(floatWidth, 0)
                                       options:\
                      NSStringDrawingTruncatesLastVisibleLine |
                      NSStringDrawingUsesLineFragmentOrigin |
                      NSStringDrawingUsesFontLeading
                                    attributes:attribute
                                       context:nil].size;
    
    return retSize.height;
}

/**
 * 计算UILabel 宽度
 */
- (CGFloat)calLabelWidth:(UIFont *)fontSize andStr:(NSString *)str floatHeight:(float)floatHeight{
    
    NSDictionary *attribute = @{NSFontAttributeName: fontSize};
    
    CGSize retSize = [str boundingRectWithSize:CGSizeMake(0, floatHeight)
                                       options:\
                      NSStringDrawingTruncatesLastVisibleLine |
                      NSStringDrawingUsesLineFragmentOrigin |
                      NSStringDrawingUsesFontLeading
                                    attributes:attribute
                                       context:nil].size;
    
    return retSize.width;
}



#pragma mark - lazy load - - - - - - - - - - - - - - - -
/** arrayMenuRights 菜单权限列表*/
- (NSMutableArray *)arrayMenuRights
{
    if(!_arrayMenuRights)
    {
        _arrayMenuRights = [[NSMutableArray alloc] init];
    }
    return _arrayMenuRights;
}

@end
