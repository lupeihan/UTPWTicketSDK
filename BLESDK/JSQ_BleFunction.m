/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：  JSQ_BleFunction.m
 生成日期：2022/5/5.
 作者：     卢沛翰
 文件说明： 解锁器规约 - 钥匙操作封装
 修改人：
 修改日期：
 ****************************************************************************************/

#import "JSQ_BleFunction.h"
#import "DefineBle.h"
//#import "LPActionSheetPicker.h"
//#import "BluetoothConfignVC.h"



typedef NS_ENUM(NSInteger, BLETYPE) {
    
    type_ResetBLE = 0,     // 复位钥匙
    
    type_UpdateProgram = 1,        // 钥匙程序升级
    
    type_UpdateTUKU = 2        // 钥匙图库升级
};


@interface JSQ_BleFunction()<BluetoothDelegate>


// 蓝牙功能类型
@property (nonatomic,assign) BLETYPE bleTYPE;

// JSQ规约 解锁器升级bin data
@property (nonatomic ,strong)NSMutableData *jsqBinData;
// JSQ规约 解锁器升级数据总帧数
@property (nonatomic,assign) NSInteger jsqBinFrameCount;
// JSQ规约 解锁器升级当前帧数
@property (nonatomic,assign) NSInteger jsqBinCurrentFrame;



@end


@implementation JSQ_BleFunction

/** 默认蓝牙是否配置*/
- (BOOL)isHaveConfignBle
{
//    if(USER_INFOR.defaultBleName.length < 1)
//    {
//        [UTMessageShow showWithTitle:@"提示" message:[NSString stringWithFormat:@"%@,前往配置?",NODefaultBleConnect] OKBlock:^{
//            BluetoothConfignVC *vc = [[BluetoothConfignVC alloc] init];
//            [[[Util share] getCurrentVC].navigationController pushViewController:vc animated:NO];
//        } CancelBlock:nil];
//        
//        return NO;
//    }else
//    {
//        return YES;
//    }
    
    return YES;
}



- (void)bluetoothOrderResponse:(NSData *)response
{
    JsqBluetoothInstruction *jsqBluetoothInstruction = [[JsqBluetoothInstruction alloc] initWithData:response];

    switch (jsqBluetoothInstruction.cmd) {
        case BL_CMD_7:{

            JsqBluetoothInstruction *frame = [JsqBluetoothInstruction sendOperationResultResponse];
            [BluetoothTool sendData:frame.allData OperString:@"操作结果上传（0x0007）"];
            if(jsqBluetoothInstruction.bodyData.length < 16)
            {
                return;
            }
//            ServerOperateResult *dic =  [JSQHistoryRecordTool JSQOpResultParsing:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(0, 16)] ticketIndex:0  isShow:YES];
//
//            NSLog(@"---------%@",dic.OperationDesc);
//            [UTMessageShow ShowString:dic.OperationDesc];

//            [HistoryRecordUpTool uploadOpResult:[NSMutableArray arrayWithObject:[dic dicFromObject]] uploadFinishBlock:^(HistoryOpResult result) {
//
//            }];
        }
            break;
        case BL_CMD_A:{
            // 4.5.10    解锁器复位命令(0x0009) ( 智能手持机→解锁器)
            [self resetLockerWithRespnse:jsqBluetoothInstruction];
        }
            break;

        case BL_CMD_C:{
            //4.5.1.13    获取解锁器软件版本应答(0x000C) (解锁器↔智能手持机)
            [self JSQGetKeyVersion:jsqBluetoothInstruction];
        }
            break;
        case BL_CMD_26:{//下载信息帧应答
            //数据帧首帧
            [self JSQSendBinFileInfoFrame];
        }
            break;
        case BL_CMD_28:{//下载数据帧应答
            [self JSQSendBinFileDataFrame];
        }
            break;
        case BL_CMD_2A:{
            //下载完成应答
        }
            break;
        case BL_CMD_2B:{//下载结果上报
            [self JSQDownloadResultParsing:jsqBluetoothInstruction];
        }
            break;
        default:{
            NSLog(@"%@",response);
        }
            break;
    }
}


#pragma mark - 复位钥匙
/** 复位钥匙*/
- (void)resetKey:(JSQ_resetKeyBlock)jsq_resetKeyBlock
{
    if(![self isHaveConfignBle])
    {
        
        if(jsq_resetKeyBlock)
        {
            jsq_resetKeyBlock(NO);
        }
        return;
    }
    
//    [UTMessageShow showStatusWithGif:@"正在连接钥匙"];
    
    self.jsq_resetKeyBlock = jsq_resetKeyBlock;
    
    self.bleTYPE = type_ResetBLE;
    [BluetoothTool shareInstance].delegate = self;
    
    if ([BluetoothTool shareInstance].btState != CONNECTED) {
        [BluetoothTool startBluetooth];
    }
}

/** 下发复位钥匙*/
- (void)BLE_ResetKey
{
    JsqBluetoothInstruction *frame = [JsqBluetoothInstruction sendResetUnlocker];
    [BluetoothTool sendData:frame.allData OperString:@"复位指令"];
}
/** 复位响应*/
- (void)resetLockerWithRespnse:(JsqBluetoothInstruction *)frame
{
    int result = 0;
    [[frame.bodyData subdataWithRange:NSMakeRange(0, 1)] getBytes:&result length:sizeof(result)];

    if(result == 1)
    {
        if(self.jsq_resetKeyBlock)
        {
            self.jsq_resetKeyBlock(YES);
        }
    }else
    {
        if(self.jsq_resetKeyBlock)
        {
            self.jsq_resetKeyBlock(NO);
        }
    }

    [BluetoothTool stopBluetooth];
}



#pragma mark - 升级钥匙
/** 钥匙程序升级方法（解锁器规约）- 选择程序或者图库*/
- (void)updateKeyFunction:(void (^)(BOOL isUpdateSuccess, BOOL isTUKU))jsq_updateKeyBlock
{
    if(![self isHaveConfignBle])
    {
        
        if(jsq_updateKeyBlock)
        {
            jsq_updateKeyBlock(NO, NO);
        }
        return;
    }

    
//    [LPActionSheetPicker showPickerWithTitle:@"请选择升级文件" rows:@[@"钥匙程序",@"钥匙图库升级"] initialSelection:0 doneBlock:^(ActionSheetStringPicker *picker, NSInteger selectedIndex, id selectedValue) {
//        
//       if(selectedIndex == 0)
//       {
//           dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//               [self updateKey:^(BOOL isSuccess) {
//                   if(jsq_updateKeyBlock)
//                   {
//                       jsq_updateKeyBlock(isSuccess, NO);
//                   }
//               }];
//           });
//       }else
//       {
//           
//           dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//               [self updateKey_TUKU:^(BOOL isSuccess) {
//                   if(jsq_updateKeyBlock)
//                   {
//                       jsq_updateKeyBlock(isSuccess, YES);
//                   }
//               }];
//           });
//       }
//        
//    } cancelBlock:^(ActionSheetStringPicker *picker){
//        
//    } origin:[[Util share]getCurrentVC].view];
}


/** 升级钥匙程序*/
- (void)updateKeyProgram:(JSQ_updateKeyBlock)jsq_updateKeyBlock
{
//    [self updateKey:^(BOOL isSuccess) {
//        if(isSuccess)
//        {
//            [UTMessageShow ShowSuccessString:@"钥匙升级完成"];
//        }else
//        {
//            [UTMessageShow ShowErrorString:@"钥匙升级失败"];
//        }
//    }];
}
/** 升级钥匙图库程序*/
- (void)updateKeyTUKU:(JSQ_updateKeyBlock)jsq_updateKeyBlock
{
//    [self updateKey_TUKU:^(BOOL isSuccess) {
//        if(isSuccess)
//        {
//            [UTMessageShow ShowSuccessString:@"钥匙图库升级完成"];
//        }else
//        {
//            [UTMessageShow ShowErrorString:@"钥匙图库升级失败"];
//        }
//    }];
}



/** 获取当前解锁器版本号 JSQ规约*/
- (void)JSQGetCurrentVersion{
    if ([BluetoothTool shareInstance].btState == CONNECTED)
    {
        [BluetoothTool sendData: [JsqBluetoothInstruction sendGetSoftVersion].allData OperString:@"JSQ规约 - 获取钥匙版本号"];
    }else
    {
//        [UTMessageShow ShowErrorString:BleConnectFail];
    }
}

/** 升级钥匙*/
- (void)updateKey:(JSQ_updateKeyBlock)jsq_updateKeyBlock
{

//    [UTMessageShow showStatusWithGif:@"正在连接钥匙"];
    
    self.bleTYPE = type_UpdateProgram;
    self.jsq_updateKeyBlock = jsq_updateKeyBlock;

    [BluetoothTool shareInstance].delegate = self;
    
    if ([BluetoothTool shareInstance].btState != CONNECTED) {
        [BluetoothTool startBluetooth];
    }
}
/** 升级钥匙（图库）*/
- (void)updateKey_TUKU:(JSQ_updateKeyBlock)jsq_updateKeyBlock
{
//    [UTMessageShow showStatusWithGif:@"正在连接钥匙"];
    
    self.bleTYPE = type_UpdateTUKU;
    self.jsq_updateKeyBlock = jsq_updateKeyBlock;

    [BluetoothTool shareInstance].delegate = self;
    
    if ([BluetoothTool shareInstance].btState != CONNECTED) {
        [BluetoothTool startBluetooth];
    }
}

/** JSQ规约 解析解锁器上传的程序版本应答帧*/
- (void)JSQGetKeyVersion:(JsqBluetoothInstruction *)jsqBluetoothInstruction{
    
    NSData *dataVersion = [jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(0, 5)];
    NSLog(@"获取版本号 ==== %@",dataVersion);
    // 解锁器程序版本号
    NSString *strVersion = [self JSQVersionToString:dataVersion];
    
    // 解锁器图库版本号
    NSString *strTukuVersion = [self JSQVersionToString:jsqBluetoothInstruction.exHeadData];
    
    NSString *msg = @"";
    
    
//    if(self.bleTYPE == type_JSQ_UpdateProgram)
//    {
//        msg = [NSString stringWithFormat:@"当前钥匙程序版本:%@\n最新钥匙程序版本:%@\n是否升级？",strVersion,USER_INFOR.JSQProgramVersion];
//    }else
//    {
//        msg = [NSString stringWithFormat:@"当前图库版本:%@\n最新图库版本:%@\n是否升级？",strTukuVersion,USER_INFOR.JSQTukuVersion];
//    }
//        
//    
//    [UTMessageShow showWithTitle:@"升级" message:msg OKBlock:^{
//        
//        [self JSQUpdateKeyCode];
//    } CancelBlock:^{
//        [BluetoothTool stopBluetooth];
//    }];
}


// JSQ规约 升级钥匙程序/图库
- (void)JSQUpdateKeyCode{
    
//    NSData *binData ;
//    if (self.bleTYPE == type_UpdateTUKU) {
//       
//        binData = [NSData dataWithContentsOfFile:[[NSBundle mainBundle] pathForResource:USER_INFOR.JSQTukuVersion ofType:@"bin"]];
//        
//    }else{
//        
//        binData = [NSData dataWithContentsOfFile:[[NSBundle mainBundle] pathForResource:USER_INFOR.JSQProgramVersion ofType:@"bin"]];
//    }
//    
//    if (!binData) {
//        [UTMessageShow ShowErrorString: @"钥匙升级失败"];
//        return;
//    }
//    
//    NSMutableData *infoData = [NSMutableData data];
//    
//    NSUInteger length = binData.length;
//    NSUInteger ntohlLength = ntohl(length);
//    NSData *ntohlLengthData = [NSData dataWithBytes:&ntohlLength length:4];
//    [infoData appendData:ntohlLengthData];
//    
//    NSUInteger sum = [BluetoothUtil CRCSum:binData];
//    NSUInteger ntohlSum = ntohl(sum);
//    NSData *ntohlSumData = [NSData dataWithBytes:&ntohlSum length:4];
//    [infoData appendData:ntohlSumData];
//    
//    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
//    [formatter setDateFormat:@"yyyyMMddHHmmss"];
//    //时间为8字节 ，所以前面一位为0
//    [infoData  appendData:[BluetoothUtil stringToHexData:[NSString stringWithFormat:@"00%@",[formatter stringFromDate:[NSDate date]]]]];
//    
//    if (self.bleTYPE == type_UpdateTUKU) {
//        Byte  typeByte[1] = {0x02};//图库(02)升级
//        [infoData appendBytes:&typeByte length:sizeof(typeByte)];
//    }else{
//        Byte  typeByte[1] = {0x01};//程序升级
//        [infoData appendBytes:&typeByte length:sizeof(typeByte)];
//    }
//    
//    //binDataCount
//    self.jsqBinFrameCount = binData.length%PERFRAMELENGTH == 0 ? binData.length/PERFRAMELENGTH : binData.length/PERFRAMELENGTH+1;
//    self.jsqBinCurrentFrame = 0;
//    
//    //binData补零
//    NSUInteger garbageByteLength = self.jsqBinFrameCount * PERFRAMELENGTH - binData.length;
//    Byte garbageByte[PERFRAMELENGTH] = {0x00};
//    self.jsqBinData = [NSMutableData dataWithData:binData];
//    [self.jsqBinData appendBytes:&garbageByte length:garbageByteLength];
//    
//
//    [UTProgressShow showProgressWithCancelBlock:^{
//         [UTProgressShow dismissProgressView];
//         [BluetoothTool stopBluetooth];
//    }];
//    
//    [UTProgressShow progressViewWithFloatValue:0];
//    [UTProgressShow progressViewWithNoticeText:@"正在升级"];
//    JsqBluetoothInstruction *infoFrame = [JsqBluetoothInstruction JSQDownloadBinFileInfoFrame:infoData];
//    [BluetoothTool sendData:infoFrame.allData OperString:@"JSQ规约 - 解锁器升级信息帧"];
}

/** JSQ规约 发送升级文件信息帧*/
- (void)JSQSendBinFileInfoFrame{
    [BluetoothTool sendData:[JsqBluetoothInstruction JSQDownloadBinFileDataFrame:[self.jsqBinData subdataWithRange:NSMakeRange(self.jsqBinCurrentFrame*PERFRAMELENGTH, PERFRAMELENGTH)]].allData OperString:@"JSQ规约 - 程序升级数据帧"];
    
    float progress = (float)self.jsqBinCurrentFrame/(float)self.jsqBinFrameCount;
    
//    [UTProgressShow progressViewWithFloatValue:progress];
    self.jsqBinCurrentFrame++;
}

/** JSQ规约 发送升级文件数据帧*/
- (void)JSQSendBinFileDataFrame{
    if (self.jsqBinCurrentFrame < self.jsqBinFrameCount)
    {
        [BluetoothTool sendData:[JsqBluetoothInstruction JSQDownloadBinFileDataFrame:[self.jsqBinData subdataWithRange:NSMakeRange(self.jsqBinCurrentFrame*PERFRAMELENGTH, PERFRAMELENGTH)]].allData OperString:@"JSQ规约 - 程序升级数据帧"];
        
        float progress = (float)self.jsqBinCurrentFrame/(float)self.jsqBinFrameCount;
        
//        [UTProgressShow progressViewWithFloatValue:progress];
        
        
    }else if (self.jsqBinCurrentFrame == self.jsqBinFrameCount)//当数据帧发送完成时，发送应用程序下载完毕命令
    {
        [BluetoothTool sendData:[JsqBluetoothInstruction JSQDownloadBinFileFinish].allData OperString:@"JSQ规约 -当数据帧发送完成时，发送应用程序下载完毕命令"];
        
//        [UTProgressShow progressViewWithFloatValue:1];
//        [UTMessageShow ShowSuccessString:NSLocalizedString(@"JSQDownloadedSuccessfully", nil)];
//        [UTProgressShow dismissProgressView];
    }
    self.jsqBinCurrentFrame++;
}

/** JSQ规约 解锁器上报升级文件下载结果解析*/
- (void)JSQDownloadResultParsing:(JsqBluetoothInstruction *)jsqBluetoothInstruction{
    
    [BluetoothTool sendData:[JsqBluetoothInstruction JSQDownloadBinFileResultAck].allData OperString:@"JSQ规约 - 升级下载结果上报"];

    NSInteger result = 0;
    [jsqBluetoothInstruction.bodyData getBytes:&result length:1];
    
    if (result == 1) {
        
        if(self.jsq_updateKeyBlock)
        {
            self.jsq_updateKeyBlock(YES);
        }
//        [UTMessageShow ShowSuccessString:@"升级完成"];
        
    }else{
        if(self.jsq_updateKeyBlock)
        {
            self.jsq_updateKeyBlock(NO);
        }
//        [UTMessageShow ShowSuccessString:@"升级失败"];
    }
}
// 周围蓝牙外设Array
- (void)searchDeviceArray:(NSMutableArray *)array
{
//    BleModel *ble = [BleModel new];
//    ble.name = USER_INFOR.defaultBleName;
//    ble.UUID = USER_INFOR.defaultBleUUID;
//    
//    if(ble.name.length < 1)
//    {
//        return;
//    }
//    
//
//    NSMutableDictionary *dicBle = [[NSMutableDictionary alloc] init];
//    for(int i = 0; i<array.count; i++)
//    {
//        BleModel *bleArray = array[i];
//        
//        [dicBle setValue:bleArray.peripheral forKey:bleArray.name];
//        
//        
//        if([bleArray.name isEqualToString:ble.name])
//        {
//            [BluetoothTool connectPeripheral:bleArray.peripheral WithConnectionBlock:^{
//
//                if(self.bleTYPE == type_ResetBLE)
//                {
//                    [self BLE_ResetKey];
//                }
//                else if(self.bleTYPE == type_UpdateProgram)
//                {
//                    [self JSQGetCurrentVersion];
//                   
//                }else if(self.bleTYPE == type_UpdateTUKU)
//                {
//                    [self JSQGetCurrentVersion];
//                }
//                
////                [UTMessageShow DismissGif];
//            }];
//            [BluetoothTool stopScanBluetooth];
//        }
//    }
}

- (void)bluetoothReconnect:(CBPeripheral *)peripheral
{
//    if(self.reconnectBluetooth)
//    {
        [BluetoothTool startBluetooth];
//    }
}

- (void)connectTimeOut:(BtConnectState)state{
//     [UTMessageShow ShowErrorString: BleConnectTimeOut];
}


/** 解锁器版本号数据转字符串*/
- (NSString *)JSQVersionToString:(NSData *)JSQData
{
    NSString *str_10 = [BluetoothUtil data_to_string_10:JSQData];
    
    if(!str_10 || str_10.length <1 )
    {
        return @"";
    }
    NSMutableString *strResult = [[NSMutableString alloc] initWithString:str_10];
    
    // 解锁器版本1.00.01表示为：1，0，0，0，1；因此在index=1、4位置插入"."符号
    [strResult insertString:@"." atIndex:1];
    [strResult insertString:@"." atIndex:4];

    [strResult stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    return strResult;
}

@end
