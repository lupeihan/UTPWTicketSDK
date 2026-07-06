
/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BleDataBackPassTool.m
 生成日期：  17/4/25.
 作者：    王芳
 文件说明： 解锁记录回传
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BleDataBackPassTool.h"
#import "DefineBle.h"
//#import "UTProgressShow.h"
//#import "RecordHelper.h"   // LPH TODO
#import "BlueDataRecordFile.h"

// 回传时间5秒都没收到数据，断开蓝牙
#define recallDataTime 5.0
// E匙通操作记录分段值 - 蓝牙回传操作记录，每96帧数据为一段；每到96帧，需要再发送一次link，以前遗留下来的设计思想
#define EstRecordSection 96
@interface BleDataBackPassTool()

/** 是否回传数据*/
@property (nonatomic,assign) BOOL isRecallData;

@end

@implementation BleDataBackPassTool

+ (void)historyOperation:(void (^) (HistoryOpResult result)) uploadFinishBlock{
//    dispatch_async(dispatch_get_main_queue(), ^{
//
//        [UTMessageShow showStatusWithGif:@"回传中"];
//    });
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
          [[self alloc] historyOperation:uploadFinishBlock];
    });
}




#pragma mark - 操作记录回传 - - - - - - - - - - - - - - - -
- (void)historyOperation:(void (^) (HistoryOpResult result)) uploadFinishBlock
{

    self.isRecallData = NO;

//    if (USER_INFOR.statute_type == STATUTE_EST) {
//        NSString *checkString=@"00 0F 04 00 00 00 00";
//        [BluetoothTool sendData:[BluetoothInstruction SingleFrame:CMD_SendSingleData data:[BluetoothUtil dataWithHexString:checkString]].allData OperString:@"查询解锁器追忆信息数目"];
//    }else{
//         Byte version[8] = {0x00};
//        [BluetoothTool sendData:[BluetoothInstruction LinkFrame:LINK_RecNoDetection synchronousVersionData:[NSData dataWithBytes:&version length:sizeof(version)]].allData OperString:@"自学钥匙数据蓝牙下发"];
//    }
    Byte version[8] = {0x00};
   [BluetoothTool sendData:[BluetoothInstruction LinkFrame:LINK_RecNoDetection synchronousVersionData:[NSData dataWithBytes:&version length:sizeof(version)]].allData OperString:@"自学钥匙数据蓝牙下发"];
    __weak typeof(self) weakSelf = self;
    __block NSMutableData *historyData = [NSMutableData data];
    __block NSInteger frameCount = 0;
    __block NSInteger historyOpCount = 0;
    __block NSInteger i = 0;


    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(recallDataTime * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakSelf recallResponse:uploadFinishBlock];
    });
    
    [[BluetoothTool shareInstance] setNotifyCharacteristicBlock:^(CBCharacteristic *characteristic,NSData *recvData,NSError *error){
        
        [BlueDataRecordFile writeFile:recvData OperString:@"接收钥匙回传数据"];
        
        BluetoothInstruction *ins = [BluetoothInstruction  initWithByteData:recvData];
        if (ins.function == FUNCTION_Ack && ins.cmd == LINK_RecNoDetection) //没有操作记录
        {
             // Link Ack
        }else if(ins.function == FUNCTION_Ack  && ins.cmd == CMD_SendSingleData){
            // 查询解锁器追忆信息数目 Ack

        }else if(ins.function == FUNCTION_RecSingleData  && ins.cmd == CMD_RecSingleData){

             [BluetoothTool sendData:[BluetoothInstruction ACKFrame:CMD_RecSingleData
                                                             taskNo:NODATA
                                                          otherData:nil].allData
                          OperString:@"钥匙上传追忆信息确认ACK"];
          
             historyOpCount = CFSwapInt16BigToHost(*(int16_t*)([[ins.bodyData subdataWithRange:NSMakeRange(3, 2)] bytes]));
            NSLog(@"钥匙上传追忆信息数目 %ld",(long)historyOpCount);
            if(historyOpCount < 1)
            {
                if (uploadFinishBlock) {
                    uploadFinishBlock(History_Op_Empty);
                    return ;
                }
            }else
            {
                dispatch_time_t timer = dispatch_time(DISPATCH_TIME_NOW, 0.5 * NSEC_PER_SEC);
                dispatch_after(timer, dispatch_get_main_queue(), ^{
                    
                   [self recordSendLink];
                });
            }

        }
        else if (ins.function == FUNCTION_RecMutalInfo && ins.cmd == CMD_HistoryKey) {

            frameCount = CFSwapInt16BigToHost(*(int16_t*)([[ins.bodyData subdataWithRange:NSMakeRange(1, 2)] bytes]));

            // 钥匙已操作项数 从下标第33个开始取2位
            if(ins.bodyData.length > 35)
            {
                historyOpCount = CFSwapInt16BigToHost(*(int16_t*)([[ins.bodyData subdataWithRange:NSMakeRange(33, 2)] bytes]));
            }
            
            NSLog(@"帧数 = %ld,  记录数 = %ld",(long)frameCount,(long)historyOpCount);
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                
                [BluetoothTool sendData:[BluetoothInstruction
                                         ACKFrame:CMD_HistoryKey
                                         taskNo:NODATA otherData:nil].allData
                             OperString:@"操作记录回传确认ACK"];
                
            });
        
        }else  if(ins.function == FUNCTION_RecMutalData && ins.cmd == CMD_HistoryKey){

            self.isRecallData = YES;

            [BluetoothTool sendData:[BluetoothInstruction ACKFrame:CMD_HistoryKey taskNo:NODATA otherData:nil].allData OperString:@"操作记录回传确认ACK"];
            i++;
            //第一帧为垃圾帧
            if(i!=1){
                [historyData appendData:[ins.bodyData subdataWithRange:NSMakeRange(2, ins.bodyData.length-2)]];
            }
            
            if(i%EstRecordSection == 0)
            {
                i = i-EstRecordSection;
                //每96帧，需要发一次link
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [weakSelf recordSendLink];
                });
                NSLog(@"帧数 = %ld,  记录数 = %ld",(long)frameCount,(long)historyOpCount);
            } else if  (i == frameCount)
            {
                //接收追忆数据完成 解析数据上传
                self.isRecallData = NO;
                [BleDataBackPassTool parseOpResult:historyData historyOpCount:historyOpCount uploadFinishBlock:uploadFinishBlock];
            }
        }else if (ins.function == FUNCTION_Nak)
        {
            self.isRecallData = NO;
//            [UTMessageShow ShowErrorString:@"获取操作记录失败"];
            [BluetoothTool stopBluetooth];
            if (uploadFinishBlock) {

                uploadFinishBlock(History_Op_Fail_BT);
                return;
            }
        }

    }];
}


/** 回传操作记录蓝牙Link发送*/
- (void)recordSendLink
{
    
    Byte linkVersion[8] = {0x61,0x00,0x05,0x0E,0x0A,0x12,0x01,0x11};
    [BluetoothTool sendData:[BluetoothInstruction
                             LinkFrame:LINK_RecDetection
                             synchronousVersionData:[NSData dataWithBytes:&linkVersion length:sizeof(linkVersion)]].allData
                 OperString:@"操作记录回传(每96帧需再发送link)"];
    
}


/** 回传响应，超过时间未响应则断开回传*/
- (void)recallResponse:(void (^) (HistoryOpResult result)) uploadFinishBlock
{
    if(self.isRecallData == NO)
    {
//        [UTMessageShow Dismiss];
        if (uploadFinishBlock) {
            uploadFinishBlock(History_Op_Empty);
        }
    }
}



/**  解析上传锁控（EST）操作记录
 *   回调记录结果HistoryOpResult
 */
+ (void)parseOpResult:(NSData *)historyData historyOpCount:(NSInteger)historyOpCount  uploadFinishBlock:(void (^)(HistoryOpResult result))uploadFinishBlock
{
    [BleDataBackPassTool parseOpResult:historyData historyOpCount:historyOpCount uploadFinishBlock:uploadFinishBlock arrayResultBlock:nil];
}


/**  解析操作记录*/
+ (void)parseOpResult:(NSData *)historyData historyOpCount:(NSInteger)historyOpCount  uploadFinishBlock:(void (^)(HistoryOpResult result))uploadFinishBlock arrayResultBlock:(void (^)(NSArray *arrResult))arrayResultBlock
{
    // LPH TODO
    
    
//    NSLog(@"操作次数总计为：%ld个接收数据完成==== %@",(long)historyOpCount,historyData);
//    //解析操作结果，31个字节
//    NSMutableArray *resultArr  = [NSMutableArray array];
//    NSString *time;
//    NSInteger opResult = 0;
//    NSString *rfid;
//    NSData *tem;
//    NSData *temName;
//    NSDateFormatter *format = [[NSDateFormatter alloc] init];
//    NSDate *OPERATETIME;
//    NSString *OPERATIONDESC;
//    NSDictionary *dic = [NSDictionary dictionary];
//    NSArray *code;
//    NSString *operater;
//    Byte zoreByte[12] = {0x00};
//    NSInteger index = 0;
//    
//    [format setDateFormat:@"yyMMddHHmmss"];
//    
//    for (int i=0; i< historyOpCount; i++)
//    {
//        if(historyData.length < 1)
//        {
//            continue;
//        }
//        
//        if(historyData.length < i*HISTORYOPERATIONLENGTH + HISTORYOPERATIONLENGTH)
//        {
//            continue;
//        }
//        tem = [historyData subdataWithRange:NSMakeRange(i*HISTORYOPERATIONLENGTH, HISTORYOPERATIONLENGTH)];
//        
//        // 容错
//        if(tem.length < 33)
//        {
//           continue;
//        }
//        
//        rfid = [BluetoothUtil dataToHexString:[tem subdataWithRange:NSMakeRange(0, 6)]];
//        
//        NSInteger deviceId = CFSwapInt16BigToHost(*(int16_t*)([[tem subdataWithRange:NSMakeRange(6, 2)] bytes]));
//        
//        [[tem subdataWithRange:NSMakeRange(8, 1)] getBytes:&opResult length:1];
//        
//        time = [BluetoothUtil dataToHexString:[tem subdataWithRange:NSMakeRange(9, 6)]];
//        
//        
//        OPERATETIME  = [format dateFromString:time];
//        OPERATETIME  = [OPERATETIME dateByAddingTimeInterval:60*60*8];
//        
//        temName = [tem subdataWithRange:NSMakeRange(15, 12)];
//        
//        if ([temName isEqualToData:[NSData dataWithBytes:&zoreByte length:12]]) {
//            operater = @"";
//        }else
//        {
//            operater = [BluetoothUtil getGB2312StringFromData:temName];
//            operater = [operater stringByReplacingOccurrencesOfString:@"\0" withString:@""];
//            if(!operater)
//            {
//                operater = @"";
//            }
//        }
//        
//        index = CFSwapInt32BigToHost(*(int*)([[tem subdataWithRange:NSMakeRange(29, 4)] bytes]));
//        
//        NSLog(@"操作结果打印信息 ：rfid === %@,matrix ==== %ld,opResult === %ld,time === %@ , operator === %@ ,index = %ld",rfid,(long)deviceId,(long)opResult,OPERATETIME,operater,(long)index);
//        
//        OPERATIONDESC = [BleDataBackPassTool OperationResult:opResult];
//        
//        code = [UTDB selectTableByCloumn:kColleCode cloumn:@"Matrix" value:[NSString stringWithFormat: @"%ld",(long)deviceId]];
//        
//        long rfid10 = strtoul([rfid UTF8String],0,16);
//        
//        // 容错
//        if(rfid10 < 1)
//        {
//            continue;
//        }
//        
//        //要保证任务的IDXID是唯一的
//        NSArray *tasks = [UTDB selectTableByCloumn:kTaskLog cloumn:@"IDXID" value:[NSString stringWithFormat:@"%ld",(long)index]];
//                
//        dic = @{@"Rfid":[NSNumber numberWithLong:rfid10],
//                @"OperateTime":OPERATETIME,
//                @"OperationResult":[NSNumber numberWithInteger:opResult],
//                @"LockTypeId":code.firstObject[@"Property"] == nil?@0:code.firstObject[@"Property"],
//                @"OperationDesc":OPERATIONDESC,
//                @"Writer":operater,
//                @"JsqTaskId":tasks.count == 0 ? @"":tasks.firstObject[@"GUID"],
//                };
//
//        [resultArr addObject:dic];
//        
//    }
//    if (resultArr.count < 1)
//    {
//        if (uploadFinishBlock)
//        {
//            uploadFinishBlock(History_Op_Empty);
//        }
//    }else{
//        
//        if(arrayResultBlock)
//        {
//            arrayResultBlock(resultArr.copy);
//        }
//        
//        // LPH TODO
////        [RecordHelper uploadOpResult:resultArr uploadFinishBlock:uploadFinishBlock];
//    }

}



/**  解锁结果描述*/
+ (NSString *)OperationResult:(NSInteger)operationResult
{
    NSString *resultStr = @"";
    switch (operationResult) {
        case 0:
            resultStr = @"合上锁";
            break;
        case 1:
            resultStr = @"打开锁"; 
            break;
        case 2:
            resultStr = @"开锁正常完成";
            break;
        case 3:
            resultStr = @"验电通过";
            break;
        case 4:
            resultStr = @"无权限";
            break;
        case 5:
            resultStr = @"有电，禁止操作";
            break;
        case 6:
            resultStr = @"验电无应答";
            break;
        case 7:
            resultStr = @"走错间隔";
            break;
        case 8:
            resultStr = @"巡视完成";
            break;
            
        default:
            break;
    }
    return resultStr;
}
@end
