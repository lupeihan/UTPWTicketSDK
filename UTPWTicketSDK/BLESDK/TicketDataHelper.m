/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   TicketDataHelper.m
 生成日期：  16/8/18.
 作者：     wangfang
 文件说明： 票数据组帧
 修改人：
 修改日期：
 ****************************************************************************************/
#import "TicketDataHelper.h"
#import "BluetoothUtil.h"
#import "Util.h"
#import "BluetoothInstruction.h"

@implementation TicketDataHelper


+ (NSDictionary *)ticketData:(NSDictionary *)taskDic{
    
    // LPH TODO
    return @{};
    
    
//    NSMutableData *ticketInfo = [NSMutableData data];
//    NSMutableData *ticketData = [NSMutableData data];
//    
//    NSInteger opTicketLength = 0;
//    NSInteger opTicketAuthorAddr = 0;
//    
//    NSMutableArray *arrayItem = [[NSMutableArray alloc] initWithArray:[UTDB selectTableByCloumn:kTicketItemRfid
//                                                                                         cloumn:@"TaskItemGUID"
//                                                                                          value:taskDic[@"GUID"]]];
//    
//    NSInteger countTicketItemRfid = arrayItem.count;
//    //取操作票
//    NSInteger quence = 0;
//    
//    
//    // 该段排序代码添加与2018-07-27 by lph。 由于3A钥匙新增功能对增加闭锁属性的设置
//    // 排序，以便跟下面传票，对设备进行排序成 对应
//    [arrayItem sortUsingComparator:^NSComparisonResult(NSDictionary *obj1, NSDictionary *obj2) {
//        //        compare 比较规则options
//        //        NSLiteralSearch 区分大小写(完全比较)
//        //        NSCaseInsensitiveSearch 不区分大小写
//        //        NSNumericSearch 只比较字符串的个数，而不比较字符串的字面值
//        int result = [obj1[@"RfidCode"] compare:obj2[@"RfidCode"] options:NSCaseInsensitiveSearch];
//        if (result < 0) {
//            return NSOrderedDescending;
//        }
//        if (result > 0) {
//            return NSOrderedAscending;
//        }
//        return NSOrderedSame;
//    }];
//    
//    
//    
//    for(int i=0 ;i<countTicketItemRfid; i++)
//    {
//        NSMutableData *opContent = [NSMutableData data];
//        
//        // 获取设备ID
//        NSDictionary *dicTicketItemRfid = arrayItem[i];
//            
//        NSString *deviceId = dicTicketItemRfid[@"DeviceId"] ;
//           
//        // 获取设备内码值
//        NSArray  *arrDevices = [UTDB selectTableByCloumn:kDeviceInfo cloumn:@"DeviceId" value:deviceId];
//        if(arrDevices.count < 1)
//        {
//            continue;
//        }
//        NSUInteger Matrix = [arrDevices[0][@"Matrix"] integerValue];
//        NSData *tem = [NSData dataWithBytes:&Matrix length:2];
//        [opContent appendData:[tem subdataWithRange:NSMakeRange(1, 1)]];
//        [opContent appendData:[tem subdataWithRange:NSMakeRange(0, 1)]];
//        
//        // 获取本项描述信息，高字节保留，低字节为操作属性
//        NSString *BSProperty = dicTicketItemRfid[@"RFIDProperty"];
//        
//
//        NSLog(@"闭锁属性 %@",BSProperty);
//        NSLog(@"锁码 %@",arrayItem[i]);
//        
//        if(!BSProperty)
//        {
//            
//            BSProperty = @"0";
//        }
//        //        NSString *strBSProperty = [[Util share]
//        //                                   string_10_to_string_16:BSProperty
//        //                                   byteCount:2];
//        //    原先       Byte opByte[2] = {0x00,0x08};
//        //    改为       查找BSProperty
//        Byte b1 = 0x00;
//        const char *s = [BSProperty UTF8String];
//        Byte b2 = (Byte)strtol(s, NULL, 16);
//        Byte opByte[2] = {b1,b2}; //如何获取本项描述信息，高字节保留，低字节为操作属性
//        
//        
//        [opContent appendBytes:&opByte length:sizeof(opByte)];
//        
//        tem = [NSData dataWithBytes:&quence length:2];
//        [opContent appendData:[tem subdataWithRange:NSMakeRange(1, 1)]];
//        [opContent appendData:[tem subdataWithRange:NSMakeRange(0, 1)]];
//        [ticketData appendData:opContent];
//        
//        quence++;
//    }
//    
//    
//    if (ticketData.length == 0)
//    {
//        [UTMessageShow ShowErrorString:@"票数据异常，传票失败"];
//        [UTProgressShow dismissProgressView];
//        return nil;
//    }
//    Byte ticketEndByte[6] = {0xFF,0x06,0x00,0x00,0x00,0x00};
//    [ticketData appendBytes:&ticketEndByte length:sizeof(ticketEndByte)];
//    
//    opTicketLength = ticketData.length;
//    
//    Byte beginByte[3] = {0x00,0x01,0x07};
//    Byte endByte[2] = {0x17,0x00};
//    
//    NSMutableArray *deviceArr = [NSMutableArray array];
//    //取票信息显示信息
//    [deviceArr removeAllObjects];
//    
//    
//    
//    NSMutableArray *devices = [NSMutableArray array];
//    
//    for (int i = 0;i < countTicketItemRfid;i++){
//        
//        NSString *DeviceId = arrayItem[i][@"DeviceId"] ;
//        
//        if ([deviceArr containsObject:DeviceId])
//        {
//            continue;
//        }
//        [deviceArr addObject:DeviceId];
//        NSString *sql = [NSString stringWithFormat:@"SELECT a.Matrix,a.Description,a.DeviceId,b.RFIDCode,b.Property FROM DeviceInfo a,ColleCode b where a.DeviceId=b.DeviceId and a.DeviceId = '%@'",DeviceId];
//        NSArray *temDevices = [UTDB selectCustomSQLData:sql];
//        [devices addObjectsFromArray:temDevices];
//    }
//    [devices sortUsingComparator:^NSComparisonResult(NSDictionary *obj1, NSDictionary *obj2) {
//        //        compare 比较规则options
//        //        NSLiteralSearch 区分大小写(完全比较)
//        //        NSCaseInsensitiveSearch 不区分大小写
//        //        NSNumericSearch 只比较字符串的个数，而不比较字符串的字面值
//        int result = [obj1[@"RFIDCode"] compare:obj2[@"RFIDCode"] options:NSCaseInsensitiveSearch];
//        if (result < 0) {
//            return NSOrderedDescending;
//        }
//        if (result > 0) {
//            return NSOrderedAscending;
//        }
//        return NSOrderedSame;
//    }];
//    NSLog(@"排序后的数组==%@",devices);
//    
//    for (int i = 0;i < devices.count;i++){
//        NSDictionary *deviceInfo = devices[i];
//        NSMutableData *displayContentData = [NSMutableData data];
//        
//        NSString *description = deviceInfo[@"Description"];
//        [displayContentData appendData:[BluetoothUtil getGB2312DataFromString:description withEndByte:0x00]];
//        //密码为空，分段个数为1，起始符号0x07
//        [displayContentData appendBytes:&beginByte length:sizeof(beginByte)];
//        
//        NSInteger rfidCount = 1;
//        NSData *tem = [NSData dataWithBytes:&rfidCount length:1];
//        [displayContentData appendData:tem];
//        
//        
//        NSString *rfid = deviceInfo[@"RFIDCode"];
//        if(!rfid){
//            rfid = @"000000000000";
//        }
//        [displayContentData appendData:[BluetoothUtil getASCIIDataFromString:rfid withEndByte:NODATA]];
//        //十六进制的Matrix
//        NSUInteger Matrix = [deviceInfo[@"Matrix"] integerValue];
//        NSString * matrix = [NSString stringWithFormat:@"%04lX",(unsigned long)Matrix];
//        [displayContentData appendData:[BluetoothUtil getASCIIDataFromString:matrix withEndByte:NODATA]];
//        //十六进制的Property
//        NSUInteger Property = [deviceInfo[@"Property"] integerValue];
//        NSString * property = [NSString stringWithFormat:@"%02lX",(unsigned long)Property];
//        [displayContentData appendData:[BluetoothUtil getASCIIDataFromString:property withEndByte:NODATA]];
//
//        
//        [displayContentData appendBytes:&endByte length:sizeof(endByte)];
//        
//        [ticketData appendData:displayContentData];
//
//    }
//    
//    opTicketAuthorAddr = ticketData.length;
//    
//    //授权人 先取Writer字段;
////    NSString *writer = taskDic[@"SendOrder"];
//    
////#warning - 改为使用WRITER
////    NSString *writer = taskDic[@"Writer"];
//    NSString *writer = taskDic[@"WRITER"];
//    NSArray *staffList = [UTDB selectTableByCloumn:kStaff cloumn:@"Name" value:writer];
//    NSDictionary *staffInfo = staffList.firstObject;
//    
//    NSUInteger count = staffList.count;
//    NSData *countData = [NSData dataWithBytes:&count length:2];
//    [ticketData appendData:[countData subdataWithRange:NSMakeRange(1, 1)]];
//    [ticketData appendData:[countData subdataWithRange:NSMakeRange(0, 1)]];
//    
//    
//    Byte septate = {0x2C};
//    Byte endPersonByte[2] = {0x0D,0x0A};
//    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
//    [formatter setDateFormat:@"yyMMddHHmmss"];
//    
//    
//    NSInteger tem = [staffInfo[@"TeamId"] integerValue];
//    NSData  *teamIdData = [BluetoothUtil getASCIIDataFromString:[NSString stringWithFormat:@"%ld",tem] withEndByte:septate];
//    [ticketData appendData:teamIdData];
//    //班组名
//    NSArray *department = [UTDB selectTableByCloumn:kDepartment cloumn:@"TeamId" value:staffInfo[@"TeamId"]];
//    NSString *teamName = department.firstObject[@"Name"];
//    if(teamName.length > 8)
//    {
//        teamName = [teamName substringToIndex:8];
//    }
//        
//    NSData  *teamNameData = [BluetoothUtil getGB2312DataFromString:teamName withEndByte:septate];
//    [ticketData appendData:teamNameData];
//    //用户名
//    NSString *staffName = staffInfo[@"Name"];
//    NSData  *staffNameData = [BluetoothUtil getGB2312DataFromString:staffName withEndByte:septate];
//    [ticketData appendData:staffNameData];
//    
//    //密码 ASCII
//    NSString *passwordDES = staffInfo[@"Password"];
//    NSString *password = [passwordDES DES_decrypt];
//    NSData  *passwordData = [BluetoothUtil getASCIIDataFromString:password withEndByte:septate];
//    [ticketData appendData:passwordData];
//    
//    //rfid ASCII 默认没有
//    [ticketData appendBytes:&septate length:sizeof(septate)];
//    
//    //人员权限 ASCII
//    NSData  *personPermissionData = [BluetoothUtil getASCIIDataFromString:@"0" withEndByte:septate];
//    [ticketData appendData:personPermissionData];
//    
//    
//    //权限开始时间 ASCII(StartTime)
//    NSString *startTime =  [formatter stringFromDate:[NSDate date]];
//    NSData  *startTimeData = [BluetoothUtil getASCIIDataFromString:startTime withEndByte:septate];
//    [ticketData appendData:startTimeData];
//    
//    //权限结束时间 一百年 ASCII(endtime)
//    //    NSString *endTime = [formatter stringFromDate:[[NSDate date] dateByAddingTimeInterval:31536000000]];
//    NSString *endTime = @"991231235959";
//    NSData  *endTimeData = [BluetoothUtil getASCIIDataFromString:endTime withEndByte:septate];
//    [ticketData appendData:endTimeData];
//    
//    
//    //操作人ID ASCII
//    tem = [staffInfo[@"PersonNo"] integerValue];
//    NSData  *personNoData = [BluetoothUtil getASCIIDataFromString:[NSString stringWithFormat:@"%ld",tem] withEndByte:NODATA];
//    [ticketData appendData:personNoData];
//    
//    [ticketData appendBytes:&endPersonByte length:sizeof(endPersonByte)];
//    
//    
//    //补垃圾帧 N+1
//    NSUInteger dataCount = ticketData.length%PERFRAMELENGTH == 0 ? ticketData.length/PERFRAMELENGTH + 1 :ticketData.length/PERFRAMELENGTH + 2;
//    NSUInteger garbageByteLength = dataCount * PERFRAMELENGTH - ticketData.length;
//    Byte garbageByte[PERFRAMELENGTH*3] = {0x00};
//    [ticketData appendBytes:&garbageByte length:garbageByteLength];
//    
//    
//    //组头帧数据
//    //本段数据帧 2字节
//    NSData *temData = [NSData dataWithBytes:&dataCount length:2];
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(1, 1)]];
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(0, 1)]];
//    //本次传输操作票数据的总帧数 2字节
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(1, 1)]];
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(0, 1)]];
//    //开票设备ID  2字节 ?如何获取
//    [ticketInfo appendBytes:&endByte length:sizeof(endByte)];
//    //开票设备类型描述 1字节
//    Byte temByte = 0x03;
//    [ticketInfo appendBytes:&temByte length:1];
//    //操作票任务号  1字节  ？
//    NSInteger inde = [taskDic[@"IDXID"] integerValue];
//    //     NSInteger inde = 1234;
//    [ticketInfo appendBytes:&inde length:1];
//    //操作票序号 4字节 ？
//    Byte temBytes[4] = {0x00,0x00,0x00,0x00};
//    NSUInteger index = ntohl(inde);
//    NSData *indexData = [NSData dataWithBytes:&index length:4];
//    [ticketInfo appendData:indexData];
//    //操作票版本号  4字节
//    Byte version[4] = {0x00,0x00,0x00,0x16};
//    [ticketInfo appendBytes:&version length:sizeof(version)];
//    //本次操作的站号 2字节 ?
//    [ticketInfo appendBytes:&temBytes length:2];
//    //操作票属性 2字节
//    [ticketInfo appendBytes:&temBytes length:2];
//    //操作票长度 2字节
//    temData = [NSData dataWithBytes:&opTicketLength length:2];
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(1, 1)]];
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(0, 1)]];
//    //操作票特性字节 1字节
//    temByte = 0x01;
//    [ticketInfo appendBytes:&temByte length:1];
//    //本张操作票帧数 2字节
//    count = dataCount - 1;
//    temData = [NSData dataWithBytes:&count length:2];
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(1, 1)]];
//    [ticketInfo appendData:[temData subdataWithRange:NSMakeRange(0, 1)]];
//    //操作票扩展任务号 2字节 00
//    [ticketInfo appendBytes:&temBytes length:2];
//    //地线锁码表起始地址 4字节 00
//    [ticketInfo appendBytes:&temBytes length:4];
//    //临时授权人员表的起始地址 4字节
//    NSUInteger addr = ntohl(opTicketAuthorAddr);
//    temData = [NSData dataWithBytes:&addr length:4];
//    [ticketInfo appendData:temData];
//    
//    //校准时间 6字节
//    NSString *time = [formatter stringFromDate:[NSDate date]];
//    NSData *timeData = [BluetoothUtil dataWithHexString:[BluetoothUtil timeStringFormHexString:time]];
//    [ticketInfo appendData:timeData];
//    
//    //有效时间 4字节 结束时间 - 开始时间 (20160101000000)
//    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss Z"];
//    NSString *startTimeStr = @"2006-01-01 00:00:00 +0000";
//    NSDate *end = [formatter dateFromString:taskDic[@"EndTime"]];
//    NSInteger  effectiveTime = [end timeIntervalSinceDate:[formatter dateFromString:startTimeStr]];
//    NSUInteger effectiveTime2 = ntohl(effectiveTime);
//    NSData *effectiveTimeData = [NSData dataWithBytes:&effectiveTime2 length:4];
//    [ticketInfo appendData:effectiveTimeData];
//    
//    
//    //是否为有序票 1字节 0为无序票
//    temByte = 0x00;
//    [ticketInfo appendBytes:&temByte length:1];
//    
//    NSDictionary *resultDic = @{@"ticketInfo":ticketInfo,
//                                @"ticketData":ticketData,
//                                @"dataCount":[NSNumber numberWithInteger:dataCount]};
//    
//    return resultDic;
}

@end

