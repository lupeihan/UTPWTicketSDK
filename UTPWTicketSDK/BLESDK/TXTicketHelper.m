/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   TXTicketHelper.m
 生成日期：2021/8/25.
 作者：     卢沛翰
 文件说明： 图形操作帮助类:存储、请求、计算等
 修改人：
 修改日期：
 ****************************************************************************************/

#import "TXTicketHelper.h"
#import "util.h"
#import "RequestTool.h"
#include <CommonCrypto/CommonDigest.h>
#import "DefineInterface.h"

// 获取SVG文件 (GET)
#define rgraphics_getSvg  [CZP_PREFIX stringByAppendingString: @"/graphics/getSvg"]
// 获取指定图形文件中的操作票设备（GET）
#define rticket_queryTicketDevices          [CZP_PREFIX stringByAppendingString: @"/ticket/queryTicketDevices"]
// 根据设备ID获取设备、挂牌数据、端子带电状态(第一次加载图形、刷新图形的实时数据)
#define rgraphics_getRealTimeDataAndDevicePort  [CZP_PREFIX stringByAppendingString: @"/graphics/getRealTimeDataAndDevicePort"]



@interface TXTicketHelper()

/** 非实时 遥信数据（开票、置位  摘牌需要用来获取设备的状态）*/
//@property (nonatomic,strong) NSArray *arrNotRealTimeData_yxInfos;

@end

@implementation TXTicketHelper


+ (TXTicketHelper *)share
{
    static TXTicketHelper *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[TXTicketHelper alloc] init];
        [_shareInstance initData];
    });
    
    return _shareInstance;
}

/** （还原）初始化数据*/
- (void)initData
{
//    self.obj_TicketPreviewVC = nil;
    self.obj_TicketCreateVC = nil;
    self.obj_ResetTicketVC = nil;
    
//    self.RunMode = @"";
//    self.RunType = @"";
}

/** 挂牌按钮清单*/
- (NSArray *)GPListData
{
    NSMutableArray *arr = [[NSMutableArray alloc] init];
    
//    [arr addObject:@{@"title":@"挂地线", @"Image":@"Icon_GP_GDX", @"Type":@"GDX",@"IsSelect":@"0"}];

    [arr addObject:@{ @"icon":@"Icon_GP_GZP",@"IsSelect":@"0", @"index":@"2",
                      @"title":@"挂工作牌",  @"name":@"工作牌",@"type":@"Working",
                     @"href":@"OtherClass:gongzuopai",@"mainType":@"3001",
                     @"subType":@"8702",@"width":@"18",@"height":@"17.5"
                      }];
     
   
    [arr addObject:@{@"icon":@"Icon_GP_GJDP" ,@"IsSelect":@"0",@"index":@"3",
                     @"title":@"挂接地牌", @"name":@"接地牌",@"type":@"Ground",
                     @"href":@"OtherClass:jdp",@"mainType":@"3001",
                     @"subType":@"8707",@"width":@"18",@"height":@"17.5"
                   }];
     
    [arr addObject:@{ @"icon":@"Icon_GP_GJXP",@"IsSelect":@"0", @"index":@"4",
                      @"title":@"挂检修牌",@"name":@"检修牌",@"type":@"Overhaul",
                      @"href":@"OtherClass:jxp",@"mainType":@"3001",
                      @"subType":@"8703",@"width":@"18",@"height":@"17.5"
                   }];


    [arr addObject:@{@"icon":@"Icon_GP_GGZP",@"IsSelect":@"0", @"index":@"5",
                     @"title":@"挂故障牌",@"name":@"故障牌",@"type":@"Fault",
                     @"href":@"OtherClass:guzhangpai",@"mainType":@"3001",
                     @"subType":@"8705",@"width":@"18",@"height":@"17.5"
                   }];
    
    
    [arr addObject:@{ @"icon":@"Icon_GP_GDDZYP",@"IsSelect":@"0", @"index":@"6",
                     @"title":@"挂带电作业牌", @"name":@"带电作业牌",@"type":@"LiveWorking",
                     @"href":@"OtherClass:ddbs",@"mainType":@"3001",
                     @"subType":@"8708",@"width":@"8",@"height":@"12"
                   }];
    
    
    [arr addObject:@{@"icon":@"Icon_GP_GBDP",@"IsSelect":@"0",@"index":@"7",
                     @"title":@"挂保电牌",@"name":@"保电牌",@"type":@"KeepLoad",
                     @"href":@"OtherClass:bdp",@"mainType":@"3001",
                     @"subType":@"8704",@"width":@"18",@"height":@"17.5"
                     }];
    
    
    [arr addObject:@{ @"icon":@"Icon_GP_GJSP", @"index":@"8",@"IsSelect":@"0",
                     @"title":@"挂警示牌",@"name":@"警示牌",@"type":@"NoteInfo",
                     @"href":@"OtherClass:jsp",@"mainType":@"3001",
                     @"subType":@"8706",@"width":@"18",@"height":@"17.5"
                   }];
    
    
    return  arr.copy;
}

#pragma mark - 数据查找
/** 查找挂牌数据
 *  type: 挂牌类型
 */
- (NSDictionary *)findGuaPaiData:(NSString *)type
{
    if([type isEqualToString:@"GroundLine"])
    {
        return @{@"index":@"1", @"name":@"地线",@"type":@"GroundLine",
                 @"href":@"EnergyConsumer:dtdx",@"mainType":@"3001",
                 @"subType":@"8701",@"width":@"8",@"height":@"8",
                 @"icon":@"Icon_GP_GDX.png"};
    }else if([type isEqualToString:@"Working"])
    {
        return @{@"index":@"2", @"name":@"工作牌",@"type":@"Working",
                 @"href":@"OtherClass:gongzuopai",@"mainType":@"3001",
                 @"subType":@"8702",@"width":@"18",@"height":@"17.5",
                 @"icon":@"Icon_GP_GZP.png"};
    }else if([type isEqualToString:@"Ground"])
    {
        return @{@"index":@"3", @"name":@"接地牌",@"type":@"Ground",
                 @"href":@"OtherClass:jdp",@"mainType":@"3001",
                 @"subType":@"8707",@"width":@"18",@"height":@"17.5",
                 @"icon":@"Icon_GP_GJDP.png"};
    }else if([type isEqualToString:@"Overhaul"])
    {
        return @{@"index":@"4", @"name":@"检修牌",@"type":@"Overhaul",
                 @"href":@"OtherClass:jxp",@"mainType":@"3001",
                 @"subType":@"8703",@"width":@"18",@"height":@"17.5",
                 @"icon":@"Icon_GP_GJXP.png"};
    }else if([type isEqualToString:@"Fault"])
    {
        return @{@"index":@"5", @"name":@"故障牌",@"type":@"Fault",
                 @"href":@"OtherClass:guzhangpai",@"mainType":@"3001",
                 @"subType":@"8705",@"width":@"18",@"height":@"17.5",
                 @"icon":@"Icon_GP_GGZP.png"};
    }else if([type isEqualToString:@"LiveWorking"])
    {
        return @{@"index":@"6", @"name":@"带电作业牌",@"type":@"LiveWorking",
                 @"href":@"OtherClass:ddbs",@"mainType":@"3001",
                 @"subType":@"8708",@"width":@"8",@"height":@"12",
                 @"icon":@"Icon_GP_GDDZYP.png"};
    }else if([type isEqualToString:@"KeepLoad"])
    {
        return @{@"index":@"7", @"name":@"保电牌",@"type":@"KeepLoad",
                 @"href":@"OtherClass:bdp",@"mainType":@"3001",
                 @"subType":@"8704",@"width":@"18",@"height":@"17.5",
                 @"icon":@"Icon_GP_GBDP.png"};
    }else if([type isEqualToString:@"NoteInfo"])
    {
        return @{@"index":@"8", @"name":@"警示牌",@"type":@"NoteInfo",
                 @"href":@"OtherClass:jsp",@"mainType":@"3001",
                 @"subType":@"8706",@"width":@"18",@"height":@"17.5",
                 @"icon":@"Icon_GP_GJSP.png"};
    }
                                                                                  
    return nil;
}


/** 查找设备/端子 RGB
 * status： 状态值（0=无电，1=带电，2=接地，3=带电接地）
 * deviceID: 设备ID
 * arrDevicelevel： 设备ID电压等级列表
 */
- (NSString *)find_Port_RGB:(NSInteger)status deviceID:(NSString *)deviceID
{
    if(status == 0)
    {
        //  无电：#FEFEFE            // 白色 （固定颜色，RGB：254,254,254）
        return @"254,254,254,255";
    }else if(status == 2)
    {
        //  接地： #818181         // 灰色  （固定颜色，RGB：129,129,129）
        return @"129,129,129,255";
    }else if(status == 3)
    {
        // 带电接地：#00FFFF    // 青色    （固定颜色，RGB：0,255,255）
        return @"0,255,255,255";
    }else  if(status == 1)
    {
       // 带电：#F04155          // 红色（不固定颜色，RGB：40,65,85 - - 根据电压等级查找，如：电压等级：VoltLevel="10kV" ）
        // 带电状态，需要查电压表
        NSString *voltlevel = self.dicDeviceIDAndLevel[deviceID];
//        MDVoltages *md = [MDVoltages findFirstByCriteria:[NSString stringWithFormat:@"where name = '%@'",voltlevel]];
//        if(!md)
//        {
//            return @"255,255,255,255";
//        }else
//        {
//            return md.color;
//            
//            
//        }
        
        return @"255,255,255,255";
    }else
    {
        // 状态找不到，返回白色
        return @"255,255,255,255";
    }
}

/** 查找SVG内容文本*/
- (NSString *)findSVGContent:(NSString *)temp_svgFileName
{
    NSFileManager* fm = [NSFileManager defaultManager];
    NSData* data = [[NSData alloc] init];
    NSString *svgRealPath = [[Util share] getSVGRealFilePath:temp_svgFileName];
    data = [fm contentsAtPath:svgRealPath];
    NSString *strSVG = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];

    return strSVG;
}


/** 查找挂牌 SVG内容文本*/
- (NSString *)findGuapaiSVGContent
{
    NSFileManager* fm = [NSFileManager defaultManager];
    NSBundle *bundle = [NSBundle mainBundle];
    NSString *guapaiPath = [bundle pathForResource:@"guapaituyuan" ofType:@"svg"];
    NSData* data = [fm contentsAtPath:guapaiPath];
    NSString *strSVG = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];

    return strSVG;
}


#pragma mark - SVG数据请求
/** 获取所选svg文件名  （本地无文件缓存，则请求获取；本地有文件缓存，则比较MD5，不一致情况下请求获取）*/
- (void)findSVGFileName:(NSDictionary *)data success:(void (^)(NSString *svgFileName))success failure:(void (^)(void))failure
{
    if(!data || data.count < 1)
    {
        if(failure)
        {
            failure();
        }
        return;
    }
    // 判断本地是否已有，有则返回，无则请求
    BOOL isLastSVGFile = [[Util share] isLocalHasLastSVGFile:data[@"name"]];

    if(isLastSVGFile)
    {
        // 本地有保存
        if(success)
        {
            success(data[@"name"]);
        }
    }else
    {
        [self requestSaveSVGFile:data success:^{

            if(success)
            {
                success(data[@"name"]);
            }

        } failure:failure];
    }
}



/** 请求并保存SVG文件*/
- (void)requestSaveSVGFile:(NSDictionary *)data success:(void (^)(void))success failure:(void (^)(void))failure{
    
    
    [RequestTool GET:rgraphics_getSvg parameters:@{@"fileid":data[@"fileId"]} success:^(id responseObject) {
        
        NSString *SvgContent = responseObject[@"data"];
        NSLog(@"requestSaveSVGFile: %@",SvgContent);
        SvgContent = [SvgContent stringByReplacingOccurrencesOfString:@"\\r" withString:@" "];
        SvgContent = [SvgContent stringByReplacingOccurrencesOfString:@"\\n" withString:@" "];
        // 保存svg文件
        [[Util share] saveSVGFile:SvgContent fileName:data[@"name"]];

        if(success)
        {
            success();
        }
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}


#pragma mark - 预览数据请求
/** 获取锁定设备
 * graphId 图形文件ID
 */
- (void)getLockDevice:(NSString *)graphId success:(void (^)(NSArray *arrLockDevice))success failure:(void (^)(void))failure
{
    if(!graphId)
    {
        return;
    }
        
    [RequestTool GET:rticket_queryTicketDevices parameters:@{@"graphId":graphId} success:^(id responseObject) {
        
        NSArray *data = responseObject[@"data"];
        
        NSMutableArray *arrLockDeviceID = [[NSMutableArray alloc] init];
        for(NSInteger i=0; i<data.count ; i++)
        {
            [arrLockDeviceID addObject:data[i][@"id"]];
        }
            
        if(success)
        {
            success(arrLockDeviceID);
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}


/** 获取预览数据（getRealTimeData +  executeDevicePortStatus ）
 * 成功回调：
 *  RealTimeData_yxInfos            遥信列表
 *  RealTimeData_denoterTags   挂牌列表
 *  DevicePortStatus                    设备端子信息  （ status状态，0=无电，1=带电，2=接地，3=带电接地; deviceId 设备ID; terminal 端子）
 */
- (void)getPreviewData:(NSArray *)arrayDeviceID success:(void (^)(NSArray *RealTimeData_yxInfos, NSArray *RealTimeData_denoterTags, NSArray *DevicePortStatus))success failure:(void (^)(void))failure
{
    [RequestTool POST:rgraphics_getRealTimeDataAndDevicePort parameters:@{@"deviceIds":arrayDeviceID} success:^(id responseObject) {
        
        NSDictionary *data = responseObject[@"data"];
        NSArray *arrRealTimeData_yxInfos = data[@"yxInfos"];          // 遥信列表
        NSArray *arrRealTimeData_denoterTags = data[@"denoterTags"];  // 挂牌列表
        NSArray *arrDevicePortStatus = data[@"devicePorts"]; // 设备端子信息  状态，0=无电，1=带电，2=接地，3=带电接地
        
        if(success)
        {
            success(arrRealTimeData_yxInfos,arrRealTimeData_denoterTags, arrDevicePortStatus);
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        
        if(failure)
        {
            failure();
        }
    }];
}

/** （预览）根据设备ID获取设备、挂牌数据*/
- (void)getRealTimeData:(NSArray *)arrayDeviceID success:(void (^)( NSDictionary *data))success failure:(void (^)(void))failure
{
    NSDictionary *parameters = @{@"deviceIds":arrayDeviceID};
    
    [RequestTool POST:rgraphics_getRealTimeData parameters:parameters success:^(id responseObject) {
        
        NSDictionary *data = responseObject[@"data"];
        
        NSLog(@"getRealTimeData :------------------%@-------------------",data);
        
        if(success)
        {
            success(data);
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}

/** （预览）查询端子带电状态*/
- (void)executeDevicePortStatus:(NSArray *)arrayDeviceID success:(void (^)(NSArray *dataDevicePortStatus))success failure:(void (^)(void))failure
{
    NSDictionary *parameters = @{@"deviceIds":arrayDeviceID};
    
    [RequestTool POST:rtopo_executeDevicePortStatus parameters:parameters success:^(id responseObject) {
        
        NSArray *data = responseObject[@"data"];
        if(success)
        {
            success(data);
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}

#pragma mark - 开票、置位数据请求
/** 获取非实时数据（getOperatorData  +  executeDevicePortStatusNotReal ）
 * 成功回调：
 *  NotRealTimeData_yxInfos            非实时遥信列表
 *  NotRealTimeData_denoterTags   非实时挂牌列表
 *  NotRealDevicePortStatus             非实时设备端子信息  （ status状态，0=无电，1=带电，2=接地，3=带电接地; deviceId 设备ID; terminal 端子）
 */
- (void)getNotRealData:(NSArray *)arrayDeviceID success:(void (^)(NSArray *NotRealTimeData_yxInfos, NSArray *NotRealTimeData_denoterTags, NSArray *NotRealDevicePortStatus))success failure:(void (^)(void))failure
{
    __block NSArray *arrNotRealTimeData_yxInfos; // 获取设备、挂牌数据
    __block NSArray *arrNotRealTimeData_denoterTags; // 获取设备、挂牌数据
    __block NSArray *arrNotRealDevicePortStatus;  // 端子带电状态

//    @WeakObj(self);
    
    __weak typeof(self) Weakself = self;
    
    [self getOperatorData:arrayDeviceID success:^(NSDictionary *data) {

        arrNotRealTimeData_yxInfos = data[@"yxInfos"];          // 遥信列表
    
        arrNotRealTimeData_denoterTags = data[@"denoterTags"];  // 挂牌列表
       
        [Weakself executeDevicePortStatusNotReal:arrayDeviceID success:^(NSArray *dataDevicePortStatus) {

            arrNotRealDevicePortStatus = dataDevicePortStatus;  // 设备端子信息  状态，0=无电，1=带电，2=接地，3=带电接地

            if(success)
            {
                success(arrNotRealTimeData_yxInfos, arrNotRealTimeData_denoterTags , arrNotRealDevicePortStatus);
            }

        } failure:^{
            if(failure)
            {
                failure();
            }
        }];

    } failure:^{
        if(failure)
        {
            failure();
        }
    }];
}

/** （非实时）根据设备ID获取设备、挂牌数据(倒闸票、状态设置操作时的数据)*/
- (void)getOperatorData:(NSArray *)arrayDeviceID success:(void (^)( NSDictionary *data))success failure:(void (^)(void))failure
{
    NSDictionary *parameters = @{@"deviceIds":arrayDeviceID};
    
    [RequestTool POST:rgraphics_getOperatorData parameters:parameters success:^(id responseObject) {
        
        NSDictionary *data = responseObject[@"data"];
        
        if(success)
        {
            success(data);
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}

/** （非实时）查询端子带电状态(非实时状态，倒闸票、状态设置操作时的数据)*/
- (void)executeDevicePortStatusNotReal:(NSArray *)arrayDeviceID success:(void (^)(NSArray *dataDevicePortStatus))success failure:(void (^)(void))failure
{
    NSDictionary *parameters = @{@"deviceIds":arrayDeviceID};
    
    [RequestTool POST:rtopo_executeDevicePortStatusNotReal parameters:parameters success:^(id responseObject) {
        
        NSArray *data = responseObject[@"data"];
        if(success)
        {
            success(data);
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}


#pragma mark - 拓扑防误判断请求
/** 执行配网倒闸防误判断*/
- (void)topoExecutePwdzfw:(NSDictionary *)data FWsuccess:(void (^)(void))FWsuccess FWFail:(void (^)( NSArray  *fwResult))FWFail  wrong:(void (^)(NSDictionary *wrong))wrong failure:(void (^)(void))failure
{
    NSDictionary *parameters = @{@"deviceId":data[@"deviceId"],
                                 @"from":data[@"fromState"],
                                 @"to":data[@"toState"] };
    
    [RequestTool GET:rtopo_executePwdzfw parameters:parameters success:^(id responseObject) {

        NSDictionary *dic = responseObject[@"data"];

        BOOL pass = [dic[@"pass"] boolValue];

        if(pass)
        {
            if(FWsuccess)
            {
                FWsuccess();
            }
        }else
        {
            NSArray *fwResult = dic[@"fwResult"];
            if(!fwResult)
            {
                fwResult = @[];
            }
            
            if(FWFail)
            {
                FWFail(fwResult);
            }
        }
    } wrong:^(NSDictionary *dicWrong) {

        if(wrong)
        {
            wrong(dicWrong);
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}

/** 执行配网挂牌/摘牌防误判断
 * isGuaPai: YES 挂牌   NO摘牌
 */
- (void)topoGPfw:(NSDictionary *)data isGuaPai:(BOOL)isGuaPai FWsuccess:(void (^)(void))FWsuccess FWFail:(void (^)(NSArray *fwResult))FWFail  wrong:(void (^)(NSDictionary *wrong))wrong failure:(void (^)(void))failure
{
    NSString *url = rtopo_executePwgpfw; // 挂牌
    if(!isGuaPai)
    {
        url = rtopo_executePwzpfw; // 摘牌
    }
        
    [RequestTool GET:url parameters:data success:^(id responseObject) {
        
        NSDictionary *dic = responseObject[@"data"];

        BOOL pass = [dic[@"pass"] boolValue];
        
        if(pass)
        {
            if(FWsuccess)
            {
                FWsuccess();
            }
        }else
        {
            NSArray *fwResult = dic[@"fwResult"];
            if(!fwResult)
            {
                fwResult = @[];
            }
            
            if(FWFail)
            {
                FWFail(fwResult);
            }
        }
    } wrong:^(NSDictionary *dicWrong) {
        
        if(wrong)
        {
            wrong(dicWrong);
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}


/** 更新遥信数据*/
- (void)updateYX:(NSDictionary *)dic success:(void (^)(void))success failure:(void (^)(void))failure
{
    NSDictionary *ticketDevices = @{@"id":dic[@"deviceId"],
                                    @"toState":dic[@"toState"]};
    
    [RequestTool POST:roperator_updateYx parameters:@{@"ticketDevices":@[ticketDevices]} success:^(id responseObject)
     {
        if(success)
        {
            success();
        }
    } wrong:^(NSDictionary *dicWrong) {
            
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}



#pragma mark - 操作
/** 初始化云图操作数据(开倒闸票、状态设置需要调用)
 * 参数：isSet 是否状态设置
 */
- (void)getOperatorInitIsStateSet:(BOOL)isStateSet success:(void (^)(void))success failure:(void (^)( NSString *msg ))failure
{
    [RequestTool GET:roperator_init parameters:@{@"isStateSet":[NSNumber numberWithBool:isStateSet]} success:^(id responseObject) {
        
        if(success)
        {
            success();
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            NSString *msg =  dicWrong[@"message"];
            if(!msg || msg.length < 1)
            {
                msg = rServerFail;
            }
            failure(msg);
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure(rServerFail);
        }
    }];
}


/** 关闭云图操作数据(结束倒闸票、状态设置需要调用)
 * isSetStatus ： 是否状态设置
 */
- (void)getOperatorClose:(BOOL)isSetStatus success:(void (^)(void))success failure:(void (^)(void))failure
{
    NSString *msg = @"当前票未保存，确定要放弃开票吗？";
    if(isSetStatus)
    {
        msg = @"状态设置未保存，确定要放弃吗？";
    }
//    [UTMessageShow showWithTitle:@"提示" message:msg OKBlock:^{
//        
//        [self requestClose:success failure:failure];
//    } CancelBlock:^{
//        
//    }];
}


- (void)requestClose:(void (^)(void))success failure:(void (^)(void))failure
{
    [RequestTool GET:roperator_close parameters:nil success:^(id responseObject) {
        
        if(success)
        {
            success();
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}

/** 新增挂牌*/
- (void)addTag:(NSArray *)arrTag success:(void (^)( NSArray *arrAddTagSuccess))success failure:(void (^)(void))failure
{
    [RequestTool POST:roperator_addTag parameters: @{@"denoterTagParams":arrTag} success:^(id responseObject) {
        
        if(success)
        {
            NSArray *data = responseObject[@"data"];
            success(data);
        }
    } wrong:^(NSDictionary *dicWrong) {
        if(failure)
        {
            failure();
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}

/** 删除挂牌信息*/
- (void)deleteTag:(NSString *)TagID success:(void (^)(void))success wrong:(void (^)(NSString *strMsg))wrong failure:(void (^)(void))failure
{
    [RequestTool GET:roperator_deleteTag parameters:@{@"id":TagID} success:^(id responseObject) {
        
        if(success)
        {
            success();
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        NSString *message = dicWrong[@"message"];
        if(!message || message.length < 1)
        {
            message = @"摘牌请求失败";
        }
        
        if(wrong)
        {
            wrong(message);
        }
        
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
    
  
}




#pragma mark - 术语
/** 请求操作术语*/
- (void)requestRunTimeTerm:(NSDictionary *)parameters success:(void (^)(NSArray *arrRunTimeTerm))success wrong:(void (^)(NSDictionary *wrong))wrong failure:(void (^)(void))failure
{
    [RequestTool GET:rterm_getRunTimeTerm parameters:parameters success:^(id responseObject) {
        
        NSArray *arrRunTimeTerm = responseObject[@"data"];
        if([arrRunTimeTerm isKindOfClass:[NSNull class]])
        {
            if(wrong)
            {
                wrong(@{@"message":@"数据异常"});
            }
            return;
        }
            
        if(success)
        {
            success(arrRunTimeTerm);
        }
            
    } wrong:^(NSDictionary *dicWrong) {
        if(wrong)
        {
            wrong(@{@"message":@"数据异常"});
        }
    } failure:^(NSError *error) {
        if(failure)
        {
            failure();
        }
    }];
}


#pragma mark - 开票/状态设置保存
/** 开票/状态设置保存
 * isStateSet ：  YES状态设置  NO图形开票
 * ticketName： 票名（状态设置也当做票处理）
 */
- (void)saveTicket:(BOOL)isStateSet ticketName:(NSString *)ticketName success:(void (^)(NSDictionary *dicSuccess))success wrong:(void (^)(NSString *strMsg))wrong failure:(void (^)(void))failure
{
//    @WeakObj(self);

    __weak typeof(self) Weakself = self;

    NSMutableDictionary *parameters = [[NSMutableDictionary alloc] init];
    [parameters setValue:ticketName forKey:@"name"];
//    [parameters setValue:USER_INFOR.deptId forKey:@"deptId"];
    if(isStateSet)
    {
        [parameters setValue:@"1" forKey:@"typeId"];  // 状态设置传1
    }else
    {
        [parameters setValue:@"2" forKey:@"typeId"];  // 操作票传2
    }
    
    [parameters setValue:[self makeKeyOperItem:isStateSet] forKey:@"items"];
    
    [RequestTool POST:rticket_save parameters:parameters success:^(id responseObject) {
        
        if(isStateSet)
        {
            [Weakself updateDeviceStateById:responseObject[@"data"]];
        }
        if(success)
        {
            success(responseObject);
        }
        
    } wrong:^(NSDictionary *dicWrong) {
        
        NSString *message = dicWrong[@"message"];
        if(!message || message.length < 1)
        {
            if(isStateSet)
            {
                message = @"状态设置保存失败";
            }else
            {
                message = @"开票保存失败";
            }
        }
        
        if(wrong)
        {
            wrong(message);
        }
        
    } failure:^(NSError *error) {
       
        if(failure)
        {
            failure();
        }
    }];
}

/** 状态设置之后调 - 通过票ID更新实时数据(保存状态设置需要调用)*/
- (void)updateDeviceStateById:(NSString *)idStr
{
    [RequestTool GET:roperator_updateDeviceStateById parameters:@{@"id":idStr} success:^(id responseObject) {

    } wrong:^(NSDictionary *dicWrong) {

    } failure:^(NSError *error) {

    }];
}


#pragma mark - 开票数据组织
/** 找到提示项目
 * isBefore： 是：前置Before    否：后置After
 * dicItemBase：项内容 （提示项的数据组装，需要依赖项内容的部分字段）
 */
- (NSArray *)findTips:(NSArray *)termTips isBefore:(BOOL)isBefore dicItemBase:(NSDictionary *)dicItemBase
{
    NSString *location = @"After";
    if(isBefore)  {
        location = @"Before";
    }
    
    NSPredicate *preicate = [NSPredicate predicateWithFormat:@"location matches[c] %@ ", location];
    
    NSArray *arrLocation = [NSMutableArray
                       arrayWithArray:[termTips filteredArrayUsingPredicate:preicate]];
    
    
    NSSortDescriptor* sortDescriptor = [NSSortDescriptor sortDescriptorWithKey:@"serialNum" ascending:YES];
    NSArray* sortPackageResListArr = [arrLocation sortedArrayUsingDescriptors:[NSArray arrayWithObject:sortDescriptor]];
    
    NSMutableArray *arrayReturn = [[NSMutableArray alloc] init];
    for(NSInteger i=0; i<sortPackageResListArr.count; i++)
    {
        NSDictionary *dicTips = sortPackageResListArr[i];
        // 过滤并排序后，基于dicItemBase 组装数据（把跟dicItemBase的KEY一样的字段替换）
        NSMutableDictionary *dicKeyItem = [[NSMutableDictionary alloc] initWithDictionary:dicItemBase];
        
        [dicKeyItem setValue:dicTips[@"measure"] forKey:@"measure"];
        
        
        NSString *danger = dicTips[@"danger"];
        if(danger && danger.length > 0)
        {
            [dicKeyItem setValue:danger forKey:@"danger"];
        }else
        {
            [dicKeyItem removeObjectForKey:@"danger"];
        }
       
        [dicKeyItem setValue:dicTips[@"description"] forKey:@"opDesc"];
        [dicKeyItem setValue:dicTips[@"term"] forKey:@"term"];
        [dicKeyItem setValue:@"Tips" forKey:@"itemType"];
        [dicKeyItem setValue:dicTips[@"toKey"] forKey:@"toKey"];
        
        [arrayReturn addObject:dicKeyItem];
    }
    
    return arrayReturn.copy;
}

/** 生成钥匙操作项（把提示项拆分 -请求用）
 *  isStateSet：是否状态设置。 状态设置不需要生成tips数据
 */
- (NSArray *)makeKeyOperItem:(BOOL)isStateSet
{
    NSArray *itemList = self.arrayItems;
     
    NSMutableArray *uploadItemList = [[NSMutableArray alloc] init];
    
    for(NSInteger i=0; i<itemList.count; i++)
    {
        NSDictionary *dicItem = itemList[i];
        NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
        [dic setValue:@"" forKey:@"danger"];
        [dic setValue:@"" forKey:@"measure"];
        [dic setValue:@"0" forKey:@"sequence"];
        // DenoterTag, GroundLine, None, Operate, Tips
//        [dic setValue:@"Operate" forKey:@"itemType"];
        
        // 挂牌有targetDevice值
        NSString *targetDevice = dicItem[@"targetDevice"];
        if(targetDevice && targetDevice.length > 0)
        {
            [dic setValue:targetDevice  forKey:@"targetDevice"];
        }
        // 挂牌摘牌有targetTerminal值
        NSString *targetTerminal = dicItem[@"targetTerminal"];
        if(targetTerminal && targetTerminal.length > 0)
        {
            [dic setValue:targetTerminal  forKey:@"targetTerminal"];
        }
   
        [dic setValue:dicItem[@"itemType"] forKey:@"itemType"];
        
        [dic setValue:dicItem[@"deviceId"] forKey:@"deviceId"];
        [dic setValue:dicItem[@"deviceName"] forKey:@"deviceName"];
        [dic setValue:dicItem[@"fromState"] forKey:@"fromState"];
       
        [dic setValue:dicItem[@"mainType"] forKey:@"mainType"];
        
        [dic setValue:dicItem[@"description"] forKey:@"opDesc"];
        
        [dic setValue:dicItem[@"subType"] forKey:@"subType"];
        [dic setValue:dicItem[@"term"] forKey:@"term"];
        [dic setValue:dicItem[@"toState"] forKey:@"toState"];
        [dic setValue:dicItem[@"graphId"] forKey:@"graphId"];
        
        if(isStateSet)
        {
            // 状态设置不需要生成tips数据
            [uploadItemList addObject:dic];
        }else
        {
            // 图形开票需要生成票tips数据
            NSArray *termTips = dicItem[@"termTips"];
            if(termTips &&
               ![termTips isKindOfClass:[NSNull class]]
               && termTips.count > 0)
            {
                // 有提示项，需要拆装
                // 前置
                NSArray *arrBefore = [self findTips:termTips isBefore:YES dicItemBase:dic];
                [uploadItemList addObjectsFromArray:arrBefore];
                
                [uploadItemList addObject:dic];
                
                // 后置
                NSArray *arrAfter = [self findTips:termTips isBefore:NO dicItemBase:dic];
                [uploadItemList addObjectsFromArray:arrAfter];
            }else
            {
                [uploadItemList addObject:dic];
            }
        }

    }
    
    NSMutableArray *arrReturn = [[NSMutableArray alloc] init];
    for(NSInteger j=0; j<uploadItemList.count; j++)
    {
        NSMutableDictionary *dicUpload = uploadItemList[j];
        [dicUpload setValue:[NSString stringWithFormat:@"%ld",j+1] forKey:@"sequence"];
        [arrReturn addObject:dicUpload];
    }

    return arrReturn.copy;
}



/** 组织下传到 JS 的遥信数据*/
- (NSString *)makeJSstring_YXData:(NSArray *)yxInfos
{
    NSMutableArray *arrayYXData = [[NSMutableArray alloc] init];
    for(NSInteger i=0; i<yxInfos.count; i++)
    {
        NSDictionary *dic = yxInfos[i];
        NSDictionary *dicYX = @{@"deviceId":dic[@"deviceId"] , @"value":dic[@"value"]};
//        NSDictionary *dicYX = @{@"deviceId":dic[@"deviceId"] , @"value":@"1"};
        [arrayYXData addObject:dicYX];
    }
    NSData *dataYX = [NSJSONSerialization dataWithJSONObject:arrayYXData options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr_YX = [[NSString alloc] initWithData:dataYX encoding:NSUTF8StringEncoding];
    NSString *str_YX = [self noWhiteSpaceString:paraStr_YX];
    return str_YX;
}

/** 组织下传到 JS 的端子带电状态数据*/
- (NSString *)makeJSstring_DevicePortStatusData:(NSArray *)DevicePortStatus
{
    NSMutableArray *arrayJSDDevicePortStatus = [[NSMutableArray alloc] init]; // 端子带电状态
    for(NSInteger j=0; j<DevicePortStatus.count; j++)
    {
        NSDictionary *dicPortStatus = DevicePortStatus[j];
        NSString *deviceId = dicPortStatus[@"deviceId"];
        
        NSDictionary *dicJSColor = @{@"deviceId":deviceId,
                                     @"terminal" : dicPortStatus[@"terminal"],
                                     @"status" : dicPortStatus[@"status"]};
        [arrayJSDDevicePortStatus addObject:dicJSColor];
    }

    NSData *dataDevicePortStatus = [NSJSONSerialization dataWithJSONObject:arrayJSDDevicePortStatus options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr_DevicePortStatus = [[NSString alloc] initWithData:dataDevicePortStatus encoding:NSUTF8StringEncoding];
    NSString *str_DevicePortStatus = [self noWhiteSpaceString:paraStr_DevicePortStatus];
    return str_DevicePortStatus;
}

/** 组织下传到 JS 的挂牌数据*/
- (NSString *)makeJSstring_DenoterTags:(NSArray *)denoterTags
{
    NSData *datadenoterTags = [NSJSONSerialization dataWithJSONObject:denoterTags options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr_denoterTags = [[NSString alloc] initWithData:datadenoterTags encoding:NSUTF8StringEncoding];
    NSString *str_denoterTags = [[TXTicketHelper share] noWhiteSpaceString:paraStr_denoterTags];
    return str_denoterTags;
}

/** 设备电压值记录*/
- (void)deviceWithVoltlevelSetting:(NSArray *)arrayData
{
    [self.dicDeviceIDAndLevel removeAllObjects];
    
    for(NSInteger i=0; i<arrayData.count; i++)
    {
        NSDictionary *dic = arrayData[i];
        [self.dicDeviceIDAndLevel setValue:dic[@"voltlevel"]  forKey:dic[@"deviceId"] ];
    }
}


/** 查找设备状态*/
- (NSDictionary *)findDeviceStateByID:(NSString *)deviceID
{
    for(NSInteger i=0; i<self.arrayYXData.count; i++)
    {
        NSDictionary *dic = self.arrayYXData[i];
        NSString *ID = dic[@"deviceId"];
        if([ID isEqualToString:deviceID])
        {
            return dic;
        }
    }
    return @{@"deviceId":deviceID, @"value":@"0"};
}


// 清掉图形操作相关信息
- (void)clearSVGSaveInfo
{
    self.dicSelectSVG = nil;
    [self.arrayItems removeAllObjects];
    self.obj_ResetTicketVC = nil;
    self.obj_TicketCreateVC = nil;
//    self.obj_TicketPreviewVC = nil;
}


/** 去空格 处理传递给JS的字符串*/
- (NSString *)noWhiteSpaceString:(NSString *)newString {
  
  // 去除掉首尾的空白字符和换行字符
    newString = [newString stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    newString = [newString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    newString = [newString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
  // 去除掉首尾的空白字符和换行字符使用
    newString = [newString stringByReplacingOccurrencesOfString:@" " withString:@""];
  // 可以去掉空格，注意此时生成的strUrl是autorelease属性的，所以不必对strUrl进行release操作！
    return newString;
}



#pragma mark - lazy load - - - - - - - - - - - - - - - -
/** 操作项*/
- (NSMutableArray *)arrayItems
{
    if(!_arrayItems)
    {
        _arrayItems = [[NSMutableArray alloc] init];
    }
    return _arrayItems;
}

/** 当前SVG图 设备ID和电压等级列表(每次加载SVG 重新赋值一次)
 * KEY:    deviceId
 * VALUE:  voltlevel
 */
- (NSMutableDictionary *)dicDeviceIDAndLevel
{
    if(!_dicDeviceIDAndLevel)
    {
        _dicDeviceIDAndLevel = [[NSMutableDictionary alloc] init];
    }
    return _dicDeviceIDAndLevel;
}


@end

