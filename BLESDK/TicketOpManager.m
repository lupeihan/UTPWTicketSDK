//
//  TicketOpManager.m
//  jssdk
//
//  Created by lu peihan on 2025/4/21.
//

#import "TicketOpManager.h"
#import "BluetoothTool.h"
#import "DefineBle.h"
#import "UserModel.h"
#import "JSQHistoryRecordTool.h"
#import "Util.h"


@interface TicketOpManager ()
@property (nonatomic, strong) NSTimer *countdownTimer;
@end
@implementation TicketOpManager

//内部方法
+ (instancetype)sharedInstance{
    static TicketOpManager *_sharedInstance = nil;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        _sharedInstance = [[TicketOpManager alloc] init];
    });
    return _sharedInstance;
}


//外部方法

- (void)bluetoothReconnect:(CBPeripheral *)peripheral {
    NSLog(@"ticketOpManager bluetoothReconnect:");
    
}


/** 发送失败*/
- (void)sendFailure{
    NSLog(@"ticketOpManager sendFailure:");
};

/**连接超时*/
- (void)connectTimeOut:(BtConnectState)state{
    NSLog(@"ticketOpManager connectTimeOut:");
};

/**手机蓝牙与解锁器连接状态*/
- (void)onPortStatusChanged:(BOOL)isConnect{
    NSLog(@"ticketOpManager onPortStatusChanged isConnect:%@",isConnect?@"YES":@"NO");
    if (isConnect) {
        [self.countdownTimer invalidate];
        self.countdownTimer = nil;
        self.btConnectStateBlock(YES, @"解锁器已连接");
    }else{
        self.btConnectStateBlock(NO,@"解锁器已断开连接");
    }
};

- (void)searchDeviceArray:(NSMutableArray *)array {
    NSLog(@"ticketOpManager searchDeviceArry:");
    if (self.isConnect) {
        BleModel *ble = [BleModel new];
        ble.name = UserModel.sharedInstance.defaultBleName;
        if(ble.name.length < 1)
        {
            return;
        }
        
        for(int i = 0; i<array.count; i++)
        {
            BleModel *bleArray = array[i];
            
            if([bleArray.name isEqualToString:ble.name])
            {
                // 停止搜索
                [BluetoothTool stopScanBluetooth];
                
                [BluetoothTool connectPeripheral:bleArray.peripheral WithConnectionBlock:^{
                }];
                return;
            }
        }
    }
}

- (void)setKeyOpItem:(KeyOpItem *)item {
    @synchronized (self) {
        if (_mKeyOpItem != item) {
            _mKeyOpItem = item;
        }
        if (_serverOperateResult) {
            _serverOperateResult = nil;
        }
    }
}

- (void)bluetoothOrderResponse:(NSData *)response
{
    JsqBluetoothInstruction *jsqBluetoothInstruction = [[JsqBluetoothInstruction alloc] initWithData:response];
    //    NSLog(@"farme === %@",response);
    
    switch (jsqBluetoothInstruction.cmd) {
        case BL_CMD_1:{ // RFID锁码上传
            NSLog(@"bluetoothOrderResponse BL_CMD_1");
            
            //            JsqBluetoothInstruction *frame = [JsqBluetoothInstruction sendGetCodeResponse];
            
            NSString *rfid = [BluetoothUtil dataToHexString:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(0, 6)]];
            if ([rfid isEqualToString:@"000000000000"]) {
                return;
            }
            if (self.mKeyOpItem) {
                NSLog(@"mkeyOpItem 不为空");
                NSArray *rfidArray = self.mKeyOpItem.rfidList;
                if (rfidArray) {
                    for (NSDictionary *dict in rfidArray) {
                        NSString *rfidStr = dict[@"rfidCode"];
                        NSLog(@"bluetoothOrderResponse 操作票中的rfidStr:%@",rfidStr);
                        if ([rfid isEqualToString:rfidStr]) {
                            _rfidProperty = [dict[@"rfidProperty"] intValue];
                            [self sendUnlockCmd:rfid lockType:_rfidProperty];
                            return;
                        }
                        }
                    JsqBluetoothInstruction *frame = [JsqBluetoothInstruction sendRfidIllegalCmd];
                    [BluetoothTool sendData:frame.allData OperString:@"下发操作指令(0x0005)( 智能手持机→解锁器)"];
                    self.serverOperateResult = [[ServerOperateResult alloc] init];
                    self.serverOperateResult.OperateTime = [[Util share] currentDateAndTimeStr];
                    self.serverOperateResult.operResult = -10086;//等待后台定义
                    
                    if (self.ticketOperateBlock) {
                        self.ticketOperateBlock(@"走错间隔");
                    }
                    }else{
                        NSLog(@"解析失败: 数组为空");
                    }
                }else{
                    NSLog(@"bluetoothOrderResponse keyOpItem为空");
                }
            }
            break;
        case BL_CMD_7:{  // 操作结果上传
            NSLog(@"bluetoothOrderResponse BL_CMD_7");
            //            [self BL_CMD_7:jsqBluetoothInstruction];
            
            
            JsqBluetoothInstruction *frame = [JsqBluetoothInstruction sendOperationResultResponse];
            [BluetoothTool sendData:frame.allData OperString:@"操作结果上传（0x0007）"];
            
            //操作结果解析 显示
            self.serverOperateResult =  [JSQHistoryRecordTool JSQOpResultParsing:[jsqBluetoothInstruction.bodyData subdataWithRange:NSMakeRange(0, 16)] ticketIndex:0  isShow:YES rfidProperty:_rfidProperty];
            NSLog(@"%@", self.serverOperateResult);
            self.ticketOperateBlock(self.serverOperateResult.OperationDesc);
        }
            break;
        case BL_CMD_1E:{ //操作追忆信息获取应答
            NSLog(@"bluetoothOrderResponse BL_CMD_1E");
            //            [self JsqGetRecallParsing:jsqBluetoothInstruction isShowInfo:NO];
        }
            break;
            
        case BL_CMD_1F:{ //上报追忆信息信息帧
            NSLog(@"bluetoothOrderResponse BL_CMD_1F");
            //            [self JsqRecallInfoParsing:jsqBluetoothInstruction];
        }
            break;
        case BL_CMD_21:{ //上报追忆信息数据帧
            NSLog(@"bluetoothOrderResponse BL_CMD_12");
            //            [self JSQRecallDataParsing:jsqBluetoothInstruction];
        }
        default:{
            NSLog(@"bluetoothOrderResponse default");
            NSLog(@"%@",response);
        }
    }
}
    
    /*
     *发送解锁命令
     */
    - (void)sendUnlockCmd:(NSString *)RFID lockType:(NSInteger)lockType{
        
        NSInteger type = lockType;
        BOOL needYD = NO;
        if (type == 20 || type == 5 || type == 25 || type == 140) {
            needYD = YES;
        }
        JsqBluetoothInstruction *frame = [JsqBluetoothInstruction sendOperationOrderWithRFID:RFID LockType:type needYd:needYD];
        [BluetoothTool sendData:frame.allData OperString:@"下发操作指令(0x0003)( 智能手持机→解锁器)"];
    }
    
    // 启动倒计时
    - (void)startConnect {
        [BluetoothTool startBluetooth];
        // 确保在主线程操作
        dispatch_async(dispatch_get_main_queue(), ^{
            // 取消已有计时器
            [self.countdownTimer invalidate];
            self.countdownTimer = nil;
            
            // 创建新计时器（7秒后触发）
            self.countdownTimer = [NSTimer scheduledTimerWithTimeInterval:7.0
                                                                   target:self
                                                                 selector:@selector(handleTimeout)
                                                                 userInfo:nil
                                                                  repeats:NO];
            NSLog(@"倒计时开始");
        });
    }
    
    +(void)startConnect{
        [self sharedInstance].startConnect;
    }
    
    // 超时处理
    - (void)handleTimeout {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSLog(@"--- 超时：设备未连接 ---");
            [BluetoothTool stopScanBluetooth];
            self.btConnectStateBlock(NO, @"解锁器连接超时");
            [self.countdownTimer invalidate];
            self.countdownTimer = nil;
        });
    }
    @end
    
