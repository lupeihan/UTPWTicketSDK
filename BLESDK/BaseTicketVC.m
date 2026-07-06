/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BaseTicketVC.m
 生成日期：  2021/7/16
 作者：     甘浩旻
 文件说明： 开票基础视图
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BaseTicketVC.h"
#import "TicketCreateVC.h"
//#import "ResetTicketVC.h"
#import "UIView+Extension.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import "util.h"
//#import "SyncData.h"
#import "DefineBase.h"
#import "Masonry.h"
#import "MDVoltages.h"



@interface BaseTicketVC () <WKNavigationDelegate,WKUIDelegate,WKScriptMessageHandler>





@property (strong, nonatomic) UILabel *labelTip;

@property (nonatomic, assign) BOOL isShowAarray;
// 背景
@property (strong, nonatomic) UIImageView *bgImageView;


@end

@implementation BaseTicketVC




#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    
    // 接线图
    [self readSVGData];
    
    [self UIconfig];
}

- (void)readSVGData
{
    // 接线图
    [self.arrSVG removeAllObjects];
//    [self.arrSVG addObjectsFromArray:[MDGraphicsFileList selectData_Dictionary:@"select * from MDGraphicsFileList"]];
}

/** 重新加载页面*/
- (void)reLoadPage
{
    [self readSVGData];
    [TXTicketHelper share].dicSelectSVG = nil;
    [self showSVGSelect];
}


- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
    if(self.arrSVG.count < 1)
    {
//        [UTMessageShow ShowString:@"接线图缺失！"];
        return;
    }

    __weak typeof(self)weakSelf = self;
    // SVG 文件选择、获取、加载
//    @WeakObj(self);
    
    [self.selectView showData:self.arrSVG key:@"name" selectBlock:^(NSInteger selectIndex) {

        __block NSDictionary *dicSelect = weakSelf.arrSVG[selectIndex];
        [weakSelf showSVGWithDictionary:dicSelect ];
        [weakSelf selectViewRow:selectIndex];
        
    } updateBlock:^{
        
//        [[SyncData share]requestGraphicsData:^{
//            
//            [Weakself reLoadPage];
//        } failure:^{
//            
//            [UTMessageShow ShowString:rServerFail];
//        }];
        
    }];

    [self showSVGSelect];
}


/** 根据接线图名称查找并切换显示接线图*/
- (void)searchAndChangeSVG:(NSString *)svgName
{
    for(NSInteger i=0; i<self.arrSVG.count ; i++)
    {
        NSDictionary *dic = self.arrSVG[i];
        NSString *name = [dic[@"name"] stringByReplacingOccurrencesOfString:@".siv" withString:@""];
        if([name isEqualToString:svgName])
        {
           [self showSVGWithDictionary:dic ];
           [self selectViewRow:i];
            return;
        }
    }
//    [UTMessageShow ShowString:@"未找到指定图形文件，请检查是否入库"];
}


/** 展示所选SVG图*/
- (void)showSVGSelect
{
//    [UTMessageShow showStatusWithGif:@"载入中..."];
    
    if([TXTicketHelper share].dicSelectSVG == nil)
    {
        // 未选择SVG
        self.bgImageView = [[UIImageView alloc] init];
        self.bgImageView.image = [UIImage imageNamed:@"ImageTicket_SVGEmpty"];
        self.bgImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.view addSubview:self.bgImageView];
        [self.bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.view);
            make.width.mas_equalTo(200);
            make.height.mas_equalTo(200);
        }];

        
        [self showSVGWithDictionary:self.arrSVG[0]];
        [self selectViewRow:0];
        
        return;
    }
    
    // 已选择SVG
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                   {
        [self selectViewRow: [self.arrSVG indexOfObject:[TXTicketHelper share].dicSelectSVG]];
        [self RunNativeCallJS];
    });
}



- (void)rightAction {
    __weak typeof(self) weakSelf = self;
    
    if (self.isShowAarray) {
        [self initRightButtonWithTitle:@"显示图形列表"];
        self.isShowAarray = NO;
        [UIView animateWithDuration:0.3 animations:^{
            [weakSelf.selectView mas_updateConstraints:^(MASConstraintMaker *make) {
                
                make.width.mas_equalTo(0);
            }];
            [weakSelf.selectView.superview layoutIfNeeded];
        }];
        
    } else {
        [self initRightButtonWithTitle:@"隐藏图形列表"];
        self.isShowAarray = YES;
        [UIView animateWithDuration:0.3 animations:^{
            [weakSelf.selectView mas_updateConstraints:^(MASConstraintMaker *make) {
                
                make.width.mas_equalTo(300);
            }];
            [weakSelf.selectView.superview layoutIfNeeded];
            
        }];
    }
}




#pragma mark - WKNavigationDelegate
- (void)webView:(WKWebView *)webView didFinishNavigation:(null_unspecified WKNavigation *)navigation {

    [self svgVoltagesSetting];
}


#pragma mark - WKScriptMessageHandler
- (void)userContentController:(nonnull WKUserContentController *)userContentController didReceiveScriptMessage:(nonnull WKScriptMessage *)message
{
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
}

#pragma mark - WKUIDelegate delegate method
- (void)webView:(WKWebView *)webView runJavaScriptTextInputPanelWithPrompt:(NSString *)prompt defaultText:(nullable NSString *)defaultText initiatedByFrame:(WKFrameInfo *)frame completionHandler:(void (^)(NSString * _Nullable result))completionHandler {
    
    // 原生回调数据到JS（加载SVG文件用）
    if ([prompt isEqualToString:  wb_NativePassValueToJS_LoadSVGData]) {
        
        // SVG文件读取
        NSString *strSVG = [[TXTicketHelper share]findSVGContent:[TXTicketHelper share].SVGName];

        // SVG 挂牌
        NSString *strSVG_guapai = [[TXTicketHelper share]findGuapaiSVGContent];
        
        // 组织传值给JS
        NSDictionary *dicSVGLoad = @{ @"svgData": strSVG ,
                                      @"tuyuan":strSVG_guapai};
        NSData *dataSVGLoad = [NSJSONSerialization dataWithJSONObject:dicSVGLoad options:NSJSONWritingPrettyPrinted error:nil];
        NSString *paraStr = [[NSString alloc] initWithData:dataSVGLoad encoding:NSUTF8StringEncoding];
        
        completionHandler(paraStr);  // 加载后JS返回SVG设备ID+电压等级(wb_JSGetSVGDeviceID)
    }
}




/** 通过选择的图形*/
- (void)showSVGWithDictionary:(NSDictionary *)dicSVG
{
//    [UTMessageShow showStatusWithGif:@"正在显示图形..."];
    [[TXTicketHelper share] findSVGFileName:dicSVG success:^(NSString * _Nonnull svgFileName) {
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                       {
            // 切换svg逻辑
            [self changeSVGLogic:dicSVG svgFileName:svgFileName];
        });
 
    } failure:^{
//        [UTMessageShow DismissGif];
//        [UTMessageShow ShowString:@"文件加载失败"];
    }];
    

}




/** 切换SVG逻辑*/
- (void)changeSVGLogic:(NSDictionary *)dicSVGSelect svgFileName:(NSString *)svgFileName
{
    if(self.bgImageView != nil)
    {
        [self.bgImageView removeFromSuperview];
        self.bgImageView = nil;
    }
    
    [TXTicketHelper share].SVGName = svgFileName;
    [TXTicketHelper share].dicSelectSVG = dicSVGSelect;
    

    // 为防止JS设备点击事件重复绑定， 这里每次切换时候，都删掉webview，重新载入
    [self createWebView];
    
    [self RunNativeCallJS];  // 读取SVG内容
}


/** 更新SVG设备实时状态*/
- (void)updateSVGDeviceState
{
//    [UTMessageShow showStatusWithGif:@"正在更新设备状态..."];

    NSArray *deviceIds = [[TXTicketHelper share].dicDeviceIDAndLevel allKeys];

//    if([self isKindOfClass:[TicketPreviewVC class]])
//    {
//        // 预览 ： 获取实时状态
//        [[TXTicketHelper share]getPreviewData:deviceIds success:^(NSArray * _Nonnull RealTimeData_yxInfos, NSArray * _Nonnull RealTimeData_denoterTags, NSArray * _Nonnull DevicePortStatus) {
//
////            [UTMessageShow DismissGif];
//            [self svgShowDataSet:RealTimeData_yxInfos DevicePortStatus:DevicePortStatus denoterTags: RealTimeData_denoterTags];
//        } failure:^{
////            [UTMessageShow ShowString:@"实时状态获取失败"];
//        }];
//    }else
//    {
//        // 非预览 : 获取非实时状态
//        [[TXTicketHelper share]getNotRealData:deviceIds success:^(NSArray * _Nonnull NotRealTimeData_yxInfos, NSArray * _Nonnull NotRealTimeData_denoterTags, NSArray * _Nonnull NotRealDevicePortStatus) {
//
////            [UTMessageShow DismissGif];
//            [self svgShowDataSet:NotRealTimeData_yxInfos DevicePortStatus:NotRealDevicePortStatus  denoterTags:NotRealTimeData_denoterTags];
//        } failure:^{
//
////            [UTMessageShow ShowString:@"非实时状态获取失败"];
//        }];
//    }
    
    
    // 非预览 : 获取非实时状态
    [[TXTicketHelper share]getNotRealData:deviceIds success:^(NSArray * _Nonnull NotRealTimeData_yxInfos, NSArray * _Nonnull NotRealTimeData_denoterTags, NSArray * _Nonnull NotRealDevicePortStatus) {

//            [UTMessageShow DismissGif];
        [self svgShowDataSet:NotRealTimeData_yxInfos DevicePortStatus:NotRealDevicePortStatus  denoterTags:NotRealTimeData_denoterTags];
    } failure:^{

//            [UTMessageShow ShowString:@"非实时状态获取失败"];
    }];
}


/** 初始化电压JS等级数据*/
- (void)svgVoltagesSetting
{
    
    NSArray *arr = [NSArray new];
    
//    NSArray *arr = [MDVoltages findAll];
    NSMutableArray *jsVoltages = [[NSMutableArray alloc] init];
    for(NSInteger i=0; i<arr.count; i++)
    {
        MDVoltages *md = arr[i];
        [jsVoltages addObject:@{@"color":md.color, @"voltlevelNames":@[md.graphName,md.name]}];
    }

    NSDictionary *dicValueToJS = @{@"1":jsVoltages,
                          @"0":@"254,254,254,1",
                          @"2":@"129,129,129,1",
                          @"3":@"0,255,255,1"
    };
    
    NSData *dataDenoter = [NSJSONSerialization dataWithJSONObject:dicValueToJS options:NSJSONWritingPrettyPrinted error:nil];
    NSString *paraStr_Denoter = [[NSString alloc] initWithData:dataDenoter encoding:NSUTF8StringEncoding];
    NSString *str_Denoter = [[TXTicketHelper share] noWhiteSpaceString:paraStr_Denoter];
    NSString * jsStr_Denoter = [NSString stringWithFormat:@"window.receiveMsgFromApp('%@')", str_Denoter];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                   {
        [self.webView evaluateJavaScript: jsStr_Denoter completionHandler:^(id _Nullable resp, NSError * _Nullable error) {

            if (error) {
                NSLog(@"receiveMsgFromApp初始化电压等级 注入失败：%@",error.description);
//                [UTMessageShow ShowString:@"加载电压失败"];
            }
        }];
    });
}

/** 批量设置svg图中的设备状态yxInfos、挂牌信息DevicePortStatus、端子带电状态denoterTags */
- (void)svgShowDataSet:(NSArray *)yxInfos DevicePortStatus:(NSArray *)DevicePortStatus denoterTags:(NSArray *)denoterTags
{
    
    __weak typeof(self) weakSelf = self;
    [[TXTicketHelper share]getLockDevice:[TXTicketHelper share].dicSelectSVG[@"fileId"] success:^(NSArray * _Nonnull arrLockDevice) {

        // 带锁定状态
        NSMutableArray *arrYXInfos_withLock = [[NSMutableArray alloc] init];
        for(NSInteger i=0; i<yxInfos.count ;i++)
        {
            NSMutableDictionary *dicYXInfo = yxInfos[i];
            NSString *deviceId = dicYXInfo[@"deviceId"];
            if([arrLockDevice containsObject:deviceId])
            {
                NSInteger value = [dicYXInfo[@"value"] integerValue];
                [dicYXInfo setValue:[NSString stringWithFormat:@"%ld",value + svg_lock_State_over] forKey:@"value"];
            }
            [arrYXInfos_withLock addObject:dicYXInfo];
        }
        // 处理设备状态数据
        [weakSelf SVGShow_yxInfos:arrYXInfos_withLock];
        [TXTicketHelper share].arrayYXData = arrYXInfos_withLock;
        
        // 处理端子带电状态数据
        [weakSelf SVGShow_DevicePortStatus:DevicePortStatus];

        
        // 处理挂牌信息
        [weakSelf SVGShow_denoterTags:denoterTags];
        
    } failure:^{

    }];
}


/** svg显示遥信信息*/
- (void)SVGShow_yxInfos:(NSArray *)yxInfos
{
    NSString *str_YX = [[TXTicketHelper share] makeJSstring_YXData:yxInfos];
    NSString * jsStrYX = [NSString stringWithFormat:@"window.initDevice('%@')", str_YX];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                   {
        [self.webView evaluateJavaScript: jsStrYX completionHandler:^(id _Nullable resp, NSError * _Nullable error) {

            if (error) {
                NSLog(@"initDevice设备状态 注入失败：%@",error.description);
//                [UTMessageShow ShowString:@"加设备状态载失败"];
            }
        }];
    });
}

/** svg显示端子带电状态信息*/
- (void)SVGShow_DevicePortStatus:(NSArray *)DevicePortStatus
{
    
    if(!DevicePortStatus || DevicePortStatus.count < 1){
        return;
    }
    
    
    NSString *str_DevicePortStatus = [[TXTicketHelper share] makeJSstring_DevicePortStatusData:DevicePortStatus];
    
    NSString * jsStr_DevicePortStatus = [NSString stringWithFormat:@"window.initTerminalColor('%@')", str_DevicePortStatus];
     dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                   {
        [self.webView evaluateJavaScript: jsStr_DevicePortStatus completionHandler:^(id _Nullable resp, NSError * _Nullable error) {

            if (error) {
                NSLog(@"initTerminalColor端子带电状态 注入失败：%@",error.description);
//                [UTMessageShow ShowString:@"加载带电状态失败"];
            }
        }];
    });
}

/** svg显示挂牌信息*/
- (void)SVGShow_denoterTags:(NSArray *)denoterTags
{
    if(denoterTags == nil ||  denoterTags.count < 1)
    {
        return;
    }
    NSString *str_denoterTags = [[TXTicketHelper share] makeJSstring_DenoterTags:denoterTags];
    NSString * jsStr_denoterTags = [NSString stringWithFormat:@"window.initDenoterTags('%@')", str_denoterTags];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                   {
        [self.webView evaluateJavaScript: jsStr_denoterTags completionHandler:^(id _Nullable resp, NSError * _Nullable error) {

            if (error) {
                NSLog(@"initDenoterTags端挂牌信息 注入失败：%@",error.description);
//                [UTMessageShow ShowString:@"加载挂牌信息失败"];
            }
        }];
    });
}


/** 原生唤起JS 返回来调原生方法（用于加载svg图片） */
- (void)RunNativeCallJS
{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^
                   {
        [self.webView evaluateJavaScript: wb_RunNativeCallJS completionHandler:^(id _Nullable resp, NSError * _Nullable error) {

            if (error) {
                NSLog(@"RunNativeCallJS 注入失败：%@",error.description);
            }
        }];
    });
}





#pragma mark - UI
// UI配置
- (void)UIconfig{
    
    self.isShowAarray = YES;
    self.selectView = [[SVGFileListView alloc] init];
    
    [self.view addSubview:self.selectView];
    [self.view addSubview:self.svgGPView];
    [self.view addSubview:self.centerView];
    [self.view addSubview:self.bottombView];
    
    
   
    [self initRightButtonWithTitle:@"隐藏图形列表"];
    
    [self.selectView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.view);
        make.top.mas_equalTo(self.view).offset(0);
        make.width.mas_equalTo([self selectViewWidth]);
        make.bottom.mas_equalTo(0);
    }];
    
    float SVGGPHeight = 0;
    if([[[Util share] getCurrentVC] isKindOfClass:[TicketCreateVC class]])
    {
        // 开票页面、置位页面   需要展示挂牌
        SVGGPHeight = 80;
    }else
    {
        // 预览页面挂牌页面不需要显示
        SVGGPHeight = 0;
    }
   
    float svgGPView_top = (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)? 64.5 : 20;
    [self.svgGPView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.selectView.mas_right).offset(3);
        make.top.mas_equalTo(self.view).offset(svgGPView_top);
        make.right.mas_equalTo(self.view);
        make.height.mas_equalTo(SVGGPHeight);
    }];
    
    [self.centerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.svgGPView.mas_bottom).offset(0);
        make.left.mas_equalTo(self.selectView.mas_right).offset(3);
        make.right.mas_equalTo(self.view);
        make.bottom.mas_equalTo(self.bottombView.mas_top);
    }];

    float bottombView_bottom = (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)? 0 : 8;
    // 底部按钮栏
    [self.bottombView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.selectView.mas_right);
        make.right.mas_equalTo(self.view);
        make.bottom.mas_equalTo(self.view).offset(-bottombView_bottom);
        make.height.mas_equalTo(45);
    }];
    
    [self createWebView];
}

/** 创建webview  防止JS多次绑定设备点击事件*/
- (void)createWebView
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.webView removeFromSuperview];
        self.webView = nil;

        [self.centerView addSubview:self.webView];
        [self.webView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.mas_equalTo(self.centerView);
        }];
    });

}

- (void)selectViewRow:(NSInteger)index
{
    dispatch_async(dispatch_get_main_queue(), ^{
        NSIndexPath *ip=[NSIndexPath indexPathForRow:index inSection:0];
        [self.selectView.tab selectRowAtIndexPath:ip animated:YES scrollPosition:UITableViewScrollPositionBottom];
    });
    
}

/** 返回svg图选择列表宽度*/
- (float)selectViewWidth
{
    if ([UIApplication sharedApplication].statusBarOrientation == UIDeviceOrientationLandscapeRight || [UIApplication sharedApplication].statusBarOrientation == UIDeviceOrientationLandscapeLeft) {
        //当前横屏
        
        if((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad))
        {
            return self.view.height *  0.4;
        }else
        {
            return self.view.height *  0.8;
        }
        
    } else {
        //当前竖屏
        if((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad))
        {
            return self.view.width *  0.4;
        }else
        {
            return self.view.width *  0.8;
        }
    }
}


#pragma mark - lazy load
- (UIView *)centerView {
    if (!_centerView) {
        _centerView = [[UIView alloc] init];
    }
    return _centerView;
}

- (SVGGPView *)svgGPView {
    if (!_svgGPView) {
        _svgGPView = [[SVGGPView alloc] init];
    }
    return _svgGPView;
}

- (UIView *)bottombView {
    if (!_bottombView) {
        _bottombView = [[UIView alloc] init];
    }
    return _bottombView;
}

- (WKWebView *)webView {
    
    if (!_webView) {
        // WKWebView的配置
        WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
        //是否支持JavaScript
        configuration.preferences.javaScriptEnabled = true;
        //不通过用户交互，是否可以打开窗口
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = YES;
        
        WKUserContentController *userContentController = [[WKUserContentController alloc] init];
        [userContentController addScriptMessageHandler:self name: wb_JSGetSVGDeviceID];
        [userContentController addScriptMessageHandler:self name: wb_JSClickDeviceInfo];
        [userContentController addScriptMessageHandler:self name: wb_JSClickGuapaiInfo];
        [userContentController addScriptMessageHandler:self name: wb_JSUnitClickMessage];
        [userContentController addScriptMessageHandler:self name: wb_JSLog];

        [userContentController addScriptMessageHandler:self name: wb_RunNativeCallJS];
        
        
        configuration.userContentController = userContentController;
        
        WKWebView *webView = [[WKWebView alloc]initWithFrame: CGRectZero configuration: configuration];
        _webView = webView;
        _webView.UIDelegate = self;
        _webView.navigationDelegate = self;
        NSString *path = [[NSBundle mainBundle] pathForResource:@"index" ofType:@"html"];
        NSURL* url = [NSURL fileURLWithPath:path];
        if(url){
            NSURLRequest* request = [NSURLRequest requestWithURL:url];
            _webView.configuration.allowsInlineMediaPlayback = YES;
            [_webView loadRequest:request];
        }else{
            NSLog(@"路径未找到%@",path);
        }
    }
    
    return _webView;
}



/** arrSVG*/
- (NSMutableArray *)arrSVG
{
    if(!_arrSVG)
    {
        _arrSVG = [[NSMutableArray alloc] init];
    }
    return _arrSVG;
}


@end

