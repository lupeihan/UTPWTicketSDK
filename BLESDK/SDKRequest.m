//
//  SDKRequest.m
//  jssdk
//
//  Created by lu peihan on 2025/4/12.
//

#import "SDKRequest.h"
#import "UserModel.h"
#import "RequestTool.h"
#import "DefineInterface.h"
#import "KeyOpItem.h"
#import "TicketOpManager.h"
#import "Util.h"
#import "ServerOperateResult.h"

@implementation SDKRequest



- (void)testAAA{
    
    NSLog(@"testAAA");
    
}

// 初始化配网服务地址
- (void)serverAddressInit:(NSString *)serverAddress withToken:(NSString *)token withResponse:(void (^)(id responseObject))response {
    
    UserModel *user = [UserModel sharedInstance];
    
    [user updateServerAddress:serverAddress];
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    //    NSString *url =@"http://192.168.44.162:18682/czp/login/getAccessToken";
    NSString *url = [self completeURLString:rlogin_getAccessToken];
    
    NSDictionary *params = @{
        @"user": @"2"
    };
    
    NSDictionary *headers = @{
        @"Client-Id": @"618388780cf20c73894b83c6",
        @"Referer": @"http://192.168.44.162:18682/",
        @"tenant-id": @"default",
        @"Client-Agent": @"mobile"
    };
    
    [manager POST:url
       parameters:params
          headers:headers
         progress:nil
          success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSLog(@"请求成功：%@", responseObject);
        if([responseObject[rKeySuccess]integerValue] == rRqeuestSuccess)
        {
            NSString *token = responseObject[@"data"];
            [user updateToken:token];
            NSLog(@"初始化服务地址成功");
            NSDictionary *result = @{
                @"Data": @"初始化服务地址成功",
                @"isSuccess": @YES,
                @"msg": @"初始化服务地址成功"
            };
            response(result);
        }else{
            NSDictionary *result = @{
                @"Data": @"初始化服务地址成功,获取token失败",
                @"isSuccess": @NO,
                @"msg": responseObject[@"message"]
            };
            response(result);
            NSLog(@"初始化服务地址失败：%@",responseObject[@"message"]);
        }
    }
          failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSDictionary *result = @{
            @"Data": rServerFail,
            @"isSuccess": @NO,
            @"msg": error.localizedDescription
        };
        response(result);
        NSLog(@"请求失败：%@", error.localizedDescription);
    }];
}


// 在线防误校验
- (void)onlineFWCheck:(NSString *)ticketId withIndex:(NSInteger *)index withResponse:(void (^)(id responseObject))response {
    
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    NSString *url = [self completeURLString:rticket_executeOpItemfw];
    NSLog(@"%@",url);
    NSDictionary *params = @{
        @"ticketId": ticketId,
        @"sequence": [NSNumber numberWithInteger:*index]
    };
    NSLog(@"请求参数：%@",params);
    NSDictionary *headers = @{
        @"Client-Id": @"618388780cf20c73894b83c6",
        @"Referer": @"http://192.168.44.162:18682/",
        @"tenant-id": @"default",
        @"Client-Agent": @"mobile",
        @"x-token": [UserModel sharedInstance].token
    };
    NSLog(@"请求头：%@",headers);
    [manager GET:url
      parameters:params
         headers:headers
        progress:nil
         success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSLog(@"请求成功：%@", responseObject);
        if([responseObject[rKeySuccess]integerValue] == rRqeuestSuccess)
        {
            NSDictionary *data = responseObject[@"data"];
            NSDictionary *keyOpItemNs = data[@"keyOpItem"];
            KeyOpItem *keyOpItem = [[KeyOpItem alloc] init];
            [keyOpItem setValuesForKeysWithDictionary:keyOpItemNs];
            [[TicketOpManager sharedInstance]setKeyOpItem:keyOpItem];
            NSLog(@"在线防误请求成功");
            NSNumber *isPass = data[@"fwInfo"][@"pass"];
            NSString *msg = [isPass boolValue]?@"防误校验通过":@"防误校验不通过";
            NSDictionary *result = @{
                @"Data": @{
                    @"fwResult": data[@"fwInfo"][@"fwResult"],
                    @"opItemType": keyOpItemNs[@"opItemType"],
                    @"pass": data[@"fwInfo"][@"pass"]
                },
                @"isSuccess": @YES,
                @"msg": msg
            };
            response(result);
        }else{
            NSDictionary *result = @{
                @"isSuccess": @NO,
                @"msg": responseObject[@"message"]
            };
            response(result);
            NSLog(@"在线防误请求失败：%@",responseObject[@"message"]);
        }
    }
         failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSDictionary *result = @{
            @"isSuccess": @NO,
            @"msg": error.localizedDescription
        };
        response(result);
        NSLog(@"请求失败：%@", error.localizedDescription);
    }];
    
}

// 组装操作结果
- (void)resolveOperRecord:(NSString *)user userId:(NSString *)userId ticketId:(NSString *)ticketId sequence:(NSInteger *)sequence state:(NSString *)state dxImei:(NSString *)dxImei response:(void (^)(id responseObject))response
{
    TicketOpManager *mTicketOpManager = [TicketOpManager sharedInstance];
    if (![TicketOpManager sharedInstance].mKeyOpItem
        || ![mTicketOpManager.mKeyOpItem.ticketId isEqualToString:ticketId]
        || mTicketOpManager.mKeyOpItem.sequence != *sequence) {
        NSDictionary *result = @{
            @"Data": @"未进行防误校验",
            @"isSuccess": @NO,
            @"msg": @"未进行防误校验"
        };
        response(result);
        return;
    }
    NSDictionary *params;
    if ([state isEqualToString:@"Executing"]) {
        if(mTicketOpManager.mKeyOpItem.operType == 1 && !mTicketOpManager.serverOperateResult){
            NSDictionary *result = @{
                @"Data": @"未执行锁具操作",
                @"isSuccess": @NO,
                @"msg": @"未执行锁具操作"
            };
            response(result);
            return;
        }else if(mTicketOpManager.mKeyOpItem.operType == 0){//提示项
            NSNumber *rfidProperty = [NSNumber numberWithInt:-1];
            NSNumber *opResult = [NSNumber numberWithInt:32];
            params = @{
                @"ticketId": mTicketOpManager.mKeyOpItem.ticketId,
                @"ticketState": state,
                @"itemResults": @[
                    @{
                        @"opResult":opResult,
                        @"opTime":[[Util share]currentDateAndTimeStr],
                        @"opType":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.operType],
                        @"operator":user,
                        @"operatorId":userId,
                        @"rfidProperty":rfidProperty,
                        @"sequnce":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.sequence]
                    }]
            };
            [self uploadOperRecord:params response:^(id responseObject) {
                response(responseObject);
            }];
        }else if ([TicketOpManager sharedInstance].mKeyOpItem && [TicketOpManager sharedInstance].serverOperateResult) {
            if ([mTicketOpManager.mKeyOpItem.opItemType isEqualToString:@"DynGroundLine"]&&mTicketOpManager.dxImei) {
                //imei是南网物联网平台的唯一识别，通过imei获取地线柜id和地线编号填入操作记录回传给后台
                AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
                NSString *url = [self completeURLString:rticket_getDxByImei];
                NSLog(@"%@",url);
                NSDictionary *params = @{
                    @"imei": mTicketOpManager.dxImei
                };
                NSLog(@"请求参数：%@",params);
                NSDictionary *headers = @{
                    @"Client-Id": @"618388780cf20c73894b83c6",
                    @"Referer": @"http://192.168.44.162:18682/",
                    @"tenant-id": @"default",
                    @"Client-Agent": @"mobile",
                    @"x-token": [UserModel sharedInstance].token
                };
                NSLog(@"请求头：%@",headers);
                [manager GET:url
                  parameters:params
                     headers:headers
                    progress:nil
                     success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
                    NSLog(@"请求成功：%@", responseObject);
                    if([responseObject[rKeySuccess]integerValue] == rRqeuestSuccess)
                    {
                        NSDictionary *params = @{
                            @"ticketId": mTicketOpManager.mKeyOpItem.ticketId,
                            @"ticketState": state,
                            @"itemResults": @[@{
                                @"dxImei": mTicketOpManager.dxImei	,
                                @"dxNo": responseObject[@"data"][@"num"],
                                @"cabinetId": responseObject[@"data"][@"cabinetId"],
                                @"opResult":[NSNumber numberWithInteger:mTicketOpManager.serverOperateResult.operResult],
                                @"opTime":mTicketOpManager.serverOperateResult.OperateTime,
                                @"opType":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.operType],
                                @"operator":user,
                                @"operatorId":userId,
                                @"rfidProperty":[NSNumber numberWithInteger:mTicketOpManager.rfidProperty],
                                @"sequnce":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.sequence]
                            }]
                        };
                        [self uploadOperRecord:params response:^(id responseObject) {
                            response(responseObject);
                        }];
                    }else{
                        NSDictionary *result = @{
                            @"isSuccess": @NO,
                            @"msg": responseObject[@"message"]
                        };
                        response(result);
                        NSLog(@"获取地线信息失败：%@",responseObject[@"message"]);
                    }
                }
                     failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
                    NSDictionary *result = @{
                        @"isSuccess": @NO,
                        @"msg": error.localizedDescription
                    };
                    response(result);
                    NSLog(@"请求失败：%@", error.localizedDescription);
                }];
            }else{
                params = @{
                    @"ticketId": mTicketOpManager.mKeyOpItem.ticketId,
                    @"ticketState": state,
                    @"itemResults": @[@{
                        @"dxImei": dxImei,
                        @"opResult":[NSNumber numberWithInteger:mTicketOpManager.serverOperateResult.operResult],
                        @"opTime":mTicketOpManager.serverOperateResult.OperateTime,
                        @"opType":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.operType],
                        @"operator":user,
                        @"operatorId":userId,
                        @"rfidProperty":[NSNumber numberWithInteger:mTicketOpManager.rfidProperty],
                        @"sequnce":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.sequence]
                    }]
                };
                [self uploadOperRecord:params response:^(id responseObject) {
                    response(responseObject);
                }];
            }
        }
    }else if([state isEqualToString:@"Skip"]){
        NSNumber *rfidProperty = [NSNumber numberWithInt:-1];
        NSNumber *opResult = [NSNumber numberWithInt:65];
        params = @{
            @"ticketId": mTicketOpManager.mKeyOpItem.ticketId,
            @"ticketState": @"Executing",
            @"itemResults": @[@{
                @"opResult":opResult,
                @"opTime":[[Util share] currentDateAndTimeStr],
                @"opType":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.operType],
                @"operator":user,
                @"operatorId":userId,
                @"rfidProperty":rfidProperty,
                @"sequnce":[NSNumber numberWithInteger:mTicketOpManager.mKeyOpItem.sequence]
            }]
        };
        [self uploadOperRecord:params response:^(id responseObject) {
            response(responseObject);
        }];
    }else if([state isEqualToString:@"Finish"]||[state isEqualToString:@"Abort"]){
        NSDictionary *result = @{
            @"Data": state,
            @"isSuccess": @NO,
            @"msg": @"暂无操作"
        };
        response(result);
        return;
    }else{
        NSDictionary *result = @{
            @"Data": state,
            @"isSuccess": @NO,
            @"msg": @"暂无操作"
        };
        response(result);
        return;
    }
}

// 上传操作结果
-(void)uploadOperRecord:(NSDictionary *)params response:(void (^)(id responseObject))response{
    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
    manager.requestSerializer = [AFJSONRequestSerializer serializer];
    [manager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    
    NSString *url = [self completeURLString:rticket_uploadExecuteResult];
    NSLog(@"%@",url);
    NSLog(@"请求参数：%@",params);
    NSDictionary *headers = @{
        @"Client-Id": @"618388780cf20c73894b83c6",
        @"Referer": @"http://192.168.44.162:18682/",
        @"tenant-id": @"default",
        @"Client-Agent": @"mobile",
        @"x-token": [UserModel sharedInstance].token
    };
    NSLog(@"请求头：%@",headers);
    [manager POST:url
       parameters:params
          headers:headers
         progress:nil
          success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSDictionary *result = @{
            @"Data": @"上传成功",
            @"isSuccess": responseObject[@"success"],
            @"msg":[responseObject[@"success"] boolValue]?@"上传成功":responseObject[@"message"]
        };
        response(result);
    }
          failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSDictionary *result = @{
            @"Data": @"请求失败",
            @"isSuccess": @NO,
            @"msg": error.localizedDescription
        };
        response(result);
    }];
}

// 解析地线数据
- (void)resolveDXData:(NSDictionary *)data response:(void (^)(id responseObject))response{
    NSLog(@"解析地线数据");
    KeyOpItem *mKeyOpItem = TicketOpManager.sharedInstance.mKeyOpItem;
    NSDictionary *resultDict;
    @try{
        if (mKeyOpItem && [mKeyOpItem.opItemType isEqualToString:@"DynGroundLine"]) {
            NSDictionary *deviceData = data[@"devices"][@"services"][0][@"data"];
            NSNumber *stateA = deviceData[@"stateA"];
            NSNumber *stateB = deviceData[@"stateB"];
            NSNumber *stateC = deviceData[@"stateC"];
            NSNumber *stateD = deviceData[@"stateD"];
            NSNumber *result = @(0);
            NSString *resultStr =  @"地线未操作完成";
            BOOL isTaskFinish = NO;
            [TicketOpManager sharedInstance].dxImei = deviceData[@"devId"];
            ServerOperateResult *serverOperateResult;
            if ([stateA intValue] == 1 && [stateB intValue] == 1 && [stateC intValue] == 1 && [stateD intValue] == 1) {
                isTaskFinish = (mKeyOpItem.toState == 1);
                result = @(1);
                resultStr = @"地线已全部挂接";
            }else if ([stateA intValue] == 2 && [stateB intValue] == 2 && [stateC intValue] == 2 && [stateD intValue] == 2){
                isTaskFinish = (mKeyOpItem.toState == 0);
                resultStr = @"地线已全部拆除";
                result = @(2);
            }
            if (isTaskFinish) {
                serverOperateResult = [[ServerOperateResult alloc] init];
                serverOperateResult.operResult = 999;
                serverOperateResult.OperateTime = [Util share].currentDateAndTimeStr;
                [TicketOpManager sharedInstance].rfidProperty = -1;
                [TicketOpManager sharedInstance].serverOperateResult = serverOperateResult;
            }
            resultDict = @{
                @"Data": @{
                    @"groundD": deviceData[@"stateD"],
                    @"hookA": deviceData[@"stateA"],
                    @"hookB": deviceData[@"stateB"],
                    @"hookC": deviceData[@"stateC"],
                    @"isTaskFinish": @(isTaskFinish),
                    @"result": result,
                    @"resultStr":resultStr
                },
                @"msg": resultStr,
                @"isSuccess": @YES
            };
        }else{
            resultDict = @{
                @"Data": @{
                    @"groundD": @0,
                    @"hookA": @0,
                    @"hookB": @0,
                    @"hookC": @0,
                    @"isTaskFinish": @NO,
                    @"result": @0,
                    @"resultStr": @"未防误校验或当前操作项非智能地线操作项"
                },
                @"msg": @"未防误校验或当前操作项非智能地线操作项",
                @"isSuccess": @NO
            };
        }
    }
    @catch(NSException *exception){
        resultDict = @{
            @"Data": @{
                @"groundD": @0,
                @"hookA": @0,
                @"hookB": @0,
                @"hookC": @0,
                @"isTaskFinish": @NO,
                @"result": @0,
                @"resultStr": exception.reason
            },
            @"msg": exception.reason,
            @"isSuccess": @NO
        };
    }
    @finally{
        response(resultDict);
    }
}


#pragma mark - 字符串拼接
/** 拼接URL,IP、端口*/
- (NSString *)completeURLString:(NSString *)url
{
    NSString *ServerAddress = [UserModel sharedInstance].serverAddress;
    
    if(!ServerAddress || ServerAddress.length < 1)
    {
        ServerAddress = rDefaultServer;
    }
    
    NSString *URLString = [NSString stringWithFormat:@"%@%@", ServerAddress,url];
    
    URLString = [URLString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet characterSetWithCharactersInString:@"`#%^{}\"[]|\\<> "].invertedSet];
    
    return URLString;
}


@end
