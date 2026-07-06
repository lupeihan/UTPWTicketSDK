/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothInstruction.h
 生成日期：  17/3/27.
 作者：     王芳
 文件说明：Est规约报文格式
 修改人：
 修改日期： 1D规约与Est规约报文格式一致
 ****************************************************************************************/

#import <Foundation/Foundation.h>
#import "BluetoothUtil.h"


// 蓝牙通讯编码类型，根据《解锁器与智能手持机通讯规约》4.5应用层命令详述
// 枚举，BL_X, X:代表文档对应命令编号
typedef enum : Byte {
    CMD_InitiateKey     = 0x01, // 电脑钥匙自学
    CMD_AuthorKey       = 0x02, // 传输操作票，临时授权票
    CMD_SendMutalData   = 0x6A, // 上位机系统下传多帧数据
    CMD_SendSingleData  = 0x6B, // 上位机系统下传单帧数据
    CMD_RecSingleData   = 0x6D, // 钥匙上传单帧数据
    CMD_Single_HistoryKey = 0x81, // 电脑钥匙追忆回传数据 单帧
    CMD_Stop_HistoryKey = 0x82, // 电脑钥匙中止回传(IRDA 使用)
    CMD_HistoryKey      = 0x84, // 电脑钥匙追忆回传数据
    CMD_OnlineResult      = 0x8C, // 电脑钥匙向主机汇报操作结果（实时回传）
} EST_CMD;

// 命令码 ， 根据《DNYS-1D电脑钥匙通讯规约V2.67》应用层命令详述
typedef enum : Byte {
    YD_CMD_InitiateKey     = 0x01, // 电脑钥匙自学
    YD_CMD_AuthorKey       = 0x02, // 传输操作票，临时授权票
} YD_CMD;

//功能码，Est规约与1D规约公用
typedef enum : Byte {
    FUNCTION_Ack              = 0x7F, // 确认ACK
    FUNCTION_Nak              = 0x00, // 不确认ACK
    FUNCTION_Link             = 0x11, // 新版本程序握手命令LINK，0x01（旧的也支持）
    FUNCTION_SendSingleData   = 0x02, // 其他设备下传单帧数据命令
    FUNCTION_RecSingleData    = 0x04, // 其他设备上传单帧数据命令
    FUNCTION_SendMutalInfo    = 0x06, // 其他设备下传多帧数据信息帧命令
    FUNCTION_RecMutalInfo     = 0x07, // 其他设备上传多帧数据信息帧命令
    FUNCTION_SendMutalData    = 0x03, // 其他设备下传多帧数据数据帧命令
    FUNCTION_RecMutalData     = 0x05, // 其他设备上传多帧数据数据帧命令
    
    //1D规约多的功能码
    FUNCTION_Ticket_Link      = 0xfd, //导票握手命令
    FUNCTION_CDMA_Link        = 0x08, //CDMA链路层命令
    FUNCTION_Pair_Time        = 0x23, //其他设备下传单帧透传数据命令
    
} FUNCTION;

/**
 *   LinkFeatureByte ： 0x00 : 上行连接有自学版本号检查
 0x01 : 下行连接有自学版本号检查
 0x02 : 上行连接无自学版本号检查
 0x03 : 下行连接无自学版本号检查
 */
typedef enum : Byte {
    LINK_RecDetection   = 0x00,
    LINK_SendDetection   = 0x01,
    LINK_RecNoDetection   = 0x02,
    LINK_SendNoDetection   = 0x03,
} LINKFEATURE;

/** 首段*/
static Byte const FIRSTSECTION = 0x00;

static NSInteger const HISTORYOPERATIONLENGTH = 33;

@interface BluetoothInstruction : NSObject

@property (nonatomic, assign) Byte cmd;
@property (nonatomic, assign) Byte function;
@property (nonatomic, strong) NSData *allData;
@property (nonatomic, strong) NSData *bodyData;
@property (nonatomic, assign) NSInteger bodyLength;

/**
 *解析接收的字节
 */
+ (instancetype)initWithByteData:(NSData*)data;

/**
 * 确认ACK
 */
+ (instancetype) ACKFrame:(Byte)cmd taskNo:(Byte)taskNo otherData:(NSData *)otherData;

/**
 * 不确认NAK
 */
+ (instancetype) NAKFrame:(Byte)cmd ErrorCode:(Byte)ErrorCode taskNo:(Byte)taskNo otherData:(NSData *)otherData;

/*
 *校时LINK：
 */
+ (instancetype) PairTimeFrame;
/**
 *握手LINK
 */
+ (instancetype) LinkFrame:(Byte)LinkFeatureByte  synchronousVersionData:(NSData *)synchronousVersionData;

/**
 *信息帧 （其他设备下传多帧数据信息帧命令）
 */
+ (instancetype)InformationFrame:(Byte)cmd SectionFlag:(Byte)SectionFlag data:(NSData *)data;

/**
 *数据帧 （其他设备下传多帧数据数据帧命令）
 */
+ (instancetype)DataFrame:(Byte)cmd FrameNo:(NSUInteger)FrameNo data:(NSData *)data;

/**单帧格式
 */
+ (instancetype)SingleFrame:(Byte)cmd data:(NSData *)data;

/**升级帧格式
 *接收升级文件是以256字节为一帧处理，文件为256的整数倍
 */
+ (instancetype)UpgradeFrame:(NSData *)data;



@end
