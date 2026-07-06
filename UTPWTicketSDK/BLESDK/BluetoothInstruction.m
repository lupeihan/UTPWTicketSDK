/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothInstruction.m
 生成日期：  17/3/27.
 作者：     王芳
 文件说明： 
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BluetoothInstruction.h"

@interface BluetoothInstruction()


@end

@implementation BluetoothInstruction


/**初始化报文格式
 * 同步头、功能码、报文长度（数据正文长度）、命令字、数据正文、校验码(不包括同步头和校验码本身)
 */
- (instancetype)initWithInstruction:(Byte)function cmd:(Byte)cmd body:(NSData*)body {
    self = [super init];
    NSMutableData *allByte = [NSMutableData dataWithBytes:&SYNC_HEAD length:sizeof(SYNC_HEAD)];
    
    [allByte appendBytes:&function length:sizeof(function)];
    
    self.function = function;
    
    //报文长度 高字节在前，低字节在后
    NSUInteger i = body.length;
    self.bodyLength = i;
    
//    NSUInteger len = ntohs(i);
//    NSData *length = [NSData dataWithBytes: &len length: 2];
//    [allByte appendData:length];
    NSData *length = [NSData dataWithBytes: &i length: 2];
    [allByte appendData:[length subdataWithRange:NSMakeRange(1, 1)]];
    [allByte appendData:[length subdataWithRange:NSMakeRange(0, 1)]];
    
    [allByte appendBytes:&cmd length:sizeof(cmd)];
    
    [allByte appendData:body];
    
//    NSData *crc16CheckData = [allByte subdataWithRange:NSMakeRange(4, allByte.length-4)];
    NSMutableData *crc16CheckData = [NSMutableData data];
    [crc16CheckData appendBytes:&function length:sizeof(function)];
    [crc16CheckData appendData:[length subdataWithRange:NSMakeRange(1, 1)]];
    [crc16CheckData appendData:[length subdataWithRange:NSMakeRange(0, 1)]];
    [crc16CheckData appendBytes:&cmd length:sizeof(cmd)];
    [crc16CheckData appendData:body];
    
    //校验码 高字节在前
    unsigned short crc16Sum = [BluetoothUtil CRC16:crc16CheckData];
    Byte crc16Sumb1 = (crc16Sum >> 8) & 0xFF;
    Byte crc16Sumb2 = crc16Sum & 0xFF;

    [allByte appendBytes:&crc16Sumb1 length:sizeof(crc16Sumb1)];
    [allByte appendBytes:&crc16Sumb2 length:sizeof(crc16Sumb2)];

    self.allData = allByte;
    return self;
}

/**解析接收的数据
 */
- (instancetype)initWithByteData:(NSData*)data
{
    self = [super init];

    // 同步头
    NSData *head = [data subdataWithRange:NSMakeRange(0, 4)];
    if (![head isEqualToData:[NSData dataWithBytes:&SYNC_HEAD length:sizeof(SYNC_HEAD)]]) {
        return nil;
    }
    
    unsigned char function;
    [data getBytes:&function range:NSMakeRange(4, 1)];
    self.function = function;
    
    NSInteger bodyLength = 0;
    NSInteger bodyLength2 = 0;
    [[data subdataWithRange:NSMakeRange(5, 1)]  getBytes:&bodyLength length:1];
//    NSLog(@"bodyLength1:%ld",(long)bodyLength);
    [[data subdataWithRange:NSMakeRange(6, 1)]  getBytes:&bodyLength2 length:1];
//    NSLog(@"bodyLength2:%ld",(long)bodyLength2);
    self.bodyLength  = bodyLength*256 + bodyLength2;
//    NSLog(@"bodyLength:%ld",(long)self.bodyLength);
    
    unsigned char cmd;
    [data getBytes:&cmd range:NSMakeRange(7, 1)];
    self.cmd = cmd;
    
    
    self.bodyData = [data subdataWithRange:NSMakeRange(8, self.bodyLength)];
    
    return self;
}

/** 
 * 确认ACK
 * 1.当接收的帧无命令字节时，应返回命令字0x00
 * 2.数据中文为  保留（8BYTES 先高后低） + 其他数据
 * 3.保留字节的7个字节暂时没有实际含义的字节，为以后扩展用，当前赋值0 在采取蓝牙传输方式下，接收操作票时第一个字节为钥匙当前任务号值，其他情况下暂时无实际含义
 * 4.其他数据 的含义见具体命令的解释
 */
+ (instancetype) ACKFrame:(Byte)cmd taskNo:(Byte)taskNo otherData:(NSData *)otherData
{
     NSMutableData *bodyData = [NSMutableData data];
    
    if (taskNo != NODATA)
    {
        Byte keepByte[7] = {0x00,0x00,0x00,0x00,0x00,0x00,0x00};
        [bodyData appendBytes:&keepByte length:sizeof(keepByte)];
        NSData *taskNoData = [NSData dataWithBytes:&taskNo length:1];
        [bodyData appendData:taskNoData];
    }
    
   
    if (bodyData)
    {
         [bodyData appendData:otherData];
    }
    return [[self alloc] initWithInstruction:FUNCTION_Ack cmd:cmd body:bodyData];
}

/**
 * 不确认NAK
 * 1.当接收的帧无命令字节时，应返回命令字0x00
 * 2.数据中文为  保留（8BYTES 先高后低） + 其他数据
 * 3.保留字节的7个字节暂时没有实际含义的字节，为以后扩展用，当前赋值0 在采取蓝牙传输方式下，接收操作票时第一个字节为钥匙当前任务号值，其他情况下暂时无实际含义
 * 4.其他数据 的含义见具体命令的解释
 * 5.NCK错误码定义表   
                链路层:
                     0x01 无效的功能码
                     0x02  CRC校验码
                     0x03  字节数不符
                     0x04  接收超时
                     0x05  通讯超时
                 应用层:
                     0x81   无效的命令码
                     0x82   被叫设备的ID码错误
 */
+ (instancetype) NAKFrame:(Byte)cmd ErrorCode:(Byte)ErrorCode taskNo:(Byte)taskNo otherData:(NSData *)otherData
{
    NSData *taskNoData = [NSData dataWithBytes:&taskNo length:1];
    Byte keepByte[7] = {0x00,0x00,0x00,0x00,0x00,0x00,0x00};
    
    NSMutableData *bodyData = [NSMutableData dataWithBytes:&ErrorCode length:1];
    [bodyData appendData:taskNoData];
    [bodyData appendBytes:&keepByte length:sizeof(keepByte)];
    if (bodyData)
    {
        [bodyData appendData:otherData];
    }
    return [[self alloc] initWithInstruction:FUNCTION_Nak cmd:cmd body:bodyData];
}

/**校时LINK
 *   “应用层命令字”固定为0xFF，只为兼容，无需分析。
 *   钥匙不需对透传帧应答ACK，适配器也不对透传数据作重发处理！
 *   用于校时的透传数据包格式定义如下：
 */
+ (instancetype) PairTimeFrame
{
    NSMutableData *timeData = [NSMutableData data];
    Byte len[2] = {0x01, 0x06};
    NSData* nowTimeData = [BluetoothUtil dataWithHexString:[self currentTimeBCD]];
    [timeData appendBytes:&len length:sizeof(len)];
    [timeData appendData:nowTimeData];
    return [[self alloc] initWithInstruction:FUNCTION_Pair_Time cmd:0xFF body:timeData];
}

/**握手LINK
 *1.规约1.4开始，Link 0x11 ，以前 0x01  ；电子操作票的握手命令为0xF1
 *2.Link成功后在800ms内传输数据，否则要重新传输
 *3.Link特性字节（LinkFeatureByte）bit7--bit2保留为0，bit0：下行连接为1，上行连接为0
    bit1：为1：表示这次连接为无自学版本号匹配检查连接方式，表示建立连接通道，把自卸版本号传到钥匙，钥匙不进行判断；为0：表示这次连接为有自学版本号匹配检查连接方式
    LinkFeatureByte ： 0x00 : 上行连接有自学版本号检查
                  0x40 : 上行连接无自学版本号检查
                  0x80 : 下行连接有自学版本号检查
                  0xC0 : 下行连接无自学版本号检查
 *4.synchronousVersionData 为钥匙自学版本号
 */
+ (instancetype) LinkFrame:(Byte)LinkFeatureByte  synchronousVersionData:(NSData *)synchronousVersionData
{
    return [[self alloc] initWithInstruction:FUNCTION_Link cmd:LinkFeatureByte body:synchronousVersionData];
}

/**信息帧 （其他设备下传多帧数据信息帧命令）
 *  SectionFlag ： 段标志，初始段标志为0x00，其他从0x01开始，由小到大增加
 *  data     ：  在初始段信息帧里，data为初始化信息总纲
                 在其他段信息帧里，data为本段数据帧数
 */
+ (instancetype)InformationFrame:(Byte)cmd SectionFlag:(Byte)SectionFlag data:(NSData *)data
{
    NSMutableData *bodyData = [NSMutableData dataWithBytes:&SectionFlag length:1];
    [bodyData appendData:data];
    return [[self alloc] initWithInstruction:FUNCTION_SendMutalInfo cmd:cmd body:bodyData];
}

/**数据帧 （其他设备下传多帧数据数据帧命令）
 *  FrameNo  ：  帧号从0x01开始，由小到大增加
 *  data     ：  数据实体
 */
+ (instancetype)DataFrame:(Byte)cmd FrameNo:(NSUInteger)FrameNo data:(NSData *)data
{
    NSMutableData *frameCountData = [NSMutableData dataWithBytes:&FrameNo length:2];
    NSMutableData *bodyData = [NSMutableData dataWithData:[frameCountData subdataWithRange:NSMakeRange(1, 1)]];
    [bodyData appendData:[frameCountData subdataWithRange:NSMakeRange(0, 1)]];
    [bodyData appendData:data];
    return [[self alloc] initWithInstruction:FUNCTION_SendMutalData cmd:cmd body:bodyData];
}

/**一般的帧格式
 */
+ (instancetype)SingleFrame:(Byte)cmd data:(NSData *)data
{
   
    return [[self alloc] initWithInstruction:FUNCTION_SendSingleData cmd:cmd body:data];
}

/**升级帧格式
 *接收升级文件是以256字节为一帧处理，文件为256的整数倍
 */
+ (instancetype)UpgradeFrame:(NSData *)data
{
    Byte type[4] = {0x00,0x0C,0x01,0x00};
    NSMutableData *finalData = [NSMutableData dataWithBytes:&type length:sizeof(type)];
    [finalData appendData:data];
    
    return [[self alloc] initWithInstruction:FUNCTION_SendSingleData cmd:CMD_SendSingleData body:finalData];
}

/** 
 *解析接收的字节
 */
+ (instancetype)initWithByteData:(NSData*)data
{
   return  [[self alloc] initWithByteData:data];
}


/**
 *   返回当前时间 例如：11/05/16 08:42:25表示为110516084225（十进制BCD码）
 *   返回   NSString
 */
+ (NSString *)currentTimeBCD
{
    NSDateFormatter* dateFormatter;
    
    dateFormatter = [[NSDateFormatter alloc] init];
    
    [dateFormatter setDateFormat:@"yyMMddHHmmss"];
    
    NSString* string = [dateFormatter stringFromDate:[NSDate date]];

    return string;
}

@end
