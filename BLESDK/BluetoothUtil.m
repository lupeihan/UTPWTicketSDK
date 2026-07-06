/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothUtil.m
 生成日期：  16/8/23.
 作者：     卢沛翰
 文件说明： 蓝牙开发辅助类
 修改人：
 修改日期：
 ****************************************************************************************/
#import "BluetoothUtil.h"
// CRC校验
#import "CRCTool.h"
//MD5自学码
#import <CommonCrypto/CommonDigest.h>

// KEY 锁名
static NSString *keyName    =  @"LockName";
// KEY 锁类型码
static NSString *keyLockCode =  @"LockCode";

@interface BluetoothUtil()

@property (nonatomic,strong) NSMutableArray *arrayLockType;

@end

@implementation BluetoothUtil
 
/** 长度最少为22位 */
static int minimumLength = 22;
// CRC校验 - 2字节
int CRClength        = 2;

const uint8_t CrcTableH[256]=
{
    0x00,0x10,0x20,0x30,0x40,0x50,0x60,0x70,
    0x81,0x91,0xa1,0xb1,0xc1,0xd1,0xe1,0xf1,
    0x12,0x02,0x32,0x22,0x52,0x42,0x72,0x62,
    0x93,0x83,0xb3,0xa3,0xd3,0xc3,0xf3,0xe3,
    0x24,0x34,0x04,0x14,0x64,0x74,0x44,0x54,
    0xa5,0xb5,0x85,0x95,0xe5,0xf5,0xc5,0xd5,
    0x36,0x26,0x16,0x06,0x76,0x66,0x56,0x46,
    0xb7,0xa7,0x97,0x87,0xf7,0xe7,0xd7,0xc7,
    0x48,0x58,0x68,0x78,0x08,0x18,0x28,0x38,
    0xc9,0xd9,0xe9,0xf9,0x89,0x99,0xa9,0xb9,
    0x5a,0x4a,0x7a,0x6a,0x1a,0x0a,0x3a,0x2a,
    0xdb,0xcb,0xfb,0xeb,0x9b,0x8b,0xbb,0xab,
    0x6c,0x7c,0x4c,0x5c,0x2c,0x3c,0x0c,0x1c,
    0xed,0xfd,0xcd,0xdd,0xad,0xbd,0x8d,0x9d,
    0x7e,0x6e,0x5e,0x4e,0x3e,0x2e,0x1e,0x0e,
    0xff,0xef,0xdf,0xcf,0xbf,0xaf,0x9f,0x8f,
    0x91,0x81,0xb1,0xa1,0xd1,0xc1,0xf1,0xe1,
    0x10,0x00,0x30,0x20,0x50,0x40,0x70,0x60,
    0x83,0x93,0xa3,0xb3,0xc3,0xd3,0xe3,0xf3,
    0x02,0x12,0x22,0x32,0x42,0x52,0x62,0x72,
    0xb5,0xa5,0x95,0x85,0xf5,0xe5,0xd5,0xc5,
    0x34,0x24,0x14,0x04,0x74,0x64,0x54,0x44,
    0xa7,0xb7,0x87,0x97,0xe7,0xf7,0xc7,0xd7,
    0x26,0x36,0x06,0x16,0x66,0x76,0x46,0x56,
    0xd9,0xc9,0xf9,0xe9,0x99,0x89,0xb9,0xa9,
    0x58,0x48,0x78,0x68,0x18,0x08,0x38,0x28,
    0xcb,0xdb,0xeb,0xfb,0x8b,0x9b,0xab,0xbb,
    0x4a,0x5a,0x6a,0x7a,0x0a,0x1a,0x2a,0x3a,
    0xfd,0xed,0xdd,0xcd,0xbd,0xad,0x9d,0x8d,
    0x7c,0x6c,0x5c,0x4c,0x3c,0x2c,0x1c,0x0c,
    0xef,0xff,0xcf,0xdf,0xaf,0xbf,0x8f,0x9f,
    0x6e,0x7e,0x4e,0x5e,0x2e,0x3e,0x0e,0x1e };

//************************************************************
//*******               CRC 低字节表      *************
//************************************************************
const uint8_t CrcTableL[256]=
{
    0x00,0x21,0x42,0x63,0x84,0xa5,0xc6,0xe7,
    0x08,0x29,0x4a,0x6b,0x8c,0xad,0xce,0xef,
    0x31,0x10,0x73,0x52,0xb5,0x94,0xf7,0xd6,
    0x39,0x18,0x7b,0x5a,0xbd,0x9c,0xff,0xde,
    0x62,0x43,0x20,0x01,0xe6,0xc7,0xa4,0x85,
    0x6a,0x4b,0x28,0x09,0xee,0xcf,0xac,0x8d,
    0x53,0x72,0x11,0x30,0xd7,0xf6,0x95,0xb4,
    0x5b,0x7a,0x19,0x38,0xdf,0xfe,0x9d,0xbc,
    0xc4,0xe5,0x86,0xa7,0x40,0x61,0x02,0x23,
    0xcc,0xed,0x8e,0xaf,0x48,0x69,0x0a,0x2b,
    0xf5,0xd4,0xb7,0x96,0x71,0x50,0x33,0x12,
    0xfd,0xdc,0xbf,0x9e,0x79,0x58,0x3b,0x1a,
    0xa6,0x87,0xe4,0xc5,0x22,0x03,0x60,0x41,
    0xae,0x8f,0xec,0xcd,0x2a,0x0b,0x68,0x49,
    0x97,0xb6,0xd5,0xf4,0x13,0x32,0x51,0x70,
    0x9f,0xbe,0xdd,0xfc,0x1b,0x3a,0x59,0x78,
    0x88,0xa9,0xca,0xeb,0x0c,0x2d,0x4e,0x6f,
    0x80,0xa1,0xc2,0xe3,0x04,0x25,0x46,0x67,
    0xb9,0x98,0xfb,0xda,0x3d,0x1c,0x7f,0x5e,
    0xb1,0x90,0xf3,0xd2,0x35,0x14,0x77,0x56,
    0xea,0xcb,0xa8,0x89,0x6e,0x4f,0x2c,0x0d,
    0xe2,0xc3,0xa0,0x81,0x66,0x47,0x24,0x05,
    0xdb,0xfa,0x99,0xb8,0x5f,0x7e,0x1d,0x3c,
    0xd3,0xf2,0x91,0xb0,0x57,0x76,0x15,0x34,
    0x4c,0x6d,0x0e,0x2f,0xc8,0xe9,0x8a,0xab,
    0x44,0x65,0x06,0x27,0xc0,0xe1,0x82,0xa3,
    0x7d,0x5c,0x3f,0x1e,0xf9,0xd8,0xbb,0x9a,
    0x75,0x54,0x37,0x16,0xf1,0xd0,0xb3,0x92,
    0x2e,0x0f,0x6c,0x4d,0xaa,0x8b,0xe8,0xc9,
    0x26,0x07,0x64,0x45,0xa2,0x83,0xe0,0xc1,
    0x1f,0x3e,0x5d,0x7c,0x9b,0xba,0xd9,0xf8,
    0x17,0x36,0x55,0x74,0x93,0xb2,0xd1,0xf0};

+ (BluetoothUtil *)shareInstance
{
    static BluetoothUtil *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[BluetoothUtil alloc] init];
    });
    
    return _shareInstance;
}

#pragma mark - 外部调用方法 - - - - - - - - - - - - - - - - -
#pragma mark - 取硬件设备对应数据 - - - - - - - - - - - - - -
/**
 *  通过锁具ID码(十六进制)获取对应锁具名称
 *
 *  返回结果：   锁具类型 NSString
 */
+ (NSString *)selectLockTypeByID:(NSString *)hexID
{
   return [[self shareInstance] selectLockTypeByID:hexID];
}

/**
 *  锁类型列表
 */
+ (NSMutableArray *)selectLockTypeList
{
    return [[self shareInstance] selectLockTypeList];
}

/** 根据(十进制)锁属性查找锁类型,锁类型汇总（锁具类型映射表）*/
+ (NSString *)selectLocktypeListWithProperty:(NSString *)Property
{
    return [[self shareInstance]selectLocktypeListWithProperty:Property];
}

/** 锁类型汇总（锁具类型映射表）*/
+ (NSMutableDictionary *)selectLockTypeMapList
{
    return [[self shareInstance] selectLockTypeMapList];
}

/** 支持开放规约的锁类型*/
+ (NSMutableArray *)selectOpenLockTypeList
{
    return [[self shareInstance] selectOpenLockTypeList];
}

/**
 * 锁具子类型，主要针对“无线锁-高压带点显示闭锁装置（GSN2L）”，该锁具具备验电器功能又具备电编码锁的功能，两个功能都需要进行标定，因此该字节用来进行区分
 */
+ (NSMutableArray *)selectLockCilType
{
    return [[self shareInstance] selectLockCilType];
}

/**
 *  通过锁具ID码(十六进制)获取对应操作属性
 *
 *  返回结果：   锁具类型 NSString
 */
+ (NSString *)selectOperationalAttributeByID:(NSString *)hexID
{
    return [[self shareInstance] selectOperationalAttributeByID:hexID];
}


/**
 *  设备所属公司缺省值 unitech
 */
+ (NSString *)getBlueLockConfignCompanyDefault{
    return [[self shareInstance] getBlueLockConfignCompanyDefault];
}


#pragma mark - 数据转格式 - - - - - - - - - - - - - - - - -
/** 十六进制字符串转ASCII码，再转ASCII码对于字符*/
+ (NSString *)covertHexToString:(NSString *)string
{
    return [[self shareInstance] covertHexToString:string];
}

/** 十六进制字符串转十进制*/
+ (long)HexToDecimal:(NSString *)string
{
    return [[self shareInstance] HexToDecimal:string];
}

/** 十进制转十六进制字符串 */
+ (NSString *)ToHexString:(long long int)tmpid
{
    return [[self shareInstance] ToHexString:tmpid];
}

/**
 *  字符串转成对应的十六进制
 *  先转ASCII码
 *  再转十六进制字符串
 */
+ (NSString *)stringToHex:(NSString *)string
{
    return [[self shareInstance] stringToHex:string];
}

/**
 *  数字转十六进制，不足位数补0
 *  参数 number: 待转数字
 *  参数 length: 位数
 */
+ (NSString *)completeLengthForm:(int)number length:(int)length
{
  return [[self shareInstance]completeLengthForm:number length:length];
}

/**
 *  十六进制字符串补位，不足位数前面补0
 *  参数 string: 字符串
 *  参数 length: 位数
 */
+ (NSString *)completeStringForm:(NSString *)string length:(int)length
{
   return [[self shareInstance] completeStringForm:string length:length];
}


/**
 *  十六进制字符串补位，不足位数后面补0
 *  参数 string: 字符串
 *  参数 length: 位数
 */
+ (NSString *)completeStringFormAfter:(NSString *)string length:(int)length
{
    return [[self shareInstance] completeStringFormAfter:string length:length];
}

#pragma mark - CRC- - - - - - - - - - - - - - - - -
/** 验证数据长度合法性，合法则返回YES*/
+ (BOOL)verifyData:(NSString *)response
{
    return [[self shareInstance] verifyData:response];
}

/** 验证CRC校验码 是否正确*/
+ (BOOL)verifyCRCCode:(NSString *)response
{
  return [[self shareInstance] verifyCRCCode:response];
}

/** 验证CRC校验码 是否正确*/
+ (unsigned short)CRC16:(NSData *)data
{
    BYTEWORD CRCVal;
    uint8_t j=0;
    CRCVal.Word = 0;
    
    uint8_t byteArray[[data length]];
    [data getBytes:&byteArray length:[data length]];
    
    for (int i = 0; i<[data length]; i++)
    {
        Byte byte = byteArray[i];
        j = byte^CRCVal.Bytes.High;
        CRCVal.Bytes.High=CrcTableH[j]^CRCVal.Bytes.Low;
        CRCVal.Bytes.Low=CrcTableL[j];
    }
    
    return CRCVal.Word;
}
#pragma mark - 内部方法 - - - - - - - - - - - - - - - - -
//************************************************************
//*******               CRC 校验高字节表      *************
//************************************************************
/**
 *  通过锁具ID码(十六进制)获取对应锁具名称
 *
 *  返回结果：   锁具类型 NSString
 */
- (NSString *)selectLockTypeByID:(NSString *)hexID
{
    if(!hexID)
        return @"";
    if(hexID.length < 1)
        return @"";
    
    hexID = [hexID stringByReplacingOccurrencesOfString:@" " withString:@""];
        
    self.arrayLockType = [self selectLockTypeList];
    
    NSInteger count = self.arrayLockType.count;
    for(int i = 0; i< count; i++)
    {
        NSDictionary *dicLock = self.arrayLockType[i];
        
        NSString *Name = dicLock[keyName];
        NSString *LockCode = dicLock[keyLockCode];
        
        if([hexID isEqualToString:LockCode])
        {
            return Name;
        }
    }
    
    return @"未知锁类型";
}

/**
 *  通过对应锁具名称获取对应锁具ID码(十六进制)
 *
 *  返回结果：   锁码
 */
+ (NSNumber *)selectLockTypeByName:(NSString *)name
{
    if(!name)
        return @0;
    
    NSMutableArray *arrayLockType = [BluetoothUtil selectLockTypeList];
    
    if(  [[arrayLockType valueForKeyPath:keyName] containsObject:name] ){
        NSInteger index = [[arrayLockType valueForKeyPath:keyName] indexOfObject:name];
        NSDictionary *dicLock = arrayLockType[index];
        return dicLock[keyLockCode];
    }
    
    return @0;
}
/**
 *  通过对应锁具类型码(十六进制)获取对应锁具类型名称
 *
 *  返回结果：   锁具类型名称
 */
+ (NSString *)selectLockNameByType:(NSString *)Type
{
    if(!Type)
        return @"";
    
    NSMutableArray *arrayLockType = [BluetoothUtil selectLockTypeList];
    
    if(  [[arrayLockType valueForKeyPath:keyLockCode] containsObject:Type] ){
        NSInteger index = [[arrayLockType valueForKeyPath:keyLockCode] indexOfObject:Type];
        NSDictionary *dicLock = arrayLockType[index];
        return dicLock[keyName];
    }
    
    return @"";
}

/** 锁类型列表*/
- (NSMutableArray *)selectLockTypeList
{
//    if(USER_INFOR.statute_type == STATUTE_JSQ ||
//       USER_INFOR.statute_type == STATUTE_JSQ_BLE ){
//         return [self selectJSQLockTypeList];
//    }else{
//        return [self selectEstLockTypeList];
//    }
    
    
    return [self selectJSQLockTypeList];
}


/** 根据(十进制)锁属性查找锁类型,锁类型汇总（锁具类型映射表）*/
- (NSString *)selectLocktypeListWithProperty:(NSString *)Property
{
    NSString *Property_16 = [self completeLengthForm:[Property intValue] length:1];
    
    NSString *name = [[self selectLockTypeMapList ] objectForKey:Property_16];
    
    if(name.length > 0)
    {
        return name;
    }
    
    return @"";
}



/** 锁类型汇总（锁具类型映射表）*/
- (NSMutableDictionary *)selectLockTypeMapList
{
    NSMutableDictionary *dicLock = [[NSMutableDictionary alloc] init];
    
    [dicLock setObject:@"主锁编码" forKey:@"01"];
    [dicLock setObject:@"验电类"   forKey:@"02"];
    [dicLock setObject:@"合位状态检测器" forKey:@"03"];
    [dicLock setObject:@"分位状态检测器" forKey:@"04"];
    [dicLock setObject:@"空操作类" forKey:@"05"];
    [dicLock setObject:@"电位置检测器类" forKey:@"06"];
    [dicLock setObject:@"机械挂锁" forKey:@"07"];
    [dicLock setObject:@"电编码锁" forKey:@"08"];
    [dicLock setObject:@"超级防空锁" forKey:@"09"];
    [dicLock setObject:@"单向电控锁" forKey:@"0A"];
    [dicLock setObject:@"电控锁" forKey:@"0B"];
    [dicLock setObject:@"合位机械锁" forKey:@"0C"];
    [dicLock setObject:@"分位机械锁" forKey:@"0D"];
    [dicLock setObject:@"合位电编码锁" forKey:@"0E"];
    [dicLock setObject:@"分位电编码锁" forKey:@"0F"];
    [dicLock setObject:@"电编码锁2H" forKey:@"10"];
    [dicLock setObject:@"电编码锁2H合操作" forKey:@"11"];
    [dicLock setObject:@"电编码锁2H分操作" forKey:@"12"];
    [dicLock setObject:@"超级防空锁合操作" forKey:@"13"];
    [dicLock setObject:@"超级防空锁分操作" forKey:@"14"];
    [dicLock setObject:@"电气合位状态检测器" forKey:@"15"];
    [dicLock setObject:@"电气分位状态检测器" forKey:@"16"];
    [dicLock setObject:@"地线桩锁码" forKey:@"17"];
    [dicLock setObject:@"无源正逻辑反馈式电编码锁3H" forKey:@"18"];
    [dicLock setObject:@"无源负逻辑反馈式电编码锁3H" forKey:@"19"];
    [dicLock setObject:@"有源正逻辑反馈式电编码锁3H" forKey:@"1A"];
    [dicLock setObject:@"有源负逻辑反馈式电编码锁3H" forKey:@"1B"];
    [dicLock setObject:@"地线" forKey:@"1C"];
    [dicLock setObject:@"双杆-外装式门锁" forKey:@"1D"];
    [dicLock setObject:@"E匙通锁-锌合金挂锁" forKey:@"28"];
    [dicLock setObject:@"E匙通锁-塑料挂锁" forKey:@"29"];
    [dicLock setObject:@"E匙通锁-链条锁" forKey:@"2A"];
    [dicLock setObject:@"E匙通锁-把手球锁" forKey:@"2B"];
    [dicLock setObject:@"E匙通锁-把手锁" forKey:@"2C"];
    [dicLock setObject:@"E匙通锁-插芯锁" forKey:@"2D"];
    [dicLock setObject:@"E匙通锁-防盗盒锁" forKey:@"2E"];
    [dicLock setObject:@"E匙通锁-平面锁" forKey:@"2F"];
    [dicLock setObject:@"E匙通锁-连杆锁" forKey:@"30"];
    [dicLock setObject:@"E匙通锁-防火门锁" forKey:@"31"];
    [dicLock setObject:@"E匙通锁-圆孔锁" forKey:@"32"];
    [dicLock setObject:@"户外柜门锁" forKey:@"33"];
    [dicLock setObject:@"无线锁-机械锁" forKey:@"34"];
    [dicLock setObject:@"无线锁-电编码锁" forKey:@"35"];
    [dicLock setObject:@"无线锁-高压带电显示闭锁装置（GSN2L）" forKey:@"36"];
    [dicLock setObject:@"无线锁-智能面板锁" forKey:@"37"];
    [dicLock setObject:@"无线锁-智能防火门锁" forKey:@"38"];
    [dicLock setObject:@"无线锁-双孔机械锁" forKey:@"39"];
    [dicLock setObject:@"E匙通锁-单孔GSN2验电" forKey:@"3A"];
    [dicLock setObject:@"E匙通锁-巡检" forKey:@"3B"];
    [dicLock setObject:@"无线锁-机械锁合操作" forKey:@"3C"];
    [dicLock setObject:@"无线锁-机械锁分操作" forKey:@"3D"];
    [dicLock setObject:@"无线锁-电编码锁合操作" forKey:@"3E"];
    [dicLock setObject:@"无线锁-电编码锁分操作" forKey:@"3F"];
    [dicLock setObject:@"GSN2验电器（带加密）" forKey:@"40"];
    [dicLock setObject:@"隔离点标牌" forKey:@"41"];
    [dicLock setObject:@"隔离唯一标识" forKey:@"42"];
    [dicLock setObject:@"临时隔离挂锁" forKey:@"43"];
    [dicLock setObject:@"无线锁-外装式智能门锁" forKey:@"44"];
    [dicLock setObject:@"无线锁-带闭锁机械锁" forKey:@"46"];
    [dicLock setObject:@"连杆锁6A" forKey:@"4A"];
    [dicLock setObject:@"威图机柜锁" forKey:@"4B"];
    [dicLock setObject:@"电控盒锁" forKey:@"4C"];
    [dicLock setObject:@"三合一锁芯电子锁" forKey:@"4D"];
    [dicLock setObject:@"静电释放器" forKey:@"4E"];
    [dicLock setObject:@"无源负验电" forKey:@"4F"];
    [dicLock setObject:@"开闭锁挂锁" forKey:@"50"];

    
    return dicLock;
}



- (NSMutableArray *)selectJSQLockTypeList
{
    NSMutableArray *array = [[NSMutableArray alloc] init];
    
    // 五防或配网
    [array addObject:@{keyLockCode:@"1",   keyName:@"机械锁"}];
    [array addObject:@{keyLockCode:@"2",   keyName:@"电编码锁"}];
    [array addObject:@{keyLockCode:@"3",   keyName:@"电控锁"}];
    [array addObject:@{keyLockCode:@"4",   keyName:@"单向电控锁"}];
    [array addObject:@{keyLockCode:@"5",   keyName:@"GSN验电"}];
    [array addObject:@{keyLockCode:@"6",   keyName:@"无源验电"}];
    [array addObject:@{keyLockCode:@"7",   keyName:@"有源验电"}];
    [array addObject:@{keyLockCode:@"8",   keyName:@"超级防空锁"}];
    [array addObject:@{keyLockCode:@"9",   keyName:@"反馈式电编码锁"}];
    [array addObject:@{keyLockCode:@"10",   keyName:@"智能锁具"}];
    [array addObject:@{keyLockCode:@"11",   keyName:@"智能压板"}];
    [array addObject:@{keyLockCode:@"12",   keyName:@"有源电位置检测"}];
    [array addObject:@{keyLockCode:@"13",   keyName:@"无源电位置检测"}];
    [array addObject:@{keyLockCode:@"14",   keyName:@"机械锁+电编码锁"}];
    [array addObject:@{keyLockCode:@"15",   keyName:@"电编码锁 2H"}];
    [array addObject:@{keyLockCode:@"16",   keyName:@"电编码锁 3H"}];
    [array addObject:@{keyLockCode:@"17",   keyName:@"巡检锁"}];
    [array addObject:@{keyLockCode:@"18",   keyName:@"无线锁-电编码锁(UT-9371A)"}];
    [array addObject:@{keyLockCode:@"19",   keyName:@"无线锁-机械锁"}];
    [array addObject:@{keyLockCode:@"20",   keyName:@"无线锁-高压带电显示闭锁装置(GSN2L)"}];
    [array addObject:@{keyLockCode:@"21",   keyName:@"无线智能面板锁"}];
    [array addObject:@{keyLockCode:@"22",   keyName:@"无线智能防火门锁"}];
    [array addObject:@{keyLockCode:@"91",   keyName:@"蓝牙锁-机械锁"}];
    
    
    //红外通讯智能锁具，含：面板锁、防火门锁等，不分单孔和双孔，不分加密与不加密
    [array addObject:@{keyLockCode:@"23",   keyName:@"智能户外门锁"}];
    //GSN2E就是“无源负验电”，解锁器解锁完成后上报“有电”与“无电”
    [array addObject:@{keyLockCode:@"24",   keyName:@"GSN2E"}];

    [array addObject:@{keyLockCode:@"25",   keyName:@"GSN2验电器"}];
    [array addObject:@{keyLockCode:@"26",   keyName:@"无线锁-外装式智能门锁"}];
    [array addObject:@{keyLockCode:@"27",   keyName:@"无线电子标签"}];
    [array addObject:@{keyLockCode:@"28",   keyName:@"无线锁-带闭锁机械锁"}];
    [array addObject:@{keyLockCode:@"29",   keyName:@"双杆-外装式门锁"}];
    [array addObject:@{keyLockCode:@"30",   keyName:@"GSN2_DJ"}];
    // 用于E匙通系统    // 说明：1、E匙通系统锁具暂时只是列出来，在本规约中暂时不做具体应用。
    [array addObject:@{keyLockCode:@"121",   keyName:@"跳步钥匙"}];
    [array addObject:@{keyLockCode:@"128",   keyName:@"锌合金挂锁"}];
    [array addObject:@{keyLockCode:@"129",   keyName:@"塑料挂锁"}];
    [array addObject:@{keyLockCode:@"130",   keyName:@"链条锁"}];
    [array addObject:@{keyLockCode:@"131",   keyName:@"把手球锁"}];
    [array addObject:@{keyLockCode:@"132",   keyName:@"把手锁"}];
    [array addObject:@{keyLockCode:@"133",   keyName:@"插芯锁"}];
    [array addObject:@{keyLockCode:@"134",   keyName:@"防盗盒锁"}];
    [array addObject:@{keyLockCode:@"135",   keyName:@"平面锁"}];
    [array addObject:@{keyLockCode:@"136",   keyName:@"连杆锁"}];
    [array addObject:@{keyLockCode:@"137",   keyName:@"防火门锁"}];
    [array addObject:@{keyLockCode:@"138",   keyName:@"圆孔锁"}];
    [array addObject:@{keyLockCode:@"139",   keyName:@"智能锁芯锁具"}];
    [array addObject:@{keyLockCode:@"140",   keyName:@"GYD1D交流高压验电器"}];
    [array addObject:@{keyLockCode:@"141",   keyName:@"连杆锁6A"}];
    [array addObject:@{keyLockCode:@"142",   keyName:@"威图机柜锁"}];
    [array addObject:@{keyLockCode:@"143",   keyName:@"电控盒锁"}];
    [array addObject:@{keyLockCode:@"144",   keyName:@"开闭型挂锁"}];
        
    
    // B0开始分配给开放规约使用
    [array addObjectsFromArray:[self selectOpenLockTypeList]];
    return array;

}

/** 支持开放规约的锁类型*/
- (NSMutableArray *)selectOpenLockTypeList
{
    NSMutableArray *array = [[NSMutableArray alloc] init];
    [array addObject:@{keyLockCode:@"176",   keyName:@"地刀锁"}];//B0
    [array addObject:@{keyLockCode:@"177",   keyName:@"网门锁"}];//177
    [array addObject:@{keyLockCode:@"178",   keyName:@"开关锁"}];//178
    [array addObject:@{keyLockCode:@"179",   keyName:@"门锁"}];//179
    [array addObject:@{keyLockCode:@"180",   keyName:@"带电指示器"}];//180
    [array addObject:@{keyLockCode:@"181",   keyName:@"盒锁"}];//@181
    [array addObject:@{keyLockCode:@"182",   keyName:@"电子标签"}];//182

    return array;
}

/** 1D 规约Est领域的锁类型
 * 参考文档 《DNYS-1D电脑钥匙通讯规约V2.67》
 */
- (NSMutableArray *)selectEstLockTypeList
{
    NSMutableArray *array = [[NSMutableArray alloc] init];
    [array addObject:@{keyLockCode:@"1",   keyName:@"主设备类"}];
    [array addObject:@{keyLockCode:@"2",   keyName:@"验电类"}];
    [array addObject:@{keyLockCode:@"3",   keyName:@"合位状态检测器"}];
    [array addObject:@{keyLockCode:@"4",   keyName:@"分位状态检测器"}];
    [array addObject:@{keyLockCode:@"5",   keyName:@"空操作类"}];
    [array addObject:@{keyLockCode:@"6",   keyName:@"电位置检测器"}];
    [array addObject:@{keyLockCode:@"7",   keyName:@"机械挂锁"}];
    [array addObject:@{keyLockCode:@"8",   keyName:@"电编码锁"}];
    [array addObject:@{keyLockCode:@"9",   keyName:@"超级防空程锁"}];
    [array addObject:@{keyLockCode:@"10",   keyName:@"单向电控锁"}];
    [array addObject:@{keyLockCode:@"11",   keyName:@"电控锁"}];
    [array addObject:@{keyLockCode:@"12",   keyName:@"机械锁合操作"}];
    [array addObject:@{keyLockCode:@"13",   keyName:@"机械锁分操作"}];
    [array addObject:@{keyLockCode:@"14",   keyName:@"电编码锁合操作"}];
    [array addObject:@{keyLockCode:@"15",   keyName:@"电编码锁分操作"}];
    [array addObject:@{keyLockCode:@"16",   keyName:@"电编码锁2H"}];
    [array addObject:@{keyLockCode:@"17",   keyName:@"电编码锁2H合操作"}];
    [array addObject:@{keyLockCode:@"18",   keyName:@"电编码锁2H分操作"}];
    [array addObject:@{keyLockCode:@"19",   keyName:@"超级防空锁合操作"}];
    [array addObject:@{keyLockCode:@"20",   keyName:@"超级防空锁分操作"}];
    [array addObject:@{keyLockCode:@"21",   keyName:@"电气合位状态检测器"}];
    [array addObject:@{keyLockCode:@"22",   keyName:@"电气分位状态检测器"}];
    [array addObject:@{keyLockCode:@"23",   keyName:@"地线桩锁码"}];
    [array addObject:@{keyLockCode:@"24",   keyName:@"无源正逻辑反馈式电编码锁3H"}];
    [array addObject:@{keyLockCode:@"25",   keyName:@"无源负逻辑反馈式电编码锁3H"}];
    [array addObject:@{keyLockCode:@"26",   keyName:@"有源正逻辑反馈式电编码锁3H"}];
    [array addObject:@{keyLockCode:@"27",   keyName:@"有源正逻辑反馈式电编码锁3H"}];

    [array addObject:@{keyLockCode:@"28",   keyName:@"地线"}];
    [array addObject:@{keyLockCode:@"30",   keyName:@"固定程序锁解锁码"}];
    [array addObject:@{keyLockCode:@"31",   keyName:@"固定程序锁闭锁码"}];

    [array addObject:@{keyLockCode:@"32",   keyName:@"智能锁具"}];
    [array addObject:@{keyLockCode:@"33",   keyName:@"锁具单元"}];
    [array addObject:@{keyLockCode:@"34",   keyName:@"合位固定程序锁解锁码"}];
    [array addObject:@{keyLockCode:@"35",   keyName:@"合位固定程序锁闭锁码"}];
    [array addObject:@{keyLockCode:@"36",   keyName:@"分位固定程序锁解锁码"}];
    [array addObject:@{keyLockCode:@"37",   keyName:@"分位固定程序锁闭锁码"}];
    [array addObject:@{keyLockCode:@"38",   keyName:@"电编码程序锁合位锁"}];
    [array addObject:@{keyLockCode:@"39",   keyName:@"电编码程序锁分位锁"}];

    [array addObject:@{keyLockCode:@"40",   keyName:@"锌合金挂锁"}];
    [array addObject:@{keyLockCode:@"41",   keyName:@"塑料挂锁"}];
    [array addObject:@{keyLockCode:@"42",   keyName:@"链条锁"}];
    [array addObject:@{keyLockCode:@"43",   keyName:@"把手球锁"}];
    [array addObject:@{keyLockCode:@"44",   keyName:@"把手锁"}];
    [array addObject:@{keyLockCode:@"45",   keyName:@"插芯锁"}];
    [array addObject:@{keyLockCode:@"46",   keyName:@"防盗盒锁"}];
    [array addObject:@{keyLockCode:@"47",   keyName:@"平面锁"}];
    [array addObject:@{keyLockCode:@"48",   keyName:@"连杆锁"}];
    [array addObject:@{keyLockCode:@"49",   keyName:@"防火门锁"}];
    [array addObject:@{keyLockCode:@"50",   keyName:@"圆孔锁"}];
    [array addObject:@{keyLockCode:@"51",   keyName:@"户外柜门锁"}];
    [array addObject:@{keyLockCode:@"52",   keyName:@"无线锁-机械锁"}];
    [array addObject:@{keyLockCode:@"53",   keyName:@"无线锁-电编码锁"}];
    [array addObject:@{keyLockCode:@"54",   keyName:@"无线锁-高压带电显示闭锁装置（GSN2L）"}];
    [array addObject:@{keyLockCode:@"55",   keyName:@"无线智能面板锁"}];
    [array addObject:@{keyLockCode:@"56",   keyName:@"无线智能防火门锁"}];
    [array addObject:@{keyLockCode:@"57",   keyName:@"无线-双孔机械锁"}];
    [array addObject:@{keyLockCode:@"58",   keyName:@"GSN2验电锁"}];
    [array addObject:@{keyLockCode:@"59",   keyName:@"巡检"}];

    //
    [array addObject:@{keyLockCode:@"60",   keyName:@"无线锁-机械锁合操作"}];
    [array addObject:@{keyLockCode:@"61",   keyName:@"无线锁-机械锁分操作"}];
    [array addObject:@{keyLockCode:@"62",   keyName:@"无线锁-电编码锁合操作"}];
    [array addObject:@{keyLockCode:@"63",   keyName:@"无线锁-电编码锁分操作"}];
    [array addObject:@{keyLockCode:@"64",   keyName:@"GSN2验电器（带加密 )"}];

    [array addObject:@{keyLockCode:@"65",   keyName:@"隔离点标牌"}];
    [array addObject:@{keyLockCode:@"66",   keyName:@"隔离唯一标识"}];
    [array addObject:@{keyLockCode:@"67",   keyName:@"临时隔离挂锁"}];
    [array addObject:@{keyLockCode:@"68",   keyName:@"无线-外装式智能门锁"}];
    [array addObject:@{keyLockCode:@"69",   keyName:@"令克棒锁"}];

    [array addObject:@{keyLockCode:@"70",   keyName:@"无线锁-带闭锁机械锁"}];//
//    [array addObject:@{keyLockCode:@"70",   keyName:@"地线锁闭锁"}];//
    [array addObject:@{keyLockCode:@"71",   keyName:@"地线锁开锁"}];
    [array addObject:@{keyLockCode:@"72",   keyName:@"接地针锁闭锁"}];
    [array addObject:@{keyLockCode:@"73",   keyName:@"接地针锁解锁"}];
    [array addObject:@{keyLockCode:@"74",   keyName:@"连杆锁6A"}];//
    [array addObject:@{keyLockCode:@"75",   keyName:@"威图机柜锁"}];
    [array addObject:@{keyLockCode:@"76",   keyName:@"电控盒锁"}];//
    [array addObject:@{keyLockCode:@"77",   keyName:@"三合一锁芯电子锁"}];
    [array addObject:@{keyLockCode:@"78",   keyName:@"静电释放器"}];
    [array addObject:@{keyLockCode:@"79",   keyName:@"无源负验电"}];
    [array addObject:@{keyLockCode:@"80",   keyName:@"闭锁挂锁"}];
    
    return array;
}


/**
 * 锁具子类型，主要针对“无线锁-高压带点显示闭锁装置（GSN2L）”，
 该锁具具备验电器功能又具备电编码锁的功能，两个功能都需要进行标定，因此该字节用来进行区分
 */
- (NSMutableArray *)selectLockCilType{
    
    NSMutableArray *array = [[NSMutableArray alloc] init];
    
    [array addObject:@{keyLockCode:@"01",   keyName:@"验电功能标定"}];
    [array addObject:@{keyLockCode:@"02",   keyName:@"电编码锁标定"}];
    [array addObject:@{keyLockCode:@"03",   keyName:@"电编码锁电流表标定"}];
    
    return array;
}


/**
 *  通过锁具ID码(十六进制)获取对应操作属性
 *
 *  返回结果：   锁具类型 NSString
 */
- (NSString *)selectOperationalAttributeByID:(NSString *)hexID
{
    if(!hexID)
        return @"";
    if(hexID.length < 1)
        return @"";
    
    if([hexID isEqualToString:@"13"])
        return @"0000";
    
    if([hexID isEqualToString:@"16"])
        return @"0000";
    
    return @"0000";
}


/**
 *  设备所属公司缺省值 unitech
 */
- (NSString *)getBlueLockConfignCompanyDefault
{
    return @"unitech";
}

#pragma mark - 数据转格式 - - - - - - - - - - - - - - - -
/** 十六进制字符串转ASCII码，再转ASCII码对于字符*/
- (NSString *)covertHexToString:(NSString *)string
{
    // 十六进制转十进制
    long asciiCode = strtoul([string UTF8String], 0, 16);
    
    char Ascii = (char)asciiCode;
    
    // ascii码 转 对应字符
    return [NSString stringWithFormat:@"%c", Ascii];
}

/** 十六进制字符串转十进制*/
- (long)HexToDecimal:(NSString *)string
{
    long length = strtoul([string UTF8String], 0, 16);
    
    return length;
}

/** 十进制转十六进制字符串 */
-  (NSString *)ToHexString:(long long int)tmpid
{
    NSString * result = [NSString stringWithFormat:@"%llx",tmpid];
    return [result uppercaseString];
}

/**
 *  字符串转成对应的十六进制
 *  先转ASCII码
 *  再转十六进制字符串
 */
- (NSString *)stringToHex:(NSString *)string
{
    NSString *hexString = @"";
    
    const char *ch = [string cStringUsingEncoding:NSASCIIStringEncoding];
    
    int i,num = sizeof(ch)/sizeof(ch[0]);
    
    for(i = 0; i < string.length; ++i) {
        
        num = (int)ch[i];
        
        hexString = [hexString stringByAppendingFormat:@"%@",[self ToHexString:num]];
    }
    
    return hexString;
}

/**
 *  数字转十六进制，不足位数补0
 *  参数 number: 待转数字
 *  参数 length: 位数
 */
- (NSString *)completeLengthForm:(int)number length:(int)length
{
    NSString *str = [self ToHexString:number];
    
    return [self completeStringForm:str length:length];
}

/**
 *  十六进制字符串补位，不足位数前面补0
 *  参数 string: 字符串
 *  参数 length: 位数
 */
- (NSString *)completeStringForm:(NSString *)string length:(int)length
{
    int len = length * 2;
    
    int strlength = (int)string.length;
    
    NSString *str = @"";
    
    for(int i = 0;i< len - strlength ;i++)
    {
        str = [NSString stringWithFormat:@"0%@",str];
    }

     return [NSString stringWithFormat:@"%@%@",str,string];
}



/**
 *  十六进制字符串补位，不足位数后面补0
 *  参数 string: 字符串
 *  参数 length: 位数
 */
- (NSString *)completeStringFormAfter:(NSString *)string length:(int)length
{
    int len = length * 2;
    
    int strlength = (int)string.length;
    
    NSString *str = @"";
    
    for(int i = 0;i< len - strlength ;i++)
    {
        str = [NSString stringWithFormat:@"0%@",str];
    }

     return [NSString stringWithFormat:@"%@%@",string,str];
}

#pragma mark - CRC 验证 - - - - - - - - - - - - - - -
/** 验证数据长度合法性，合法则返回YES*/
- (BOOL)verifyData:(NSString *)response
{
    if(!response)
    {
        return NO;
    }
    
    int responseLength = (int)response.length/2;
    
    if(responseLength < minimumLength)
    {
        NSLog(@"数据长度不足，无法进行解析");
        return NO;
    }
    
    return YES;
}

/** 验证CRC校验码 是否正确*/
- (BOOL)verifyCRCCode:(NSString *)response
{
    NSString *verifyString = [response
                              substringWithRange:NSMakeRange(0, response.length - CRClength*2)];
    
    
    NSString *verifyCRC = [response
                           substringWithRange:NSMakeRange(response.length - CRClength*2, CRClength*2)];
    
    __block NSString *highStr = @"";
    __block NSString *lowStr  = @"";
    
    [CRCTool GetCRCCode:verifyString block:^(NSString *high, NSString *low) {
        highStr = high;
        lowStr = low;
    }];
    
    NSString *low = [BluetoothUtil ToHexString:[lowStr integerValue]];
    NSString *high = [BluetoothUtil ToHexString:[highStr integerValue]];
    
    NSString *CRC = [NSString stringWithFormat:@"%@%@",(([low length] == 1)?[NSString stringWithFormat:@"0%@",low]:low),(([high length]==1)?[NSString stringWithFormat:@"0%@",high]:high)];
    NSLog(@"CRC = %@, verifyCRC = %@",CRC,verifyCRC);
    
    if([CRC isEqualToString:verifyCRC])
    {
        NSLog(@"CRC 校验正确");
        return YES;
    }
    
    NSLog(@"CRC 校验有误");
    
    return NO;
}


/** EST & 1D规约校验
 *  检查接收数据的CRC校验是否正确
 *  正确则接收数据完整，否则继续接收
 */
+ (BOOL) CheckCRC16:(NSData*)data{
    if ([data length] <7) {
        return NO;
    }
    //去掉报文头不匹配的
    NSData *head = [data subdataWithRange:NSMakeRange(0, 4)];
    if (![head isEqualToData:[NSData dataWithBytes:&SYNC_HEAD length:sizeof(SYNC_HEAD)]]) {
        return NO;
    }
    
    //取出需要计算校验的内容部分，报文长度开始至动态部分结束 ＝ 报文 － 4同步头－2个校验码 len-6
    NSUInteger len = CFSwapInt16BigToHost(*(int16_t*)([[data subdataWithRange:NSMakeRange(5, 2)] bytes]));
    
    //[data length]-6
    if([data length] - 10 < len){
        //收到的报文长度小于真正的报文长度，直接返回NO；
        return NO;
    }
    NSData  *dataBody = [data subdataWithRange:NSMakeRange(4, len+4)];//1功能码，2报文长度，1命令字
    uint16_t crc16Sum = [BluetoothUtil CRC16:dataBody];
    Byte crc16Sumb1 = (crc16Sum >> 8) & 0xFF;
    Byte crc16Sumb2 = crc16Sum & 0xFF;
    NSMutableData  *newCheck = [NSMutableData dataWithBytes:&crc16Sumb1 length:1];
    [newCheck  appendBytes:&crc16Sumb2 length:1];
    NSData  *oldCheck = [data subdataWithRange:NSMakeRange(len+8, 2)];//[data length]-2 len+4同步头 +2长度 +1cmd + 1func
    if ([newCheck isEqualToData:oldCheck]) {
        return YES;
    }
    return NO;
}
/**JSQ 规约
 *  检查接收数据的CRC校验是否正确
 *  正确则接收数据完整，否则继续接收
 */
+ (BOOL) JsqCheckCRC16:(NSData*)data{
    if ([data length] <10) {
        return NO;
    }
    
    NSData *head = [data subdataWithRange:NSMakeRange(0, 6)];
    if (![head isEqualToData:[NSData dataWithBytes:&JSQ_HEAD length:sizeof(JSQ_HEAD)]]) {
        return NO;
    }
    //    NSUInteger len = CFSwapInt16BigToHost(*(int16_t*)([[data subdataWithRange:NSMakeRange(5, 2)] bytes]));
    //取出需要计算校验的内容部分，报文长度开始至动态部分结束 ＝ 报文 － 6同步头－2个校验码 len-8
    NSUInteger len = CFSwapInt32BigToHost(*(int32_t*)([[data subdataWithRange:NSMakeRange(10, 4)] bytes]));//1功能
    if ([data length] < len) {
        return NO;
    }
    NSData  *dataBody = [data subdataWithRange:NSMakeRange(6, len-8)];//1功能码，2报文长度，1命令字
    uint16_t crc16Sum = [BluetoothUtil CRC16:dataBody];
    Byte crc16Sumb1 = (crc16Sum >> 8) & 0xFF;
    Byte crc16Sumb2 = crc16Sum & 0xFF;
    NSMutableData  *newCheck = [NSMutableData dataWithBytes:&crc16Sumb1 length:1];
    [newCheck  appendBytes:&crc16Sumb2 length:1];
    NSData  *oldCheck = [data subdataWithRange:NSMakeRange(len-2, 2)];
    if ([newCheck isEqualToData:oldCheck]) {
        return YES;
    }
    return NO;
}
/**
 *  和校验
 */
+ (unsigned int)CRCSum:(NSData *)data
{
    uint32_t sum = 0;
    uint8_t byteArray[[data length]];
    [data getBytes:&byteArray length:[data length]];
    
    for (int i = 0; i<[data length]; i++)
    {
        Byte byte = byteArray[i];
        sum += byte;
    }
    return sum;
}

#pragma mark - MD5加密算法 - - - - - - - - - -

+ (NSString *) md5:(NSString *) input
{
    const char *cStr = [input UTF8String];
    unsigned char digest[CC_MD5_DIGEST_LENGTH];
    CC_MD5( cStr, (uint32_t)strlen(cStr), digest ); // This is the md5 call
    
    NSMutableString *output = [NSMutableString stringWithCapacity:CC_MD5_DIGEST_LENGTH * 2];
    
    for(int i = 0; i < CC_MD5_DIGEST_LENGTH; i++)
        [output appendFormat:@"%02x", digest[i]];
    
    return  output;
}
#pragma mark  - 数据转换辅助类 --------

/**
 *ASCII编码
 */
+ (NSData *)getASCIIDataFromString:(NSString *)nameStr withEndByte:(Byte)endByte
{
    
    NSData * tem = [nameStr dataUsingEncoding:NSASCIIStringEncoding];
    NSMutableData *nameData = [NSMutableData data];
    [nameData appendData:tem];
    
    if (endByte != NODATA)
    {
        [nameData appendBytes:&endByte length:sizeof(endByte)];
    }
    
    
    return  nameData;
}

/**
 *GB2312编码
 */
+ (NSData *)getGB2312DataFromString:(NSString *)nameStr withEndByte:(Byte)endByte
{
    
    NSData * tem = [nameStr dataUsingEncoding:CFStringConvertEncodingToNSStringEncoding(kCFStringEncodingGB_18030_2000)];
    
    
    NSMutableData *nameData = [NSMutableData data];
    
    [nameData appendData:tem];
    
    if (endByte != NODATA)
    {
        [nameData appendBytes:&endByte length:sizeof(endByte)];
    }
    
    
    return  nameData;
}

+(NSString *)getGB2312StringFromData:(NSData *)data
{
    NSStringEncoding encoding = CFStringConvertEncodingToNSStringEncoding(kCFStringEncodingGB_18030_2000);
    NSString *text = [[NSString alloc] initWithData:data encoding:encoding];
    return text;
}

/** 十六进制NSData转十进制字符串*/
+ (NSString *)data_to_string_10:(NSData *)data
{
    NSString *string_10 = [self dataToHexString:data];
    
    NSInteger stringLength = string_10.length;
    
    NSMutableString *strResult = [[NSMutableString alloc] initWithString:@""];
    
    if(stringLength%2 == 0)
    {
        for(NSInteger i=0;i<stringLength;i=i+2)
        {
            NSString *asciiCode = [string_10 substringWithRange:NSMakeRange(i, 2)];
            
            long length = strtoul([asciiCode UTF8String], 0, 16);
            
            NSString *stringChange =[NSString stringWithFormat:@"%c",(int)length];
            
            [strResult appendString:stringChange];
        }
    }

    
    return strResult;
}




/**
 *十六进制字符串转十六进制data
 */
+ (NSData *)dataWithHexString:(NSString *)hexStr
{
    
    hexStr = [hexStr stringByReplacingOccurrencesOfString:@" " withString:@""];
    hexStr = [hexStr lowercaseString];
    NSUInteger len = hexStr.length;
    if (!len) return nil;
    if (len % 2 != 0) {
        len = len + 1;
        hexStr = [NSString stringWithFormat:@"%@0",hexStr];
        
    }
    unichar *buf = malloc(sizeof(unichar) * len);
    if (!buf) return nil;
    [hexStr getCharacters:buf range:NSMakeRange(0, len)];
    
    NSMutableData *result = [NSMutableData data];
    unsigned char bytes;
    char str[3] = { '\0', '\0', '\0' };
    int i;
    for (i = 0; i < len / 2; i++) {
        str[0] = buf[i * 2];
        str[1] = buf[i * 2 + 1];
        bytes = strtol(str, NULL, 16);
        [result appendBytes:&bytes length:1];
    }
    free(buf);
    return result;
}

/**
 *时间十进制字符串转化成十六进制字符串
 */
+ (NSString*)timeStringFormHexString:(NSString *)timeString
{
    
    NSInteger    year = [[timeString substringWithRange:NSMakeRange(0, 2)] integerValue];
    NSInteger    mon  = [[timeString substringWithRange:NSMakeRange(2, 2)] integerValue];
    NSInteger    day  = [[timeString substringWithRange:NSMakeRange(4, 2)] integerValue];
    NSInteger    hour = [[timeString substringWithRange:NSMakeRange(6, 2)] integerValue];
    NSInteger    min  = [[timeString substringWithRange:NSMakeRange(8, 2)] integerValue];
    NSInteger    sec  = [[timeString substringWithRange:NSMakeRange(10, 2)] integerValue];
    
    return  [NSString stringWithFormat:@"%02lX%02lX%02lX%02lX%02lX%02lX",(long)year,(long)mon,(long)day,(long)hour,(long)min,(long)sec];
}
/**
 *时间十进制字符串转化成十进制字符串
 */
+ (NSString*)timeStringFormString:(NSString *)timeString
{
    NSInteger    year = [[timeString substringWithRange:NSMakeRange(0, 2)] integerValue];
    NSInteger    year2 = [[timeString substringWithRange:NSMakeRange(2, 2)] integerValue];
    NSInteger    mon  = [[timeString substringWithRange:NSMakeRange(4, 2)] integerValue];
    NSInteger    day  = [[timeString substringWithRange:NSMakeRange(6, 2)] integerValue];
    NSInteger    hour = [[timeString substringWithRange:NSMakeRange(8, 2)] integerValue];
    NSInteger    min  = [[timeString substringWithRange:NSMakeRange(10, 2)] integerValue];
    NSInteger    sec  = [[timeString substringWithRange:NSMakeRange(12, 2)] integerValue];
    
    return  [NSString stringWithFormat:@"%02ld%02ld%02ld%02ld%02ld%02ld%02ld",(long)year,(long)year2,(long)mon,(long)day,(long)hour,(long)min,(long)sec];
}

/**
 *十六进制data转十六进制字符串
 */
+ (NSString *)dataToHexString:(NSData *)data
{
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

/**
 *时间十六进制DATA转化成十进制字符串
 * timeString 格式为 yyMMddHHmmss
 * 例如 ： 12041A092626 --- 180426093838
 */
+ (NSString *)time16StringToTime10String:(NSData *)timeData{
    int8_t byteArray[[timeData length]];
    [timeData getBytes:&byteArray length:[timeData length]];
    NSMutableString *str = [NSMutableString string];
    for (int i = 0; i < [timeData length];i++) {
        int8_t byte = byteArray[i];
        [str appendFormat:@"%02d",byte];
    }
    return str;
}
/**
 *十六进制字符串转十六进制data
 */
+ (NSData *)stringToHexData:(NSString*)string {
    NSString *hexString=[[string uppercaseString] stringByReplacingOccurrencesOfString:@" " withString:@""];
    if ([hexString length]%2!=0) {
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




#pragma mark - 蓝牙锁具参数计算
/**
 * 根据蓝牙锁具电压计算电量百分比
 */
+ (NSString *)getVoltatePercent:(NSString *)voltageStr{
    
    float voltage =  [voltageStr floatValue];
    if(voltage >= 3000){
        return @"100";
    }else if(voltage >= 2900){
        return @"99.50";
    }else if(voltage >= 2800){
        return @"47.15";
    }else if(voltage >= 2700){
        return @"27.75";
    }else if(voltage >= 2600){
        return @"18.05";
    }else if(voltage >= 2500){
        return @"12.15";
    }else if(voltage >= 2400){
        return @"8.55";
    }else if(voltage >= 2300){
        return @"6.45";
    }else if(voltage >= 2200){
        return @"5.05";
    }else if(voltage >= 2100){
        return @"4.05";
    }else {
        return @"0";
    }
    
    return @"0";
}



@end
