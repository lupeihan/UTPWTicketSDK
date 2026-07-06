/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   JsqBluetoothInstruction.h
 生成日期：  18/4/25.
 作者：    王芳
 文件说明： 帧实体类 JSQ规约
 修改人：
 修改日期：
 ****************************************************************************************/

#import <Foundation/Foundation.h>
#import "JsqOptCommand.h"
#import "JsqLockOperDescHelper.h"



/** 蓝牙锁具操作类型*/
typedef NS_ENUM(NSInteger, BleLockOperatorTYPE) {
    
    type_BleLock_Close = 0,     // 0x00  闭锁
    
    type_BleLock_Open = 1,       // 0x01  解锁操作
    
    type_BleLock_TotalClose = 2,        // OxFE  总闭锁
    
    type_BleLock_AlwaysOpen = 3,        // 0xFC  常开
    
    type_BleLock_TouchClose = 4,        // 0x03  触发型闭锁
    
    type_BleLock_TotalOpen = 5        // 0xFF  总解锁
};


/** （蓝牙锁具）参数设置类型*/
typedef NS_ENUM(NSInteger, BleConfignTYPE) {
    
    type_BleLock_Location = 0,     // 0x1E  定位信息
    
    type_BleLock_Company = 1       // 0x1F  设备所属公司信息
    
};



@interface JsqBluetoothInstruction : NSObject

/** 版本号 4byte*/
@property (nonatomic,strong) NSData *version;
/** 帧长度 4byte*/
@property (nonatomic,assign) long frameLength;
/** 命令字 2byte*/
@property (nonatomic,assign) NSInteger cmd;
/** 流水号 2byte*/
@property (nonatomic,assign) NSInteger runningNO;
/** 扩展首部长度 2byte*/
@property (nonatomic,assign) NSInteger exHeadDataLength;
/** 扩展首部数据区*/
@property (nonatomic,strong) NSData *exHeadData;

/**
 *同步头 6byte
 */
@property (nonatomic, strong) NSData *head;
/**
 *帧数据区
 */
@property (nonatomic, strong) NSData *bodyData;
/**
 *CRC校验
 */
@property (nonatomic, strong) NSData *crcCheck;
/**
 *帧所有数据
 */
@property (nonatomic, strong) NSData *allData;


/**
 *解析接收的数据（已通过CRC检验的数据）
 */
- (instancetype)initWithData:(NSData*)data;

/**初始化报文格式
 * 同步头、功能码、报文长度（数据正文长度）、命令字、数据正文、校验码(不包括同步头和校验码本身)
 */
- (instancetype)initWithInstruction:(NSInteger)cmd exHeadBody:(NSData *)exHeadBody body:(NSData*)body;


/**初始化报文格式（蓝牙锁具操作调用）
 * 同步头、功能码、报文长度（数据正文长度）、命令字、数据正文、手持终端ID（新增）、校验码(不包括同步头和校验码本身)
 * 4a5351434f4d 312e3032 1600 0000  0200 0100 0027 c15c
 */
- (instancetype)initWithInstruction_BTLock:(NSInteger)cmd exHeadBody:(NSData *)exHeadBody body:(NSData*)body;



#pragma mark - 命令报文 ----

/** 4.5.1.3 RFID锁码上传应答(0x0002)( 智能手持机→解锁器)*/
+ (instancetype)sendGetCodeResponse;
/** 4.5.1.4    下发操作指令(0x0003)( 智能手持机→解锁器)*/
+ (instancetype)sendOperationOrderWithRFID:(NSString *)RFID
                                  LockType:(NSInteger)lockType
                                    needYd:(BOOL)needYd;
+ (instancetype)sendOperationOrder:(JsqOptCommand *)command;
/** 4.5.1.6    下发RFID非法(0x0005)( 智能手持机→解锁器)*/
+ (instancetype)sendRfidIllegalCmd;
/** 4.5.1.9     收到操作结果应答(0x0008) ( 智能手持机→解锁器) */
+ (instancetype)sendOperationResultResponse;

/** 4.5.1.10   解锁器复位命令(0x0009) ( 智能手持机→解锁器)*/
+ (instancetype)sendResetUnlocker;
/** 4.5.1.12 获取软件版本(0x000B)( 智能手持机→解锁器)*/
+ (instancetype)sendGetSoftVersion;
/** 4.5.1.14     下发直接操作指令(0x000D) ( 智能手持机→解锁器) */
+ (instancetype)sendOperationOrderWithLockType:(NSInteger)lockType;

/** 4.5.2.11   查询验电命令(0x0300) ( 智能手持机→蓝牙GYD-1B验电器)*/
+ (instancetype)sendCheckElectric;
/** 4.5.2.13    修改设备蓝牙名称命令(0x0302) (智能手持机→蓝牙GYD-1B验电器)*/
+ (instancetype)sendRenameBt:(NSString *)btName;
/** 4.5.2.15    验电标定命令(0x0304) (智能手持机→蓝牙GYD-1B验电器)*/
+ (instancetype)sendCalibrationCmd;
+ (instancetype)sendRenameJSQ:(NSString *)btName;

#pragma mark -  传票操作 ---
/**4.5.1.26 传票信息帧 （其他设备下传多帧数据信息帧命令） */
+ (instancetype) JsqInformationFrame:(NSData *)infoData;
/**4.5.1.28 传票数据帧 （其他设备下传多帧数据数据帧命令） */
+ (instancetype) JsqDataFrame:(NSInteger)index totalFrame:(NSInteger)totalFrame FrameNo:(NSInteger)FrameNo ticketData:(NSData *)ticketData;

#pragma mark -  回传票操作 ---
/**4.5.1.30 操作追忆信息获取*/
+ (instancetype)JSQGetRecallData:(NSInteger)ticketIndex;
/**4.5.1.33 操作追忆信息上报信息帧应答*/
+ (instancetype)JSQRecallInfoFrameACk:(NSInteger)ticketIndex;
/**4.5.1.35 操作追忆信息上报数据帧应答*/
+ (instancetype)JSQRecallDataFrameACk:(NSInteger)ticketIndex;

#pragma mark - 解锁器程序下载 -----
/**4.5.1.38    解锁器程序下载开始*/
+ (instancetype)JSQDownloadBinFileInfoFrame:(NSData *)data;
/**4.5.1.40    解锁器应用程序下载数据*/
+ (instancetype)JSQDownloadBinFileDataFrame:(NSData *)data;
/**4.5.1.42    解锁器程序下载完毕*/
+ (instancetype)JSQDownloadBinFileFinish;
/**4.5.1.45    解锁器程序下载结果上报应答*/
+ (instancetype)JSQDownloadBinFileResultAck;

#pragma mark - 解锁器清票---
/**清除解锁器操作票 0x0039*/
+ (instancetype)JSQClearTicketCmd;

#pragma mark - 获取锁具状态---
/**获取锁具状态命令 0x003F
 */
+ (instancetype)JSQGetLockStateCmd;


#pragma mark - 新蓝牙锁具命令簇---

/** 4.5.5.1 查询锁具信息
 *  phoneID 手持终端ID（8字节,先高后低）
 */
+ (instancetype)sendCheckLockInfoWithPhoneID:(NSString *)phoneID;


/** 解析应答结果  4.5.5.2    查询锁具信息应答(0x0402)( 智能锁具→智能手持终端)*/
+ (void)bluetoothResponse_BL_CMD_04_02:(JsqBluetoothInstruction *)jsqBluetoothInstruction  successBlock:(void (^)( NSString *strPhoneUUID,  NSString *rfid,NSString *lockType, NSString *strLockElc))successBlock;



/** 4.5.5.7    获取锁具软件版本(0x040B) ( 智能手持终端→智能锁具)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 */
+ (instancetype)sendGetVersionWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID;

/** 4.5.5.11    秘钥验证握手指令(0x04fb)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  key_temp   认证秘钥(16字节)
 *  RFID 智能锁具ID(6字节,先高后低)
 */
+ (instancetype)sendShakeWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID key_temp:(NSString *)key_temp;


/** 4.5.5.9    下发蓝牙名称指令(0x040D)( 智能手持终端→智能锁具)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 *  Name：名称（中文时使用UrlEncode编码，即一个汉字占3个字节，最多可下发6个中文字符(共18个字节)。）
 */
+ (instancetype)sendBleNameWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID Name:(NSString *)Name;


/** 4.5.5.3    下发操作指令(0x0403)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  Time   校准时间(6 bytes,先高后低)
 *  RFID 智能锁具ID(6字节,先高后低)
 *   BleLockOperatorTYPE:操作类型
 */
+ (instancetype)sendOperationWithPhoneID:(NSString *)phoneID Time:(NSString *)Time RFID:(NSString *)RFID Operate:(BleLockOperatorTYPE)Operate;

/** 4.5.5.6    收到操作结果应答(0x0408)( 智能手持终端→智能锁具)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 */
+ (instancetype)ReceiveResultWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID;


/** 4.5.5.19   参数配置(0x0419)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 *   confignType 参数类型（1byte 先高后低）
 *   value 参数值（n byte 先高后低）
 */
+ (instancetype)confignBleLockWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID confignType:(BleConfignTYPE)confignType value:(NSString *)value;



/** 参数配置应答结果  4.5.5.20    查询锁具信息应答(0x042C)( 智能锁具→智能手持终端)*/
+ (void)bluetoothResponse_BL_CMD_04_1A:(JsqBluetoothInstruction *)jsqBluetoothInstruction  successBlock:(void (^)(NSString *strPhoneUUID,  NSString *rfid, int Result))successBlock;



/** 4.5.5.37   读取参数配置(0x042B)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 *   confignType 参数类型（1byte 先高后低）
 */
+ (instancetype)getConfignBleLockWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID confignType:(BleConfignTYPE)confignType;


/** 解析读取参数配置应答结果  4.5.5.38    查询锁具信息应答(0x042C)( 智能锁具→智能手持终端)*/
+ (void)bluetoothResponse_BL_CMD_04_2C:(JsqBluetoothInstruction *)jsqBluetoothInstruction  successBlock:(void (^)(NSString *strPhoneUUID,  NSString *rfid, int readResult,  NSString *confignType,NSString *value))successBlock;

@end
