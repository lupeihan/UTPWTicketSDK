/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothDecode.h
 生成日期：  16/8/24.
 作者：     卢沛翰
 文件说明： 蓝牙数据解析类，对蓝牙通讯响应结果解析，返回 NSMutableDictionary
 修改人：
 修改日期：
 ****************************************************************************************/

#import <Foundation/Foundation.h>

@interface BluetoothDecode : NSObject

// 蓝牙通讯解码类型，根据《解锁器与智能手持机通讯规约》4.5应用层命令详述
// 枚举，BL_X, X:代表文档对应命令编号
typedef NS_ENUM(NSInteger, BLDECODETYPE) {
    
    Other       = 0,    // 其他
    BL_2        = 2,    // 4.5.2	RFID锁码上传(0x0001)( 解锁器→智能手持机)
    BL_5        = 5,    // 4.5.5	收到操作指令应答(0x0004) ( 解锁器→智能手持机)
    BL_11       = 11,   // 4.5.11	解锁器复位命令应答(0x000A) (解锁器↔智能手持机)
    BL_15       = 15,   // 4.5.15	收到直接操作指令应答(0x000E) ( 解锁器→智能手持机)
    BL_41       = 41    // 4.5.41	收到对时命令应答(0x0103) (蓝牙锁具→智能手持机)

};

/** 通讯类型*/
@property (nonatomic,assign) BLDECODETYPE type;

/** 解锁器返回结果解析,参数:应答数据，应答类型*/
+ (NSMutableDictionary *)dataDecrypt:(NSString *)response Type:(BLDECODETYPE)type;



#pragma mark - 提供外部获取数据 - - - - - - - - - - - - - - - - - - - - -
/** 获取同步头*/
+ (NSString *)GetHead;
/** 获取版本号*/
+ (NSString *)GetVersion;
/** 获取帧长度*/
+ (NSString *)GetFrameLength;
/** 获取命令字*/
+ (NSString *)GetOrder;
/** 获取流水号*/
+ (NSString *)GetRunningNO;
/** 获取扩展头部长度*/
+ (NSString *)GetExpandHeadLength;
/** 获取CRC校验*/
+ (NSString *)GetCRC;
/** 获取扩展数据*/
+ (NSString *)GetExpandData;
/** 获取锁类型*/
+ (NSString *)GetLockType;
/** 获取RFID*/
+ (NSString *)GetRFID;


#pragma mark - commonDataDecrypt:(NSString *)response 方法返回字典key 说明
/*
 
 固定 - - - - - - - - - - - -
 head               = 同步头
 version            = 版本号
 FrameLength        = 帧长度
 order              = 命令
 runningNO          = 流水号
 ExpandHeadLength   = 扩展头部长度
 CRC                = CRC校验码
 
 非固定 - - - - - - - - - - - -
 ExpandData         = 扩展数据字符串
 
 */


@end
