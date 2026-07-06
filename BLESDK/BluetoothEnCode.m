/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothEnCode.m
 生成日期：  16/8/26.
 作者：     卢沛翰
 文件说明： 蓝牙数据编码类，将要进行蓝牙通讯的数据进行编码组织，返回结果字符串NSString
          例如:4A5351434F4D312E3032000000160009000100008616
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BluetoothEnCode.h"
#import "CRCTool.h"
#import "BluetoothUtil.h"
// 默认初始化数据
static NSString *defaultHead        = @"JSQCOM";
static NSString *defaultVersion     = @"1.02";
static NSString *defaultFrameLength = @"22";
static NSString *defaultOrder       = @"0001";
static int      defaultRunningNO    = 1;
static NSString *defaultExpandLen   = @"0000";
static NSString *defaultCRC         = @"0000";

// 固定参数位长
//static int headlength = 6;
//static int versionlength = 4;
static int framelength = 4;
//static int orderlength = 2;
static int runningNOlength = 2;
static int expandLenlength = 2;
//static int CRClength = 2;
static int lockTypeLength = 2;
@interface BluetoothEnCode()

/** 同步头*/
@property (nonatomic,strong) NSString *head;
/** 版本号*/
@property (nonatomic,strong) NSString *version;
/** 帧长度*/
@property (nonatomic,strong) NSString *frameLength;
/** 命令字*/
@property (nonatomic,strong) NSString *order;
/** 流水号*/
@property (nonatomic,assign) int      runningNO;
/** 扩展头部长度*/
@property (nonatomic,strong) NSString *ExpandLength;
/** CRC校验*/
@property (nonatomic,strong) NSString *CRC;

@end

@implementation BluetoothEnCode


+ (BluetoothEnCode *)shareInstance
{
    static BluetoothEnCode *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[BluetoothEnCode alloc] init];
        
        [_shareInstance confignDefaultData];
    });
    
    return _shareInstance;
}

#pragma mark - 指令外部调用 - - - - - - - - - - - - - - -
/** 复位指令*/
+ (NSString *)resetUnlocker
{
    return [[self shareInstance] resetUnlocker];
}

/** 4.5.3 RFID锁码上传应答(0x0002)( 智能手持机→解锁器)*/
+ (NSString *)sendGetCodeResponse
{
   return [[self shareInstance] sendGetCodeResponse];
}

/** 4.5.4	下发操作指令(0x0003)( 智能手持机→解锁器)*/
+ (NSString *)sendOperationOrderWithRFID:(NSString *)RFID
                                LockType:(NSString *)lockType
{
    return [[self shareInstance]sendOperationOrderWithRFID:RFID LockType:lockType];
}

/** 4.5.9 	收到操作结果应答(0x0008) ( 智能手持机→解锁器) */
+ (NSString *)sendOperationResultResponse
{
    return [[self shareInstance] sendOperationResultResponse];
}
/** 4.5.14 	下发直接操作指令(0x000D) ( 智能手持机→解锁器) */
+ (NSString *)sendOperationOrderWithLockType:(NSString *)lockType
{
    return [[self shareInstance] sendOperationOrderWithLockType:lockType];
}


/** 4.5.40 	下发对时指令(0x0102) ( 智能手持机→解锁器) 未经过测试*/
+ (NSString *)settingTimeOrder
{
    return [[self shareInstance] settingTimeOrder];
}


#pragma mark - 指令内部部调用 - - - - - - - - - - - - - - -
/**	解锁器复位命令(0x0009) ( 智能手持机→解锁器)*/
- (NSString *)resetUnlocker
{
    // 同步头版本号
    NSString *headVersion = [self headAndVersion];
    // 帧长度
    int frameLen = 22;
    NSString *frameLength = [BluetoothUtil completeLengthForm:frameLen
                                                       length:framelength];
    // 命令字
    NSString *order = @"0009";
    // 流水号
    int runningno = 1;
    NSString *runningNO = [BluetoothUtil completeLengthForm:runningno
                                                     length:runningNOlength];
    // 扩展首部长度
    int expandLen = 0;
    NSString *expandLength = [BluetoothUtil completeLengthForm:expandLen
                                                        length:expandLenlength];

    NSString *calculateCRC = [NSString stringWithFormat:@"%@%@%@%@%@",
                     headVersion,
                     frameLength,
                     order,
                     runningNO,
                     expandLength];
    
    __block NSString *highStr = @"";
    __block NSString *lowStr = @"";
    
    [CRCTool GetCRCCode:calculateCRC block:^(NSString *high, NSString *low) {

        highStr = high;
        lowStr = low;
    }];

    NSString *stringResult = [NSString stringWithFormat:@"%@%@%@",calculateCRC,
                              [BluetoothUtil completeLengthForm:[lowStr intValue] length:1],
                              [BluetoothUtil completeLengthForm:[highStr intValue] length:1]];
    
    return stringResult;
}

/** 4.5.3 RFID锁码上传应答(0x0002)( 智能手持机→解锁器)*/
- (NSString *)sendGetCodeResponse
{
    // 同步头版本号
    NSString *headVersion = [self headAndVersion];
    // 帧长度
    int frameLen = 22;
    NSString *frameLength = [BluetoothUtil
                             completeLengthForm:frameLen length:framelength];
    // 命令字
    NSString *order = @"0002";
    // 流水号
    int runningno = 1;
    NSString *runningNO = [BluetoothUtil
                           completeLengthForm:runningno length:runningNOlength];
    // 扩展首部长度
    int expandLen = 0;
    NSString *expandLength = [BluetoothUtil
                              completeLengthForm:expandLen length:expandLenlength];
    
    NSString *calculateCRC = [NSString stringWithFormat:@"%@%@%@%@%@",
                              headVersion,
                              frameLength,
                              order,
                              runningNO,
                              expandLength];
    
    __block NSString *highStr = @"";
    __block NSString *lowStr = @"";
    
    [CRCTool GetCRCCode:calculateCRC block:^(NSString *high, NSString *low) {
        
        highStr = high;
        lowStr = low;
    }];
    
    NSString *stringResult = [NSString stringWithFormat:@"%@%@%@",calculateCRC,
                              [BluetoothUtil completeLengthForm:[lowStr intValue] length:1],
                              [BluetoothUtil completeLengthForm:[highStr intValue] length:1]
                              ];
    return stringResult;

}

/** 4.5.4	下发操作指令(0x0003)( 智能手持机→解锁器)*/
- (NSString *)sendOperationOrderWithRFID:(NSString *)RFID
                                LockType:(NSString *)lockType
{
    // 同步头版本号
    NSString *headVersion = [self headAndVersion];
    // 帧长度
    int frameLen = 38;
    NSString *frameLength = [BluetoothUtil
                             completeLengthForm:frameLen length:framelength];
    // 命令字
    NSString *order = @"0003";
    // 流水号
    int runningno = 1;
    NSString *runningNO = [BluetoothUtil
                           completeLengthForm:runningno length:runningNOlength];
    // 扩展首部长度
    int expandLen = 0;
    NSString *expandLength = [BluetoothUtil
                              completeLengthForm:expandLen length:expandLenlength];
    // 校准时间
    NSString *currentTime = [self currentTimeBCD];
   
    // 锁具类型
    NSString *lockTypeComplete = [BluetoothUtil
                                  completeStringForm:lockType length:lockTypeLength];

    
    // 操作属性
    
    NSString *OperationalAttribute = [BluetoothUtil
                                      selectOperationalAttributeByID:lockType];
    
    NSString *lockDescript = [NSString stringWithFormat:@"%@%@",
                              RFID,
                              OperationalAttribute];
    
    NSString *calculateCRC = [NSString stringWithFormat:@"%@%@%@%@%@%@%@%@",
                              headVersion,
                              frameLength,
                              order,
                              runningNO,
                              expandLength,
                              currentTime,
                              lockTypeComplete,
                              lockDescript];

    __block NSString *highStr = @"";
    __block NSString *lowStr = @"";
    
    [CRCTool GetCRCCode:calculateCRC block:^(NSString *high, NSString *low) {
        
        highStr = high;
        lowStr = low;
    }];
    
    NSString *stringResult = [NSString stringWithFormat:@"%@%@%@",calculateCRC,
                              [BluetoothUtil completeLengthForm:[lowStr intValue] length:1],
                              [BluetoothUtil completeLengthForm:[highStr intValue] length:1]
                              ];
    return stringResult;
}


/** 4.5.9 	收到操作结果应答(0x0008) ( 智能手持机→解锁器) */
- (NSString *)sendOperationResultResponse{
    // 同步头版本号
    NSString *headVersion = [self headAndVersion];
    // 帧长度
    int frameLen = 22;
    NSString *frameLength = [BluetoothUtil
                             completeLengthForm:frameLen length:framelength];
    // 命令字
    NSString *order = @"0008";
    // 流水号
    int runningno = 1;
    NSString *runningNO = [BluetoothUtil
                           completeLengthForm:runningno length:runningNOlength];
    // 扩展首部长度
    int expandLen = 0;
    NSString *expandLength = [BluetoothUtil
                              completeLengthForm:expandLen length:expandLenlength];
    
    NSString *calculateCRC = [NSString stringWithFormat:@"%@%@%@%@%@",
                              headVersion,
                              frameLength,
                              order,
                              runningNO,
                              expandLength];
    
    __block NSString *highStr = @"";
    __block NSString *lowStr = @"";
    
    [CRCTool GetCRCCode:calculateCRC block:^(NSString *high, NSString *low) {
        
        highStr = high;
        lowStr = low;
    }];
    
    NSString *stringResult = [NSString stringWithFormat:@"%@%@%@",calculateCRC,
                              [BluetoothUtil completeLengthForm:[lowStr intValue] length:1],
                              [BluetoothUtil completeLengthForm:[highStr intValue] length:1]
                              ];
    return stringResult;

}
/** 4.5.14 	下发直接操作指令(0x000D) ( 智能手持机→解锁器) */
- (NSString *)sendOperationOrderWithLockType:(NSString *)lockType
{
    // 同步头版本号
    NSString *headVersion = [self headAndVersion];
    // 帧长度
    int frameLen = 38;
    NSString *frameLength = [BluetoothUtil
                             completeLengthForm:frameLen length:framelength];
    // 命令字
    NSString *order = @"000D";
    // 流水号
    int runningno = 1;
    NSString *runningNO = [BluetoothUtil
                           completeLengthForm:runningno length:runningNOlength];
    // 扩展首部长度
    int expandLen = 0;
    NSString *expandLength = [BluetoothUtil
                              completeLengthForm:expandLen length:expandLenlength];
    // 校准时间
    NSString *currentTime = [self currentTimeBCD];
    
    NSString *OperationalAttribute = [BluetoothUtil
                                      selectOperationalAttributeByID:lockType];
    
    //暂时写hard code，不知道要不要传RFID。 规约文档4.5.14说的不需要RFID，
    //但是所需要的指令【锁具操作描述字节】写的要RFID
    NSString *lockDescript = [NSString stringWithFormat:@"%@%@",
                              @"80001884798D",
                              OperationalAttribute];
    
    NSString *lockTypeComplete = [BluetoothUtil
                                  completeStringForm:lockType length:lockTypeLength];
    
    NSString *calculateCRC = [NSString stringWithFormat:@"%@%@%@%@%@%@%@%@",
                              headVersion,
                              frameLength,
                              order,
                              runningNO,
                              expandLength,
                              currentTime,
                              lockTypeComplete,
                              lockDescript];
    
    __block NSString *highStr = @"";
    __block NSString *lowStr = @"";
    
    [CRCTool GetCRCCode:calculateCRC block:^(NSString *high, NSString *low) {
        
        highStr = high;
        lowStr = low;
    }];
    
    NSString *stringResult = [NSString stringWithFormat:@"%@%@%@",calculateCRC,
                              [BluetoothUtil completeLengthForm:[lowStr intValue] length:1],
                              [BluetoothUtil completeLengthForm:[highStr intValue] length:1]
                              ];
    return stringResult;
}

/** 4.5.40 	下发对时指令(0x0102) ( 智能手持机→解锁器) */
- (NSString *)settingTimeOrder
{
    // 同步头版本号
    NSString *headVersion = [self headAndVersion];
    // 帧长度
    int frameLen = 26;
    NSString *frameLength = [BluetoothUtil
                             completeLengthForm:frameLen length:framelength];
    // 命令字
    NSString *order = @"0102";
    // 流水号
    int runningno = 1;
    NSString *runningNO = [BluetoothUtil
                           completeLengthForm:runningno length:runningNOlength];
    // 扩展首部长度
    int expandLen = 0;
    NSString *expandLength = [BluetoothUtil
                              completeLengthForm:expandLen length:expandLenlength];
    // 对时时间
    NSString *currentTime = [self currentTimeBCD];
 //  NSString *currentTime =  @"180926102029";
    
    NSString *calculateCRC = [NSString stringWithFormat:@"%@%@%@%@%@%@",
                              headVersion,
                              frameLength,
                              order,
                              runningNO,
                              expandLength,
                              currentTime];
    
    __block NSString *highStr = @"";
    __block NSString *lowStr = @"";
    
    [CRCTool GetCRCCode:calculateCRC block:^(NSString *high, NSString *low) {
        
        highStr = high;
        lowStr = low;
    }];
    
    NSString *stringResult = [NSString stringWithFormat:@"%@%@%@",calculateCRC,
                              [BluetoothUtil completeLengthForm:[lowStr intValue] length:1],
                              [BluetoothUtil completeLengthForm:[highStr intValue] length:1]
                              ];
    return stringResult;
}

/** 同步头、版本号对应十六进制字符串*/
- (NSString *)headAndVersion
{
    NSString *head = [BluetoothUtil stringToHex:self.head];
    NSString *version = [BluetoothUtil stringToHex:self.version];
    
    return [NSString stringWithFormat:@"%@%@",head,version];
}


/**
 *   返回当前时间 例如：11/05/16 08:42:25表示为110516084225（十进制BCD码）
 *   返回   NSString
 */
- (NSString *)currentTimeBCD
{
    NSDateFormatter* dateFormatter;
    
    dateFormatter = [[NSDateFormatter alloc] init];
    
    [dateFormatter setDateFormat:@"yyMMddHHmmss"];
    
    NSString* string = [dateFormatter stringFromDate:[NSDate date]];

    return string;
}

#pragma mark - 初始化 - - - - - - - - - - - - - - - -
/** 固定数据，初始化*/
- (void)confignDefaultData
{
    self.head = defaultHead;
    self.version = defaultVersion;
    self.frameLength = defaultFrameLength;
    self.order = defaultOrder;
    self.runningNO = defaultRunningNO;
    self.ExpandLength = defaultExpandLen;
    self.CRC = defaultCRC;
}

#pragma mark - 设置数据参数 - - - - - - - - - - - - - - - -
/** 设置同步头*/
- (void)SetHead:(NSString *)head
{
    self.head = head;
}

/** 设置版本号*/
- (void)SetVersion:(NSString *)version
{
    self.version = version;
}

/** 设置帧长度*/
- (void)SetFrameLength:(NSString *)frameLength
{
    self.frameLength = frameLength;
}

/** 设置命令字*/
- (void)SetOrder:(NSString *)order
{
    self.order = order;
}

/** 设置流水号*/
- (void)SetRunningNO:(int)runningNO
{
    self.runningNO = runningNO;
}

/** 设置扩展首部长度*/
- (void)SetExpandLength:(NSString *)ExpandLength
{
    self.ExpandLength = ExpandLength;
}

/** 设置CRC校验码*/
- (void)SetCRC:(NSString *)CRC
{
    self.CRC = CRC;
}
#pragma mark - 获取数据参数 - - - - - - - - - - - - - - - -
/** 获取同步头*/
- (NSString *)GetHead
{
    return self.head;
}
/** 获取版本号*/
- (NSString *)GetVersion
{
    return self.version;
}

/** 获取帧长度*/
- (NSString *)GetFrameLengt
{
    return self.frameLength;
}

/** 获取命令字*/
- (NSString *)GetOrder
{
    return self.order;
}

/** 获取流水号*/
- (NSString *)GetRunningNO
{
    return [NSString stringWithFormat:@"%d",self.runningNO];
}

/** 获取扩展首部长度*/
- (NSString *)GetExpandLength
{
    return self.ExpandLength;
}

/** 获取CRC校验码*/
- (NSString *)GetCRC
{
    return self.CRC;
}



@end
