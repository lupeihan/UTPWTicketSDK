//
//  JSQHistoryRecordTool.m
//  jssdk
//
//  Created by lu peihan on 2025/4/24.
//

#import "JSQHistoryRecordTool.h"
#import "ServerOperateResult.h"
#import "JsqOperateResult.h"
#import "JsqLockOperDescHelper.h"
#import "UserModel.h"
#import "BluetoothUtil.h"
#import "Util.h"


typedef NS_ENUM(NSInteger,JSQOperateResultCode) {
    JSQOperateResult_Close = 100,
    JSQOperateResult_Open = 101,
    JSQOperateResult_Oper_Fail = 102,
    JSQOperateResult_NoPermissions = 103,
    JSQOperateResult_Overdue = 104,
    JSQOperateResult_Ele = 105,  // 验电有电
    JSQOperateResult_No_Ele = 106, // 验电无电
    
    JSQOperateResult_Oper_Success = 107, //操作成功
    JSQOperateResult_Wrong_Interval = 108, //走错间隔
    JSQOperateResult_Lock_Wrong = 109, //锁具错误/故障
    JSQOperateResult_Skip_Success = 110, //跳步成功
    JSQOperateResult_Skip_Fail = 111,  //跳步失败
    JSQOperateResult_State_Report = 112,  //状态上报
    JSQOperateResult_Oper_Abnormal = 113,  //操作异常
    
    JsqOperateResult_ConnectKey = 114, // 钥匙连接锁具
    
    JSQOperateResult_LockState_Abnormal = 115,  //操作异常（锁具状态异常）
    
    JSQOperateResult_Node_Connect = 116,  //节点闭合
    JSQOperateResult_Node_Disconnect = 117,  //节点断开
    
    JSQOperateResult_LockState_UnFinish = 120,  // 解锁出现中间态
};


@implementation JSQHistoryRecordTool

/*
 * 将钥匙上传的操作记录的结构体转化成服务器需要的格式
 * 单条记录解析
 */
+ (ServerOperateResult *)JSQOpResultParsing:(NSData *)data ticketIndex:(NSInteger)ticketIndex isShow:(BOOL)isShow rfidProperty:(NSInteger)rfidProperty{
   return  [[self alloc]JSQOpResultParsing:data ticketIndex:ticketIndex isShow:isShow rfidProperty:rfidProperty];
}



/*
 * 将钥匙上传的操作记录的结构体转化成服务器需要的格式
 *isShow : NO:为上传数据
 *         YES:界面显示
 * RFID (6字节，先高后低) +操作时间(6节，年月日时分秒)+操作设备ID(1字节)+操作结果描述(3字节，先高后低)
 */
- (ServerOperateResult *)JSQOpResultParsing:(NSData *)data ticketIndex:(NSInteger)ticketIndex isShow:(BOOL)isShow rfidProperty:(NSInteger)rfidProperty{
    
    JsqOperateResult *result = [[JsqOperateResult alloc] initJsqOperateResult:data];

    ServerOperateResult *serverOperResult = [[ServerOperateResult alloc] init];

    
    serverOperResult.OperateTime  = [[Util share] currentDateAndTimeStr];
   
    NSString *rfid = [BluetoothUtil dataToHexString:result.rfid];
    
    
    serverOperResult.Rfid = strtoul([rfid UTF8String],0,16);

    if(serverOperResult.Rfid == 0){
        return nil;
    }

    // 增加对状态锁的判断
    {
        serverOperResult.LockTypeId = rfidProperty;
        Byte bitHigh4 =  ((result.operResultDesLow & 0xF0) >> 4);
        Byte bitLow4 =  (result.operResultDesLow & 0x0F);

        serverOperResult.LockState = bitLow4;
        serverOperResult.operResult = result.operResultDesLow;
        
        //        NSInteger state = bitLow4;
        switch (serverOperResult.LockTypeId) {
            case DDZSQ:{ //带电指示器
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult =  JSQOperateResult_Ele;
                    }else if(bitLow4 == 0x02){
                        serverOperResult.OperationResult =  JSQOperateResult_No_Ele;
                    }
                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                }
                serverOperResult.OperationDesc = [self JSQOpenOpResultDesLowToString:result];
            }
                break;
            case WMS:
            case DDS:
            case KGS:
            case MS:
            case HS:{
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult = JSQOperateResult_Open;
                    }else if(bitLow4 == 0x03){
                        serverOperResult.OperationResult = JSQOperateResult_Close;
                    }else{
                        serverOperResult.OperationResult = JSQOperateResult_Oper_Fail;
                    }
                }else{
                    serverOperResult.OperationResult = result.operResultDesLow;
                }
                serverOperResult.OperationDesc = [self JSQOpenOpResultDesLowToString:result];
            }
                break;
            case WXSWZSZNMS: //无线锁-外装式门锁 1A 26   ||  双杆-外装式门锁 有双态 1D || 无线锁 - 带闭锁机械锁1C || property == 28
            case SGWZNMS:
            case WXDBSJXS:{
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult = JSQOperateResult_Open;
                    }else if(bitLow4 == 0x04){
                        serverOperResult.OperationResult = JSQOperateResult_Close;
                    }else{
                        serverOperResult.OperationResult = JSQOperateResult_Oper_Fail;
                    }
                    serverOperResult.OperationDesc = [self JSQTwoStatesOpResultDesLowToString:result];
                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                    serverOperResult.OperationDesc = [self JSQOpResultDesHighToString:result];
                }
            }
                break;
                ////验电  GSN2L - 20  GSN2验电器-25  GSN验电-5 GYD1D交流高压验电器-140
            case GYD1D:
            case GSN2:
            case GSN2YDQ:{
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult =  JSQOperateResult_Ele;
                    }else if(bitLow4 == 0x02){
                        serverOperResult.OperationResult =  JSQOperateResult_No_Ele;
                    }else{
                        serverOperResult.OperationResult = JSQOperateResult_Lock_Wrong;
                    }
                    serverOperResult.OperationDesc = [self JSQYDOpResultDesLowToString:result];
                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                    serverOperResult.OperationDesc = [self JSQOpResultDesHighToString:result];
                }
            }
                break;
            case WXSGSN2L:{
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult =  JSQOperateResult_Ele;
                    }else if(bitLow4 == 0x02){
                        serverOperResult.OperationResult =  JSQOperateResult_No_Ele;
                    }else{
                        serverOperResult.OperationResult = JSQOperateResult_Lock_Wrong;
                    }
                    serverOperResult.OperationDesc = [self JSQYDOpResultDesLowToString:result];
                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                    serverOperResult.OperationDesc = [self JSQOpResultDesHighToString:result];
                }
            }
                break;

            case TBYS:{
                //跳步钥匙 0x79
                if (bitHigh4 == 4) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult =  JSQOperateResult_Skip_Success;
                    }else if(bitLow4 == 0x02){
                        serverOperResult.OperationResult =  JSQOperateResult_Skip_Fail;
                    }
                    serverOperResult.OperationDesc = [self JSQSkipOpResultDesLowToString:result];
                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                    serverOperResult.OperationDesc = [self JSQOpResultDesHighToString:result];
                }
            }
                break;

            case GSN2DJ:{
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult =  JSQOperateResult_Ele;
                    }else if(bitLow4 == 0x02){
                        serverOperResult.OperationResult =  JSQOperateResult_No_Ele;
                    }else if(bitLow4 == 0x03){
                        serverOperResult.OperationResult = JSQOperateResult_Node_Connect;
                    }else if(bitLow4 == 0x04){
                        serverOperResult.OperationResult = JSQOperateResult_Node_Disconnect;
                    }
                    serverOperResult.OperationDesc = [self JSQYDAndDJOpResultDesLowToString:result];
                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                    serverOperResult.OperationDesc = [self JSQOpResultDesHighToString:result];
                }
            }
                break;
            case JXS:{
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult =  JSQOperateResult_Open;
                    }else if(bitLow4 == 0x02){
                        serverOperResult.OperationResult =  JSQOperateResult_Oper_Fail;
                    }
                    serverOperResult.OperationDesc = [self JSQOpResultDesLowToString:result];

                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                    serverOperResult.OperationDesc = [self JSQOpResultDesHighToString:result];
                }
            }
                break;
            default:{
                if (bitHigh4 == 2) {
                    if (bitLow4 == 0x01) {
                        serverOperResult.OperationResult =  JSQOperateResult_Oper_Success;
                    }else if(bitLow4 == 0x02){
                        serverOperResult.OperationResult =  JSQOperateResult_Oper_Fail;
                    }
                    serverOperResult.OperationDesc = [self JSQOpResultDesLowToString:result];

                }else{
                    serverOperResult.OperationResult = [self JSQOpResultDesHighToState:result];;
                    serverOperResult.OperationDesc = [self JSQOpResultDesHighToString:result];
                }
            }
                break;
        }
    }
    
    
    serverOperResult.Writer = UserModel.sharedInstance.userName;
//    serverOperResult.Description = codes.count==0? @"":codes.firstObject[@"name"];
    
    //要保证任务的IDXID是唯一的
//    NSArray *tasks = [UTDB selectTableByCloumn:kTaskLog cloumn:@"IDXID" value:[NSString stringWithFormat:@"%ld",(long)ticketIndex]];
//    serverOperResult.JsqTaskId = tasks.count == 0 ? @"":tasks.firstObject[@"GUID"];
    serverOperResult.JsqTaskId =  @"";
    return serverOperResult;
  
}

- (NSInteger) JSQOpResultDesHighToState:(JsqOperateResult *)result{
    Byte bitHigh4 =  ((result.operResultDesLow & 0xF0) >> 4);
    NSInteger state = 0;
    switch (bitHigh4) {
        case 01:{
            state =  JSQOperateResult_Wrong_Interval;
        }
            break;
        case 02:{
        }
            break;
        case 03:{
            state = JSQOperateResult_Lock_Wrong;
        }
            break;
        case 04:{
            //            state = JSQOperateResult_Wrong_Interval;
        }
            break;
        case 05:{
            state = JSQOperateResult_State_Report;
        }
            break;
        case 06:{
            state = JSQOperateResult_Oper_Abnormal;
        }
            break;
        case 07:{
            state = JSQOperateResult_LockState_Abnormal;
        }
            break;
        default:
            break;
    }
    
    return state;
}

- (NSString *) JSQOpenOpResultDesLowToString:(JsqOperateResult *)result{
    Byte bitHigh4 =  ((result.operResultDesLow & 0xF0) >> 4);
    Byte bitLow4 =  (result.operResultDesLow & 0x0F);
  
    if (bitHigh4 == 0x02) {
        
        if (result.operateDeviceId == 0xB4){ //带电指示器
            if (bitLow4 == 0x01) {
                return @"有电";
            }else if (bitLow4 == 0x02){
                return @"无电";
            }
        }else if(result.operateDeviceId == 0xB6){//电子标签
            if (bitLow4 == 0x01) {
               return @"操作成功";
            }else if (bitLow4 == 0x02){
                return @"操作失败";
            }
        }else{ //地刀锁、网门锁、开关锁、门锁、盒锁
            if (bitLow4 == 0x01) {
                return @"解锁成功";
            }else if (bitLow4 == 0x02){
                return @"锁具故障";
            }else if(bitLow4 == 0x03){
                return @"闭锁成功";
            }
        }
        
    }else if(bitHigh4 == 0x01){
        return @"走错间隔";
    }else if(bitHigh4 == 0x03){
        return @"锁具故障";
    }
    return @"";
}


- (NSString *) JSQTwoStatesOpResultDesLowToString:(JsqOperateResult *)result{
    Byte bitLow4 =  (result.operResultDesLow & 0x0F);
    NSString *descStr = @"";
    //开放规约
    switch (bitLow4) {
        case 01:{
            descStr = @"解锁成功";
        }
            break;
        case 02:{
            
            descStr = @"操作失败";
        }
            break;
        case 03:{
            descStr = @"操作前状态错误";
        }
            break;
        case 04:{
            descStr = @"闭锁成功";
        }
            break;
        default:
            break;
    }
    
    return descStr;
}
- (NSString *) JSQOpResultDesHighToString:(JsqOperateResult *)result{
    Byte bitHigh4 =  ((result.operResultDesLow & 0xF0) >> 4);
    NSString *descStr = @"";
    //开放规约
    switch (bitHigh4) {
        case 01:{
            descStr =  @"走错间隔";
        }
            break;
        case 02:{
        }
            break;
        case 03:{
            descStr = @"锁具故障";
        }
            break;
        case 04:{
            descStr = @"跳步操作";
        }
            break;
        case 05:{
            descStr = @"状态上报";
        }
            break;
        case 06:{
            descStr = @"操作异常";
        }
            break;
        case 07:{
            descStr = @"锁具状态异常";
        }
            break;
        default:
            break;
    }
    
    return descStr;
}

//验电结果解析
- (NSString *) JSQYDOpResultDesLowToString:(JsqOperateResult *)result{
    Byte bitLow4 =  (result.operResultDesLow & 0x0F);
    NSString *descStr = @"";
    //开放规约
    switch (bitLow4) {
        case 01:{
           descStr = @"有电";
        }
            break;
        case 02:{
            descStr = @"无电";
        }
            break;
        case 03:{
             descStr = @"锁具错误";
        }
            break;
        default:
            break;
    }
    
    return descStr;
}

// 跳步结果解析
- (NSString *) JSQSkipOpResultDesLowToString:(JsqOperateResult *)result{
    Byte bitLow4 =  (result.operResultDesLow & 0x0F);
    NSString *descStr = @"";
    switch (bitLow4) {
        case 01:{
            descStr = @"跳步成功";
        }
            break;
        case 02:{
            descStr = @"跳步失败";
        }
            break;
        default:
            break;
    }
    
    return descStr;
}

//验电结果解析
- (NSString *) JSQYDAndDJOpResultDesLowToString:(JsqOperateResult *)result{
    Byte bitLow4 =  (result.operResultDesLow & 0x0F);
    NSString *descStr = @"";
    //开放规约
    switch (bitLow4) {
        case 01:{
            descStr = @"有电";
        }
            break;
        case 02:{
            descStr = @"无电";
        }
            break;
        case 03:{
            descStr = @"节点闭合";
        }
            break;
        case 04:{
            descStr = @"节点断开";
        }
            break;
        default:
            break;
    }
    
    return descStr;
}

- (NSString *) JSQOpResultDesLowToString:(JsqOperateResult *)result{
    Byte bitLow4 =  (result.operResultDesLow & 0x0F);
    NSString *descStr = @"";
    //开放规约
    switch (bitLow4) {
        case 01:{
            descStr = @"操作成功";
        }
            break;
        case 02:{
            descStr = @"操作失败";
        }
        default:
            break;
    }
    return descStr;
}


@end
