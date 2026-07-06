/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BleFunction.m
 生成日期：  27/8/18.
 作者：     卢沛翰
 文件说明：  封装蓝牙方法的调用
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BleFunction.h"
#define NODefaultBleConnect @"未找到默认电子钥匙"



@interface BleFunction()


//自学数据帧
@property (nonatomic, strong) NSMutableData *dataBuffer;
//自学信息帧
@property (nonatomic, strong) NSMutableData *initiateInfoBuffer;
//数据帧总帧数
@property (nonatomic, assign) NSUInteger dataFrameCount;

@property (nonatomic,assign)BOOL MD5IsUp ;

//  是否在回传锁控的操作记录
@property (nonatomic,assign) BOOL isRecallSKData;

@end

@implementation BleFunction


+ (BleFunction *)shareInstance
{
    static BleFunction *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[BleFunction alloc] init];
    });
    
    return _shareInstance;
}



#pragma mark - 蓝牙票操作 - 传票授权钥匙
/** 传票授权钥匙*/
- (void)blueToothSendTicket:(NSDictionary *)data needCallBack:(BOOL)needCallBack isYdEstTask:(BOOL)isYdEstTask currentPeripheral:(CBPeripheral *)peripheral resultBlock:(void (^)(BOOL result))resultBlock
{
    self.currentPeripheral = peripheral;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            [self sendTicketAction:data needCallBack:needCallBack isYdEstTask:isYdEstTask  resultBlock:resultBlock];
        }];
        
    }else if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED)
    {
        [self sendTicketAction:data needCallBack:needCallBack isYdEstTask:isYdEstTask resultBlock:resultBlock];
    }
    else  if (!self.currentPeripheral)
    {
        dispatch_time_t delayTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5/*延迟执行时间*/ * NSEC_PER_SEC));
        
        dispatch_after(delayTime, dispatch_get_main_queue(), ^{
//            [UTMessageShow ShowErrorString:NODefaultBleConnect];
            
            if(resultBlock)
            {
                resultBlock(NO);
            }
        });
        
    }
}

/** 传票
 *  data：传票数据数据
 *  needCallBack：是否先回传数据
 *  isYdEstTask:  是否1D规约E匙通任务
 **/
- (void)sendTicketAction:(NSDictionary *)data needCallBack:(BOOL)needCallBack isYdEstTask:(BOOL)isYdEstTask resultBlock:(void (^)(BOOL result))resultBlock
{
    __weak __typeof__(self) weakSelf = self;
    
    if(needCallBack)
    {
        [BleDataBackPassTool historyOperation:^(HistoryOpResult result){
//            [UTMessageShow Dismiss];
            switch (result)
            {
                    case History_Op_Sucess:
                    break;
                    case History_Op_Empty:
                    break;
                    case History_Op_Fail_BT:
//                    [UTMessageShow ShowErrorString:@"蓝牙通讯出错"];
                    break;
                    case History_Op_Fail_NetWork:
                    break;
            }
            
//            [UTProgressShow showProgressWithCancelBlock:^{
//                // 取消界面时，断开蓝牙
//                [BluetoothTool stopBluetooth];
//            }];
//            [UTProgressShow progressViewWithFloatValue:0];
//            [UTProgressShow progressViewWithNoticeText:@"正在授权..."];
            
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [weakSelf transiteTicket:data isYdEstTask:isYdEstTask resultBlock:resultBlock];
                
            });
        }];
    }else
    {
//        [UTProgressShow showProgressWithCancelBlock:^{
//            // 取消界面时，断开蓝牙
//            [BluetoothTool stopBluetooth];
//        }];
//        [UTProgressShow progressViewWithFloatValue:0];
//        [UTProgressShow progressViewWithNoticeText:@"正在授权..."];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [weakSelf transiteTicket:data isYdEstTask:isYdEstTask resultBlock:resultBlock];
            
        });
    }
}


/** 传票*/
- (void)transiteTicket:(NSDictionary *)taskDic isYdEstTask:(BOOL)isYdEstTask resultBlock:(void (^)(BOOL result))resultBlock
{
    
    __weak typeof(self) weakSelf = self;
    if(!taskDic)
    {
        return;
    }


//    NSString *TaskGUID = taskDic[@"ticketid"];

    // 组帧票数据
    NSDictionary *ticketDataDic ;

//    if (USER_INFOR.statute_type == STATUTE_1D) {
//        //钥匙不需对透传帧应答ACK，适配器也不对透传数据作重发处理！
//       [BluetoothTool sendData:[BluetoothInstruction PairTimeFrame].allData OperString:@"对时"];
//        if (isYdEstTask) {
//            ticketDataDic = [YDTicketDataHelper ticketData:taskDic];
//        }else{
//            ticketDataDic = [YDFwTicketDataHelper ticketData:taskDic];
//        }
//    }else  if (USER_INFOR.statute_type == STATUTE_EST){
//      ticketDataDic =  [TicketDataHelper ticketData:taskDic];
//    }
//
//    if (!ticketDataDic) {
//
//        if(resultBlock)
//        {
//            resultBlock(NO);
//            [weakSelf sendTicketResult:NO];
//        }
//
//        return;
//    }
    NSMutableData *ticketInfo = ticketDataDic[@"ticketInfo"];
    NSMutableData *ticketData = ticketDataDic[@"ticketData"];
    NSInteger dataCount = [ticketDataDic[@"dataCount"] integerValue];

    //信息帧
    BluetoothInstruction *firstFrame = [BluetoothInstruction InformationFrame:CMD_AuthorKey SectionFlag:FIRSTSECTION data:ticketInfo];
    NSLog(@"信息 === %@",firstFrame.allData);
    [BluetoothTool sendData:firstFrame.allData OperString:@"传票"];

    __block NSUInteger frameCount = 0;
    [[BluetoothTool shareInstance] setNotifyCharacteristicBlock:^(CBCharacteristic *characteristic,NSData *recvData,NSError *error){
        NSLog(@"ACK应答 === %@",recvData);
        BluetoothInstruction *ins = [BluetoothInstruction  initWithByteData:recvData];

        if (ins.function == FUNCTION_Ack && ins.cmd == CMD_AuthorKey) {

            frameCount ++;
            if (frameCount > dataCount)
            {
                if(resultBlock)
                {
                    resultBlock(YES);
                    [weakSelf sendTicketResult:YES];
                }
                // 传票成功保存传票数据到数据库
//                [UTDB insertJSQTask:USER_INFOR.defaultBleName TaskGUID:TaskGUID];
                return ;
            }
            float progress = (float)frameCount/(float)dataCount;

//            [UTProgressShow progressViewWithFloatValue:progress];

            BluetoothInstruction *dataFrame = [BluetoothInstruction DataFrame:CMD_AuthorKey FrameNo:frameCount data:[ticketData subdataWithRange:NSMakeRange((frameCount-1)*PERFRAMELENGTH, PERFRAMELENGTH)]];
            NSLog(@"数据 %lu === %@",(unsigned long)frameCount,dataFrame.allData);
            [BluetoothTool sendData:dataFrame.allData OperString:@"传票"];

        }else if(ins.function == FUNCTION_Nak)
        {
            if(resultBlock)
            {
                resultBlock(NO);
                [weakSelf sendTicketResult:NO];
            }
        }
    }];
}

/** 传票结果*/
- (void)sendTicketResult:(BOOL)isSuccess
{
//    if(isSuccess)
//    {
//        [UTMessageShow ShowSuccessString:@"传票成功"];
//    }else
//    {
//        [UTMessageShow ShowErrorString:@"传票失败"];
//    }
//    [UTProgressShow dismissProgressView];
//    [UTMessageShow Dismiss];
    [BluetoothTool stopBluetooth];
}






#pragma mark - 事件 - 中止授权钥匙
/** 结束票*/
- (void)endTaskAction:(void (^)(void))successBlock currentPeripheral:(CBPeripheral *)peripheral
{
    self.currentPeripheral = peripheral;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            
            [self deleteTicketWithSuccessBlock:successBlock];
        }];
        
    }else  if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED){
        
        [self deleteTicketWithSuccessBlock:successBlock];
        
    }if (!self.currentPeripheral)
    {
//        [UTMessageShow ShowErrorString:NODefaultBleConnect];
    }
}




#pragma mark - 蓝牙票操作 - 结束票
/** 蓝牙钥匙结束票*/
- (void)deleteTicketWithSuccessBlock:(void (^)(void))successBlock
{
    NSString *deleteString = @"00 11 04 00 00 00 00";
    [BluetoothTool sendData:[BluetoothInstruction SingleFrame:CMD_SendSingleData data:[BluetoothUtil dataWithHexString:deleteString]].allData OperString:NODefaultBleConnect];
    [[BluetoothTool shareInstance] setNotifyCharacteristicBlock:^(CBCharacteristic *characteristic,NSData *recvData,NSError *error){
        BluetoothInstruction *ins = [BluetoothInstruction  initWithByteData:recvData];
        if (ins.function == FUNCTION_Ack && ins.cmd == CMD_SendSingleData) {
//            [UTMessageShow ShowSuccessString:@"删除票成功"];
            [BluetoothTool stopBluetooth];
            
            if(successBlock)
            {
                successBlock();
            }
            
        }else if(ins.function == FUNCTION_Nak)
        {
//            [UTMessageShow ShowErrorString:@"删除票失败"];
            [BluetoothTool stopBluetooth];
        }
    }];
}






#pragma mark - 事件 - 取消授权
/** 取消授权*/
- (void)cancelBleAuthorize:(void (^)(void))successBlock currentPeripheral:(CBPeripheral *)peripheral
{
    self.currentPeripheral = peripheral;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            
            [self bleCalcenLoginWithSuccessBlock:successBlock];
        }];
        
    }else  if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED)
    {
        [self bleCalcenLoginWithSuccessBlock:successBlock];
        
    }else if (!self.currentPeripheral)
    {
//        [UTMessageShow ShowErrorString:NODefaultBleConnect];
    }
}

#pragma mark - 事件执行 - 取消授权
/** 钥匙取消授权*/
- (void)bleCalcenLoginWithSuccessBlock:(void (^)(void))successBlock
{
    NSString *cancelString=@"00 06 06 00 00 00 00 00 00";
    [BluetoothTool sendData:[BluetoothInstruction SingleFrame:CMD_SendSingleData data:[BluetoothUtil dataWithHexString:cancelString]].allData OperString:@"钥匙取消授权"];
    [[BluetoothTool shareInstance] setNotifyCharacteristicBlock:^(CBCharacteristic *characteristic,NSData *recvData,NSError *error){
        BluetoothInstruction *ins = [BluetoothInstruction  initWithByteData:recvData];
        if (ins.function == FUNCTION_Ack && ins.cmd == CMD_SendSingleData) {
//            [UTMessageShow ShowSuccessString:@"取消登录成功"];
            [BluetoothTool stopBluetooth];
            
            if(successBlock)
            {
                successBlock();
            }
        }
    }];
}


#pragma mark - 事件执行 - 1D规约 记录正常回传
/** （正常）回传蓝牙数据*/
- (void)callBackBleDataShowTip:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock currentPeripheral:(CBPeripheral *)peripheral
{
    self.isRecallSKData = NO;
    self.currentPeripheral = peripheral;
    __weak typeof(self) weakSelf = self;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        // 未连接钥匙
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            
//            if (USER_INFOR.statute_type == STATUTE_1D) {
//                
//                [UTMessageShow showStatusWithGif:@"回传中"];
//                [weakSelf FW_1D_callBackBleDataShowTip:showTip successBlock:successBlock failBlock:failBlock currentPeripheral:peripheral];
//            }else{
//                
//                NSLog(@"JSQ、EST的回传记录 callBackAction callBackAction1");
//                [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
//            }
            
            NSLog(@"JSQ、EST的回传记录 callBackAction callBackAction1");
            [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
        }];
        
    }else if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED){
        // 已经连接钥匙
//        if (USER_INFOR.statute_type == STATUTE_1D) {
//            
//            [UTMessageShow showStatusWithGif:@"回传中"];
//            [weakSelf FW_1D_callBackBleDataShowTip:showTip successBlock:successBlock failBlock:failBlock currentPeripheral:peripheral];
//        }else{
//            
//            NSLog(@"JSQ、EST的回传记录  callBackAction callBackAction1");
//            [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
//        }
        
        NSLog(@"JSQ、EST的回传记录  callBackAction callBackAction1");
        [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
        
    }else if (!self.currentPeripheral)
    {
//        if(showTip)
//            [UTMessageShow ShowErrorString:NODefaultBleConnect];
    }
}


/** 防误1D规约（正常）回传蓝牙数据
 *   回传之后，再调用一次，回传3C钥匙回传的 锁控操作记录
 *   通过 isRecallSKData   标志是否回传锁控数据，当回传完成锁控数据之后断开蓝牙
 */
- (void)FW_1D_callBackBleDataShowTip:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock currentPeripheral:(CBPeripheral *)peripheral
{
    __weak typeof(self) weakSelf = self;
    
    [self YDCallBackAction:showTip successBlock:^{

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
    {
            NSLog(@"1D 规约回传完成，继续回传锁控数据");
            [weakSelf SKcallBackBleDataShowTip:showTip successBlock:successBlock failBlock:failBlock currentPeripheral:peripheral];
    });

    } failBlock:^{
        NSLog(@"1D规约回传功能回调");
    }];
}


/** （正常回传）锁控操作记录回调*/
- (void)SKcallBackBleDataShowTip:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock currentPeripheral:(CBPeripheral *)peripheral
{
    NSLog(@"走锁控的正常回传");
    // 标志正在回传锁控的数据
    self.isRecallSKData = YES;
    self.currentPeripheral = peripheral;
    
    __weak typeof(self) weakSelf = self;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            
//            if (USER_INFOR.statute_type == STATUTE_1D) {
//                
//                NSLog(@"锁控锁控 规约回传1");
//                [UTMessageShow showStatusWithGif:@"回传中"];
//                
//                [weakSelf YDCallBackAction:showTip successBlock:successBlock failBlock:failBlock];
//            }else{
//                
//                NSLog(@"callBackAction callBackAction2");
//                [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
//            }
            
            NSLog(@"callBackAction callBackAction2");
            [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
        }];
        
    }else if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED){
       
//        if (USER_INFOR.statute_type == STATUTE_1D) {
//            
//            NSLog(@"锁控锁控 规约回传2");
//            [UTMessageShow showStatusWithGif:@"回传中"];
//     
//            [weakSelf YDCallBackAction:showTip successBlock:successBlock failBlock:failBlock];
//        }else{
//            
//            NSLog(@"callBackAction callBackAction2");
//            [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
//        }
        NSLog(@"callBackAction callBackAction2");
        [weakSelf callBackAction:showTip successBlock:successBlock failBlock:failBlock];
    }else if (!self.currentPeripheral)
    {
//        if(showTip)
//            [UTMessageShow ShowErrorString:NODefaultBleConnect];
    }
}

/**1D 回传蓝牙数据*/
- (void)YDCallBackAction:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock{

//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
//    {
////        [UTMessageShow showStatusWithGif:@"回传中"];
//    });
// 
//    [YDBleDataBackPassTool historyOperation:^(HistoryOpResult result) {
//  
//        switch (result) {
//            case History_Op_Sucess:
//            {
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    [UTMessageShow ShowSuccessString:@"操作记录回传完成"];
//                    if(successBlock)
//                    {
//                        successBlock();
//                    }
//                });
//            }
//                break;
//            case History_Op_Empty:
//            {
//                if(showTip){
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        if(successBlock)
//                        {
//                            successBlock();
//                        }
//                    });
//                }else{
//                    [UTMessageShow Dismiss];
//                }
//            }
//                break;
//            case History_Op_Fail_BT:
//            {
//                if(showTip){
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        [UTMessageShow ShowErrorString:@"蓝牙通讯出错"];
//                        if(failBlock)
//                        {
//                            failBlock();
//                        }
//                    });
//                }
//            }
//                break;
//            case History_Op_Fail_NetWork:
//            {
//                // 无网络情况下也回调成功
//                if(showTip){
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        if(successBlock)
//                        {
//                            successBlock();
//                        }
//                    });
//                }else{
//                    [UTMessageShow DismissGif];
//                }
//            } break;
//            default:
//            { }break;
//        }
//        
//        
//        // LPH  改为回传锁控之后才断开（加了一层判断）
//        if(self.isRecallSKData == YES)
//        {
//            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                NSLog(@"正常回传 回传锁控之后才断开");
//                [BluetoothTool stopBluetooth];
//                [UTMessageShow DismissGif];
//            });
//        }
//        
//    }];
}




#pragma mark - 事件执行 - 1D规约  记录中止回传
/** 中止回传蓝牙数据 （3C钥匙  1D规约，中止回传）*/
- (void)stop_callBackBleDataShowTip:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock currentPeripheral:(CBPeripheral *)peripheral
{
    self.isRecallSKData = NO;
    self.currentPeripheral = peripheral;
    __weak typeof(self) weakSelf = self;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            
//            [UTMessageShow showStatusWithGif:@"回传中"];
            [weakSelf FW_1D_Stop_callBackBleDataShowTip:showTip successBlock:successBlock failBlock:failBlock currentPeripheral:peripheral];
            
        }];
        
    }else if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED){

        [weakSelf FW_1D_Stop_callBackBleDataShowTip:showTip successBlock:successBlock failBlock:failBlock currentPeripheral:peripheral];
        
    }else if (!self.currentPeripheral)
    {
//        if(showTip)
//            [UTMessageShow ShowErrorString:NODefaultBleConnect];
    }
}

/** 防误1D规约（中止）回传蓝牙数据
 *   回传之后，再调用一次，回传3C钥匙回传的 锁控操作记录
 *   通过 isRecallSKData   标志是否回传锁控数据，当回传完成锁控数据之后断开蓝牙
 */
- (void)FW_1D_Stop_callBackBleDataShowTip:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock currentPeripheral:(CBPeripheral *)peripheral
{
    __weak typeof(self) weakSelf = self;
    
    [self YDStopCallBackAction:showTip successBlock:^{

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
    {
            NSLog(@"1D 规约中止回传完成，继续回传锁控数据");
            [weakSelf SK_Stop_callBackBleDataShowTip:showTip successBlock:successBlock failBlock:failBlock currentPeripheral:peripheral];
    });

    } failBlock:^{
        NSLog(@"1D规约中止回传功能回调");
    }];
}


/** （中止回传）锁控操作记录回调*/
- (void)SK_Stop_callBackBleDataShowTip:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock currentPeripheral:(CBPeripheral *)peripheral
{
    NSLog(@"走锁控的中止回传");
    // 标志正在回传锁控的数据
    self.isRecallSKData = YES;
    self.currentPeripheral = peripheral;
    
    __weak typeof(self) weakSelf = self;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            
            [weakSelf YDStopCallBackAction:showTip successBlock:successBlock failBlock:failBlock];
        }];
        
    }else if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED){
       
        [weakSelf YDStopCallBackAction:showTip successBlock:successBlock failBlock:failBlock];
        
    }else if (!self.currentPeripheral)
    {
//        if(showTip)
//            [UTMessageShow ShowErrorString:NODefaultBleConnect];
    }
}

/**1D （中止）回传蓝牙数据*/
- (void)YDStopCallBackAction:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock{

//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
//    {
//        [UTMessageShow showStatusWithGif:@"回传中"];
//    });
// 
//    [YDBleDataBackPassTool stophistoryOperation:^(HistoryOpResult result) {
//  
//        switch (result) {
//            case History_Op_Sucess:
//            {
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    [UTMessageShow ShowSuccessString:@"操作记录回传完成"];
//                    if(successBlock)
//                    {
//                        successBlock();
//                    }
//                });
//            }
//                break;
//            case History_Op_Empty:
//            {
//                if(showTip){
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        if(successBlock)
//                        {
//                            successBlock();
//                        }
//                    });
//                }else{
//                    [UTMessageShow Dismiss];
//                }
//            }
//                break;
//            case History_Op_Fail_BT:
//            {
//                if(showTip){
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        [UTMessageShow ShowErrorString:@"蓝牙通讯出错"];
//                        if(failBlock)
//                        {
//                            failBlock();
//                        }
//                    });
//                }
//            }
//                break;
//            case History_Op_Fail_NetWork:
//            {
//                // 无网络情况下也回调成功
//                if(showTip){
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                        if(successBlock)
//                        {
//                            successBlock();
//                        }
//                    });
//                }else{
//                    [UTMessageShow Dismiss];
//                }
//            } break;
//            default:
//            { }break;
//        }
//
//        
//        if(self.isRecallSKData == YES)
//        {
//            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                NSLog(@"中止回传 回传锁控之后才断开");
//                [BluetoothTool stopBluetooth];
//                [UTMessageShow DismissGif];
//            });
//        }
//        
//    }];
}




#pragma mark - 事件执行 - JSQ、E匙通规约  记录中止回传
/**EST & JSQ 回传蓝牙数据*/
- (void)callBackAction:(BOOL)showTip successBlock:(void (^)(void))successBlock failBlock:(void (^)(void))failBlock{
    
    [BleDataBackPassTool historyOperation:^(HistoryOpResult result){
        
        switch (result) {
            case History_Op_Sucess:
            {
                dispatch_async(dispatch_get_main_queue(), ^{
//                    [UTMessageShow ShowSuccessString:@"操作记录回传完成"];
                    if(successBlock)
                    {
                        successBlock();
                    }
                });
            }
                break;
            case History_Op_Empty:
            {
                if(showTip){
                    dispatch_async(dispatch_get_main_queue(), ^{
//                        [UTMessageShow ShowString:@"钥匙中没有操作记录"];
//                        [UTMessageShow Dismiss];
                        if(failBlock)
                        {
                            failBlock();
                        }
                    });
                }else{
//                    [UTMessageShow Dismiss];
                }
            }
                break;
            case History_Op_Fail_BT:
            {
                if(showTip){
                    dispatch_async(dispatch_get_main_queue(), ^{
//                        [UTMessageShow ShowErrorString:@"蓝牙通讯出错"];
//                        [UTMessageShow Dismiss];
                        if(failBlock)
                        {
                            failBlock();
                        }
                    });
                }else{
                    dispatch_async(dispatch_get_main_queue(), ^{
//                        [UTMessageShow Dismiss];
                    });
                }
            }
                break;
            case History_Op_Fail_NetWork:
            {           } break;
            default:
            {            }break;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [BluetoothTool stopBluetooth];
        });
    }];
}

#pragma mark - 蓝牙功能 - 钥匙自学
/** 钥匙自学
 * isAuthorKey          ：是否自学完成后直接授权
 * userData             : 用户授权信息
 * peripheral           : 当前连接外设
 * initKeySuccessBlock  : 自学钥匙成功回调
 * authorKeySuccessBlock:授权钥匙成功回调
 * failBlock            :操作失败回调
 **/
- (void)initDataActionWithIsAuthorKey:(BOOL)isAuthorKey
                             userData:(NSDictionary *)userData
                    currentPeripheral:(CBPeripheral *)peripheral
                  initKeySuccessBlock:(void (^)(void))initKeySuccessBlock
                authorKeySuccessBlock:(void (^)(void))authorKeySuccessBlock
                            failBlock:(void (^)(void))failBlock
{
    self.currentPeripheral = peripheral;
    __weak typeof(self) weakSelf = self;
    
    if (self.currentPeripheral && [BluetoothTool shareInstance].btState != CONNECTED)
    {
        [BluetoothTool connectPeripheral:self.currentPeripheral WithConnectionBlock:^{
            [weakSelf makeKeyInitDataWithIsAuthorKey:isAuthorKey
                                            userData:userData
                                   currentPeripheral:peripheral initKeySuccessBlock:initKeySuccessBlock authorKeySuccessBlock:authorKeySuccessBlock failBlock:failBlock];
        }];
        
        
    }else if (self.currentPeripheral && [BluetoothTool shareInstance].btState == CONNECTED)
    {
        [self makeKeyInitDataWithIsAuthorKey:isAuthorKey
                                        userData:userData
                               currentPeripheral:peripheral initKeySuccessBlock:initKeySuccessBlock authorKeySuccessBlock:authorKeySuccessBlock failBlock:failBlock];

    }
    else  if (!self.currentPeripheral)
    {
//        [UTMessageShow ShowErrorString:NODefaultBleConnect];
    }
}
/** 自学数据组帧
 *  isAuthorKey ： 是否自学完成后直接授权
 */
- (void)makeKeyInitDataWithIsAuthorKey:(BOOL)isAuthorKey
                          userData:(NSDictionary *)userData
                 currentPeripheral:(CBPeripheral *)peripheral
               initKeySuccessBlock:(void (^)(void))initKeySuccessBlock
             authorKeySuccessBlock:(void (^)(void))authorKeySuccessBlock
                             failBlock:(void (^)(void))failBlock{
    
//    [UTMessageShow showStatusWithGif:@"正在自学数据" ];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        // 处理耗时的操作
        NSDictionary *dic ;
//        if (USER_INFOR.statute_type == STATUTE_1D) {
//            NSLog(@"1D 钥匙自学");
//            dic = [YDInitDataHelper getInitData];
//        }else if (USER_INFOR.statute_type == STATUTE_EST){ //Est规约
//            NSLog(@"E匙通 钥匙自学");
//            dic = [InitDataHelper getInitData];
//        }
        
        
        NSLog(@"E匙通 钥匙自学");
        dic = [InitDataHelper getInitData];
        
        
        if (!dic) {
            
            if(failBlock)
            {
                failBlock();
            }
            return;
        }
        self.dataBuffer = dic[InitDataBufferKey];
        self.initiateInfoBuffer = dic[InitDataInfoKey];
        self.dataFrameCount = [dic[InitDataCountKey] integerValue];
        dispatch_async(dispatch_get_main_queue(), ^{
            
//            [UTMessageShow Dismiss];
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                
                [self initKeyWithIsAuthorKey:isAuthorKey
                                        userData:userData
                               currentPeripheral:peripheral
                             initKeySuccessBlock:initKeySuccessBlock
                           authorKeySuccessBlock:authorKeySuccessBlock
                                       failBlock:failBlock];
            });
        });
    });
}

#pragma mark - 蓝牙功能 - 自学钥匙数据蓝牙下发
/** 自学钥匙数据蓝牙下发
 *  isAuthorKey ： 是否自学完成后直接授权
 */
- (void)initKeyWithIsAuthorKey:(BOOL)isAuthorKey
                      userData:(NSDictionary *)userData
             currentPeripheral:(CBPeripheral *)peripheral
           initKeySuccessBlock:(void (^)(void))initKeySuccessBlock
         authorKeySuccessBlock:(void (^)(void))authorKeySuccessBlock
                     failBlock:(void (^)(void))failBlock
{
    __block NSUInteger frameCount = 0;
    __weak typeof(self) weakSelf = self;
    
    dispatch_async(dispatch_get_main_queue(), ^{
        
//        [UTProgressShow showProgressWithCancelBlock:^{
//            // 取消界面时，断开蓝牙
//            [BluetoothTool stopBluetooth];
//        }];
//        
//        [UTProgressShow progressViewWithFloatValue:0];
//        [UTProgressShow progressViewWithNoticeText:@"正在给钥匙自学"];
    });
    
    
    
    Byte version[8] = {0x08,0x01,0x0D,0x1F,0x11,0x00,0x00,0x10};
    [BluetoothTool sendData:[BluetoothInstruction LinkFrame:LINK_SendNoDetection synchronousVersionData:[NSData dataWithBytes:&version length:sizeof(version)]].allData OperString:@"自学钥匙数据蓝牙下发"];
    
    
    [[BluetoothTool shareInstance] setNotifyCharacteristicBlock:^(CBCharacteristic *characteristic,NSData *recvData,NSError *error){
        
        BluetoothInstruction *ins = [BluetoothInstruction  initWithByteData:recvData];
        if (ins.function == FUNCTION_Ack && ins.cmd == LINK_SendNoDetection) {
            
            BluetoothInstruction *firstFrame = [BluetoothInstruction InformationFrame:CMD_InitiateKey SectionFlag:FIRSTSECTION data:weakSelf.initiateInfoBuffer];
            
            [BluetoothTool sendData:firstFrame.allData OperString:@"Link成功 发送信息帧"];
            
        }else  if (ins.function == FUNCTION_Ack && ins.cmd == CMD_InitiateKey) {
            
            frameCount ++;
            if (frameCount > self.dataFrameCount)
            {
                if(initKeySuccessBlock)
                {
                    initKeySuccessBlock();
                }
//                [UTMessageShow ShowSuccessString:@"解锁器自学成功"];
//                [UTProgressShow dismissProgressView];
                
                // 调用授权方法   authorKey
                if(isAuthorKey)
                {
                    
                    dispatch_time_t timer = dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC);
                    dispatch_after(timer, dispatch_get_main_queue(), ^{
                        
                        [weakSelf authorKeyWithUserData:userData
                         currentPeripheral:peripheral
                                  authorKeySuccessBlock:authorKeySuccessBlock
                                              failBlock:failBlock];
                        
                    });
                }else
                {
                    // 不需要授权的时候，主动断开
                    [BluetoothTool stopBluetooth];
                }
                return ;
            }
            
            float progress = (float)frameCount/(float)self.dataFrameCount;
            
//            [UTProgressShow progressViewWithFloatValue:progress];
            
            BluetoothInstruction *dataFrame = [BluetoothInstruction DataFrame:CMD_InitiateKey FrameNo:frameCount data:[weakSelf.dataBuffer subdataWithRange:NSMakeRange((frameCount-1)*PERFRAMELENGTH, PERFRAMELENGTH)]];
            
            [BluetoothTool sendData:dataFrame.allData OperString:[NSString stringWithFormat:@"解锁器自学第%ld帧",(unsigned long)frameCount]];
            
        }else  if (ins.function == FUNCTION_Nak)
        {
            if(failBlock)
            {
                failBlock();
            }
//            [UTMessageShow ShowErrorString:@"解锁器自学失败"];
//            [UTProgressShow dismissProgressView];
            [BluetoothTool stopBluetooth];
            return ;
        }else
        {
            NSLog(@"____");
        }
        
    }];
}

#pragma mark - 蓝牙功能 - 授权钥匙
// 授权钥匙
- (void)authorKeyWithUserData:(NSDictionary *)data
            currentPeripheral:(CBPeripheral *)peripheral
        authorKeySuccessBlock:(void (^)(void))authorKeySuccessBlock
                    failBlock:(void (^)(void))failBlock
{
    
    // LPH TODO
    
//    NSString *Name = data[@"Name"];
//    NSString *EndTime = data[@"EndTime"];
//    NSString *StartTime = data[@"StartTime"];
//    __weak typeof(self) weakSelf = self;
//
//    //授权钥匙需要字段 数据实体类型（2byte）0x01，内容长度 1byte 0x0C  登录人ID两个字节，校准时间6个字节，有效时间4个字节
//    NSMutableData *authorKeyData = [[NSMutableData alloc] init];
//    //前面三个字节固定
//    Byte fixedByte[3] = {0x00,0x01,0x0C};
//    [authorKeyData appendBytes:&fixedByte length:sizeof(fixedByte)];
//    //授权人ID
//    NSArray *StaffArr = [UTDB selectTableByCloumn:kStaff cloumn:@"Name" value:Name];
//    NSUInteger logUserID = [StaffArr.firstObject[@"PersonNo"] integerValue];
//    NSData *logUserIDData = [NSData dataWithBytes: &logUserID length: 2];
//    [authorKeyData appendData:[logUserIDData subdataWithRange:NSMakeRange(1, 1)]];
//    [authorKeyData appendData:[logUserIDData subdataWithRange:NSMakeRange(0, 1)]];
//    //校准时间 现在的时间
//    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
//    [formatter setDateFormat:@"yyMMddHHmmss"];
//    NSString *time = [formatter stringFromDate:[NSDate date]];
//    NSData *timeData = [BluetoothUtil dataWithHexString:[BluetoothUtil timeStringFormHexString:time]];
//    [authorKeyData appendData:timeData];
//
//    //有效时间 是从2006年1月1日0时0分0秒 的时间差
//    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
//    NSDate *endTime = [formatter dateFromString:EndTime];
//    NSString *startTimeStr = @"2006-01-01 00:00:00";
//    NSInteger effectiveTime = [endTime timeIntervalSinceDate:[formatter dateFromString:startTimeStr]];
//    NSUInteger effectiveTime2 = ntohl(effectiveTime);
//    NSData *effectiveTimeData = [NSData dataWithBytes:&effectiveTime2 length:4];
//    [authorKeyData appendData:effectiveTimeData];
//
//    NSLog(@"authorKeyData === %@",authorKeyData);
//    //插入授权记录
//    NSDate *beginTime = [formatter dateFromString:StartTime];
//    weakSelf.MD5IsUp = NO;
//    [BluetoothTool sendData:[BluetoothInstruction SingleFrame:CMD_SendSingleData data:authorKeyData].allData OperString:@"有效时间"];
//    __block BOOL isAuthor = NO;
//    [[BluetoothTool shareInstance] setNotifyCharacteristicBlock:^(CBCharacteristic *characteristic,NSData *recvData,NSError *error){
//        BluetoothInstruction *ins = [BluetoothInstruction  initWithByteData:recvData];
//
//        if (ins.function == FUNCTION_Ack && ins.cmd == CMD_SendSingleData) {
//            NSLog(@"ins.bodyData %ld",(unsigned long)ins.bodyData.length);
//            if (!isAuthor) {
//                isAuthor = YES;
//                NSLog(@"发送授权任务已结束");
//                [weakSelf insertAuthorStaffWithLoginUserId:logUserID  authorUserName:Name IsAuthSuccess:1 BEGINTIME:beginTime ENDTIME:endTime];
//                [NSTimer scheduledTimerWithTimeInterval:6 target:self selector:@selector(connectTimeout) userInfo:nil repeats:NO];
//            }else{
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    [UTMessageShow ShowSuccessString:@"授权成功"];
//                });
//                [BluetoothTool stopBluetooth];
//                if(authorKeySuccessBlock)
//                {
//                    authorKeySuccessBlock();
//                }
//            }
//        }else if  (ins.function == FUNCTION_RecSingleData && ins.cmd == CMD_RecSingleData ) {
//            //钥匙上传自学的MD5码
//            [BluetoothTool sendData:[BluetoothInstruction ACKFrame:CMD_RecSingleData taskNo:0x00 otherData:nil].allData OperString:@"钥匙上传自学的MD5码"];
//
//
//            if(ins.bodyData.length < 19)
//            {
//                [weakSelf authorizeFail];
//                return ;
//            }
//
//            NSData *MD5 = [ins.bodyData subdataWithRange:NSMakeRange(3, 16)];
//            NSLog(@"钥匙上传MD5 === %@",MD5);
//
//            weakSelf.MD5IsUp = YES;
//
//            //校验MD5码是否正确
//            NSData *md5Data = USER_INFOR.MD5Data;
//            NSLog(@"保存md5Data === %@",md5Data);
//            if (md5Data!=nil &&[md5Data isEqualToData:MD5])
//            {
//                //告诉钥匙不需要自学
//                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                    NSString *author=@"00 02 08 00 00 00 00 00 00 00 00";
//                    [BluetoothTool sendData:[BluetoothInstruction SingleFrame:CMD_SendSingleData data:[BluetoothUtil dataWithHexString:author]].allData OperString:@"告诉钥匙不需要自学"];
//                });
//            }else
//            {
//                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                    //重新发送自学数据
//                    [weakSelf initDataActionWithIsAuthorKey:YES
//                                                   userData:data currentPeripheral:peripheral
//                                        initKeySuccessBlock:nil
//                                      authorKeySuccessBlock:authorKeySuccessBlock
//                                                  failBlock:nil];
//                });
//            }
//
//        }else  if (ins.function == FUNCTION_Nak)
//        {
//            if(failBlock)
//            {
//                failBlock();
//            }
//            [weakSelf authorizeFail];
//        }
//    }];
    
}







/** 保存授权记录*/
- (void)insertAuthorStaffWithLoginUserId:(NSInteger)authorUserId authorUserName:(NSString *)authorUserName IsAuthSuccess:(NSInteger)IsAuthSuccess BEGINTIME:(NSDate *)BEGINTIME ENDTIME:(NSDate *)ENDTIME
{
    
    // LPH TODO
    
//    NSArray *StaffArr = [UTDB selectTableByCloumn:kStaff cloumn:@"Name" value:USER_INFOR.UserName];
//    NSUInteger LoginStaffId = [StaffArr.firstObject[@"PersonNo"] integerValue];
//    
//    [UTDB insertAuthStaffDeviceKeyWithLoginStaffId:LoginStaffId
//                                          AuthTime:[[Util shareInstance] currentTimeKeepTimeRight]
//                                     IsAuthSuccess:IsAuthSuccess
//                                           StaffId:authorUserId
//                                         StaffName:authorUserName
//                                         StationNo:USER_INFOR.StationStationNo
//                                              Name:@""
//                                         BEGINTIME:BEGINTIME
//                                           ENDTIME:ENDTIME
//                                         ISFOREVER:0];
}









/** 授权失败*/
- (void)authorizeFail
{
//    [UTMessageShow ShowErrorString:@"授权失败"];
    [BluetoothTool stopBluetooth];
}

/** 连接超时*/
- (void)connectTimeout{
    if (!self.MD5IsUp) {
//        [UTMessageShow ShowErrorString:@"通讯错误"];
        [BluetoothTool stopBluetooth];
    }
}





/** 蓝牙外设数据*/
- (void)searchDeviceArray:(NSMutableArray *)array{}

/** 蓝牙响应数据*/
- (void)bluetoothOrderResponse:(NSString *)response{}

/** 重连解锁器*/
- (void)bluetoothReconnect:(CBPeripheral *)peripheral
{}

@end
