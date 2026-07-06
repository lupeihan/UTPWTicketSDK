/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothUtil.h
 生成日期：  16/8/23.
 作者：     卢沛翰
 文件说明： 蓝牙开发辅助类
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>
#import "DefineBlueData.h"

@interface BluetoothUtil : NSObject


typedef union
{
    uint16_t Word;        //例如0x1234;
    struct
    {
        uint8_t Low;    //0x34
        uint8_t High;    //0x12
    }Bytes;
}BYTEWORD;


#pragma mark - 取硬件设备对应数据 - - - - - - - - - - - - - -

/**
 *  通过锁具ID码(十六进制)获取对应锁具名称
 *
 *  返回结果：   锁具类型 NSString
 */
+ (NSString *)selectLockTypeByID:(NSString *)hexID;

/**
 *  通过对应锁具名称获取对应锁具ID码(十六进制)
 *
 *  返回结果：   锁码
 */
+ (NSNumber *)selectLockTypeByName:(NSString *)name;

/**
 *  通过对应锁具类型码(十六进制)获取对应锁具类型名称
 *
 *  返回结果：   锁具类型名称
 */
+ (NSString *)selectLockNameByType:(NSString *)Type;

/**
 *  锁类型列表
 */
+ (NSMutableArray *)selectLockTypeList;

/** 支持开放规约的锁类型*/
+ (NSMutableArray *)selectOpenLockTypeList;

/**
 * 锁具子类型，主要针对“无线锁-高压带点显示闭锁装置（GSN2L）”，该锁具具备验电器功能又具备电编码锁的功能，两个功能都需要进行标定，因此该字节用来进行区分
 */
+ (NSMutableArray *)selectLockCilType;

/**
 *  通过锁具ID码(十六进制)获取对应操作属性
 *
 *  返回结果：   锁具类型 NSString
 */
+ (NSString *)selectOperationalAttributeByID:(NSString *)hexID;

/**
 *  设备所属公司缺省值 unitech
 */
+ (NSString *)getBlueLockConfignCompanyDefault;

/** 根据(十进制)锁属性查找锁类型,锁类型汇总（锁具类型映射表）*/
+ (NSString *)selectLocktypeListWithProperty:(NSString *)Property;


/** 锁类型汇总（锁具类型映射表）*/
+ (NSMutableDictionary *)selectLockTypeMapList;

#pragma mark - 数据转格式 - - - - - - - - - - - - - - - - -

/** 十六进制字符串转ASCII码，再转ASCII码对于字符*/
+ (NSString *)covertHexToString:(NSString *)string;

/** 十六进制字符串转十进制*/
+ (long)HexToDecimal:(NSString *)string;

/** 十进制转十六进制字符串 */
+ (NSString *)ToHexString:(long long int)tmpid;

/**
 *  字符串转成对应的十六进制
 *  先转ASCII码
 *  再转十六进制字符串
 */
+ (NSString *)stringToHex:(NSString *)string;

/**
 *  数字转十六进制，不足位数补0
 *  参数 number: 待转数字
 *  参数 length: 位数
 */
+ (NSString *)completeLengthForm:(int)number length:(int)length;

/**
 *  十六进制字符串补位，不足位数前面补0
 *  参数 string: 字符串
 *  参数 length: 位数
 */
+ (NSString *)completeStringForm:(NSString *)string length:(int)length;

/**
 *  十六进制字符串补位，不足位数后面补0
 *  参数 string: 字符串
 *  参数 length: 位数
 */
+ (NSString *)completeStringFormAfter:(NSString *)string length:(int)length;
#pragma mark - CRC - - - - - - - - - - - - - - - - -

/** 验证数据长度合法性，合法则返回YES*/
+ (BOOL)verifyData:(NSString *)response;

/** 验证CRC校验码 是否正确*/
+ (BOOL)verifyCRCCode:(NSString *)response;

/** 检查接收数据的CRC校验是否正确 */
+ (BOOL)CheckCRC16:(NSData *)data;
/**JSQ 规约 检查接收数据的CRC校验是否正确 */
+ (BOOL)JsqCheckCRC16:(NSData*)data;

/** 检查接收数据的和校验是否正确 */
+ (unsigned int)CRCSum:(NSData *)data;
/**
 *查表法CRC校验
 */
+ (unsigned short)CRC16:(NSData *)data;

#pragma mark - 数据辅助类---
/**
 *ASCII编码
 */
+ (NSData *)getASCIIDataFromString:(NSString *)nameStr withEndByte:(Byte)endByte;

/**
 *GB2312编码
 */
+ (NSData *)getGB2312DataFromString:(NSString *)nameStr withEndByte:(Byte)endByte;
+ (NSString *)getGB2312StringFromData:(NSData *)data;

/** 十六进制NSData转十进制字符串*/
+ (NSString *)data_to_string_10:(NSData *)data;

/**
 *十六进制字符串转十六进制data
 */
+ (NSData *)dataWithHexString:(NSString *)hexStr;

/**
 *时间十进制字符串转化成十六进制字符串
 */
+ (NSString*)timeStringFormHexString:(NSString *)timeString;

/**
 *时间十进制字符串转化成十进制字符串
 */
+ (NSString*)timeStringFormString:(NSString *)timeString;
/**
 *十六进制data转十六进制字符串
 */
+(NSString *)dataToHexString:(NSData *)data;

/**
 *十六进制字符串转十六进制data
 */
+ (NSData *)stringToHexData:(NSString*)string;

/**
 *时间十六进制DATA转化成十进制字符串
 * timeString 格式为 yyMMddHHmmss
 * 例如 ： 12041A092626 --- 180426093838
 */
+ (NSString *)time16StringToTime10String:(NSData *)timeData;
#pragma mark - MD5---
/**
 *自学数据计算MD5码
 */
+ (NSString *) md5:(NSString *) input;


#pragma mark - 蓝牙锁具参数计算
/**
 * 根据蓝牙锁具电压计算电量百分比
 */
+ (NSString *)getVoltatePercent:(NSString *)voltageStr;

@end
