/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothTool.m
 生成日期：  16/8/12.
 作者：     卢沛翰
 文件说明： 蓝牙调用类
 修改人：
 修改日期：
 ****************************************************************************************/
#import "BluetoothTool.h"
#import "BleModel.h"
#import "BluetoothUtil.h"
#import "BluetoothInstruction.h"
#import "BlueDataRecordFile.h"


// 优特特征《优特集团蓝牙链路标准V1.11》
#define UTServerUUID @"0x55540001-5554-0000-0055-4E4954454348"
#define UTNotifyUUID @"0x55540002-5554-0000-0055-4E4954454348"
#define UTWrityUUID @"0x55540003-5554-0000-0055-4E4954454348"


/** 连接超时时间 */
static double connTimeOut = 7.0f;




@interface BluetoothTool()
{

    
    /** 搜索得到的外设蓝牙设备信息集合*/
    NSMutableArray *arrayeBluetooth;
    NSInteger flag ;
  
}






//系统蓝牙设备管理对象，可以把他理解为主设备，通过他，可以去扫描和链接外设
@property (strong,nonatomic) CBPeripheral *myperipheral;

@property (strong, nonatomic) CBCharacteristic *writeCharacteristic;
@property (strong, nonatomic) CBCharacteristic *notifyCharacteristic;
@property (nonatomic,assign) NSUInteger sendRepeat;
@property (nonatomic,assign) NSUInteger timeout;
@property (nonatomic,strong) NSTimer *timer;
@property (nonatomic,strong) NSData *currentSendData;
@property (nonatomic,strong) NSMutableData * recvData;


@property (nonatomic,strong) CBCentralManager *manager;

@property (nonatomic,copy) DisconnectionBluetoothBlock disconnectionBluetoothBlock;


@end

@implementation BluetoothTool


/**
 *  单例
 *
 *  @return BluetoothTool
 */
+ (BluetoothTool *)shareInstance
{
    static BluetoothTool *_shareInstance = nil;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate,^{
        _shareInstance = [[BluetoothTool alloc] init];

        _shareInstance.manager = [[CBCentralManager alloc]initWithDelegate:_shareInstance queue:nil options:nil];//@{CBCentralManagerScanOptionAllowDuplicatesKey:@(NO)}
        
    });
    return _shareInstance;
}

#pragma mark - 提供外部调用方法 - - - - - - - - - - - - - - - - - - -
/** 开始蓝牙扫描*/
+ (void)startBluetooth
{
    [[self shareInstance] startBluetooth];
}
/** 停止蓝牙扫描*/
+ (void)stopScanBluetooth
{
    [[self shareInstance] stopScan];
}
/** 连接设备*/
+ (void)connectionDeviceWithIndex:(NSInteger)index Block:(ConnectionBluetoothBlock)block
{
    [[self shareInstance] connectionDeviceWithIndex:index Block:block];
}

/** 连接外设*/
+ (void)connectPeripheral:(CBPeripheral *)peripheral
{
    [[self shareInstance] connectPeripheral:peripheral];
}

/** 连接外设*/
+ (void)connectPeripheral:(CBPeripheral *)peripheral WithConnectionBlock:(ConnectionBluetoothBlock)block
{
    [[self shareInstance] connectPeripheral:peripheral WithConnectionBlock:block];
}
/** 断开蓝牙设备*/
+ (void)stopBluetooth
{
    [[self shareInstance] stopBluetooth];
}


/**
 * 向蓝牙设备发送指令
 * order: 指令
 * operString:  操作术语
 */
+ (void)operation:(NSString *)order OperString:(NSString *)operString
{
    [[self shareInstance]operation:order OperString:operString];
}


/**
 * 向蓝牙设备发送指令
 * order: 指令
 * operString:  操作术语
 */
+ (void)sendData:(NSData *)data OperString:(NSString *)operString
{
    [[self shareInstance] sendData:data OperString:operString];
}

#pragma mark - 内部方法 - - - - - - - - - - - - - - - - - -
/**
 * 向蓝牙设备发送指令
 * order: 指令
 * operString:  操作术语
 */
- (void)sendData:(NSData *)data OperString:(NSString *)operString
{
    if(!data)
    {
        
        return;
    }
    
    [self writeValueData:data OperString:operString];
}

/**
 * 向蓝牙设备发送指令
 * order: 指令
 * operString:  操作术语
 */
- (void)operation:(NSString *)order OperString:(NSString *)operString
{
    NSData* data = [self stringToData:order];
    
    if(!data)
    {
        NSLog(@"指令有误");
        return;
    }
    
    NSLog(@"已经向外设%@的特征值%@写入数据",self.myperipheral.name,self.writeCharacteristic.description);
    NSLog(@"- - - - - - - - - - - 下发指令 - - - - - - - -\n");
    [self writeValueData:data OperString:operString];
}

/** 蓝牙应答结果*/
- (void)bluetoothOrderResponse:(NSData *)response
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(bluetoothOrderResponse:)])
    {
        [self.delegate bluetoothOrderResponse:response];
    }
}


#pragma mark - 提供外部调用方法 - - - - - - - - - - - - - -
/** 开始蓝牙扫描*/
- (void)startBluetooth
{
    arrayeBluetooth = [[NSMutableArray alloc] init];

    //如果蓝牙正在扫描，先关闭
    [self stopScan];
    [self scanBluetooth];
}

/** 连接设备*/
- (void)connectionDeviceWithIndex:(NSInteger)index Block:(ConnectionBluetoothBlock)block
{
    self.connectionBluetoothBlock = block;
    
    BleModel *blemodel = arrayeBluetooth[index];
    
    CBPeripheral *peripheral = blemodel.peripheral;
 
    [self connectPeripheral: peripheral];
  
}

/** 连接外设*/
- (void)connectPeripheral:(CBPeripheral *)peripheral
{

    dispatch_async(dispatch_get_main_queue(), ^{
//        [UTMessageShow showStatusWithGif:@"正在连接蓝牙"];
    });

    //    //发送超时判断
    [self clearData];
    _myperipheral = peripheral;
    
    /*连接选项->
     CBConnectPeripheralOptionNotifyOnConnectionKey :当应用挂起时，如果有一个连接成功时，如果我们想要系统为指定的peripheral显示一个提示时，就使用这个key值。
     CBConnectPeripheralOptionNotifyOnDisconnectionKey :当应用挂起时，如果连接断开时，如果我们想要系统为指定的peripheral显示一个断开连接的提示时，就使用这个key值。
     CBConnectPeripheralOptionNotifyOnNotificationKey:
     当应用挂起时，使用该key值表示只要接收到给定peripheral端的通知就显示一个提
     */
    NSDictionary *connectOptions = @{CBConnectPeripheralOptionNotifyOnConnectionKey:@YES,
                                     CBConnectPeripheralOptionNotifyOnDisconnectionKey:@YES,
                                     CBConnectPeripheralOptionNotifyOnNotificationKey:@YES};
  
    [self.manager connectPeripheral:peripheral options:connectOptions];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSTimer scheduledTimerWithTimeInterval:connTimeOut target:self selector:@selector(connectTimeout) userInfo:nil repeats:NO];
    });
   
    self.btState = CONNECTING;
}


/** 连接外设*/
- (void)connectPeripheral:(CBPeripheral *)peripheral WithConnectionBlock:(ConnectionBluetoothBlock)block
{
    
    dispatch_async(dispatch_get_main_queue(), ^{
//        [UTMessageShow showStatusWithGif:@"正在连接蓝牙"];
    });
    
    //    //发送超时判断
    [self clearData];
    self.connectionBluetoothBlock = block;
    _myperipheral = peripheral;
    /*连接选项->
     CBConnectPeripheralOptionNotifyOnConnectionKey :当应用挂起时，如果有一个连接成功时，如果我们想要系统为指定的peripheral显示一个提示时，就使用这个key值。
     CBConnectPeripheralOptionNotifyOnDisconnectionKey :当应用挂起时，如果连接断开时，如果我们想要系统为指定的peripheral显示一个断开连接的提示时，就使用这个key值。
     CBConnectPeripheralOptionNotifyOnNotificationKey:
     当应用挂起时，使用该key值表示只要接收到给定peripheral端的通知就显示一个提
     */
    NSDictionary *connectOptions = @{CBConnectPeripheralOptionNotifyOnConnectionKey:@YES,
                                     CBConnectPeripheralOptionNotifyOnDisconnectionKey:@YES,
                                     CBConnectPeripheralOptionNotifyOnNotificationKey:@YES};
    
    [self.manager connectPeripheral:peripheral options:connectOptions];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSTimer scheduledTimerWithTimeInterval:connTimeOut target:self selector:@selector(connectTimeout) userInfo:nil repeats:NO];
    });
    
    self.btState = CONNECTING;
}

/**连接超时判断*/
- (void)connectTimeout{
    
    if (self.btState == CONNECTED || self.btState == DISCONNECTED) {
        return;
    }

//    [UTMessageShow ShowErrorString:@"连接超时"];
    
    self.notifyCharacteristicBlock = nil;
    self.connectionBluetoothBlock = nil;
    [self stopBluetooth];
    if(self.delegate && [self.delegate respondsToSelector:@selector(connectTimeOut:)])
    {
       
        [self.delegate connectTimeOut:self.btState];

    }
}

/** 断开蓝牙设备*/
- (void)stopBluetooth
{
    NSLog(@"断开蓝牙设备");
    
    if(self.manager && self.myperipheral)
    {
        [self.manager cancelPeripheralConnection:self.myperipheral];
        self.notifyCharacteristic = nil;
    }
}


/** 扫描外设*/
- (void)scanBluetooth
{
    if (self.manager)
    {
        [self.manager scanForPeripheralsWithServices:nil options:nil];
    }
}


/** 停止扫描外设*/
- (void)stopScan{
    if (self.manager && [self.manager isScanning]) {
        [self.manager stopScan];
    }
}

#pragma mark - 2 扫描外设（discover），扫描外设的方法我们放在centralManager成功打开的委托中，因为只有设备成功打开，才能开始扫描，否则会报错。

-(void)centralManagerDidUpdateState:(CBCentralManager *)central{
    
//    if (central.state == CBCentralManagerStatePoweredOff)
//    {
//        [UTMessageShow ShowString:@"手机蓝牙未开启"];
//    }
//    else if(central.state == CBCentralManagerStatePoweredOn)
//    {
//        /*
//         开始扫描周围的外设,第一个参数nil就是扫描周围所有的外设，扫描到外设后会进入 didDiscoverPeripheral
//         */
//        [self.manager scanForPeripheralsWithServices:nil options:nil];
//    }
//    else
//    {
//        //可以自己判断其他的类型
//        /*
//         CBCentralManagerStateUnknown = 0,
//         CBCentralManagerStateResetting,
//         CBCentralManagerStateUnsupported,
//         CBCentralManagerStateUnauthorized,
//         CBCentralManagerStatePoweredOff,
//         CBCentralManagerStatePoweredOn,
//         */
//    }
    
    
    if (central.state == CBManagerStatePoweredOff)
    {
//        [UTMessageShow ShowString:@"手机蓝牙未开启"];
    }
    else if(central.state == CBManagerStatePoweredOn)
    {
        /*
         开始扫描周围的外设,第一个参数nil就是扫描周围所有的外设，扫描到外设后会进入 didDiscoverPeripheral
         */
        [self.manager scanForPeripheralsWithServices:nil options:nil];
    }
    else
    {
        //可以自己判断其他的类型
        /*
         CBCentralManagerStateUnknown = 0,
         CBCentralManagerStateResetting,
         CBCentralManagerStateUnsupported,
         CBCentralManagerStateUnauthorized,
         CBCentralManagerStatePoweredOff,
         CBCentralManagerStatePoweredOn,
         */
    }
}

#pragma mark - 3 连接外设(connect)
//扫描到设备会进入方法
-(void)centralManager:(CBCentralManager *)central
didDiscoverPeripheral:(CBPeripheral *)peripheral
    advertisementData:(NSDictionary *)advertisementData
                 RSSI:(NSNumber *)RSSI{
    
    
    NSString *peripheralName = peripheral.name;

    NSArray *kCBAdvDataServiceUUIDs = advertisementData[@"kCBAdvDataServiceUUIDs"];
    
    NSString *UUIDs = @"";
  
    for(int i=0; i < kCBAdvDataServiceUUIDs.count; i++)
    {
        UUIDs = [NSString stringWithFormat:@"%@%@",UUIDs,kCBAdvDataServiceUUIDs[i]];
    }
    
    if(peripheralName)
    {
        peripheral.delegate = self;
        [self addToRecallArray:peripheral advertisementData:advertisementData];
    }
}

//连接到Peripherals-成功
- (void)centralManager:(CBCentralManager *)central didConnectPeripheral:(CBPeripheral *)peripheral
{
    NSLog(@"didConnectPeripheral = %@",self.myperipheral);
    self.btState = CONNECTED;
  
    [peripheral setDelegate:self];
    [central stopScan];
    [peripheral discoverServices:nil];
}

//连接到Peripherals-失败
-(void)centralManager:(CBCentralManager *)central didFailToConnectPeripheral:(CBPeripheral *)peripheral error:(NSError *)error
{
    self.btState = CONNECTOUTTIME;
    if (self.delegate && [self.delegate respondsToSelector:@selector(onPortStatusChanged:)]) {
        [self.delegate onPortStatusChanged:NO];
    }
    NSLog(@">>>连接到名称为（%@）的设备-失败,原因:%@",[peripheral name],[error localizedDescription]);
}

//Peripherals断开连接
- (void)centralManager:(CBCentralManager *)central didDisconnectPeripheral:(CBPeripheral *)peripheral error:(NSError *)error{
    self.btState = DISCONNECTED;
    NSLog(@">>>外设连接断开连接 %@: %@\n", [peripheral name], [error localizedDescription]);
    self.notifyCharacteristicBlock = nil;
    self.connectionBluetoothBlock = nil;
    if (self.delegate && [self.delegate respondsToSelector:@selector(onPortStatusChanged:)]) {
        [self.delegate onPortStatusChanged:NO];
    }
}

// 代理，断开连接
- (void)disconnect:(CBPeripheral *)peripheral
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(bluetoothReconnect:)])
    {
        [self.delegate bluetoothReconnect:peripheral];
    }
}


#pragma mark - 4 扫描外设中的服务和特征(discover)
//连接到Peripherals-成功,扫描到Services
-(void)peripheral:(CBPeripheral *)peripheral didDiscoverServices:(NSError *)error
{ 
    if (error)
    {
        NSLog(@">>>Discovered services for %@ with error: %@", peripheral.name, [error localizedDescription]);
        return;
    }
  
    for (CBService *service in peripheral.services)
    {
        NSLog(@"service.UUID %@",service.UUID);
      
        //扫描每个service的Characteristics，扫描到后会进入方法： didDiscoverCharacteristicsForService
        [peripheral discoverCharacteristics:nil forService:service];
    }
}


//扫描到Characteristics
-(void)peripheral:(CBPeripheral *)peripheral didDiscoverCharacteristicsForService:(CBService *)service error:(NSError *)error{
    
    if (error)
    {
        NSLog(@"error Discovered characteristics for %@ with error: %@", service.UUID, [error localizedDescription]);
        return;
    }
    
    // 是否可以回调，防止只有监听到FF01所在服务才允许回调
    BOOL isRecall = NO;
    // FF01 是可读特征，对该特征进行订阅，该方法回调peripheral:didUpdateValueForCharacteristic:error:方法
    for (CBCharacteristic *characteristic in service.characteristics)
    {
//        if(USER_INFOR.statute_type == STATUTE_JSQ_BLE)
//        {
//            // 蓝牙锁具操作
//            if ([service.UUID isEqual:[CBUUID UUIDWithString:UTServerUUID]])
//            {
//                if([characteristic.UUID isEqual:[CBUUID UUIDWithString:UTNotifyUUID]])
//                {
//                    [peripheral setNotifyValue:YES forCharacteristic:characteristic];
//                    self.notifyCharacteristic = characteristic;
//                   
//                }else  if([characteristic.UUID isEqual:[CBUUID UUIDWithString:UTWrityUUID]])
//                {
//                    self.writeCharacteristic = characteristic;
//                    isRecall = YES;
//                }
//                
//            }else{
//                NSLog(@"== 其他服务");
//            }
//            
//        }else
//        {
//            // 连接普通钥匙操作 - 蓝牙钥匙1A、2A、3A等等...用
//            NSString *strUUID = [NSString stringWithFormat:@"%@",characteristic.UUID];
//            
//            if([strUUID isEqualToString:@"FF01"])
//            {
//                [peripheral setNotifyValue:YES forCharacteristic:characteristic];
//                self.notifyCharacteristic = characteristic;
//                
//                isRecall = YES;
//            }
//            if([strUUID isEqualToString:@"FF02"])
//            {
//                self.writeCharacteristic = characteristic;
//            }
//        }
        
        // 连接普通钥匙操作 - 蓝牙钥匙1A、2A、3A等等...用
        NSString *strUUID = [NSString stringWithFormat:@"%@",characteristic.UUID];
        
        if([strUUID isEqualToString:@"FF01"])
        {
            [peripheral setNotifyValue:YES forCharacteristic:characteristic];
            self.notifyCharacteristic = characteristic;
            
            isRecall = YES;
        }
        if([strUUID isEqualToString:@"FF02"])
        {
            self.writeCharacteristic = characteristic;
        }
    }
    
    if(isRecall)
    {
        self.btState = CONNECTED;

        dispatch_async(dispatch_get_main_queue(), ^{
//            [UTMessageShow DismissGif];
        });
        
        if (self.delegate && [self.delegate respondsToSelector:@selector(onPortStatusChanged:)]) {
            [self.delegate onPortStatusChanged:YES];
        }
        if(self.connectionBluetoothBlock)
        {
           self.connectionBluetoothBlock();
        }
    }
}


//搜索到Characteristic的Descriptors
-(void)peripheral:(CBPeripheral *)peripheral didDiscoverDescriptorsForCharacteristic:(CBCharacteristic *)characteristic error:(NSError *)error{

    //打印出Characteristic和他的Descriptors
    for (CBDescriptor *d in characteristic.descriptors) {
       
        NSLog(@"Descriptor uuid:==%@",d.UUID);
    }
   
    //如果需要更新Characteristic的Descriptors
   
    for (CBDescriptor *d in characteristic.descriptors) {
        [peripheral readValueForDescriptor:d];
    }
    
    //执行一次的方法
    for (CBDescriptor *d in characteristic.descriptors) {
        [peripheral readValueForDescriptor:d];
    }
}

//获取到Descriptors的值
-(void)peripheral:(CBPeripheral *)peripheral didUpdateValueForDescriptor:(CBDescriptor *)descriptor error:(NSError *)error{
    
   
    NSData *data = descriptor.value;
    
    
    NSLog(@"didUpdateValueForDescriptor %@",[self dataToString:data]);
    
    
    //打印出DescriptorsUUID 和value
    //这个descriptor都是对于characteristic的描述，一般都是字符串，所以这里我们转换成字符串去解析
    NSLog(@"characteristic uuid:%@  value:%@",[NSString stringWithFormat:@"%@",descriptor.UUID],descriptor.value);
}

//获取的charateristic的值
- (void)peripheral:(CBPeripheral *)peripheral didUpdateValueForCharacteristic:(CBCharacteristic *)characteristic error:(NSError *)error{
    
    NSString *strUUID = [NSString stringWithFormat:@"%@",characteristic.UUID];

    // 原代码
    //    if (![strUUID isEqualToString:@"FF01"])
    //    {
    //        return;
    //    }

    // lph 2020.12.30 对蓝牙锁具兼容更改
    // FF01是对蓝牙钥匙的兼容判断；
    if (![strUUID isEqualToString:@"FF01"] &&
        characteristic.properties != CBCharacteristicPropertyNotify)
    {
        return;
    }

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [BlueDataRecordFile writeFile:characteristic.value OperString:@"钥匙应答"];
    });
    
//    if (USER_INFOR.statute_type == STATUTE_JSQ ||
//        USER_INFOR.statute_type == STATUTE_JSQ_BLE){
//        if (self.recvData.length ==  0) {
//            if (characteristic.value.length > 6) {
//                NSData *head = [characteristic.value subdataWithRange:NSMakeRange(0, 6)];
//                if (![head isEqualToData:[NSData dataWithBytes:&JSQ_HEAD length:sizeof(JSQ_HEAD)]]) {
//                    return ;
//                }
//            }
//        }
//        [self.recvData appendData:characteristic.value];
//        
//        if([BluetoothUtil JsqCheckCRC16:self.recvData])
//        {
//            NSData *temData = self.recvData.copy;
//            //清除发送的超时判断
//            [self clearData];
//            [self stopTimer];
//            //先清楚数据再处理数据，防止第二帧数据已经发送，接收数据还未清除
//            [self bluetoothOrderResponse:temData];
//        }
//    }else{
//        
//        //1D && EST
//        if (self.notifyCharacteristicBlock) {
//            //一帧数据收不全的情况
// 
//            NSData *dataValue = characteristic.value;
//            [self.recvData appendData:dataValue];
//
//            if ([BluetoothUtil CheckCRC16:self.recvData]) {
//                
//                [self stopTimer];
//                
//                //判断是不是同时收到两桢数据
//                NSUInteger len = CFSwapInt16BigToHost(*(int16_t*)([[self.recvData subdataWithRange:NSMakeRange(5, 2)] bytes])) + 10;
// 
//                if ([self.recvData length] > len) {
//                                       
//                    self.notifyCharacteristicBlock(characteristic,[self.recvData subdataWithRange:NSMakeRange(0, len)] ,error);
//
//                    if([self.recvData length] > len)
//                    {
//                        NSData *dataSub = [self.recvData subdataWithRange:NSMakeRange(len,([self.recvData length] - len))];
//                        self.recvData = nil;
//                        self.recvData = [[NSMutableData alloc] init];
//                        [self.recvData appendData:dataSub];
//                    }
//                   
//                    if ([BluetoothUtil CheckCRC16:self.recvData]) {
//                        self.notifyCharacteristicBlock(characteristic,self.recvData ,error);
//                        //清除发送的超时判断
//                        [self clearData];
//                    }
//                
//                }else{
//                    self.notifyCharacteristicBlock(characteristic,self.recvData ,error);
//                    //清除发送的超时判断
//                    [self clearData];
//                }
//            }
//        }
//    }
    
    
    if (self.recvData.length ==  0) {
        if (characteristic.value.length > 6) {
            NSData *head = [characteristic.value subdataWithRange:NSMakeRange(0, 6)];
            if (![head isEqualToData:[NSData dataWithBytes:&JSQ_HEAD length:sizeof(JSQ_HEAD)]]) {
                return ;
            }
        }
    }
    [self.recvData appendData:characteristic.value];
    
    if([BluetoothUtil JsqCheckCRC16:self.recvData])
    {
        NSData *temData = self.recvData.copy;
        //清除发送的超时判断
        [self clearData];
        [self stopTimer];
        //先清楚数据再处理数据，防止第二帧数据已经发送，接收数据还未清除
        [self bluetoothOrderResponse:temData];
    }
}

//发数据到外设的某一个特征值上面，并且响应的类型是 CBCharacteristicWriteWithResponse，如果确定发送到外设了，就会给你一个回应
- (void)peripheral:(CBPeripheral *)peripheral didWriteValueForCharacteristic:(CBCharacteristic *)characteristic error:(nullable NSError *)error;
{
    
    if (!error) {
//        NSLog(@"说明发送成功，characteristic.uuid为：%@",[characteristic.UUID UUIDString]);
    }else{
        NSLog(@"发送失败了啊！characteristic.uuid为：%@",[characteristic.UUID UUIDString]);
//        [UTProgressShow dismissProgressView];
//        [UTMessageShow ShowErrorString:@"发送失败"];
    }
}


//characteristic.isNotifying 状态改变
- (void)peripheral:(CBPeripheral *)peripheral didUpdateNotificationStateForCharacteristic:(CBCharacteristic *)characteristic error:(NSError *)error {
  
    if (error) {
        
        NSLog(@"Error changing notification state: %@",
              
              [error localizedDescription]);
        return;
    }
//    if (self.disconnectionBluetoothBlock) {
//        NSLog(@"self.myperipheral.services.characteristics == %@",self.myperipheral.services.firstObject.characteristics);
//        [self.manager cancelPeripheralConnection:self.myperipheral];
//        self.disconnectionBluetoothBlock = nil;
//    }
    NSLog(@">>>didUpdateNotificationStateForCharacteristic");
    NSLog(@">>>uuid:%@,isNotifying:%@",characteristic.UUID,characteristic.isNotifying?@"YES":@"NO");
   
}

#pragma mark - 5 把数据写到Characteristic中
//写数据
-(void)writeCharacteristic:(CBPeripheral *)peripheral
            characteristic:(CBCharacteristic *)characteristic
                     value:(NSData *)value
{
    NSLog(@"%lu", (unsigned long)characteristic.properties);
    
    switch ((unsigned long)characteristic.properties) {
        case 11:
        {
            NSLog(@"CBPeripheralStateDisconnected  未连接11");
        }
            break;
        case 12:
        {
            NSLog(@"CBPeripheralStateConnecting  正在连接12");
        }
            break;
        case 13:
        {
            NSLog(@"CBPeripheralStateConnected  已经连接13");
        }
            break;
       
    }
    
    //只有 characteristic.properties 有write的权限才可以写
    if(characteristic.properties & CBCharacteristicPropertyWrite){
        /*
         最后一个type参数可以为CBCharacteristicWriteWithResponse或type:CBCharacteristicWriteWithResponse,区别是是否会有反馈
         */
        [peripheral writeValue:value forCharacteristic:characteristic type:CBCharacteristicWriteWithResponse];
    }else{
        NSLog(@"该字段不可写！");
    }
    
}

/**
 * 发送报文
 * data: 报文
 * operString:  操作术语
 */
- (void)writeValueData:(NSData*)data OperString:(NSString *)operString{
    
    if(!self.writeCharacteristic)
    {
        return;
    }
    //发送超时判断
//    if(USER_INFOR.statute_type == STATUTE_JSQ ||
//       USER_INFOR.statute_type == STATUTE_JSQ_BLE)
//    {
//            NSInteger cmd = 0;
//            [[data subdataWithRange:NSMakeRange(15, 1)] getBytes:&cmd length:1];
//            if(cmd == BL_CMD_2 || cmd == BL_CMD_8 || cmd == BL_CMD_2C || cmd == BL_CMD_20 || cmd == BL_CMD_22){
//             //应答，不做处理
//            }else if (self.timeout == 0) {
//                [self startTimer];
//                [self clearData];
//            }
//    }else  //Est 规约  && 1D规约
//    {
//        NSString *str = [self  dataToString:[data subdataWithRange:NSMakeRange(4, 1)] ] ;
//        if(([str integerValue] == FUNCTION_SendSingleData) || ([str integerValue] == FUNCTION_SendMutalData) || ([str integerValue] == FUNCTION_SendMutalInfo) || ([str integerValue] == 11)){
//            if (self.timeout == 0) {
//                [self clearData];
//                [self startTimer];
//            }
//        }
//    }
    
    
    NSInteger cmd = 0;
    [[data subdataWithRange:NSMakeRange(15, 1)] getBytes:&cmd length:1];
    if(cmd == BL_CMD_2 || cmd == BL_CMD_8 || cmd == BL_CMD_2C || cmd == BL_CMD_20 || cmd == BL_CMD_22){
     //应答，不做处理
    }else if (self.timeout == 0) {
        [self startTimer];
        [self clearData];
    }
    
    
    self.currentSendData = data;
    
    
    NSLog(@"APP下发%@",[self dataToString:data]);
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [BlueDataRecordFile writeFile:data OperString:operString];
    });

    [self.myperipheral writeValue:data forCharacteristic:self.writeCharacteristic type:CBCharacteristicWriteWithResponse];
}


- (void)sendTimeout{
    
    self.timeout++;
//    NSLog(@"%lu",(unsigned long)self.timeout);
    //定时器开启就会调用此函数
    if (self.timeout%4 != 0 && self.timeout != 1) {
//        self.sendRepeat++;
        [self writeValueData:self.currentSendData OperString:@""];
    }else if (self.timeout%4 == 0 ) {//&& self.sendRepeat%3 == 0
        [self stopTimer];
        if(self.delegate && [self.delegate respondsToSelector:@selector(sendFailure)])
        {
            [self.delegate sendFailure];
            [self stopBluetooth];
            
        }
    }
}

- (void)clearData{
    self.sendRepeat = 0;
    self.timeout = 0;
    self.recvData = [NSMutableData data];
}

- (void)startTimer{
    if (self.timer == nil) {
//        self.timer = [NSTimer scheduledTimerWithTimeInterval:3.0f target:self selector:@selector(sendTimeout) userInfo:nil repeats:YES];//
        self.timer = [NSTimer timerWithTimeInterval:3.f target:self selector:@selector(sendTimeout) userInfo:nil repeats:YES];
        [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
    }
    self.timer.fireDate = [NSDate distantPast];
    

}

- (void)stopTimer{
    self.timer.fireDate = [NSDate distantFuture];
    self.timeout = 0;
}


#pragma mark - 6 订阅Characteristic的通知

//设置通知，数据通知会进入：didUpdateValueForCharacteristic方法
-(void)notifyCharacteristic:(CBPeripheral *)peripheral
             characteristic:(CBCharacteristic *)characteristic{
    
    [peripheral setNotifyValue:YES forCharacteristic:characteristic];
}

//取消通知
-(void)cancelNotifyCharacteristic:(CBPeripheral *)peripheral
                   characteristic:(CBCharacteristic *)characteristic{
    [peripheral setNotifyValue:NO forCharacteristic:characteristic];
}

- (void)peripheral:(CBPeripheral *)peripheral didWriteValueForDescriptor:(CBDescriptor *)descriptor error:(NSError *)error
{
    NSLog(@"接收到数据");
}

- (void)peripheralManager:(CBPeripheralManager *)peripheral central:(CBCentral *)central didSubscribeToCharacteristic:(CBCharacteristic *)characteristic {
    NSLog(@"通知订阅");
}

- (void)peripheralManager:(CBPeripheralManager *)peripheral central:(CBCentral *)central didUnsubscribeFromCharacteristic:(CBCharacteristic *)characteristic {
    NSLog(@"取消通知");
}
#pragma mark - 7 断开连接(disconnect)

//停止扫描并断开连接
-(void)disconnectPeripheral:(CBCentralManager *)centralManager
                 peripheral:(CBPeripheral *)peripheral{
    //停止扫描
    [centralManager stopScan];
    //断开连接
    [centralManager cancelPeripheralConnection:peripheral];
    
}


#pragma mark - 返回信息处理 - - - - - - - - - - - - - -
/** 代理回调搜索到的设备信息*/
- (void)recallSearchDeviceArray
{
//    BleModel *ble = [BleModel new];
//    ble.name = USER_INFOR.defaultBleName;
//    
//    if(ble.name.length > 0)
//    {
//        for(int i = 0; i<arrayeBluetooth.count; i++)
//        {
//            BleModel *bleArray = arrayeBluetooth[i];
//            
//            if([bleArray.name isEqualToString:ble.name])
//            {
//                self.currentPeripheral = bleArray.peripheral;
//            }
//        }
//    }
    if(self.delegate && [self.delegate respondsToSelector:@selector(searchDeviceArray:)])
    {
        [self.delegate searchDeviceArray:arrayeBluetooth];
    }
}


// 将搜索得到外设蓝牙设备信息加入回调数组
- (void)addToRecallArray:(CBPeripheral *)peripheral advertisementData:(NSDictionary *)advertisementData
{
    if(!arrayeBluetooth)
    {
        arrayeBluetooth = [[NSMutableArray alloc] init];
    }
    
    
    NSString *UUIDs = [peripheral.identifier UUIDString];
   if(!UUIDs)
   {
       UUIDs = @"";
   }
    
    NSString *kCBAdvDataLocalName = @"";
    NSString *macAddress = @"";
    if(advertisementData)
    {
        NSData *kCBAdvDataManufacturerData = advertisementData[@"kCBAdvDataManufacturerData"];
        if(kCBAdvDataManufacturerData != nil)
        {
//            kCBAdvDataLocalName = [self dataToString:kCBAdvDataManufacturerData];
            kCBAdvDataLocalName = advertisementData[@"kCBAdvDataLocalName"];
        }
        
        // 处理截取MAC地址 （需要写入硬件中才有，没写则取不到）
        
       NSString *kCBAdvDataManufacturerData_str = [self dataToString:kCBAdvDataManufacturerData];
        macAddress = [self macAddress:kCBAdvDataManufacturerData_str];
        
//        kCBAdvDataLocalName = advertisementData[@"kCBAdvDataLocalName"];
    }
    

    BleModel *ble = [[BleModel alloc] init];
    ble.name = peripheral.name;
    ble.UUID = UUIDs;
    ble.kCBAdvDataLocalName = kCBAdvDataLocalName;
    ble.MAC = macAddress;
    ble.peripheral = peripheral;
    
    [arrayeBluetooth addObject:ble];
  
    
    [self recallSearchDeviceArray];
}



#pragma mark - NSData 互转 NSString - - - - - - - - - - - - - -
- (NSData *)stringToData:(NSString*)string {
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

- (NSString *)dataToString:(NSData *)data {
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



/** MAC 地址处理*/
- (NSString *)macAddress:(NSString *)kCBAdvDataLocalName
{
    if(kCBAdvDataLocalName.length < 1)
    {
        return @"";
    }
    
    
     if(kCBAdvDataLocalName.length < 4)
     {
         return @"";
     }
    
    NSString *str_4 =  [kCBAdvDataLocalName substringToIndex:4];

    if([str_4 isEqualToString:@"5554"])
    {
        // kCBAdvDataLocalName 是5554开头  0x55  0x54   UT : 是UT公司的蓝牙锁具
        // 例如：蓝牙锁具获取的   555401013078CD5F38C1A40001
        //                     5554010130是固定的长度，可能会变
        //                     78CD5F38C1A4是MAC地址，需要倒序组装
        // 从最后倒数截取
        if(kCBAdvDataLocalName.length < 22)
        {
            return @"";
        }
        

        NSUInteger length = kCBAdvDataLocalName.length;
        
        NSString *str_MAC_6 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(length - 12,2)];
        NSString *str_MAC_5 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(length - 10,2)];
        NSString *str_MAC_4 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(length - 8,2)];
        NSString *str_MAC_3 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(length - 6,2)];
        NSString *str_MAC_2 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(length - 4,2)];
        NSString *str_MAC_1 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(length - 2,2)];
        
        NSString *strMAC_return = [NSString stringWithFormat:@"%@:%@:%@:%@:%@:%@",str_MAC_1,str_MAC_2,str_MAC_3,str_MAC_4,str_MAC_5,str_MAC_6];
        return strMAC_return;
    }else if ([str_4 isEqualToString:@"0000"])
    {
        if(kCBAdvDataLocalName.length < 16)
        {
            return @"";
        }if(kCBAdvDataLocalName.length > 16)
        {
            return kCBAdvDataLocalName;
        }
            
        NSString *str_MAC_1 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(4,2)];
        NSString *str_MAC_2 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(6,2)];
        NSString *str_MAC_3 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(8,2)];
        NSString *str_MAC_4 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(10,2)];
        NSString *str_MAC_5 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(12,2)];
        NSString *str_MAC_6 =  [kCBAdvDataLocalName substringWithRange:NSMakeRange(14,2)];
        NSString *strMAC_return = [NSString stringWithFormat:@"%@:%@:%@:%@:%@:%@",str_MAC_1,str_MAC_2,str_MAC_3,str_MAC_4,str_MAC_5,str_MAC_6];
        return strMAC_return;
    }
        
    
    
    return @"";
}


@end
