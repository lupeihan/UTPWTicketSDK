/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BaseTicketVC.h
 生成日期：  2021/7/16
 作者：     甘浩旻
 文件说明： 开票基础视图
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BaseViewController.h"
#import <WebKit/WebKit.h>

#import "TXTicketHelper.h"
#import "SVGFileListView.h"
#import "SVGGPView.h"





NS_ASSUME_NONNULL_BEGIN





@interface BaseTicketVC : BaseViewController


// 挂牌
@property (strong, nonatomic)  SVGGPView *svgGPView;
// 文件列表
@property (strong, nonatomic)  SVGFileListView *selectView;
// 显示底部操作按钮
@property (strong, nonatomic) UIView *bottombView;
// 中间视图
@property (strong, nonatomic) UIView *centerView;
// 显示svg
@property (strong, nonatomic) WKWebView *_Nullable webView;



/** SVG文件列表*/
@property (strong, nonatomic) __block NSMutableArray *arrSVG;






/** 重新加载页面*/
- (void)reLoadPage;

/** 更新SVG设备实时状态*/
- (void)updateSVGDeviceState;


/** 批量设置svg图中的设备状态yxInfos、端子带电状态DevicePortStatus、挂牌信息
 */
- (void)svgShowDataSet:(NSArray *)yxInfos DevicePortStatus:(NSArray *)DevicePortStatus denoterTags:(NSArray *)denoterTags;



/** svg显示挂牌信息*/
- (void)SVGShow_denoterTags:(NSArray *)denoterTags;

/** 根据接线图名称查找并切换显示接线图*/
- (void)searchAndChangeSVG:(NSString *)svgName;



- (void)userContentController:(nonnull WKUserContentController *)userContentController didReceiveScriptMessage:(nonnull WKScriptMessage *)message;


@end

NS_ASSUME_NONNULL_END
