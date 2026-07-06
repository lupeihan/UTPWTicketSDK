/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   InitDataHelper.m
 生成日期：  2017/6/8
 作者：     fangny
 文件说明： Est规约获取自学数据
 修改人：
 修改日期：
 ****************************************************************************************/

#import "InitDataHelper.h"
#import "BlueDataRecordFile.h"
#import "DefineBlueData.h"
#import "BluetoothUtil.h"
#import "NSString+DES.h"
#import "util.h"


@interface InitDataHelper()
//自学数据帧
@property (nonatomic, strong) NSMutableData *dataBuffer;
//自学信息帧
@property (nonatomic, strong) NSMutableData *initiateInfoBuffer;
//最大设备号
@property (nonatomic, assign) NSUInteger maxDeviceNo;
//最大站号
@property (nonatomic, assign) NSUInteger maxStationNo;
//锁编码数
@property (nonatomic, assign) NSUInteger lockNumber;
//设备汉字编码表
@property (nonatomic, assign) NSUInteger deviceCodingOffSet;
//锁码去偏移地址
@property (nonatomic, assign) NSUInteger lockRfidOffSet;
//设备所属站号
@property (nonatomic, assign) NSUInteger stationNoOffSet;
//偏移地址索引表
@property (nonatomic, assign) NSUInteger addrTableOffSet;
//登录人员描述表
@property (nonatomic, assign) NSUInteger logUserInfoOffSet;
//人员与授权设备对应表
@property (nonatomic, assign) NSUInteger devAuthorOffSet;
//操作属性关联表
@property (nonatomic, assign) NSUInteger opPropertyOffSet;
//自学数据MD5码
@property (nonatomic, assign) NSUInteger md5OffSet;
//短信猫或者短信平台号码
@property (nonatomic, assign) NSUInteger messageNumberOffSet;
//人员电话号码表
@property (nonatomic, assign) NSUInteger phoneNumberOffSet;
//强制验电闭锁前导项表
@property (nonatomic, assign) NSUInteger ydLeadCfgOffSet;
//数据帧总帧数
@property (nonatomic, assign) NSUInteger dataFrameCount;
//自学数据的MD5码值
@property (nonatomic, strong) NSData *md5Data;

@property (nonatomic, strong) NSArray *deviceArr;

@property (nonatomic, strong) NSArray *staffArr;

@end


@implementation InitDataHelper


// *** 获取初始化数据对外接口  *********************/
+ (NSDictionary *)getInitData{
  return   [[self alloc] getInitiateData];
}

+ (NSData *)getInitDataMD5Value{
    return   [[self alloc] getInitDataMD5];
}


// *** 具体实现部分  *********************/
- (NSDictionary *)getInitiateData{

    [self getInitDataMD5];
    [self getInitiateInfo];
    
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    [dic setObject:self.dataBuffer forKey:InitDataBufferKey];
    [dic setObject:self.initiateInfoBuffer forKey:InitDataInfoKey];
    [dic setObject:[NSNumber numberWithInteger:self.dataFrameCount] forKey:InitDataCountKey];
    
    return dic;
}

- (NSData *)getInitDataMD5
{
    self.dataBuffer = [NSMutableData data];
    self.initiateInfoBuffer = [NSMutableData data];
    self.deviceArr = [NSArray array];
    self.staffArr = [NSArray array];
    @autoreleasepool {
        [self getStationName];
        [self getDeviceCoding];
        [self getStaffData];
        [self getStaffDevData];
        [self getEstTypeData];
        [self getMD5Value];
        [self getMessageNumber];
        [self getPhoneNumber];
        [self getYDLeadCfg];
        [self updateAddrTable];
        [self updateMD5Value];
    }
    return self.md5Data;
}




- (void)getInitiateInfo
{
    Byte tem[10] = {0x00};
    
    _dataFrameCount =  self.dataBuffer.length%PERFRAMELENGTH == 0?self.dataBuffer.length/PERFRAMELENGTH + 1: self.dataBuffer.length/PERFRAMELENGTH +2;
    NSData *frameCountData = [NSData dataWithBytes:&_dataFrameCount length:2];
    //本段自学数据总帧数
    [self.initiateInfoBuffer appendData:[frameCountData subdataWithRange:NSMakeRange(1, 1)]];
    [self.initiateInfoBuffer appendData:[frameCountData subdataWithRange:NSMakeRange(0, 1)]];
    //自学数据总帧数
    [self.initiateInfoBuffer appendData:[frameCountData subdataWithRange:NSMakeRange(1, 1)]];
    [self.initiateInfoBuffer appendData:[frameCountData subdataWithRange:NSMakeRange(0, 1)]];
    
    //自学压缩算法
    [self.initiateInfoBuffer appendBytes:&tem length:1];
    
    //自学压缩包长度
    [self.initiateInfoBuffer appendBytes:&tem length:3];
    //自学数据格式版本号
    Byte version[4] = {0x00,0x00,0x00,0x16};
    [self.initiateInfoBuffer appendBytes:&version length:4];
    //传出自学数据的设备ID
    [self.initiateInfoBuffer appendBytes:&tem length:2];
    //传出自学数据的设备类型描述
    Byte deviceType[1] = {0x03};
    [self.initiateInfoBuffer appendBytes:&deviceType length:1];
    //系统最大站号 1byte
    NSData *maxStationData = [NSData dataWithBytes:&_maxStationNo length:1];
    [self.initiateInfoBuffer appendData:maxStationData];
    //系统最大设备号 2byte
    NSData *maxDeviceData = [NSData dataWithBytes:&_maxDeviceNo length:2];
    [self.initiateInfoBuffer appendData:[maxDeviceData subdataWithRange:NSMakeRange(1, 1)]];
    [self.initiateInfoBuffer appendData:[maxDeviceData subdataWithRange:NSMakeRange(0, 1)]];
    //锁编码个数 2byte
    NSData *lockNumberData = [NSData dataWithBytes:&_lockNumber length:2];
    [self.initiateInfoBuffer appendData:[lockNumberData subdataWithRange:NSMakeRange(1, 1)]];
    [self.initiateInfoBuffer appendData:[lockNumberData subdataWithRange:NSMakeRange(0, 1)]];
    //设备汉字编码表起始地址 2byte
    NSUInteger temAddr = _deviceCodingOffSet;
    NSData *deviceCodingData = [NSData dataWithBytes:&temAddr length:2];
    [self.initiateInfoBuffer appendData:[deviceCodingData subdataWithRange:NSMakeRange(1, 1)]];
    [self.initiateInfoBuffer appendData:[deviceCodingData subdataWithRange:NSMakeRange(0, 1)]];
    //锁码区起始地址
    NSUInteger lockRfidAddr = ntohl(_lockRfidOffSet);
    NSData *lockRfidData = [NSData dataWithBytes:&lockRfidAddr length:4];
    [self.initiateInfoBuffer appendData:lockRfidData];
    //智能解锁关联表区起始地址 (kong)
    NSUInteger stationNoAddr = ntohl(_stationNoOffSet);
    NSData *stationNoData = [NSData dataWithBytes:&stationNoAddr length:4];
    [self.initiateInfoBuffer appendData:stationNoData];
    //设备所属站号表起始地址
    [self.initiateInfoBuffer appendData:stationNoData];
    //锁编码所占的字节个数
    Byte codingCount = 0x06;
    [self.initiateInfoBuffer appendBytes:&codingCount length:1];
    //确认人员身边编码表起始地址
    [self.initiateInfoBuffer appendBytes:&tem length:4];
    //网络控制器地址描述表起始地址
    [self.initiateInfoBuffer appendBytes:&tem length:4];
    //偏移地址索引表起始地址
    NSUInteger addrTableAddr = ntohl(_addrTableOffSet);
    NSData *addrTableData = [NSData dataWithBytes:&addrTableAddr length:4];
    [self.initiateInfoBuffer appendData:addrTableData];
    
    //补垃圾数据
    NSUInteger garbageByteLength = self.dataFrameCount * PERFRAMELENGTH - self.dataBuffer.length;
    Byte garbageByte[PERFRAMELENGTH*3] = {0x00};
    [self.dataBuffer appendBytes:&garbageByte length:garbageByteLength];
    
}
//获取站名描述区
- (void)getStationName
{
    
    // LPH TODO
    
    
//    NSString *sql = @"select max(StationId) from StationCfg";
//    NSArray *arr = [UTDB selectCustomSQLData:sql];
//
//    if (arr.count > 0)
//    {
//        self.maxStationNo = [arr.firstObject[@"max(StationId)"] integerValue];
//    }
//
//    NSArray *stationList = [UTDB selectTableBy:kStationCfg Order:@"StationId"];
//    Byte endByte = 0x00;
//
//    for (int i = 0; i < stationList.count; i++)
//    {
//        NSDictionary *stationInfo = stationList[i];
//        NSData *stationName = [BluetoothUtil getGB2312DataFromString:stationInfo[@"Name"] withEndByte:endByte];
//        [self.dataBuffer appendData:stationName];
//    }
//
//    self.deviceCodingOffSet = self.dataBuffer.length;
}

- (void)getDeviceCoding
{
    // LPH TODO
    
    
//    // deviceInfo      672    - 672
//    // staff           56     - 56
//    // EstStaffDevType 37632  - 37632
//
//    //取锁码信息
//    NSString *sql3 = @"SELECT a.RFIDCode,a.Property,b.Matrix,b.DeviceId FROM ColleCode a INNER JOIN DeviceInfo b ON a.DeviceId = b.DeviceId ORDER BY a.RFIDCode DESC";
//    NSArray *rfidList = [UTDB selectCustomSQLData:sql3];
//
//    //升序 取设备信息
//    _deviceArr = [UTDB selectTableBy:kDeviceInfo Order:@"Matrix"];
//
//    //登录人员信息描述表
//    NSString *sql = @"select a.PersonNo ,a.Name ,a.Password,a.RfidCode,a.TeamId,a.TelNo,a.Roles,a.RfidCode,b.Name ,b.Name as departmentName,a.Name as PersonName from Staff a,Department b where a.TeamId = b.TeamId order by a.TeamId";
//
//    _staffArr = [UTDB selectCustomSQLData:sql];
//
//    self.maxDeviceNo = [_deviceArr.lastObject[@"Matrix"] integerValue];
//
//    Byte endByte = 0x00;
//    //设备汉字编码区 按照锁编码升序排序
//    if (_deviceArr.count == 0)
//    {
//        [UTMessageShow ShowErrorString:@"自学数据有误，请重新同步数据"];
//        return;
//    }
//
//    // EST 规约自学数据，汉字编码表设备内码值为0的，表示该设备没有自学（钥匙程序追忆查找时候用到）
////    Byte tem_0[1] = {0x00};
////    [self.dataBuffer appendBytes:tem_0 length:1];
//
//    for (int k = 0; k < _deviceArr.count; k++)//rfidList
//    {
//        @autoreleasepool
//        {
//            NSDictionary *deviceInfo  = _deviceArr[k];
//            NSString *description = deviceInfo[@"Description"];
//            if ([description isEqualToString:@""])
//            {
//                description = deviceInfo[@"SBBH"];
//            }
//            NSData *descriptionData = [BluetoothUtil getGB2312DataFromString:description withEndByte:endByte];
//            [self.dataBuffer appendData:descriptionData];
//        }
//    }
//
////    NSLog(@"完成设备汉字编码部分");
//    self.lockRfidOffSet = self.dataBuffer.length;
//
//    //锁码区 按照Rfid降序排序
//    self.lockNumber = rfidList.count;
//    Byte tem[6] = {0x00};
//    for (int i = 0 ; i < rfidList.count; i++)
//    {
//        @autoreleasepool
//        {
//            NSMutableData *test = [NSMutableData data];
//            NSDictionary *rfidInfo = rfidList[i];
//            NSData *rfidData = [BluetoothUtil dataWithHexString:rfidInfo[@"RFIDCode"]];
//            if (!rfidData) {
//
//                [self.dataBuffer appendBytes:&tem length:6];
//
//            }else if(rfidData.length < 6){
//                [self.dataBuffer appendBytes:rfidData.bytes length:rfidData.length];
//                [self.dataBuffer appendBytes:&tem length:6-rfidData.length];
//
//            }else if( rfidData.length > 6){
//                  [self.dataBuffer appendBytes:rfidData.bytes length:6];
//            }else{
//
//                [self.dataBuffer appendData:rfidData];
//            }
//
////            NSDictionary *deviceInfo = [UTDB selectTableByCloumn:kDeviceInfo cloumn:@"DeviceId" value:rfidInfo[@"DeviceIc"]].firstObject;
//            NSInteger deviceId = [rfidInfo[@"Matrix"] integerValue];
//            NSData *deviceIdData = [NSData dataWithBytes: &deviceId length: 2];
//            [self.dataBuffer appendData:[deviceIdData subdataWithRange:NSMakeRange(1, 1)]];
//            [self.dataBuffer appendData:[deviceIdData subdataWithRange:NSMakeRange(0, 1)]];
//            [test appendData:[deviceIdData subdataWithRange:NSMakeRange(1, 1)]];
//            [test appendData:[deviceIdData subdataWithRange:NSMakeRange(0, 1)]];
//
//
//            NSInteger property = [rfidInfo[@"Property"] integerValue];
//            NSData *propertyData = [NSData dataWithBytes: &property length: 1];
//            [self.dataBuffer appendData:propertyData];
//            [test appendData:propertyData];
////            NSLog(@"rfidList.count = %lu  , %@",(unsigned long)i,test);
//
//        }
//    }
//
////    NSLog(@"完成锁码区部分");
//    self.stationNoOffSet = self.dataBuffer.length;
//
//    //设备所属站号 按照锁编码生序排序
//    NSInteger stationNo = 0;
//    for (int j = 0; j < _deviceArr.count; j++)
//    {
//        @autoreleasepool
//        {
//            NSDictionary *deviceInfo = _deviceArr[j];
//            stationNo = [deviceInfo[@"StationNo"] integerValue];
//            NSData *stationNoData = [NSData dataWithBytes:&stationNo length:1];
//            [self.dataBuffer appendData:stationNoData];
//        }
//    }
////    NSLog(@"完成设备站号部分");
//    self.addrTableOffSet = self.dataBuffer.length;
//
//    //先预留出位置，之后更新 地址偏移表
//    Byte addrByte[44] = {0x00};
//    [self.dataBuffer appendBytes:&addrByte length:44];
//    self.logUserInfoOffSet = self.dataBuffer.length;
    
}

//登录人员信息
- (void)getStaffData{
    
    if (_staffArr.count < 1)
    {
        self.devAuthorOffSet = self.dataBuffer.length;
        
    }else
    {
        @autoreleasepool
        {
            NSUInteger staffCount = _staffArr.count;
            NSData *countData = [NSData dataWithBytes:&staffCount length:2];
            [self.dataBuffer appendData:[countData subdataWithRange:NSMakeRange(1, 1)]];
            [self.dataBuffer appendData:[countData subdataWithRange:NSMakeRange(0, 1)]];
            
            [self getStaff:_staffArr];
            self.devAuthorOffSet = self.dataBuffer.length;
        }
    }
//    NSLog(@"完成人员登录部分");
}

//人员表
- (void)getStaff:(NSArray *)staffList
{
    Byte septate = {0x2C};
    Byte finishByte[2] = {0x0D,0x0A};
    
    
    [BlueDataRecordFile writeFile:nil OperString:@"自学 - - - - - 人员表 - - - - - "];
    
    for (int i = 0; i < staffList.count; i++)
    {
        @autoreleasepool
        {
            // 人员表- 蓝牙记录txt
            NSMutableData *Write_StaffData = [NSMutableData new];
            
            NSDictionary *staffInfo = staffList[i];
            
            //班组ID ASCII
            NSInteger temId = [staffInfo[@"TeamId"] integerValue];
            NSData  *teamIdData = [BluetoothUtil getASCIIDataFromString:[NSString stringWithFormat:@"%ld",(long)temId] withEndByte:septate];
            //[BlueDataRecordFile writeFile:teamIdData OperString:@"自学 - 人员表 - 班组ID ASCII"];
            [self.dataBuffer appendData:teamIdData];
            [Write_StaffData appendData:teamIdData];
            
            
            //班组名(16byte)
            NSString *teamName = staffInfo[@"departmentName"];
            NSData  *teamNameData = [BluetoothUtil getGB2312DataFromString:teamName withEndByte:septate];
            if (teamNameData.length > 17) {
                [self.dataBuffer appendBytes:[teamNameData bytes] length:16];
                [self.dataBuffer appendBytes:&septate length:sizeof(septate)];
            }else{
                [self.dataBuffer appendData:teamNameData];
            }
            //[BlueDataRecordFile writeFile:teamNameData OperString:@"自学 - 人员表 - 班组名(16byte)"];
            [Write_StaffData appendData:teamNameData];
            
            
            //用户名(12byte)
            NSString *staffName = staffInfo[@"PersonName"];
            NSData  *staffNameData = [BluetoothUtil getGB2312DataFromString:staffName withEndByte:septate];
            if (staffNameData.length > 13) {
                [self.dataBuffer appendBytes:[staffNameData bytes] length:12];
                [self.dataBuffer appendBytes:&septate length:sizeof(septate)];
            }else{
                [self.dataBuffer appendData:staffNameData];
            }
            //[BlueDataRecordFile writeFile:staffNameData OperString:@"自学 - 人员表 - 用户名(12byte)"];
            [Write_StaffData appendData:staffNameData];
            
            //密码 ASCII（10byte）
            NSString *passwordDES = staffInfo[@"Password"];
            NSString *password = [passwordDES DES_decrypt];
            NSData  *passwordData = [BluetoothUtil getASCIIDataFromString:password withEndByte:septate];
            [self.dataBuffer appendData:passwordData];
            //[BlueDataRecordFile writeFile:passwordData OperString:@"自学 - 人员表 - 密码 ASCII（10byte）"];
            [Write_StaffData appendData:passwordData];
            
            
            //RFID码（12Byte）
            // 增加于2018 - 05 - 14   自学人员数据增加人员采码
            NSInteger RFID = [staffInfo[@"RfidCode"]integerValue];
            
            
            if(RFID != 0)
            {
                NSString *RFID_10 = [NSString stringWithFormat:@"%ld",(long)RFID];
                NSString *RFID_16 = [[Util share] string_10_to_string_16:RFID_10 byteCount:12];
                NSData  *RFIDData = [BluetoothUtil getASCIIDataFromString:RFID_16 withEndByte:septate];
                [self.dataBuffer appendBytes:[RFIDData bytes] length:12];
                [self.dataBuffer appendBytes:&septate length:sizeof(septate)];
                [Write_StaffData appendData:RFIDData];
            }else
            {
                 [self.dataBuffer appendBytes:&septate length:sizeof(septate)];
            }

            //[BlueDataRecordFile writeFile:nil OperString:@"自学 - 人员表 - rfid ASCII 默认没有(0x2C)"];

            //人员权限 ASCII
            NSData  *personPermissionData = [BluetoothUtil getASCIIDataFromString:@"0" withEndByte:septate];
            [self.dataBuffer appendData:personPermissionData];
            //[BlueDataRecordFile writeFile:personPermissionData OperString:@"自学 - 人员表 - 人员权限 ASCII"];
            [Write_StaffData appendData:personPermissionData];
            
            
            //权限开始时间 ASCII
            NSString *startTime = @"100101000000";
            NSData  *startTimeData = [BluetoothUtil getASCIIDataFromString:startTime withEndByte:septate];
            [self.dataBuffer appendData:startTimeData];
           // [BlueDataRecordFile writeFile:startTimeData OperString:@"自学 - 人员表 - 权限开始时间 ASCII"];
            [Write_StaffData appendData:startTimeData];
            
            
            //权限结束时间 一百年 ASCII
            NSString *endTime = @"991231235959";
            NSData  *endTimeData = [BluetoothUtil getASCIIDataFromString:endTime withEndByte:septate];
            [self.dataBuffer appendData:endTimeData];
            //[BlueDataRecordFile writeFile:endTimeData OperString:@"自学 - 人员表 - 权限结束时间 一百年 ASCII"];
            [Write_StaffData appendData:endTimeData];
            
            
            //操作人ID ASCII 4byte
            temId = [staffInfo[@"PersonNo"] integerValue];
            NSData  *personNoData = [BluetoothUtil getASCIIDataFromString:[NSString stringWithFormat:@"%ld",(long)temId] withEndByte:NODATA];
            if(personNoData.length > 4){
                [self.dataBuffer appendBytes:[personNoData bytes] length:4];
            }else{
                [self.dataBuffer appendData:personNoData];
            }
            //[BlueDataRecordFile writeFile:personNoData OperString:@"自学 - 人员表 - 操作人ID ASCII 4byte"];
            [Write_StaffData appendData:personNoData];
            
            [self.dataBuffer appendBytes:&finishByte length:sizeof(finishByte)];

            [BlueDataRecordFile writeFile:Write_StaffData OperString:[NSString stringWithFormat:@"自学 - 人员表 第%d条数据",i]];
        }
    }
    

}

//人员与授权设备对应表
- (void)getStaffDevData{

    [self getDevAuthor:_staffArr devList:_deviceArr];
//    NSLog(@"完成人员与授权设备部分");
}

// 人员与授权设备对应表
- (void)getDevAuthor:(NSArray *)staffList devList:(NSArray *)devList
{
    
    // LPH TODO
    
//    NSInteger staffCount= staffList.count;
//    NSData *countData = [NSData dataWithBytes:&staffCount length:2];
//    [BlueDataRecordFile writeFile:nil OperString:@"自学 - - - - - 人员与授权设备对应表 - - - - - "];
//    // 人员与授权设备对应表- 蓝牙记录txt
//    NSMutableData *StaffDevi_StaffData = [NSMutableData new];
//
//    //人员个数
//    [self.dataBuffer appendData:[countData subdataWithRange:NSMakeRange(1, 1)]];
////    [BlueDataRecordFile writeFile:[countData subdataWithRange:NSMakeRange(1, 1)] OperString:@"自学 - 人员与授权设备对应表 - 人员个数"];
//    [self.dataBuffer appendData:[countData subdataWithRange:NSMakeRange(0, 1)]];
////    [BlueDataRecordFile writeFile:[countData subdataWithRange:NSMakeRange(0, 1)] OperString:@"自学 - 人员与授权设备对应表 - 人员个数"];
//    [StaffDevi_StaffData appendData:[countData subdataWithRange:NSMakeRange(1, 1)]];
//    [StaffDevi_StaffData appendData:[countData subdataWithRange:NSMakeRange(0, 1)]];
//
//    //设备个数_lockNumber
//    NSInteger deviceCount = devList.count;
//    countData = [NSData dataWithBytes:&deviceCount length:2];
//    [self.dataBuffer appendData:[countData subdataWithRange:NSMakeRange(1, 1)]];
////    [BlueDataRecordFile writeFile:[countData subdataWithRange:NSMakeRange(1, 1)] OperString:@"自学 - 人员与授权设备对应表 - 设备个数_lockNumber"];
//    [self.dataBuffer appendData:[countData subdataWithRange:NSMakeRange(0, 1)]];
////    [BlueDataRecordFile writeFile:[countData subdataWithRange:NSMakeRange(0, 1)] OperString:@"自学 - 人员与授权设备对应表 - 设备个数_lockNumber"];
//    [StaffDevi_StaffData appendData:[countData subdataWithRange:NSMakeRange(1, 1)]];
//    [StaffDevi_StaffData appendData:[countData subdataWithRange:NSMakeRange(0, 1)]];
//
//
//    [BlueDataRecordFile writeFile:StaffDevi_StaffData OperString:@"自学 - 人员与授权设备对应表"];
//
//
//
//    //人员与设备缓存
//    NSMutableArray *staffDeviceArr = (NSMutableArray *)[UTDB selectTable:kEstStaffDevice];
//    //将二位数组转化成规定格式的报文
//    //    NSInteger nlen = (staffCount + 8 - 1) / 8;  //授权人员矩阵码的字节数
//    NSString *sbbh = @"";
//    NSDictionary *devUserDic = [self map:staffDeviceArr];
//
//
//    // 写入设备编号（内码）- 蓝牙记录txt
//    NSMutableData *Write_deviceIdData = [NSMutableData new];
//
//    for (int kdev = 0; kdev < devList.count; kdev++)
//    {
//        //写入设备编号（内码）
//        NSInteger deviceId = [devList[kdev][@"Matrix"] integerValue];
//        NSData *deviceIdData = [NSData dataWithBytes: &deviceId length: 2];
//        [self.dataBuffer appendData:[deviceIdData subdataWithRange:NSMakeRange(1, 1)]];
//        [self.dataBuffer appendData:[deviceIdData subdataWithRange:NSMakeRange(0, 1)]];
//
//
//        // 写入设备编号（内码）- 蓝牙记录txt
//        [Write_deviceIdData appendData:[deviceIdData subdataWithRange:NSMakeRange(1, 1)]];
//        [Write_deviceIdData appendData:[deviceIdData subdataWithRange:NSMakeRange(0, 1)]];
//
//        sbbh = devList[kdev][@"SBBH"];
//
//        @autoreleasepool
//        {
//
//            NSArray *StaffIdArr = [devUserDic valueForKeyPath:sbbh];
//            Byte userDevMat = 0x00;
//            for (int user = 0; user < staffCount; user++)
//            {
//                //                NSLog(@"user ==== %d",user);
//                NSString *staffId = staffList[user][@"PersonNo"];
//
//                if ([StaffIdArr containsObject:staffId])
//                {
//                    userDevMat = (Byte)((userDevMat << 1) | 1);
//                }else
//                {
//                    userDevMat = (Byte)((userDevMat << 1) | 0);
//                }
//
//                if ((user+1)%8 == 0 && user != 0)
//                {
//                    [self.dataBuffer appendBytes:&userDevMat length:sizeof(userDevMat)];
//                    userDevMat = 0x00;
//                }
//                if (user == staffCount - 1)
//                {
////                    NSInteger elen = (user+1)%8 ;
////                    NSInteger slen = 8-elen;
////                    for (int i = 0; i < slen; i++) {
////                        userDevMat = (Byte)((userDevMat << 1) | 0);   //超出部分补0
////                    }
////                    [self.dataBuffer appendBytes:&userDevMat length:sizeof(userDevMat)];
//
//                    NSInteger elen = (user+1+8-1)/8 ;
//                    NSInteger slen = elen*8 - (user+1);
//                    if (slen > 0) {
//                        for (int i = 0; i < slen; i++) {
//                            userDevMat = (Byte)((userDevMat << 1) | 0);   //超出部分补0
//                        }
//                        [self.dataBuffer appendBytes:&userDevMat length:sizeof(userDevMat)];
//                    }
//                }
//            }
//        }
//    }
//    [BlueDataRecordFile writeFile:Write_deviceIdData OperString:@"自学 - 写入设备编号（内码"];
//
//
//    self.opPropertyOffSet = self.dataBuffer.length;
}



// 操作属性关联表
- (void)getEstTypeData{
    [self getEstType:_deviceArr];
}

- (void)getEstType:(NSArray *)deviceList{
    NSInteger EstType = 0;
    
    // 操作属性关联表 - 蓝牙记录txt
    NSMutableData *Write_deviceInfoData = [NSMutableData new];
    
    for (int i = 0 ; i < deviceList.count; i++)
    {
        @autoreleasepool
        {
            NSDictionary *deviceInfo = deviceList[i];
            
            EstType = [deviceInfo[@"EstType"] integerValue];
            NSData *EstTypeData = [NSData dataWithBytes:&EstType length:1];
//            NSLog(@"EstType == %ld ,EstTypeData == %@",(long)EstType,EstTypeData);
//            [BlueDataRecordFile writeFile:EstTypeData OperString:@"自学 - 操作属性关联表"];
            [self.dataBuffer appendData:EstTypeData];
            [Write_deviceInfoData appendData:EstTypeData];
        }
    }
    [BlueDataRecordFile writeFile:Write_deviceInfoData OperString:@"自学 - 操作属性关联表"];
    
    self.md5OffSet = self.dataBuffer.length;
//    NSLog(@"操作属性关联表部分");

}
- (NSDictionary *) map:(NSArray *)arr
{
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    
    [arr enumerateObjectsUsingBlock:^(NSDictionary* obj, NSUInteger idx, BOOL * _Nonnull stop) {
        
        NSArray *staffId = [dic valueForKey:obj[@"Name"]];
        if (!staffId) {
            staffId = @[];
        }
        staffId = [staffId arrayByAddingObject:obj[@"StaffId"]];
        [dic setValue:staffId forKey:obj[@"Name"]];
        
    }];
    return dic;
}
//获得自学MD5码
- (void)getMD5Value
{
    Byte md[16] = {0x00};
    [self.dataBuffer appendBytes:&md length:sizeof(md)];
    self.messageNumberOffSet = self.dataBuffer.length;
}

//短信猫或者短信平台号码
- (void)getMessageNumber
{
    self.phoneNumberOffSet = self.dataBuffer.length;
}

//人员电话号码表
- (void)getPhoneNumber
{
    self.ydLeadCfgOffSet = self.dataBuffer.length;
}

// 强制验电闭锁前导项表
- (void)getYDLeadCfg
{
    
    // LPH TODO
    
    
//    NSArray *ydLeadList = [UTDB selectTableByDESC:kEstYDLead Order:@"UM"];
//
//    NSMutableData *temDataBuffer = [NSMutableData data];
//    NSInteger ydLeadCount = 0;
//
//    for (int i = 0; i < ydLeadList.count; i++) {
//        NSDictionary *ydLeadInfo = ydLeadList[i];
//        NSData *UMRfidData = [BluetoothUtil dataWithHexString:ydLeadInfo[@"UM"]];
////        [BlueDataRecordFile writeFile:UMRfidData OperString:@"自学 - 强制验电闭锁前导项表 - UM"];
//        if(!UMRfidData){
//            continue;
//        }
//        NSString *LeadUMStr = ydLeadInfo[@"LeadUM"];
//        NSArray *LeadUMList = [LeadUMStr componentsSeparatedByString:@","];
//        for (int j = 0; j < (LeadUMList.count - 1); j++) {
//            NSData *LeadUMRfidData = [BluetoothUtil dataWithHexString:LeadUMList[j]];
//            if(!LeadUMRfidData){
//                continue;
//            }
//            ydLeadCount++;
//            [temDataBuffer appendData:UMRfidData];
//            [temDataBuffer appendData:LeadUMRfidData];
////            [BlueDataRecordFile writeFile:UMRfidData OperString:@"自学 - 强制验电闭锁前导项表 - UMRfidData"];
////            [BlueDataRecordFile writeFile:LeadUMRfidData OperString:@"自学 - 强制验电闭锁前导项表 - LeadUMRfidData"];
//        }
//    }
//    [BlueDataRecordFile writeFile:temDataBuffer OperString:@"自学 - 强制验电闭锁前导项表"];
//
//    //前导项表元素个数
//    NSData *ydLeadCountData = [NSData dataWithBytes:&ydLeadCount length:2];
//    // 强制验电闭锁前导项表- 蓝牙记录txt
//    NSMutableData *Write_ydLeadCountData = [NSMutableData new];
//
//    [self.dataBuffer appendData:[ydLeadCountData subdataWithRange:NSMakeRange(1, 1)]];
//    [self.dataBuffer appendData:[ydLeadCountData subdataWithRange:NSMakeRange(0, 1)]];
//
//    [Write_ydLeadCountData appendData:[ydLeadCountData subdataWithRange:NSMakeRange(1, 1)]];
//    [Write_ydLeadCountData appendData:[ydLeadCountData subdataWithRange:NSMakeRange(0, 1)]];
//
//    [BlueDataRecordFile writeFile:Write_ydLeadCountData OperString:@"自学 - 强制验电闭锁前导项表 - 前导项表元素个数"];
//
//
//    [self.dataBuffer appendData:temDataBuffer];

}

- (void)updateAddrTable
{
    // 登录人员偏移地址
    NSUInteger logUserInfoAddr = ntohl(_logUserInfoOffSet);
    NSData *logUserData = [NSData dataWithBytes:&logUserInfoAddr length:4];
    [BlueDataRecordFile writeFile:logUserData OperString:@"自学 - 登录人员偏移地址"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.addrTableOffSet+16, 4) withBytes:[logUserData bytes]];
    
    // 人员与授权设备对应表偏移地址
    NSUInteger devAuthorAddr = ntohl(_devAuthorOffSet);
    NSData *devAuthorData = [NSData dataWithBytes:&devAuthorAddr length:4];
    [BlueDataRecordFile writeFile:devAuthorData OperString:@"自学 - 人员与授权设备对应表偏移地址"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.addrTableOffSet+20, 4) withBytes:[devAuthorData bytes]];
    
    // 操作属性关联表偏移地址
    NSUInteger opPropertyAddr = ntohl(_opPropertyOffSet );
    NSData *opPropertyData = [NSData dataWithBytes:&opPropertyAddr length:4];
    [BlueDataRecordFile writeFile:opPropertyData OperString:@"自学 - 操作属性关联表偏移地址"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.addrTableOffSet+24, 4) withBytes:[opPropertyData bytes]];
    
    // 自学MD5偏移地址
    NSUInteger md5Addr = ntohl(_md5OffSet );
    NSData *md5Data = [NSData dataWithBytes:&md5Addr length:4];
    [BlueDataRecordFile writeFile:md5Data OperString:@"自学 - 自学MD5偏移地址"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.addrTableOffSet+28, 4) withBytes:[md5Data bytes]];
    
    // 短信号码偏移地址
    NSUInteger messageNumberAddr = ntohl(_messageNumberOffSet );
    NSData *messageNumberData = [NSData dataWithBytes:&messageNumberAddr length:4];
    [BlueDataRecordFile writeFile:messageNumberData OperString:@"自学 - 短信号码偏移地址"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.addrTableOffSet+32, 4) withBytes:[messageNumberData bytes]];
    
    // 人员电话号码偏移地址
    NSUInteger phoneNumberAddr = ntohl(_phoneNumberOffSet );
    NSData *phoneNumberData = [NSData dataWithBytes:&phoneNumberAddr length:4];
    [BlueDataRecordFile writeFile:phoneNumberData OperString:@"自学 - 人员电话号码偏移地址"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.addrTableOffSet+36, 4) withBytes:[phoneNumberData bytes]];
    
    // 强制验电闭锁前导向表
    NSUInteger ydLeadCfgAddr = ntohl(_ydLeadCfgOffSet );
    NSData *ydLeadCfgData = [NSData dataWithBytes:&ydLeadCfgAddr length:4];
    [BlueDataRecordFile writeFile:ydLeadCfgData OperString:@"自学 - 强制验电闭锁前导向表"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.addrTableOffSet+40, 4) withBytes:[ydLeadCfgData bytes]];
}

- (void)updateMD5Value
{
    NSString *md5Str = [BluetoothUtil md5:[BluetoothUtil dataToHexString:self.dataBuffer]];
    _md5Data = [BluetoothUtil dataWithHexString:md5Str];
    [BlueDataRecordFile writeFile:_md5Data OperString:@"自学 - 自学数据的MD5码值"];
    [self.dataBuffer replaceBytesInRange:NSMakeRange(self.md5OffSet, 16) withBytes:[_md5Data bytes]];
    //保存MD5码值 临时屏蔽
//    USER_INFOR.MD5Data = _md5Data;
//    [USER_INFOR saveData];
    
}



@end
