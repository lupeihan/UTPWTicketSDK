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


#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>



@interface Util : NSObject


/**
 *  单例
 */
+ (Util *)share;

#pragma - mark MD5加密
/** md5加密*/
- (NSString *)md5HashToLower32Bit:(NSString *)str;

#pragma mark - 判断网络
/**
 * 判断是否有网络，有则返回YES，无则返回NO
 */
- (BOOL)netAvailable;

#pragma mark - 系统信息 - - - - - - - - - - - - - - - - - - - -
/** 获取当前VC*/
- (UIViewController *)getCurrentVC;

- (UIViewController *)_topViewController:(UIViewController *)vc;
/** 获取APP版本号*/
- (NSString *)getAPPVersion;

/** 获取APP测试版本号*/
- (NSString *)getAPPBetaVersion;

/** 密码：年+月*2+日*3 */
- (NSString *)getUTPassword;

/** 校验动态密码
 *  规则：按照当前年月日8位数换算，每位乘以2，超过十位的留个位数拼接。
 *  例子1：20201014-------------》40402028
 *  例子2：20200928---------------》40400846
 */
- (BOOL)verityDynamicPassword:(NSString *)pwd;

/*
 *  函数功能:      通过 keychain 获取用户UDID
 *  若之前未存过，则生成一个并进行保存
 *
 */
- (NSString *)selectUUID;

/**
 *  生成GUID
 */
- (NSString*)stringWithUUID;


#pragma mark - 文件管理 - - - - - - - - - - - - - - - - - - - -
/** 创建文件夹*/
- (void)createFolder:(NSString *)path;

#pragma mark SVG文件管理
/** 判断本地保存的SVG文件是否已有
 */
- (BOOL)isLocalHasLastSVGFile:(NSString *)svgFileName;

/** 删除本地多余的SVG文件*/
- (void)deleteLocalSVGFile:(NSString *)svgFileName;

/** 删除本地所有的SVG文件*/
- (void)deleteAllLocalSVGFile;

/** 保存SVG文件*/
- (NSString *)saveSVGFile:(NSString *)svgContent fileName:(NSString *)fileName;

/** 获取svg文件所在的物理路径*/
- (NSString *)getSVGRealFilePath:(NSString *)svgFileName;

/** 获取本地存储的SVG文件列表*/
- (NSArray *)getSVGLocalFileList;

/** 删除文件*/
- (BOOL)deleFile:(NSString *)path;

#pragma mark - 查找数据 - - - - - - - - - - - - - - - - - - -
/** 通过文件名获取图片*/
//- (UIImage *)selectTypeImage:(NSString *)imgName;


#pragma mark - UI控件 - - - - - - - - - - - - - - - - - - -
/** 创建导航栏按钮*/
- (UIButton *)createNavigationItemButtonWithImage:(UIImage*)image Width:(float)width;

/** UITableView section标题*/
- (UILabel *)tableViewSectionTitle:(NSString *)text;





#pragma mark - 计算数据、数据处理 - - - - - - - - - - - - - - - -
/**
 * 计算字符串宽度
 *
 * fontSize 字体大小
 * height   高度
 */
- (CGFloat)calculateRowWidth:(NSString *)string fontSize:(float)fontSize height:(float)height;



/** 数据处理，转为字典*/
- (NSDictionary *)AnalyDataWithJsonString:(NSString *)jsonString;

/** 数据处理，转为数组*/
- (NSArray *)AnalyDataWithJSONString:(NSString *)jsonString;

/** 数据处理，转为数组+字典*/
- (NSMutableArray *)AnalyDataWithResponseString:(NSString *)responseString;

/**
 * 数组转JSON字符串
 */
- (NSString *)arrayToJSONString:(NSArray *)array;

/**
 * 字典转JSON字符串
 */
- (NSString *)dicToJSONString:(NSDictionary *)dic;

/** model转化为字典*/
- (NSDictionary *)dicFromObject:(NSObject *)object;

//将可能存在model数组转化为普通数组
- (id)arrayOrDicWithObject:(id)origin;


/** model数组转字典数组*/
- (NSMutableArray *)arrayModel_Dictionary:(NSArray *)array;

#pragma - mark - HEX string 与 NSData 互转
/** HEX string 转data*/
- (NSData*)dataFormHexString:(NSString*)hexString;

/** data 转 hex string*/
- (NSString *)hexStringFromData:(NSData*)data;

/** 转换字典为json字符串*/
-(NSString *)convertToJsonData:(NSDictionary *)dict;



#pragma mark - 时间处理
/**
 *   返回   NSString  yyyy-MM-dd HH:mm:ss
 */
- (NSString *)stringTimeByDate:(NSDate *)date;
/** 当前时间戳*/
- (NSString *)getNowTimeTimestamp;
/** 当前时间*/
- (NSString*)getCurrentTimes;
/** 当前时间（精确到时分秒） */
- (NSString*)getCurrentTimes2;
/**
 *   返回   NSString XXXX年XX月XX日
 */
- (NSString *)stringTimeByDateY_M_D:(NSDate *)date;
/**
 *  十年后时间：年-月-日 时:分:秒
 */
- (NSString *)currentDateAndTime_10Years_Str;

/** 判断传入时间是否未来时间*/
- (BOOL)isTimeInFuture:(NSString *)strData;


/** 判断时间戳时间对比当前时间过期*/
- (BOOL)isTokenExpiry:(NSString *)tokenExpiryDate;

/**
 * 比较2个时间，精确到时 返回：YES，date1<date2   NO，date1>=date2
 */
- (BOOL)DateFullCompare:(NSString *)date1 date2:(NSString *)date2;

/**
 *   返回需要转换时间的   NSString
 */
- (NSString *)dateStringFromDate:(NSDate *)date WithFormat:(NSString *)format;

/**
 *   返回需要转换时间的   NSString
 */
- (NSString *)dateStringFromDateMs:(NSDate *)date WithFormat:(NSString *)format;

/**
 *   返回需要转换时间的   NSString
 */
- (NSString *)dateStringFromDate:(NSDate *)date ;

/**
 *   返回需要转换时间的   NSString
 */
- (NSString *)dateStringFromDateMs:(NSDate *)date ;

/**
 * 比较2个时间 返回：YES，date1<=date2   NO，date1>date2
 */
- (BOOL)DateCompare:(NSString *)date1 date2:(NSString *)date2 WithFormat:(NSString *)Format;

/**
 * 比较2个时间 返回：YES，date1<=date2   NO，date1>date2
 */
- (BOOL)DateCompare:(NSString *)date1 date2:(NSString *)date2;


/**  将时间戳转换成时间*/
- (NSString *)getTimeFromTimestamp:(NSInteger)time;


/**  将时间戳转换成时间  精确到时分秒*/
- (NSString *)getTimeFromTimestamp2:(NSInteger)time;

/** 时间转为时间戳*/
- (NSString *)getTimestampFromTime:(NSString *)timeString;

/** 处理请求的开始时间参数*/
- (NSString *)startTimeString:(NSString *)text;
/** 处理请求的结束时间参数*/
- (NSString *)endTimeString:(NSString *)text;

/**
 *  当前时间：年-月-日 时:分:秒
 */
- (NSDate *)currentDateAndTime;

/**
 *  当前时间：年-月-日 时:分:秒
 */
- (NSDate *)currentDateAndTimeMs;
/**
 *  当前时间：年-月-日 时:分:秒
 */
- (NSString *)currentDateAndTimeStr;
/**
 *  当前时间：年-月-日 时:分:秒.毫秒
 */
- (NSString *)currentDateAndTimeMsStr;

/**
 *  按照输入的格式 将字符串转成NSDate
 */
- (NSDate *)dateByTimeString:(NSString *)string WithFormat:(NSString *)format;
#pragma mark - 数据验证

/**
 校验身份证号码是否正确 返回BOOL值

 @param idCardString 身份证号码
 @return 返回BOOL值 YES or NO
 */
- (BOOL)verifyIDCardString:(NSString *)idCardString;

/**
校验手机号码是否正确 返回BOOL值

@param mobileNum 身份证号码
@return 返回BOOL值 YES or NO
*/
- (BOOL)validateContactNumber:(NSString *)mobileNum;

/**
通过图片Data数据第一个字节 来获取图片扩展名

@param data 图片数据
@return 返回NSString *字符串值
*/
- (NSString *)contentTypeForImageData:(NSData *)data;

/**
UIImage转为NSString

@param image 图片数据
@return 返回NSString *字符串值
*/
- (NSString *)UIImageToBase64Str:(UIImage *) image;


/**
NSDictionary转为Json格式的NSString

@param dict 字典
@return 返回NSString *字符串
*/
- (NSString *)getJsonStringWithDic:(NSDictionary *)dict;


/** 去空格 处理传递给JS的字符串*/
- (NSString *)noWhiteSpaceString:(NSString *)newString;



#pragma mark - 用户权限
/** 查询所有用户权限*/
- (void)updatePermissions;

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
 */
- (BOOL)IsPermissionsAllow:(NSString *)function;

/** 是否需要临时授权任务相关的设备，支持在线解锁（不需要开票）
 */
- (BOOL)IsJSQTask_OnlineUnlock;

#pragma mark - 蓝牙
/** 十进制字符串转十六进制字符串 字节数，不够字节数在前面补0*/
- (NSString *)string_10_to_string_16:(NSString *)strSource
                           byteCount:(NSInteger)byteCount;

- (NSString *)dataToString:(NSData *)data;



#pragma mark - 计算
/**
 * 计算UILabel高度
 */
- (CGFloat)calLabelHeight:(UIFont *)fontSize andStr:(NSString *)str floatWidth:(float)floatWidth;

/**
 * 计算UILabel 宽度
 */
- (CGFloat)calLabelWidth:(UIFont *)fontSize andStr:(NSString *)str floatHeight:(float)floatHeight;


@end
