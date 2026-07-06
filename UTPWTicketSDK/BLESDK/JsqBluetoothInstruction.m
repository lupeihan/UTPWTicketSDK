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

#import "JsqBluetoothInstruction.h"
#import "BluetoothUtil.h"
#import "BluetoothTool.h"


static const Byte VERSION[] = {0x31,0x2E,0x30,0x34};
@implementation JsqBluetoothInstruction


//  新蓝牙锁具命令簇   默认秘钥
NSString *default_key_temp = @"ut&&hz.com.12345";

/**
 *解析接收的数据（已通过CRC检验的数据）
 * farme === <4a5351434f4d 312e3032 0000001c 0001 0007 0000 0080d07f9918 a624>
 */
- (instancetype)initWithData:(NSData*)data
{
    self = [super init];
    
    // 同步头
    NSData *head = [data subdataWithRange:NSMakeRange(0, 6)];
    if (![head isEqualToData:[NSData dataWithBytes:&JSQ_HEAD length:sizeof(JSQ_HEAD)]]) {
        return nil;
    }
    
    // 版本号
//    self.version = [data subdataWithRange:NSMakeRange(6, 4)];

//    [[NSUserDefaults standardUserDefaults] setObject:self.version forKey:@"keyVersion"];
//    [[NSUserDefaults standardUserDefaults]synchronize];
    //    NSInteger frameLength = 0;
    //    NSInteger frameLength2 = 0;
    NSInteger frameLength3 = 0;
    NSInteger frameLength4 = 0;
    //    [[data subdataWithRange:NSMakeRange(10, 1)]  getBytes:&frameLength length:1];
    //    [[data subdataWithRange:NSMakeRange(11, 1)]  getBytes:&frameLength2 length:1];
    [[data subdataWithRange:NSMakeRange(12, 1)]  getBytes:&frameLength3 length:1];
    [[data subdataWithRange:NSMakeRange(13, 1)]  getBytes:&frameLength4 length:1];
    self.frameLength  = frameLength3*256 +frameLength4;
    
    NSInteger cmd1 = 0;
    NSInteger cmd2 = 0;
    [data getBytes:&cmd1 range:NSMakeRange(14, 1)];
    [data getBytes:&cmd2 range:NSMakeRange(15, 1)];
    self.cmd = cmd1*256 + cmd2;
    NSLog(@"cmd == %ld",(long)self.cmd);
    
    NSInteger num = 0;
    NSInteger num2 = 0;
    [data getBytes:&num range:NSMakeRange(16, 1)];
    [data getBytes:&num2 range:NSMakeRange(17, 1)];
    self.runningNO = num * 256 + num2;
    NSLog(@"runningNO == %ld",(long)self.runningNO);
    
    NSInteger exHeadDataLength1 = 0;
    NSInteger exHeadDataLength2 = 0;
    [data getBytes:&exHeadDataLength1 range:NSMakeRange(18, 1)];
    [data getBytes:&exHeadDataLength2 range:NSMakeRange(19, 1)];
    self.exHeadDataLength = exHeadDataLength1 * 256 + exHeadDataLength2;
    NSLog(@"exHeadDataLength == %ld",(long)self.exHeadDataLength);
    
    self.exHeadData = [data subdataWithRange:NSMakeRange(20, self.exHeadDataLength)];
    NSLog(@"exHeadData == %@",_exHeadData);
    self.bodyData = [data subdataWithRange:NSMakeRange(20+self.exHeadDataLength, self.frameLength - 22 - self.exHeadDataLength)];
    NSLog(@"bodyData == %@",self.bodyData);
    
    return self;
}

/**初始化报文格式
 * 同步头、功能码、报文长度（数据正文长度）、命令字、数据正文、校验码(不包括同步头和校验码本身)
 * 4a5351434f4d 312e3032 1600 0000  0200 0100 0027 c15c
 */
- (instancetype)initWithInstruction:(NSInteger)cmd exHeadBody:(NSData *)exHeadBody body:(NSData*)body
{
    self = [super init];
    NSMutableData *allByte = [NSMutableData dataWithBytes:&JSQ_HEAD length:sizeof(JSQ_HEAD)];
    
//    self.version = [[NSUserDefaults standardUserDefaults] objectForKey:@"keyVersion"];
//
//    //版本号
//    [allByte appendData:self.version];
      [allByte appendBytes:&VERSION length:sizeof(VERSION)];
//    //帧长度
//    [allByte appendData:self.version];
      [allByte appendBytes:&VERSION length:sizeof(VERSION)];
    
    //命令字
    int j =  ntohs((int)cmd);
    NSData *data = [NSData dataWithBytes:&j length:2];
    [allByte appendData:data];
    NSLog(@"cmd == %@",data);
    
    // 流水号
    int runningno = ntohs(1);
    [allByte appendBytes:&runningno length:2];
    
    //扩展区
    if (exHeadBody) {
        int exHeadLength =  ntohs((int)[exHeadBody length]);
        NSData *tem = [NSData dataWithBytes:&exHeadLength length:2];
        [allByte appendData:tem];
        [allByte appendData:exHeadBody];
    }else{
        Byte by[] = {0x00,0x00};
        [allByte appendBytes:&by length:sizeof(by)];
    }
    //帧数据区
    [allByte appendData:body];
    NSInteger frameLength = [allByte length] + 2;
    
    j = ntohl(frameLength);
    [allByte replaceBytesInRange:NSMakeRange(10, 4) withBytes:[[NSData dataWithBytes:&j length:4] bytes]];
    
    //除去同步头4byte 和 校验码2byte
    NSData *crc16CheckData = [allByte subdataWithRange:NSMakeRange(6, frameLength-8)];;
    
    //校验码 高字节在前
    unsigned short crc16Sum = [BluetoothUtil CRC16:crc16CheckData];
    Byte crc16Sumb1 = (crc16Sum >> 8) & 0xFF;
    Byte crc16Sumb2 = crc16Sum & 0xFF;
    
    [allByte appendBytes:&crc16Sumb1 length:sizeof(crc16Sumb1)];
    [allByte appendBytes:&crc16Sumb2 length:sizeof(crc16Sumb2)];
    
    self.allData = allByte;
//    BLELog(@"%@",allByte);
    return self;
}





/**初始化报文格式（蓝牙锁具操作调用）
 * 同步头、功能码、报文长度（数据正文长度）、命令字、数据正文、手持终端ID（新增）、校验码(不包括同步头和校验码本身)
 * 4a5351434f4d 312e3032 1600 0000  0200 0100 0027 c15c
 */
- (instancetype)initWithInstruction_BTLock:(NSInteger)cmd exHeadBody:(NSData *)exHeadBody body:(NSData*)body
{
    self = [super init];
    NSMutableData *allByte = [NSMutableData dataWithBytes:&JSQ_HEAD length:sizeof(JSQ_HEAD)];
    
     //版本号
      [allByte appendBytes:&VERSION length:sizeof(VERSION)];
     //帧长度
      [allByte appendBytes:&VERSION length:sizeof(VERSION)];
    
    //命令字
    int j =  ntohs((int)cmd);
    NSData *data = [NSData dataWithBytes:&j length:2];
    [allByte appendData:data];
    NSLog(@"cmd == %@",data);
    
    // 流水号
    int runningno = ntohs(1);
    [allByte appendBytes:&runningno length:2];
    
    //扩展区
    if (exHeadBody) {
        int exHeadLength =  ntohs((int)[exHeadBody length]);
        NSData *tem = [NSData dataWithBytes:&exHeadLength length:2];
        [allByte appendData:tem];
        [allByte appendData:exHeadBody];
    }else{
        Byte by[] = {0x00,0x00};
        [allByte appendBytes:&by length:sizeof(by)];
    }
    //帧数据区
    [allByte appendData:body];
    
//    // 手持终端ID
//    if(!dataPhoneUDID || dataPhoneUDID.length < 1)
//    {
//        Byte iPhoneID[8] = {0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00};
//        NSData *exHeadData = [NSData dataWithBytes:&iPhoneID length:sizeof(iPhoneID)];
//        [allByte appendData:exHeadData];
//    }else
//    {
//        [allByte appendData:dataPhoneUDID];
//    }
    
    
    NSInteger frameLength = [allByte length] + 2;
    
    j = ntohl(frameLength);
    [allByte replaceBytesInRange:NSMakeRange(10, 4) withBytes:[[NSData dataWithBytes:&j length:4] bytes]];
    
    
    //除去同步头4byte 和 校验码2byte
    NSData *crc16CheckData = [allByte subdataWithRange:NSMakeRange(6, frameLength-8)];;
    
    //校验码 高字节在前
    unsigned short crc16Sum = [BluetoothUtil CRC16:crc16CheckData];
    Byte crc16Sumb1 = (crc16Sum >> 8) & 0xFF;
    Byte crc16Sumb2 = crc16Sum & 0xFF;
    
    [allByte appendBytes:&crc16Sumb1 length:sizeof(crc16Sumb1)];
    [allByte appendBytes:&crc16Sumb2 length:sizeof(crc16Sumb2)];
    
    self.allData = allByte;

    return self;
}





#pragma mark - 组帧-----
/**    解锁器复位命令(0x0009) ( 智能手持机→解锁器)*/
+ (instancetype)sendResetUnlocker
{
    return [[self alloc] initWithInstruction:BL_CMD_9 exHeadBody:nil body:[NSData data]];
}
/** 4.5.3 RFID锁码上传应答(0x0002)( 智能手持机→解锁器)*/
+ (instancetype)sendGetCodeResponse
{
    return [[self alloc] initWithInstruction:BL_CMD_2 exHeadBody:nil body:[NSData data]];
}

/** 4.5.4    下发操作指令(0x0003)( 智能手持机→解锁器)*/
///< 4f4d 312e 3032 0000 0026 0003 0100 0000 110a19111939 0019 0080d07f 6997 0000 602f>
+ (instancetype)sendOperationOrderWithRFID:(NSString *)RFID
                                  LockType:(NSInteger)lockType
                                    needYd:(BOOL)needYd
{
    NSMutableData *body = [NSMutableData data];
    //校准时间 6byte
    NSDateFormatter *format = [[NSDateFormatter alloc] init];
    [format setDateFormat:@"yyMMddHHmmss"];
    [body  appendData:[BluetoothUtil stringToHexData:[format stringFromDate:[NSDate   date]]]];

    //锁具类型 2byte int 转nsdata
    int type = ntohs((int)lockType);
    NSData *tem = [NSData dataWithBytes:&type length:2];
    [body appendData:tem];
    
    //锁具操作描述字节 8byte
    [body appendData:[BluetoothUtil stringToHexData:RFID]];
    
    NSInteger opProperty =  [JsqLockOperDescHelper GetJsqOperationDescByte:lockType needYd:needYd opTimes:0];
    NSInteger property = ntohs(opProperty);
    [body appendData:[NSData dataWithBytes: &property length: 2]];
    
    return [[self alloc] initWithInstruction:BL_CMD_3 exHeadBody:nil body:body];
}

+ (instancetype)sendOperationOrder:(JsqOptCommand *)command
{
    NSMutableData *body = [NSMutableData data];
    //当前操作票序号
    NSData *ticketData;
    if (command.serialNumber != 0) {
        int ticketId = ntohl(command.serialNumber);
        ticketData = [NSData dataWithBytes:&ticketId length:4];
    }else{
        ticketData = nil;
    }
    
    //校准时间 6byte
    NSDateFormatter *format = [[NSDateFormatter alloc] init];
    format.timeZone = [NSTimeZone systemTimeZone];
    [format setDateFormat:@"yyMMddHHmmss"];
    [body  appendData:[BluetoothUtil stringToHexData:[BluetoothUtil timeStringFormHexString:[format stringFromDate:[NSDate date]]]]];
    //锁具类型 2byte int 转nsdata
    int type = ntohs((int)command.lockTypeId);
    NSData *tem = [NSData dataWithBytes:&type length:2];
    [body appendData:tem];
    
    //锁具操作描述字节 8byte
    [body appendData:[BluetoothUtil stringToHexData:command.rfid]];
    
    type = ntohs((int)command.jsqOptProperty);
    tem = [NSData dataWithBytes:&type length:2];
    [body appendData:tem];
    //    [body appendData:[BluetoothUtil stringToHexData:@"0000"]];
    
    //锁具操作附加信息
    if (command.operateExtraInfo) {
        [body appendData:command.operateExtraInfo];
    }
    return [[self alloc] initWithInstruction:BL_CMD_3 exHeadBody:ticketData body:body];
}

/** 4.5.1.6    下发RFID非法(0x0005)( 智能手持机→解锁器)*/
+ (instancetype)sendRfidIllegalCmd
{
    return [[self alloc] initWithInstruction:BL_CMD_5 exHeadBody:nil body:[NSData data]];
}


/** 4.5.9     收到操作结果应答(0x0008) ( 智能手持机→解锁器) */
+ (instancetype)sendOperationResultResponse
{
    return [[self alloc] initWithInstruction:BL_CMD_8 exHeadBody:nil body:[NSData data]];
}
/** 4.5.12 获取软件版本(0x000B)( 智能手持机→解锁器)*/
+ (instancetype)sendGetSoftVersion
{
    return [[self alloc] initWithInstruction:BL_CMD_B exHeadBody:nil body:[NSData data]];
}
/** 4.5.14     下发直接操作指令(0x000D) ( 智能手持机→解锁器) */
+ (instancetype)sendOperationOrderWithLockType:(NSInteger)lockType
{
    NSMutableData *body = [NSMutableData data];
    //校准时间 6byte
    NSDateFormatter *format = [[NSDateFormatter alloc] init];
    format.timeZone = [NSTimeZone systemTimeZone];
    [format setDateFormat:@"yyMMddHHmmss"];
    [body  appendData:[BluetoothUtil stringToHexData:[BluetoothUtil timeStringFormHexString:[format stringFromDate:[NSDate date]]]]];
    //锁具类型 2byte int 转nsdata
    int type = ntohs((int)lockType);
    NSData *tem = [NSData dataWithBytes:&type length:2];
    [body appendData:tem];
    //锁具操作描述字节 8byte
    [body appendData:[BluetoothUtil stringToHexData:@"80001884798D"]];
    [body appendData:[BluetoothUtil stringToHexData:@"0000"]];
    
    return [[self alloc] initWithInstruction:BL_CMD_3 exHeadBody:nil body:body];
}
/** 4.5.2.11   查询验电命令(0x0300) ( 智能手持机→蓝牙GYD-1B验电器)*/
+ (instancetype)sendCheckElectric
{
    return [[self alloc] initWithInstruction:BL_CMD_300 exHeadBody:nil body:[NSData data]];
}
/** 4.5.2.13    修改设备蓝牙名称命令(0x0302) (智能手持机→蓝牙GYD-1B验电器)*/
+ (instancetype)sendRenameBt:(NSString *)btName
{
    NSData *btNameData = [BluetoothUtil getGB2312DataFromString:btName withEndByte:0x00];
    return [[self alloc] initWithInstruction:BL_CMD_302 exHeadBody:nil body:btNameData];
}
/** 4.5.2.15    验电标定命令(0x0304) (智能手持机→蓝牙GYD-1B验电器)*/
+ (instancetype)sendCalibrationCmd
{
    return [[self alloc] initWithInstruction:BL_CMD_304 exHeadBody:nil body:[NSData data]];
}
/** 4.5.2.13    修改JSQ名称命令(0x3B) (智能手持机→蓝牙GYD-1B验电器)*/
+ (instancetype)sendRenameJSQ:(NSString *)btName
{
    NSData *btNameData = [BluetoothUtil getGB2312DataFromString:btName withEndByte:0x00];
    return [[self alloc] initWithInstruction:BL_CMD_3B exHeadBody:nil body:btNameData];
}

#pragma mark -  开放型规约票操作 ---

/**信息帧 （其他设备下传多帧数据信息帧命令）
 *  data     ：  在初始段信息帧里，data为初始化信息总纲
 在其他段信息帧里，data为本段数据帧数
 */
+ (instancetype) JsqInformationFrame:(NSData *)infoData
{
    return [[self alloc] initWithInstruction:BL_CMD_19 exHeadBody:nil body:infoData];
}

/**数据帧 （其他设备下传多帧数据数据帧命令）
 *  index      :   操作票序号 4byte
 *  totalFrame :   数据总帧数
 *  FrameNo    ：  帧号从0x01开始，由小到大增加
 *  data       ：  操作票数据 最大256，不足补零
 */
+ (instancetype) JsqDataFrame:(NSInteger)index totalFrame:(NSInteger)totalFrame FrameNo:(NSInteger)FrameNo ticketData:(NSData *)ticketData
{
    NSMutableData *bodyData = [NSMutableData data];
    //操作票序号
    NSInteger dex = ntohl(index);
    NSData *temData = [NSData dataWithBytes:&dex length:4];
    [bodyData appendData:temData];
    //数据总帧数
//    temData = [NSData dataWithBytes:&totalFrame length:2];
//    [bodyData appendData:[temData subdataWithRange:NSMakeRange(1, 1)]];
//    [bodyData appendData:[temData subdataWithRange:NSMakeRange(0, 1)]];
    dex = ntohs(totalFrame);
    temData = [NSData dataWithBytes:&dex length:2];
    [bodyData appendData:temData];
    //帧号
    dex = ntohs(FrameNo);
    temData = [NSData dataWithBytes:&dex length:2];
    [bodyData appendData:temData];
//    temData = [NSData dataWithBytes:&FrameNo length:2];
//    [bodyData appendData:[temData subdataWithRange:NSMakeRange(1, 1)]];
//    [bodyData appendData:[temData subdataWithRange:NSMakeRange(0, 1)]];
    //操作票数据
    [bodyData appendData:ticketData];
    return [[self alloc] initWithInstruction:BL_CMD_1B exHeadBody:nil body:bodyData];
}

#pragma mark - 回传 ----
/**操作追忆信息获取
 *  deviceType  ： 请求端设备类型 4byte
 *  ticketIndex ：  操作票序号    4byte
 *  如果解锁器只存在追忆信息，那么操作票序号为0xFFFF，下面追忆回传的所有的操作票需要都为0xFFFF
 */
+ (instancetype)JSQGetRecallData:(NSInteger)ticketIndex{
    
    //APP设备类型 扩展首部数据
    Byte deviceType[4] = {0x00,0x00,0x00,0x02};
    NSData *exHeadData = [NSData dataWithBytes:&deviceType length:sizeof(deviceType)];
    //操作票序号
    NSData *bodyData ;
    if (ticketIndex == INT_MAX) {
        Byte index[4] = {0xFF,0xFF,0xFF,0xFF};
        bodyData = [NSData dataWithBytes:&index length:sizeof(index)];
    }else{
        NSInteger dex = ntohl(ticketIndex);
        bodyData = [NSData dataWithBytes:&dex length:4];
    }
  

    return [[self alloc] initWithInstruction:BL_CMD_1D exHeadBody:exHeadData body:bodyData];
}
/**操作追忆信息上报信息帧应答 0x0020
 *  ticketIndex ：  操作票序号    4byte
 */
+ (instancetype)JSQRecallInfoFrameACk:(NSInteger)ticketIndex{
    //操作票序号
    NSInteger dex = ntohl(ticketIndex);
    NSData *bodyData = [NSData dataWithBytes:&dex length:4];
    return [[self alloc] initWithInstruction:BL_CMD_20 exHeadBody:nil body:bodyData];
}
/**操作追忆信息上报数据帧应答 0x0020
 *  ticketIndex ：  操作票序号    4byte
 */
+ (instancetype)JSQRecallDataFrameACk:(NSInteger)ticketIndex{
    //操作票序号
    NSInteger dex = ntohl(ticketIndex);
    NSData *bodyData = [NSData dataWithBytes:&dex length:4];
    return [[self alloc] initWithInstruction:BL_CMD_22 exHeadBody:nil body:bodyData];
}
/**解锁器程序下载开始 0x0025
 *  data       ：   文件大小 4byte
                    校验和  4byte
                    时间对时 8byte
                    下载数据类型 1byte
 */
+ (instancetype)JSQDownloadBinFileInfoFrame:(NSData *)data{
    return [[self alloc] initWithInstruction:BL_CMD_25 exHeadBody:nil body:data];
}
/**解锁器程序下载数据 0x0027
 *  data       ：   256字节的整数倍，不足补0
 */
+ (instancetype)JSQDownloadBinFileDataFrame:(NSData *)data{
    return [[self alloc] initWithInstruction:BL_CMD_27 exHeadBody:nil body:data];
}
/**解锁器程序下载数据 0x0029
 */
+ (instancetype)JSQDownloadBinFileFinish{
    return [[self alloc] initWithInstruction:BL_CMD_29 exHeadBody:nil body:[NSData data]];
}
/**解锁器程序下载完毕应答 0x002C
 */
+ (instancetype)JSQDownloadBinFileResultAck{
    return [[self alloc] initWithInstruction:BL_CMD_2C exHeadBody:nil body:[NSData data]];
}

/**清除解锁器操作票 0x0039
 */
+ (instancetype)JSQClearTicketCmd{
    return [[self alloc] initWithInstruction:BL_CMD_39 exHeadBody:nil body:[NSData data]];
}

/**获取锁具状态命令 0x003F
 */
+ (instancetype)JSQGetLockStateCmd{
    return [[self alloc] initWithInstruction:BL_CMD_3F exHeadBody:nil body:[NSData data]];
}



#pragma mark - 新蓝牙锁具命令簇---
/** 4.5.5.1 查询锁具信息
 *  phoneID 手持终端ID（8字节,先高后低）
 */
+ (instancetype)sendCheckLockInfoWithPhoneID:(NSString *)phoneID
{

    NSData *body = [[self alloc] iPhoneUDIDSetting:phoneID];
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_01 exHeadBody:nil body:body];
}


/** 解析应答结果  4.5.5.2    查询锁具信息应答(0x0402)( 智能锁具→智能手持终端)*/
+ (void)bluetoothResponse_BL_CMD_04_02:(JsqBluetoothInstruction *)jsqBluetoothInstruction  successBlock:(void (^)( NSString *strPhoneUUID,  NSString *rfid,NSString *lockType, NSString *strLockElc))successBlock
{
    // 设备UUID
    NSString *strPhoneUUID = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(0, 8)]];
    // 锁码
    NSString *rfid = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(8, 6)]];
    // 锁类型
    NSString *lockType = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(14, 1)]];
    // 电池电压(2字节先高后低)
    NSString *lockElc = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(15, 2)]];
    NSString *strLockElc = [NSString stringWithFormat:@"%ld",[BluetoothUtil  HexToDecimal:lockElc]];

    if(successBlock)
    {
        successBlock(strPhoneUUID,rfid,lockType, strLockElc);
    }
  
}

/** 4.5.5.3    下发操作指令(0x0403)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  Time   校准时间(6 bytes,先高后低)
 *  RFID 智能锁具ID(6字节,先高后低)
 */
+ (instancetype)sendOperationWithPhoneID:(NSString *)phoneID Time:(NSString *)Time RFID:(NSString *)RFID Operate:(BleLockOperatorTYPE)Operate
{
    NSData *bodyPhoneID = [[self alloc] iPhoneUDIDSetting:phoneID];
    NSData *bodyRFID = [[self alloc] dataWithHexString:RFID];

    NSMutableData *body = [[NSMutableData alloc] init];

    NSData *timeData = [BluetoothUtil dataWithHexString:[BluetoothUtil timeStringFormHexString:Time]];
    [body appendData:timeData]; //校准时间 现在的时间
    [body appendData:bodyPhoneID];
    [body appendData:bodyRFID];
    
    // 操作类型
    NSString *OperatorType = @"";
    switch (Operate) {
        case type_BleLock_Close:
        {
            OperatorType = @"00";
        } break;
        case type_BleLock_Open:
        {
            OperatorType = @"01";
        } break;
        case type_BleLock_TotalClose:
        {
            OperatorType = @"FE";
        } break;
        case type_BleLock_AlwaysOpen:
        {
            OperatorType = @"FC";
        } break;
        case type_BleLock_TotalOpen:
        {
            OperatorType = @"FF";
        } break;
        case type_BleLock_TouchClose:{
            OperatorType = @"03";
        } break;
        default:
            break;
    }
    NSData *OperatorTypeData =  [[self alloc] dataWithHexString:OperatorType];
    
    [body appendData:OperatorTypeData];
    
    if(Operate == type_BleLock_TouchClose){
        // 接触型闭锁需要加扩展字段
        Byte by[] = {0x01,0x00};
        [body appendBytes:&by length:sizeof(by)];
    }
    
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_03 exHeadBody:nil body:body];
}

/** 4.5.5.6    收到操作结果应答(0x0408)( 智能手持终端→智能锁具)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 */
+ (instancetype)ReceiveResultWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID
{
    NSData *bodyPhoneID = [[self alloc] iPhoneUDIDSetting:phoneID];
    NSData *bodyRFID = [[self alloc] dataWithHexString:RFID];
    NSMutableData *body = [[NSMutableData alloc] init];
    [body appendData:bodyPhoneID];
    [body appendData:bodyRFID];
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_08 exHeadBody:nil body:body];
}

/** 4.5.5.7    获取锁具软件版本(0x040B) ( 智能手持终端→智能锁具)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 */
+ (instancetype)sendGetVersionWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID
{
    NSData *bodyPhoneID = [[self alloc] iPhoneUDIDSetting:phoneID];
    NSData *bodyRFID = [[self alloc] dataWithHexString:RFID];
    NSMutableData *body = [[NSMutableData alloc] init];
    [body appendData:bodyPhoneID];
    [body appendData:bodyRFID];
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_0B exHeadBody:nil body:body];
}


/** 4.5.5.9    下发蓝牙名称指令(0x040D)( 智能手持终端→智能锁具)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 *  Name：名称（中文时使用UrlEncode编码，即一个汉字占3个字节，最多可下发6个中文字符(共18个字节)。）
 */
+ (instancetype)sendBleNameWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID Name:(NSString *)Name
{
    NSData *bodyPhoneID = [[self alloc] iPhoneUDIDSetting:phoneID];
    NSData *bodyRFID = [[self alloc] dataWithHexString:RFID];
    NSMutableData *body = [[NSMutableData alloc] init];
    [body appendData:bodyPhoneID];
    [body appendData:bodyRFID];
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_0D exHeadBody:nil body:body];
}

/** 4.5.5.11    秘钥验证握手指令(0x04fb)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  key_temp   认证秘钥(16字节)
 *  RFID 智能锁具ID(6字节,先高后低)
 */
+ (instancetype)sendShakeWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID key_temp:(NSString *)key_temp
{
    // 认证秘钥
    NSString *keyTemp = @"";
    if(!key_temp || key_temp.length < 1)
    {
        keyTemp = default_key_temp;
    }else {
        keyTemp = key_temp;
    }
        
    NSData *bodyPhoneID = [[self alloc] iPhoneUDIDSetting:phoneID];
    NSString *strKey = [[self alloc] stringToHexStr:keyTemp];
    NSData *bodyKey = [[self alloc] dataWithHexString:strKey];
    NSData *bodyRFID = [[self alloc] dataWithHexString:RFID];
    NSMutableData *body = [[NSMutableData alloc] init];
    [body appendData:bodyPhoneID];
    [body appendData:bodyRFID];
    [body appendData:bodyKey];
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_FB exHeadBody:nil body:body];
}




/** 4.5.5.19   参数配置(0x0419)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 *   confignType 参数类型（1byte 先高后低）
 *   value 参数值（n byte 先高后低）
 */
+ (instancetype)confignBleLockWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID confignType:(BleConfignTYPE)confignType value:(NSString *)value
{
    NSData *bodyPhoneID = [[self alloc] iPhoneUDIDSetting:phoneID];
    NSData *bodyRFID = [[self alloc] dataWithHexString:RFID];

    NSMutableData *body = [[NSMutableData alloc] init];

    [body appendData:bodyPhoneID];
    [body appendData:bodyRFID];
    
    // 参数类型
    NSString *ConfignTypeStr = @"";
    // 参数值
    NSString *ValueStr = @"";
    switch (confignType) {
        case type_BleLock_Location:
        {
            ConfignTypeStr = @"1E";
            // 8个字节，前4个字节经度、后4个字节纬度
            NSString *value_16 = [BluetoothUtil stringToHex:value];
            ValueStr = value_16;
        } break;
        case type_BleLock_Company:
        {
            ConfignTypeStr = @"1F";
            // 租户需要补齐100字节
          NSString *value_16 = [BluetoothUtil stringToHex:value];
          NSString *value_16_complete =  [BluetoothUtil completeStringFormAfter:value_16 length:100];
          ValueStr = value_16_complete;
        } break;
        default:
            break;
    }
    
    // 参数类型Data
    NSData *ConfignTypeData =  [[self alloc] dataWithHexString:ConfignTypeStr];
    [body appendData:ConfignTypeData];
    // 值
    NSData *ValueStrData =  [[self alloc] dataWithHexString:ValueStr];
    [body appendData:ValueStrData];
    
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_19 exHeadBody:nil body:body];
}



/** 参数配置应答结果  4.5.5.20    参数配置应答(0x041A)( 智能锁具→智能手持终端)*/  //3039453042344543A4C13869F6AC00
+ (void)bluetoothResponse_BL_CMD_04_1A:(JsqBluetoothInstruction *)jsqBluetoothInstruction  successBlock:(void (^)(NSString *strPhoneUUID,  NSString *rfid, int Result))successBlock
{
 
    
    NSLog(@"解析参数配置应答结果报文: %@", [BluetoothUtil dataToHexString:jsqBluetoothInstruction.bodyData]);
    
    // 设备UUID
    NSString *strPhoneUUID = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(0, 8)]];
   
    // 锁码
    NSString *rfid = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(8, 6)]];
    
    // 读取参数结果   0x00 成功   0x01失败
    NSString *readResult = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(14, 1)]];
    int result = [readResult intValue];
    
    if(successBlock)
    {
        successBlock(strPhoneUUID, rfid,result );
    }
  
}






/** 4.5.5.37   读取参数配置(0x042B)
 *  phoneID 手持终端ID（8字节,先高后低）
 *  RFID 智能锁具ID(6字节,先高后低)
 *   confignType 参数类型（1byte 先高后低）
 */
+ (instancetype)getConfignBleLockWithPhoneID:(NSString *)phoneID RFID:(NSString *)RFID confignType:(BleConfignTYPE)confignType 
{
    NSData *bodyPhoneID = [[self alloc] iPhoneUDIDSetting:phoneID];
    NSData *bodyRFID = [[self alloc] dataWithHexString:RFID];

    NSMutableData *body = [[NSMutableData alloc] init];

    [body appendData:bodyPhoneID];
    [body appendData:bodyRFID];
    
    // 参数类型
    NSString *ConfignTypeStr = @"";
    switch (confignType) {
        case type_BleLock_Location:
        {
            ConfignTypeStr = @"1E";
        } break;
        case type_BleLock_Company:
        {
            ConfignTypeStr = @"1F";
        } break;
        default:
            break;
    }
    NSData *ConfignTypeData =  [[self alloc] dataWithHexString:ConfignTypeStr];

    [body appendData:ConfignTypeData];
    
    return [[self alloc] initWithInstruction_BTLock:BL_CMD_04_2B exHeadBody:nil body:body];
}





/** 解析读取参数配置应答结果  4.5.5.38    查询锁具信息应答(0x042C)( 智能锁具→智能手持终端)*/
// 示例： 756E6974656368000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
+ (void)bluetoothResponse_BL_CMD_04_2C:(JsqBluetoothInstruction *)jsqBluetoothInstruction  successBlock:(void (^)(NSString *strPhoneUUID,  NSString *rfid, int readResult,  NSString *confignType,NSString *value))successBlock
{
  //  3039453042344543 A4C138C4BD4A 01 1F
    
    NSLog(@"解析读取参数配置应答结果报文: %@", [BluetoothUtil dataToHexString:jsqBluetoothInstruction.bodyData]);
    
    // 设备UUID
    NSString *strPhoneUUID = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(0, 8)]];
    // 锁码
    NSString *rfid = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(8, 6)]];
    
    // 读取参数结果   0x00 成功   0x01失败
    NSString *readResult = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(14, 1)]];
    int result = [readResult intValue];
    
    // 参数类型
    NSString *confignType = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(15, 1)]];
   
    // 参数值
    NSString *value = @"";
    if(jsqBluetoothInstruction.bodyData.length > 16){
        
        NSString *valueDataStr = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(16, jsqBluetoothInstruction.bodyData.length - 16)]];

        NSMutableArray *arrValue = [[NSMutableArray alloc] init];
        
        // 2字符一个字节
        if(valueDataStr.length %2 == 0)
        {
            for(int i=0; i< valueDataStr.length; i=i+2)
            {
                NSString *str = [valueDataStr substringWithRange:NSMakeRange(i, 2)];
                [arrValue addObject:str];
            }
        }
        NSString *taneCode = @"";
        for(int i=0; i< [arrValue count] ;i++)
        {
            taneCode = [taneCode stringByAppendingString:[BluetoothUtil covertHexToString:arrValue[i]]];
        }
        value = taneCode;
    }
   
    if(successBlock)
    {
        successBlock(strPhoneUUID, rfid,result,confignType, value);
    }
}


/** 计算手持ID*/
- (NSData *)iPhoneUDIDSetting:(NSString *)guid
{
    if(!guid || guid.length < 8)
    {
        Byte iPhoneID[8] = {0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00};
        NSData *iPhoneIDData = [NSData dataWithBytes:&iPhoneID length:sizeof(iPhoneID)];
        return iPhoneIDData;
    }
        
    NSString *guidAppend = [self stringToHexStr:[guid substringToIndex:8]];
    NSData *data = [self dataWithHexString:guidAppend];
    return data;
}



/** 字符串转十六进制字符串*/
- (NSString *)stringToHexStr:(NSString *)hexStr
{
    NSString *str = @"";
    for (int i=0;  i<hexStr.length; i++) {
        int asciiCode = [hexStr characterAtIndex:i];
        NSString *ss = [self ToHexString:asciiCode];
        str = [NSString stringWithFormat:@"%@%@",str,ss];
    }
    return str;
}


/**
 *十六进制字符串转十六进制data
 */
- (NSData *)dataWithHexString:(NSString *)hexStr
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


/** 十进制转十六进制字符串 */
-  (NSString *)ToHexString:(long long int)tmpid
{
    NSString * result = [NSString stringWithFormat:@"%llx",tmpid];
    return [result uppercaseString];
}
@end
