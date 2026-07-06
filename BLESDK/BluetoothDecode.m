/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothDecode.m
 生成日期：  16/8/24.
 作者：     卢沛翰
 文件说明： 蓝牙数据解析类，对蓝牙通讯响应结果解析，返回 NSMutableDictionary
 修改人：
 修改日期：
 ****************************************************************************************/

/* 数据各部分参数描述：
 同步头        - 6字节
 版本号        - 4 字节
 帧长度        - 4字节
 命令字        - 2字节
 流水号        - 2字节
 扩展头部长度   - 2字节
 其他特征..
 CRC校验      - 2字节(最后两位)
 */

#import "BluetoothDecode.h"
// 数据处理
#import "BluetoothUtil.h"

@interface BluetoothDecode()

// 字典 - 各数据字段解析
@property (nonatomic,strong) NSMutableDictionary *dicResponse;

/** 同步头*/
@property (nonatomic,strong) NSString *kHead;
/** 版本号*/
@property (nonatomic,strong) NSString *kVersion;
/** 帧长度*/
@property (nonatomic,strong) NSString *kFrameLength;
/** 命令字*/
@property (nonatomic,strong) NSString *kOrder;
/** 流水号*/
@property (nonatomic,strong) NSString *kRunningNO;
/** 扩展头部长度*/
@property (nonatomic,strong) NSString *kExpandHeadLength;
/** CRC校验*/
@property (nonatomic,strong) NSString *kCRC;
/** 扩展数据*/
@property (nonatomic,strong) NSString *kExpandData;

//以下数据从扩展数据 kExpandData 中解析
/** RFID*/
@property (nonatomic,strong) NSString *kRFID;
/** 锁具类型*/
@property (nonatomic,strong) NSString *kLockType;
/** 复位结果*/
@property (nonatomic,strong) NSString *kResetResult;
@end

#pragma mark -  固定数据，各个字段字节长度- - - - - - - - - - -

// 同步头 - 6字节
int headLength       = 6;
// 版本号 - 4 字节
int versionLength    = 4;
// 帧长度 - 4字节
int frameLength      = 4;
// 命令字 - 2字节
int orderLength      = 2;
// 流水号 - 2字节
int runningNOLength  = 2;
// 扩展头部长度 - 2字节
int expandHeadLength = 2;
// CRC校验 - 2字节
int CRCLength        = 2;

#pragma mark - 其他数据字节长度 - - - - - - - - - - - - - - - -
// RFID 码值 - 6字节
int RFIDLength          = 6;
// 锁具类型 - 1字节
int lockTypeLength      = 1;
// 复位结果
int resetResultLength   = 1;

@implementation BluetoothDecode

+ (instancetype)shareInstance
{
    static BluetoothDecode *_shareInstance;
    static dispatch_once_t onePreciate;
    
    dispatch_once(&onePreciate, ^{
        
        _shareInstance = [[BluetoothDecode alloc]init];
        
    });
    
    return _shareInstance;
}
//4A5351434F4D312E30320000001D00010022000080001884798D13DB53
#pragma mark - 提供外部调用方法 - - - - - - - - - - - - - - - -
/** 通用数据解析,按照规约解析出固定位置、长度的数据*/
+ (NSMutableDictionary *)dataDecrypt:(NSString *)response Type:(BLDECODETYPE)type
{
   return [[self shareInstance] dataDecrypt:response Type:type];
}

#pragma mark - 提供外部获取数据 - - - - - - - - - - - - - - - - - - - - -
/** 获取同步头*/
+ (NSString *)GetHead
{
    return [[self shareInstance] GetHead];
}
/** 获取版本号*/
+ (NSString *)GetVersion
{
    return [[self shareInstance] GetVersion];
}
/** 获取帧长度*/
+ (NSString *)GetFrameLength
{
    return [[self shareInstance] GetFrameLength];
}
/** 获取命令字*/
+ (NSString *)GetOrder
{
    return [[self shareInstance] GetOrder];
}
/** 获取流水号*/
+ (NSString *)GetRunningNO
{
    return [[self shareInstance] GetRunningNO];
}
/** 获取扩展头部长度*/
+ (NSString *)GetExpandHeadLength
{
    return [[self shareInstance]GetExpandHeadLength];
}
/** 获取CRC校验*/
+ (NSString *)GetCRC
{
    return [[self shareInstance] GetCRC];
}
/** 获取扩展数据*/
+ (NSString *)GetExpandData
{
    return [[self shareInstance] GetExpandData];
}
/** 获取锁类型*/
+ (NSString *)GetLockType
{
    return [[self shareInstance] GetLockType];
}
/** 获取RFID*/
+ (NSString *)GetRFID
{
    return [[self shareInstance] GetRFID];
}
/** 复位结果*/
+ (NSString *)GetResetResult
{
   return [[self shareInstance] GetResetResult];
}

#pragma mark - 内部方法实现 - - - - - - - - - - - - - - - -
/** 通用数据解析,按照规约解析出固定位置、长度的数据*/
- (NSMutableDictionary *)dataDecrypt:(NSString *)response Type:(BLDECODETYPE)type
{
    [self confignData];
    
    if(![BluetoothUtil verifyData:response])
    {
        return nil;
    }
    
    self.type = type;
    
   return [self decryptConnectResponse:response];
}

/** 解锁器返回结果解析 - 返回NSMutableDictionary*/
- (NSMutableDictionary *)decryptConnectResponse:(NSString *)response
{
    NSString *strValue = response;
    
    // 验证CRC校验码是否正确
//    if(![BluetoothUtil verifyCRCCode:response])
//    {
//        return nil;
//    }
    
    NSMutableArray *arrValue = [[NSMutableArray alloc] init];
    
    // 2字符一个字节
    if(strValue.length %2 == 0)
    {
        for(int i=0; i< strValue.length; i=i+2)
        {
            NSString *str = [strValue substringWithRange:NSMakeRange(i, 2)];
            [arrValue addObject:str];
        }
    }
    
    // 从arrValue分段，每个字段开始取的长度计数
    int indexStart = 0;
    
    // 同步头 - 6字节
    NSString *head = @"";
    for(int i=0; i< headLength;i++)
    {
        head = [head stringByAppendingString:[BluetoothUtil covertHexToString:arrValue[i + indexStart]]];
    }
    self.kHead = head;
    
    indexStart = indexStart + headLength;
    
    // 版本号 - 4 字节
    NSString *version = @"";
    for(int i=0; i< versionLength;i++)
    {
        version = [version stringByAppendingString:[BluetoothUtil covertHexToString:arrValue[i + indexStart]]];
    }
    self.kVersion = version;
    
    indexStart = indexStart + versionLength;
    
    // 帧长度 - 4字节
    NSString *frame = @"";
    for(int i=0; i< frameLength;i++)
    {
        frame = [frame stringByAppendingString:arrValue[i + indexStart]];
    }
   
    self.kFrameLength = [NSString stringWithFormat:@"%ld",[BluetoothUtil HexToDecimal:frame]];
    indexStart = indexStart + frameLength;
    
    // 命令字 - 2字节
    NSString *order = @"";
    for(int i=0; i< orderLength;i++)
    {
        order = [order stringByAppendingString:arrValue[i + indexStart]];
    }
    
    self.kOrder = order;
    indexStart = indexStart + orderLength;
    
    // 流水号 - 2字节
    NSString *runningNO = @"";
    for(int i=0; i< runningNOLength;i++)
    {
        runningNO = [runningNO stringByAppendingString:arrValue[i + indexStart]];
    }
    
    self.kRunningNO = runningNO;
    indexStart = indexStart + runningNOLength;
    
    // 扩展头部长度 - 2字节
    NSString *expandHead = @"";
    for(int i=0; i< runningNOLength;i++)
    {
        expandHead = [expandHead stringByAppendingString:arrValue[i + indexStart]];
    }
    
    self.kExpandHeadLength = [NSString stringWithFormat:@"%ld",[BluetoothUtil HexToDecimal:expandHead]];
    indexStart = indexStart + expandHeadLength;
    
    // CRC校验码起始位下标index
    int CRCStartIndex = (int)arrValue.count - CRCLength;
    
    // crc - 2字节
    NSString *CRC = @"";
    for(int i = CRCStartIndex; i< CRCLength + CRCStartIndex;i++)
    {
        CRC = [CRC stringByAppendingString:arrValue[i]];
    }
    
    self.kCRC = [NSString stringWithFormat:@"%ld",[BluetoothUtil HexToDecimal:CRC]];
    
    [self orgnizeDicResponse];
    
    
    NSLog(@"- - - - - - - - - - - 蓝牙应答解析数据 - - - - - - - -\n 同步头:%@        \n版本号:%@        \n帧长度:%@        \n帧长度:%ld       \n命令字:%@        \n流水号:%@        \n扩展头部长度:%@   \n扩展头部长度:%ld  \nCRC:%@          \nCRC:%ld         \n          CRC十六进制字符串%@",
          head,
          version,
          frame,
          [BluetoothUtil HexToDecimal:frame],
          order,
          runningNO,
          expandHead,
          [BluetoothUtil HexToDecimal:expandHead],
          CRC,
          [BluetoothUtil HexToDecimal:CRC],
          [BluetoothUtil ToHexString:[BluetoothUtil HexToDecimal:CRC]]);

    // 判断是否存在其他类型的数据
    // CRC起始index 与 之前其他数据计算的预订CRC起始index(indexStart)比较
    // 如果差值不为0，则代表CRC校验码之前存在其他类型的数据(ExpandData)
    int space = CRCStartIndex - indexStart;
    if(space >0)
    {
        NSString *ExpandData = @"";
        for(int i = indexStart; i< CRCStartIndex;i++)
        {
            ExpandData = [ExpandData stringByAppendingString:
                          arrValue[i]];
        }
        NSLog(@"扩展数据:%@",self.kExpandData);
        self.kExpandData = ExpandData;
        [self orgnizeDicResponseWithExpand];
        [self encodeExpandDataByType];
    }
    return self.dicResponse;
}

/** 组织返回数据dicResponse 固定数据*/
- (void)orgnizeDicResponse
{
    [self.dicResponse removeAllObjects];
    [self.dicResponse setObject:self.kHead forKey:@"head"];
    [self.dicResponse setObject:self.kVersion forKey:@"version"];
    [self.dicResponse setObject:self.kFrameLength forKey:@"FrameLength"];
    [self.dicResponse setObject:self.kOrder forKey:@"order"];
    [self.dicResponse setObject:self.kRunningNO forKey:@"runningNO"];
    [self.dicResponse setObject:self.kExpandHeadLength forKey:@"ExpandHeadLength"];
    [self.dicResponse setObject:self.kCRC forKey:@"CRC"];
}
/** 组织返回数据dicResponse 非固定数据*/
- (void)orgnizeDicResponseWithExpand
{
    [self.dicResponse setObject:self.kExpandData forKey:@"ExpandData"];
}

/** 通过不同蓝牙通讯类型，解析ExpandData*/
- (void)encodeExpandDataByType
{
    switch (self.type) {
        case Other:
        {
            break;
        }
        case BL_2:
        {
            [self ExpandDataByBL_2];
            break;
        }
        case BL_11:
        {
            [self ExpandDataByBL_11];
            break;
        }
        case BL_15:
        {
            break;
        }
        default:
            break;
    }
}

/** 4.5.2	RFID锁码上传(0x0001)( 解锁器→智能手持机)
 *  RFID      -  6字节
 *  锁具类型    - 1字节
 */
- (void)ExpandDataByBL_2
{
    NSMutableArray *arrValue = [[NSMutableArray alloc] init];
    
    if(self.kExpandData.length %2 == 0)
    {
        for(int i=0; i< self.kExpandData.length; i=i+2)
        {
            NSString *str = [self.kExpandData substringWithRange:NSMakeRange(i, 2)];
            [arrValue addObject:str];
        }
    }

    // 从arrValue分段，每个字段开始取的长度计数
    int indexStart = 0;
    
    // RFID 码值 - 6字节
    NSString *RFID = @"";
    for(int i=0; i< RFIDLength;i++)
    {
        RFID = [RFID stringByAppendingString:arrValue[i + indexStart]];
        
    }
    NSLog(@"RFID：%@",RFID);
    self.kRFID = RFID;
    indexStart = indexStart + RFIDLength;
    
    // 锁具类型 - 1字节
    NSString *lockType = @"";
    for(int i=0; i< lockTypeLength;i++)
    {
        lockType = [lockType stringByAppendingString:arrValue[i + indexStart]];
    }
    self.kLockType = lockType;
    NSLog(@"lockType：%@",lockType);
    [self.dicResponse setObject:self.kRFID forKey:@"RFID"];
    [self.dicResponse setObject:self.kLockType forKey:@"LockType"];
    
    self.kExpandData = @"";
    self.kRFID = @"";
    self.kLockType = @"";
}

/** 4.5.11	解锁器复位命令应答(0x000A)(解锁器→智能手持机)
 *  复位结果      -  1字节
 */
- (void)ExpandDataByBL_11
{
    NSLog(@"%@",self.kExpandData);
    
    NSMutableArray *arrValue = [[NSMutableArray alloc] init];
    
    if(self.kExpandData.length %2 == 0)
    {
        for(int i=0; i< self.kExpandData.length; i=i+2)
        {
            NSString *str = [self.kExpandData substringWithRange:NSMakeRange(i, 2)];
            [arrValue addObject:str];
        }
    }
    
    NSString *ResetResult = @"";
    for(int i=0; i< resetResultLength;i++)
    {
        ResetResult = [ResetResult stringByAppendingString:arrValue[i]];
        
    }
  self.kResetResult = ResetResult;
    
  [self.dicResponse setObject:self.kResetResult forKey:@"ResetResult"];
    
  self.kResetResult = @"";
}
#pragma mark - 提供外部获取数据 - - - - - - - - - - - - - - - - - - - - -

/** 获取同步头 */
- (NSString *)GetHead
{
    return self.kHead;
}
/** 获取版本号*/
- (NSString *)GetVersion
{
    return self.kVersion;
}
/** 获取帧长度*/
- (NSString *)GetFrameLength
{
    return self.kFrameLength;
}
/** 获取命令字*/
- (NSString *)GetOrder
{
    return self.kOrder;
}
/** 获取流水号*/
- (NSString *)GetRunningNO
{
    return self.kRunningNO;
}
/** 获取扩展头部长度*/
- (NSString *)GetExpandHeadLength
{
    return self.kExpandHeadLength;
}
/** 获取CRC校验*/
- (NSString *)GetCRC
{
    return self.kCRC;
}
/** 获取扩展数据*/
- (NSString *)GetExpandData
{
    return self.kExpandData;
}
/** 获取锁类型*/
- (NSString *)GetLockType
{
    return self.kLockType;
}
/** 获取RFID*/
- (NSString *)GetRFID
{
    return self.kRFID;
}
/** 复位结果*/
- (NSString *)GetResetResult
{
    return self.kResetResult;
}

#pragma mark - 数据处理方法 - - - - - - - - - - - - - - - - - - - - -
/** 初始化数据*/
- (void)confignData
{
    self.dicResponse = [[NSMutableDictionary alloc] init];
    self.kHead              = @"";
    self.kVersion           = @"";
    self.kFrameLength       = @"";
    self.kOrder             = @"";
    self.kRunningNO         = @"";
    self.kExpandHeadLength  = @"";
    self.kCRC               = @"";
    self.kExpandData        = @"";
    self.kRFID              = @"";
    self.kLockType          = @"";
    self.kResetResult       = @"";
}



@end
