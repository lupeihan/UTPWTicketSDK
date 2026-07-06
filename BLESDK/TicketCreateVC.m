/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   TicketCreateVC.m
 生成日期：  2021/7/16
 作者：     甘浩旻
 文件说明： 开票视图
 修改人：
 修改日期：
 ****************************************************************************************/

#import "TicketCreateVC.h"
#import "ExpandShrinkTableView.h"
#import "LPSelectListView.h"
#import "TXTicketHelper.h"
#import "DeviceInfoView.h"
#import "TextInputView.h"
#import "DefineBase.h"
#import "DefineColor.h"
#import "Masonry.h"

@interface TicketCreateVC ()

@property (nonatomic, strong) UIButton *duiweiButton; // 对位
@property (strong, nonatomic) UIButton *giveUpButton; // 作废
@property (strong, nonatomic) UIButton *repealButton; // 回步
@property (strong, nonatomic) UIButton *saveButton; // 保存



@property (strong, nonatomic) ExpandShrinkTableView *expandShrinkTableView;


// 当前选择防误校验的操作项（防误校验成功后，形成操作项）
@property (strong, nonatomic) NSMutableDictionary *dicCurrentItem;

@property (nonatomic, strong) NSString *strTaskName;// 任务名称

@property (nonatomic, strong) NSDictionary *dicGPSelect; // 当前选择的挂牌数据
@property (nonatomic, strong) NSMutableDictionary *dicZPSelect; // 当前选择的摘牌数据
@property (nonatomic, strong) NSMutableDictionary *dicDeviceSelect; // 当前选择的SVG设备数据

@property (nonatomic, assign) BOOL isDuiWeiModel; // 是否对位模式


@end

@implementation TicketCreateVC

- (void)viewDidLoad {
    [super viewDidLoad];
    
    if(self.isStateSet)
    {
        self.title = @"状态设置";
        [self configBottomUI_StateSet];
    }else
    {
        self.title = @"图形开票";
        [self configBottomUI_CreateTicket];
        [self configItemListUI];
    }
   
   
    [self rightAction];

    [[TXTicketHelper share].arrayItems removeAllObjects];
    [TXTicketHelper share].obj_TicketCreateVC = self;
    
    self.isDuiWeiModel = NO;
    
    // 挂牌
//    @WeakObj(self);
    __weak typeof(self) Weakself = self;
    
    [self.svgGPView showData:[[TXTicketHelper share] GPListData] selectBlock:^(NSInteger selectIndex, NSDictionary * _Nonnull dic, BOOL isSelect) {
            
        if(isSelect)
        {
            Weakself.dicGPSelect = dic;
        }else
        {
            Weakself.dicGPSelect = nil;
        }
       
    }];

}



#pragma mark - WKScriptMessageHandler
- (void)userContentController:(nonnull WKUserContentController *)userContentController didReceiveScriptMessage:(nonnull WKScriptMessage *)message {
    
    // JS 返回SVG的设备ID以及电压等级
    if ([message.name isEqualToString: wb_JSGetSVGDeviceID]) {
        // JS 返回SVG的设备ID以及电压等级
        NSArray *parameters = message.body;
        [[TXTicketHelper share]deviceWithVoltlevelSetting:parameters];

        [self updateSVGDeviceState];
    }

    if ([message.name isEqualToString: wb_JSLog]) {
        NSLog(@"JS日志：%@",message.body);
    }
    
    if([message.name isEqualToString:wb_JSClickGuapaiInfo])
    {
        NSDictionary *dicTap = message.body;
        
        NSInteger devicestatus = [[NSString stringWithFormat:@"%@",dicTap[@"devicestatus"] ] integerValue];
        if(devicestatus >= svg_lock_State_over)
        {
//            [UTMessageShow ShowString:@"设备已锁定"];
            return;
        }
        
        
        
        [self.dicZPSelect removeAllObjects];
        [self.dicZPSelect addEntriesFromDictionary:dicTap];
                        
        NSString *type = self.dicZPSelect[@"type"];
        NSDictionary *dicGuaPai = [[TXTicketHelper share] findGuaPaiData:type];
        [self.dicZPSelect setValue:dicGuaPai[@"mainType"] forKey:@"mainType"];
        [self.dicZPSelect setValue:dicGuaPai[@"subType"] forKey:@"subType"];
        
        if(self.isStateSet == NO && self.isDuiWeiModel == NO)
        {
            // 图形开票，且非对位的情况下，需要防误校验。其他情况无需
            [self ZPFWCheckItem];
        }else
        {
            [self callDeleteTag];
        }
        
    }
        
    if ([message.name isEqualToString: wb_JSClickDeviceInfo]) {
        
    
        // 当前选择设备数据
        NSDictionary *parameters = message.body;
        
        NSInteger devicestatus = [[NSString stringWithFormat:@"%@",parameters[@"devicestatus"] ] integerValue];
        if(devicestatus >= svg_lock_State_over)
        {
//            [UTMessageShow ShowString:@"设备已锁定"];
            return;
        }
        
        // 找到状态
      
//        devicestatus
        
        [self.dicDeviceSelect removeAllObjects];
        self.dicDeviceSelect = [[NSMutableDictionary alloc] initWithDictionary:parameters];
        
        NSString *deviceId = parameters[@"deviceId"];
        NSDictionary *dicCurrent = [[TXTicketHelper share] findDeviceStateByID:deviceId];
        [self.dicDeviceSelect setValue:dicCurrent[@"value"] forKey:@"devicestatus"];
        // 判断：
        // self.dicGP 有值，表示挂牌操作
        // self.dicGP = nil
        // (1) 返回信息是挂牌信息，表示摘牌操作
        // (2) 返回信息是设备信息，表示普通操作
        if(self.dicGPSelect)
        {
            if(self.isStateSet == NO && self.isDuiWeiModel == NO)
            {
                // 图形开票，且非对位的情况下，先防误校验，再挂牌
                [self GPFWCheckItem];
            }else
            {
                // 直接挂牌
                [self callAddTag];
            }
        }else
        {
            // 普通操作
            [self requestRunTimeTerm_normal];
        }
    }
    
    if([message.name isEqualToString:wb_JSUnitClickMessage])
    {
        // 当前选择单元间隔
        NSDictionary *parameters = message.body;
        NSDictionary *exterArray = parameters[@"exterData"][@"exterArray"];
        NSString *tographname = exterArray[@"tographname"];
        
        [self searchAndChangeSVG:tographname];
    }
}



//deviceId = 79A1BD8595A8CEC8265B19561A5030F9;
//deviceName = 3713K001;
//devicestatus = 1;
//mainType = 1;
//subType = 2401;
//utshapename = "\U65ad\U8def\U5668";
//voltlevel = 10kV;

//deviceId = 5B1A03352BA28C7F8D500FD1066BFD0B;
//deviceName = "10kV\U524d\U5149\U4e00\U7ebf10#\U6746";
//devicestatus = "#PoleClass:dg1-SingleColor";
//mainType = 10017;
//subType = "-1";
//utshapename = "\U7535\U67461";
//voltlevel = 10kV;

/** 请求挂牌*/
- (void)callAddTag
{
//    @WeakObj(self);
    
 
//    [UTMessageShow showInput_navite:@"添加挂牌" message:@"请输入挂牌名称" comfirmTitle:@"确定" cancelTitle:@"取消" defaultText:self.dicGPSelect[@"name"] placeholder:@"请输入任务名称" OKBlock:^(NSString *inputString) {
//
//        if(inputString.length < 1)
//        {
//            [UTMessageShow ShowString:@"请输入挂牌名称"];
//            return;
//        }
//
//        NSString *targetTerminal = @"0";  // 写死为0 时间紧急，不好实现挂在具体端子上。默认第0个
//        NSDictionary *dicAddtag= @{@"deviceId":self.dicDeviceSelect[@"deviceId"],
//                                   @"name":inputString,
//                                   @"terminal":targetTerminal,
//                                   @"type":self.dicGPSelect[@"type"]
//        };
//        
//        
//        [[TXTicketHelper share] addTag:@[dicAddtag] success:^(NSArray * _Nonnull arrAddTagSuccess) {
//            
//            // 校验成功
//            // 调addTag挂牌成功
//            // 请求操作术语getRunTimeTerm生成操作项
//            // 更新图executeDevicePortStatusNotReal
//            NSDictionary *dicAddTagSuccess = arrAddTagSuccess[0];
//            [Weakself requestRunTimeTerm_gp:dicAddTagSuccess[@"id"] gpDeviceName:inputString targetTerminal:targetTerminal];
//            
//            
//        } failure:^{
//            
//        }];
//
//  } CancelBlock:nil];
}

/** 请求摘牌*/
- (void)callDeleteTag
{
    @WeakObj(self);
    
    [[TXTicketHelper share]deleteTag:self.dicZPSelect[@"id"] success:^{
        // 校验成功
        // 调deleteTag摘牌
        // 请求操作术语getRunTimeTerm生成操作项
        // svg去掉摘牌
        [Weakself requestRunTimeTerm_zp];
        [Weakself svgRemoveTag:@[self.dicZPSelect[@"id"]]];
        
    } wrong:^(NSString * _Nonnull strMsg) {
//        [UTMessageShow ShowString:strMsg];
    } failure:^{
//        [UTMessageShow ShowString:@"摘牌请求失败"];
    }];
}


#pragma mark - 对位
/** 对位*/
- (void)duiweiAction{

    self.duiweiButton.selected = !self.duiweiButton.isSelected;
    
    self.isDuiWeiModel = self.duiweiButton.isSelected;

}

#pragma mark - 回步
/** 回步*/
- (void)repealAction {
     
    if([TXTicketHelper share].arrayItems.count < 1)
    {
//        [UTMessageShow ShowString:@"无操作项"];
        return;
    }
    
    NSDictionary *dicLast = [TXTicketHelper share].arrayItems.lastObject;

    NSLog(@"%@",dicLast);
    
    NSString *AddItemType = dicLast[@"AddItemTypeKEY"];
    
    if([AddItemType isEqualToString:AddItem_Normal])
    {
        [self repealAction_Normal:dicLast];
       
    }else if([AddItemType isEqualToString:AddItem_AddTag])
    {
        [self repealAction_AddTag:dicLast];
    }else if([AddItemType isEqualToString:AddItem_DelTag])
    {
        [self repealAction_DelTag:dicLast];
    }
}

/** 普通操作项回步(状态反向改回去，删掉该操作项)*/
- (void)repealAction_Normal:(NSDictionary *)dicLast
{
    NSDictionary *ticketDevices = @{@"deviceId":dicLast[@"deviceId"],
                                    @"toState":dicLast[@"fromState"]};
    
//    [UTMessageShow showStatusWithGif:@"正在更新设备状态..."];
    
    [[TXTicketHelper share]updateYX:ticketDevices success:^{
        
        // 删掉最后一项
        [self repealRequestSuccess:YES];
        
    } failure:^{
        
//        [UTMessageShow ShowString:@"更新遥信数据失败"];
    }];
}


/** 挂牌操作项回步 (调用摘牌方法，把挂牌去掉，删掉该操作项)*/
- (void)repealAction_AddTag:(NSDictionary *)dicLast
{
    NSString *tagID = dicLast[@"id"];
    [[TXTicketHelper share]deleteTag:tagID success:^{
       
        // 删掉最后一项
        [self repealRequestSuccess:NO];
        
        // 摘牌请求成功，调JS删掉摘牌
        [self svgRemoveTag:@[tagID]];
        
    } wrong:^(NSString * _Nonnull strMsg) {
//        [UTMessageShow ShowString:strMsg];
    } failure:^{
//        [UTMessageShow ShowString:@"摘牌请求失败"];
    }];
}

/** 摘牌操作项回步(调用挂牌方法，把挂牌加回去，删掉该操作项)*/
- (void)repealAction_DelTag:(NSDictionary *)dicLast
{
    NSDictionary *dicAddtag= @{@"deviceId":dicLast[@"targetDevice"],
                               @"name":dicLast[@"name"],
                               @"terminal":dicLast[@"terminal"],
                               @"type":dicLast[@"type"],
                               @"id":dicLast[@"id"]
    };
    
    
    [[TXTicketHelper share] addTag:@[dicAddtag] success:^(NSArray * _Nonnull arrAddTagSuccess) {
        
        // 摘牌回步，相当于重新挂牌。问题：挂牌ID会重新生成,需要重新替换这个ID
        NSDictionary *dicAddTag = arrAddTagSuccess[0];
        
        // 删掉最后一项
        [self repealRequestSuccess:NO];
       
        // 挂牌请求成功，调JS加上摘牌
        NSDictionary *denoterTags = @{@"deviceId":dicAddTag[@"deviceId"],
                                      @"deviceName":dicLast[@"deviceName"],
                                      @"id":dicAddTag[@"id"],
                                      @"isRealTime":[NSString stringWithFormat:@"%@",dicAddTag[@"isRealTime"]],
                                      @"name":dicAddTag[@"name"],
                                      @"terminal":dicAddTag[@"terminal"],
                                      @"type":dicAddTag[@"type"]
        };
        
        [self SVGShow_denoterTags:@[denoterTags]];
        
    } failure:^{
        
    }];
}

/** 替换所有操作记录，就挂牌ID，更换未新挂牌ID*/
- (void)replaceOldTagID:(NSString *)oldTagID newTagID:(NSString *)newTagID
{
    for(NSInteger i=0; i<[TXTicketHelper share].arrayItems.count; i++ )
    {
        NSMutableDictionary *dicItem = [[NSMutableDictionary alloc] initWithDictionary:[TXTicketHelper share].arrayItems[i]];
        if([dicItem[@"id"] isEqualToString:oldTagID])
        {
            [dicItem setValue:newTagID forKey:@"id"];
            [[TXTicketHelper share].arrayItems replaceObjectAtIndex:i withObject:dicItem];
        }
    }
    
}


/** 回步请求成功*/
- (void)repealRequestSuccess:(BOOL)isNeedReloadSVGData
{
    // 回步成功
    [[TXTicketHelper share].arrayItems removeLastObject];
    
    // 去掉最后一步操作项
    NSMutableArray *realItemList = [[NSMutableArray alloc] initWithArray:[[TXTicketHelper share] makeKeyOperItem:self.isStateSet]];
    [self.expandShrinkTableView dataSourceSet:realItemList];
    
    if(isNeedReloadSVGData)
    {
        // 更新SVG状态
        [self updateSVGDeviceState];
    }
}

/** 开票结束*/
- (void)giveupAction {
    
//    [[TXTicketHelper share] getOperatorClose:self.isStateSet success:^{
//      
//        [self.navigationController popViewControllerAnimated:YES];
//        
//    } failure:^{
//        
//    }];
    
    [self.navigationController popViewControllerAnimated:YES];
}



/** 保存票*/
- (void)saveAction {
    
    NSDateFormatter *formatter =[[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    NSString *currentTime = [formatter stringFromDate:[NSDate date]];
    NSString *defaultText = @"";
    
    if(self.isStateSet)
    {
        // 状态设置
        defaultText = [NSString stringWithFormat:@"状态设置票_%@",currentTime];
        self.strTaskName = defaultText;
        [self saveTicket];
    }else
    {
        // 图形开票
        defaultText = [NSString stringWithFormat:@"倒闸操作票_%@",currentTime];
        @WeakObj(self);
        TextInputView *vv =  [[TextInputView alloc]init];
        [vv showWithText:defaultText title:@"输入"];
        vv.okBlock = ^(NSString * _Nonnull text) {
            Weakself.strTaskName = text;
            [Weakself saveTicket];
        };
    }
}


- (void)back
{
    [self giveupAction];
}


#pragma mark - 请求防误校验
/** 防误校验（普通操作）*/
- (void)FWCheckItem:(void (^)(void))FWsuccessBlock
{
    [[TXTicketHelper share] topoExecutePwdzfw:self.dicCurrentItem FWsuccess:^{
        
        if(FWsuccessBlock)
        {
            FWsuccessBlock();
        }
        
    } FWFail:^( NSArray * _Nonnull fwResult) {
        
        [self fwCheckFail:fwResult];
        
    } wrong:^(NSDictionary * _Nonnull wrong) {
            
        NSString *strMsg = wrong[@"message"];
        if(!strMsg || strMsg.length < 1)
        {
            strMsg = @"操作失败";
        }
//        [UTMessageShow ShowString:strMsg];
        
    } failure:^{
//        [UTMessageShow ShowString:rServerFail];
    }];
}

/** 挂牌防误校验*/
- (void)GPFWCheckItem
{
    NSDictionary *dicGPfwData = @{@"deviceId": self.dicDeviceSelect[@"deviceId"],
                                  @"port":@"0", // 写死为0 时间紧急，不好实现挂在具体端子上。默认第0个
                                  @"type":self.dicGPSelect[@"type"]
    };
    
    [[TXTicketHelper share]topoGPfw:dicGPfwData isGuaPai:YES FWsuccess:^{
        
        // 校验成功
        // 调addTag挂牌
        // 请求操作术语getRunTimeTerm生成操作项
        // 更新图executeDevicePortStatusNotReal
        [self callAddTag];
        
    } FWFail:^(NSArray * _Nonnull fwResult) {
        
        [self gpfwCheckFail:fwResult];
        
    } wrong:^(NSDictionary * _Nonnull wrong) {
//        [UTMessageShow ShowString:@"挂牌防误校验失败"];
    } failure:^{
//        [UTMessageShow ShowString:@"挂牌防误校验失败"];
    }];
}


/** 摘牌防误校验*/
- (void)ZPFWCheckItem
{
    NSDictionary *dicZPfwData = @{@"deviceId": self.dicZPSelect[@"deviceId"],
                                  @"port":@"0", // 写死为0 时间紧急
                                  @"type":self.dicZPSelect[@"type"]
    };
    
    [[TXTicketHelper share]topoGPfw:dicZPfwData isGuaPai:NO FWsuccess:^{
        
        // 校验成功
        // 调deleteTag摘牌
        // 请求操作术语getRunTimeTerm生成操作项
        // 更新图executeDevicePortStatusNotReal
        [self callDeleteTag];
        
    } FWFail:^(NSArray * _Nonnull fwResult) {
        
        [self zpfwCheckFail:fwResult];
        
    } wrong:^(NSDictionary * _Nonnull wrong) {
//        [UTMessageShow ShowString:@"摘牌防误校验失败"];
    } failure:^{
//        [UTMessageShow ShowString:@"摘牌防误校验失败"];
    }];
}

/** 防误校验失败*/
- (void)fwCheckFail:(NSArray *)arrFail
{
    if(!arrFail || arrFail.count < 1)
    {
//        [UTMessageShow ShowString:@"防误校验失败"];
        return;
    }
     
    [DeviceInfoView showListWithData:arrFail SuccessBlock:^(DeviceOperate deviceOperate) {
        
        if(deviceOperate == DeviceWarning)
        {
            // 强制执行
            // 更新遥信数据
            [self updateYX_normal];
        }

    }];
}


/** 挂牌防误校验失败*/
- (void)gpfwCheckFail:(NSArray *)arrFail
{
    if(!arrFail || arrFail.count < 1)
    {
//        [UTMessageShow ShowString:@"防误校验失败"];
        return;
    }
    
    [DeviceInfoView showListWithData:arrFail SuccessBlock:^(DeviceOperate deviceOperate) {
        
        if(deviceOperate == DeviceWarning)
        {
            // 强制执行
            [self callAddTag];
        }
        
    }];
}

/** 摘牌防误校验失败*/
- (void)zpfwCheckFail:(NSArray *)arrFail
{
    if(!arrFail || arrFail.count < 1)
    {
//        [UTMessageShow ShowString:@"防误校验失败"];
        return;
    }
    
    [DeviceInfoView showListWithData:arrFail SuccessBlock:^(DeviceOperate deviceOperate) {
        
        if(deviceOperate == DeviceWarning)
        {
            // 强制执行
            [self callDeleteTag];
        }
        
    }];
}

#pragma mark - 请求操作术语
/** 请求操作术语（普通操作）*/
- (void)requestRunTimeTerm_normal
{
    NSDictionary *parameters = @{@"isShowTermTips":@"1",
                                 @"deviceName":self.dicDeviceSelect[@"deviceName"],
                                 @"mainType":self.dicDeviceSelect[@"mainType"],
                                 @"subType":self.dicDeviceSelect[@"subType"],
                                 @"state":self.dicDeviceSelect[@"devicestatus"],
                                 @"deviceId":self.dicDeviceSelect[@"deviceId"],
                                 @"targetDeviceId":@""
    };
    
    [[TXTicketHelper share]requestRunTimeTerm:parameters success:^(NSArray * _Nonnull arrRunTimeTerm) {
        

        if(arrRunTimeTerm.count < 1)
        {
//            [UTMessageShow ShowString:@"数据异常"];
        }else if(arrRunTimeTerm.count == 1)
        {
            // 只有单状态
            [self selectRunTimeTerm_normal:arrRunTimeTerm[0]];
        }else
        {
            // 多状态，让用户去选择
            [LPSelectListView showListWithData:arrRunTimeTerm showKey:@"description" title:@"操作选择" SuccessBlock:^(NSMutableArray *arraySelect) {
                
                if(arraySelect.count < 1)
                {
                    return;
                }

                NSDictionary *dicSelect = arraySelect[0];
                [self selectRunTimeTerm_normal:dicSelect];
            } FailBlock:^{ }];
        }
    } wrong:^(NSDictionary * _Nonnull wrong) {
        
//        [UTMessageShow ShowString:wrong[@"message"]];
        
    } failure:^{
//        [UTMessageShow ShowString:rServerFail];
    }];
}

/** 请求操作术语（普通操作）*/
- (void)selectRunTimeTerm_normal:(NSDictionary *)dicSelectRunTimeTerm
{
    [self.dicCurrentItem removeAllObjects];
    [self.dicCurrentItem  addEntriesFromDictionary:dicSelectRunTimeTerm];
    [self.dicCurrentItem addEntriesFromDictionary:self.dicDeviceSelect];
    [self.dicCurrentItem setValue:[TXTicketHelper share].dicSelectSVG[@"fileId"] forKey:@"graphId"];
    [self.dicCurrentItem setValue:AddItem_Normal forKey:AddItemType_KEY];
    [self.dicCurrentItem setValue:@"Operate" forKey:@"itemType"];
    
    @WeakObj(self);
    
    
    if(self.isStateSet == NO && self.isDuiWeiModel == NO)
    {
        //  图形开票 + 非对位模式，需要防误校验
        [self FWCheckItem:^{
            // 更新遥信数据
            [Weakself updateYX_normal];
        }];
    }else
    {
        // 更新遥信数据
        [Weakself updateYX_normal];
    }
}


/** 更新遥信数据（普通操作）*/
- (void)updateYX_normal
{
    [[TXTicketHelper share]updateYX:self.dicCurrentItem success:^{

        [self saveItemWhenFromFWCheck];
        
    } failure:^{
    
//        [UTMessageShow ShowString:@"更新遥信数据失败"];
    }];
}


/** 请求操作术语（挂牌操作）*/
- (void)requestRunTimeTerm_gp:(NSString *)tagID gpDeviceName:(NSString *)gpDeviceName targetTerminal:(NSString *)targetTerminal
{
    NSDictionary *parameters = @{
                                 @"deviceName":self.dicDeviceSelect[@"deviceName"],
                                 @"state":DenoterTag_GuaPai_RunTimeTerm,  // 挂牌0  摘牌1；
                                 @"mainType":self.dicGPSelect[@"mainType"],
                                 @"subType":self.dicGPSelect[@"subType"],
                                 @"targetDeviceId":self.dicDeviceSelect[@"deviceId"]
    };
    
    [[TXTicketHelper share]requestRunTimeTerm:parameters success:^(NSArray * _Nonnull arrRunTimeTerm) {
        
        if(arrRunTimeTerm.count < 1)
        {
//            [UTMessageShow ShowString:@"数据异常"];
        }else if(arrRunTimeTerm.count == 1)
        {
            // 保存项（并请求更新）
            [self.dicCurrentItem removeAllObjects];
            [self.dicCurrentItem addEntriesFromDictionary:arrRunTimeTerm[0]] ;
            [self.dicCurrentItem addEntriesFromDictionary:self.dicDeviceSelect];
            [self.dicCurrentItem setValue:tagID forKey:@"id"];
            [self.dicCurrentItem setValue:AddItem_AddTag forKey:AddItemType_KEY];
            [self.dicCurrentItem setValue:[TXTicketHelper share].dicSelectSVG[@"fileId"] forKey:@"graphId"];
            [self.dicCurrentItem setValue:self.dicDeviceSelect[@"deviceId"] forKey:@"targetDevice"];
            [self.dicCurrentItem setValue:self.dicGPSelect[@"mainType"] forKey:@"mainType"];
            [self.dicCurrentItem setValue:self.dicGPSelect[@"subType"] forKey:@"subType"];
            [self.dicCurrentItem setValue:gpDeviceName forKey:@"deviceName"];
            [self.dicCurrentItem setValue:targetTerminal forKey:@"targetTerminal"];
            [self.dicCurrentItem setValue:tagID forKey:@"deviceId"];
            [self.dicCurrentItem setValue:@"DenoterTag" forKey:@"itemType"];
            
            [self saveItemWhenFromFWCheck];
            [self.svgGPView clearSelect];
            self.dicGPSelect = nil;
        }
    } wrong:^(NSDictionary * _Nonnull wrong) {
        
//        [UTMessageShow ShowString:wrong[@"message"]];
        
    } failure:^{
//        [UTMessageShow ShowString:rServerFail];
    }];
}


/** 请求操作术语（摘牌操作）*/
- (void)requestRunTimeTerm_zp
{
    NSDictionary *parameters = @{
                                 @"deviceName":self.dicZPSelect[@"deviceName"],
                                 @"state":DenoterTag_ZhaiPai_RunTimeTerm,  // 挂牌0  摘牌1
                                 @"mainType":self.dicZPSelect[@"mainType"],
                                 @"subType":self.dicZPSelect[@"subType"],
                                 @"targetDeviceId":self.dicZPSelect[@"deviceId"]
    };
    
    [[TXTicketHelper share]requestRunTimeTerm:parameters success:^(NSArray * _Nonnull arrRunTimeTerm) {
        
        if(arrRunTimeTerm.count < 1)
        {
//            [UTMessageShow ShowString:@"数据异常"];
        }else if(arrRunTimeTerm.count == 1)
        {
            // 保存项（并请求更新）
            [self.dicCurrentItem removeAllObjects];
            [self.dicCurrentItem addEntriesFromDictionary:arrRunTimeTerm[0]] ;
            [self.dicCurrentItem addEntriesFromDictionary:self.dicZPSelect];
            [self.dicCurrentItem setValue:AddItem_DelTag forKey:AddItemType_KEY];
            [self.dicCurrentItem setValue:[TXTicketHelper share].dicSelectSVG[@"fileId"] forKey:@"graphId"];
            [self.dicCurrentItem setValue:self.dicZPSelect[@"deviceId"] forKey:@"targetDevice"];
            [self.dicCurrentItem setValue:self.dicZPSelect[@"id"]  forKey:@"deviceId"];
            [self.dicCurrentItem setValue:@"DenoterTag" forKey:@"itemType"];
            [self saveItemWhenFromFWCheck];
            [self.svgGPView clearSelect];
            self.dicGPSelect = nil;
        }
    } wrong:^(NSDictionary * _Nonnull wrong) {
        
//        [UTMessageShow ShowString:wrong[@"message"]];
        
    } failure:^{
//        [UTMessageShow ShowString:rServerFail];
    }];
}


/** SVG移除摘牌*/
- (void)svgRemoveTag:(NSArray *)tagIDs
{
    NSData *dataTags = [NSJSONSerialization dataWithJSONObject:tagIDs options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr_Tags = [[NSString alloc] initWithData:dataTags encoding:NSUTF8StringEncoding];
    NSString *str_Tags = [[TXTicketHelper share] noWhiteSpaceString:paraStr_Tags];
    
    NSString * jsStrTags = [NSString stringWithFormat:@"window.removeSign('%@')", str_Tags];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                   {
        [self.webView evaluateJavaScript: jsStrTags completionHandler:^(id _Nullable resp, NSError * _Nullable error) {

            if (error) {
                NSLog(@"removeSign移除SVG 挂牌 注入失败：%@",error.description);
            }
        }];
    });
}

#pragma mark - 生成操作项
/** 防误校验成功，形成操作项（并更新状态）*/
- (void)saveItemWhenFromFWCheck
{
    [self updateSVGDeviceState];
    
    if(self.isDuiWeiModel)
    {
        // 对位模式不生成项
        return;
    }
    [[TXTicketHelper share].arrayItems addObject:self.dicCurrentItem.copy];

    // 开票情况下 更新操作项列表
    if(self.isStateSet == NO)
    {
        NSMutableArray *realItemList = [[NSMutableArray alloc] initWithArray:[[TXTicketHelper share] makeKeyOperItem:self.isStateSet]];
        
        [self.expandShrinkTableView dataSourceSet:realItemList];
    }
}



// 保存票
- (void)saveTicket
{
   if( [TXTicketHelper share].arrayItems.count < 1)
   {
//       [UTMessageShow ShowString:@"无操作项"];
       return;
   }
       
    [[TXTicketHelper share] saveTicket:self.isStateSet  ticketName:self.strTaskName  success:^(NSDictionary * _Nonnull dicSuccess) {
        
//        [UTMessageShow ShowString:@"保存成功"];
        [self.navigationController popViewControllerAnimated:YES];
        
    } wrong:^(NSString * _Nonnull strMsg) {
        
//        [UTMessageShow ShowString:strMsg];
        
    } failure:^{
//        [UTMessageShow ShowString:rServerFail];
        
    }];
}

/** 开票UI*/
- (void)configBottomUI_CreateTicket
{
    
    [self.bottombView addSubview:self.duiweiButton];
    [self.bottombView addSubview:self.saveButton];
    [self.bottombView addSubview:self.repealButton];
    [self.bottombView addSubview:self.giveUpButton];

    
    [self.duiweiButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.mas_equalTo(self.bottombView);
        make.width.mas_equalTo(self.bottombView.mas_width).multipliedBy(0.25);
    }];
    
    [self.giveUpButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.mas_equalTo(self.bottombView);
        make.left.mas_equalTo(self.duiweiButton.mas_right);
        make.width.mas_equalTo(self.duiweiButton);
    }];
    
    
    [self.repealButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.mas_equalTo(self.bottombView);
        make.left.mas_equalTo(self.giveUpButton.mas_right);
        make.width.mas_equalTo(self.giveUpButton);
    }];
    
    [self.saveButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.mas_equalTo(self.bottombView);
        make.left.mas_equalTo(self.repealButton.mas_right);
        make.width.mas_equalTo(self.giveUpButton);
    }];
}

/** 状态设置UI*/
- (void)configBottomUI_StateSet
{
    [self.bottombView addSubview:self.saveButton];
    [self.bottombView addSubview:self.giveUpButton];

    [self.giveUpButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.mas_equalTo(self.bottombView);
        make.width.mas_equalTo(self.bottombView.mas_width).multipliedBy(0.5);
    }];
    
    [self.saveButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.mas_equalTo(self.bottombView);
        make.left.mas_equalTo(self.giveUpButton.mas_right);
        make.width.mas_equalTo(self.giveUpButton);
    }];
    
    
}

/** 操作项列表UI*/
- (void)configItemListUI
{
    [self.view addSubview:self.expandShrinkTableView];
    
    [self.expandShrinkTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.view);
        make.bottom.mas_equalTo(self.bottombView).offset(-45);
        make.right.mas_equalTo(self.view);
        make.height.mas_equalTo(40);
    }];
}

#pragma mark - lazy load
- (UIButton *)duiweiButton {
    if (!_duiweiButton) {
        _duiweiButton = [[UIButton alloc] init];
        [_duiweiButton setImage:[UIImage imageNamed:@"TXKP_UnDuiWei"] forState:UIControlStateNormal];
        [_duiweiButton setImage:[UIImage imageNamed:@"TXKP_DuiWei"] forState:UIControlStateSelected];
        
        [_duiweiButton setTitle:@"对位模式" forState:UIControlStateNormal];
        [_duiweiButton addTarget:self action:@selector(duiweiAction) forControlEvents:UIControlEventTouchUpInside];
        [_duiweiButton setTitleColor:COLOR_BUTTON forState:UIControlStateNormal];
        [self.duiweiButton setTitleColor:COLOR_BUTTONSelect forState:UIControlStateSelected];
    }
    return _duiweiButton;
}

- (UIButton *)repealButton {
    if (!_repealButton) {
        _repealButton = [[UIButton alloc] init];
        [_repealButton setImage:[UIImage imageNamed:@"TXKP_BackStep"] forState:UIControlStateNormal];
        [_repealButton setTitle:@" 回步" forState:UIControlStateNormal];
        [_repealButton addTarget:self action:@selector(repealAction) forControlEvents:UIControlEventTouchUpInside];
        [_repealButton setTitleColor:COLOR_BUTTON forState:UIControlStateNormal];
    }
    return _repealButton;
}

- (UIButton *)giveUpButton {
    if (!_giveUpButton) {
        _giveUpButton = [[UIButton alloc] init];
        if(self.isStateSet)
        {
            [_giveUpButton setImage:[UIImage imageNamed:@"TXKP_GiveUpStateSet"] forState:UIControlStateNormal];
            [_giveUpButton setTitle:@" 放弃设置" forState:UIControlStateNormal];
        }else
        {
            [_giveUpButton setImage:[UIImage imageNamed:@"TXKP_GiveUp"] forState:UIControlStateNormal];
            [_giveUpButton setTitle:@" 作废" forState:UIControlStateNormal];
        }
      
        [_giveUpButton addTarget:self action:@selector(giveupAction) forControlEvents:UIControlEventTouchUpInside];
        [_giveUpButton setTitleColor:COLOR_BUTTON forState:UIControlStateNormal];
    }
    return _giveUpButton;
}

- (UIButton *)saveButton {
    if (!_saveButton) {
        _saveButton = [[UIButton alloc] init];
       
        if(self.isStateSet)
        {
            [_saveButton setImage:[UIImage imageNamed:@"TXKP_Save"] forState:UIControlStateNormal];
            [_saveButton setTitle:@" 保存设置" forState:UIControlStateNormal];
        }else
        {
            [_saveButton setImage:[UIImage imageNamed:@"TXKP_Save"] forState:UIControlStateNormal];
            [_saveButton setTitle:@" 保存" forState:UIControlStateNormal];
        }
        
        [_saveButton addTarget:self action:@selector(saveAction) forControlEvents:UIControlEventTouchUpInside];
        [_saveButton setTitleColor:COLOR_BUTTON forState:UIControlStateNormal];
    }
    return _saveButton;
}


- (ExpandShrinkTableView *)expandShrinkTableView {
    if (!_expandShrinkTableView) {
        __weak typeof(self) weakSelf = self;
        _expandShrinkTableView = [[ExpandShrinkTableView alloc] initWithFrame:CGRectZero block:^(NSInteger height, BOOL isExpand) {
          
            [UIView animateWithDuration:0.2 animations:^{
                
                [weakSelf.expandShrinkTableView mas_updateConstraints:^(MASConstraintMaker *make) {
                   
                    make.height.mas_equalTo(height);
                    
                    if(isExpand)
                    {
                        make.bottom.mas_equalTo(weakSelf.bottombView).offset(0);
                        
                    }else
                    {
                        make.bottom.mas_equalTo(weakSelf.bottombView).offset(-45);
                    }
                    
                }];
                [weakSelf.expandShrinkTableView.superview layoutIfNeeded];
                
            }];
        }];
    }
    return _expandShrinkTableView;
}




- (NSMutableDictionary *)dicCurrentItem
{
    if(!_dicCurrentItem)
    {
        _dicCurrentItem = [[NSMutableDictionary alloc] init];
    }
    return _dicCurrentItem;
}



- (NSMutableDictionary *)dicZPSelect
{
    if(!_dicZPSelect)
    {
        _dicZPSelect = [[NSMutableDictionary alloc] init];
    }
    return _dicZPSelect;
}

@end

