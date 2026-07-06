/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   TXTicketHelper.h
 生成日期：2021/8/25.
 作者：     卢沛翰
 文件说明：  图形操作帮助类:存储、请求、计算等
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>



NS_ASSUME_NONNULL_BEGIN

@class TicketCreateVC;
//@class TicketPreviewVC;
@class ResetTicketVC;




@interface TXTicketHelper : NSObject


+ (TXTicketHelper *)share;


//@property (nonatomic,strong) TicketPreviewVC * __nullable obj_TicketPreviewVC;
@property (nonatomic,strong) TicketCreateVC * __nullable obj_TicketCreateVC;
@property (nonatomic,strong) ResetTicketVC * __nullable obj_ResetTicketVC;


@property (nonatomic,strong) NSArray *arrayYXData; // 遥信数据


@property (nonatomic,strong) NSString *SVGName;
@property (nonatomic,strong) NSDictionary *__nullable dicSelectSVG;



/** 记录当前选择的操作项，防误校验成功则暂存*/
@property (nonatomic,strong) NSDictionary *dicCurrentSelectItem;
/** 记录开票操作项列表*/
@property (nonatomic,strong) NSMutableArray *arrayItems;



// 分页请求用
@property (nonatomic,assign) NSInteger PageIndex;

/** 当前SVG图 设备ID和电压等级列表(每次加载SVG 重新赋值一次)
 * KEY:    deviceIds
 * VALUE:  voltlevel
 */
@property (nonatomic, strong) NSMutableDictionary *dicDeviceIDAndLevel;

/** （还原）初始化数据*/
- (void)initData;
// 清掉图形操作相关信息
- (void)clearSVGSaveInfo;

/** 挂牌按钮清单*/
- (NSArray *)GPListData;

#pragma mark - 数据查找
/** 查找SVG内容文本*/
- (NSString *)findSVGContent:(NSString *)temp_svgFileName;

/** 查找挂牌 SVG内容文本*/
- (NSString *)findGuapaiSVGContent;

/** 查找挂牌数据
 *  type: 挂牌类型
 */
- (NSDictionary *)findGuaPaiData:(NSString *)type;

/** 查找设备/端子 RGB
 * status： 状态值（0=无电，1=带电，2=接地，3=带电接地）
 * deviceID: 设备ID
 */
- (NSString *)find_Port_RGB:(NSInteger)status deviceID:(NSString *)deviceID ;



/** 查找设备状态*/
- (NSDictionary *)findDeviceStateByID:(NSString *)deviceID;


#pragma mark - 预览数据请求
/** 获取锁定设备
 * graphId 图形文件ID
 */
- (void)getLockDevice:(NSString *)graphId success:(void (^)(NSArray *arrLockDevice))success failure:(void (^)(void))failure;


/** 获取所选svg文件名  （本地无文件缓存，则请求获取；本地有文件缓存，则比较MD5，不一致情况下请求获取）*/
- (void)findSVGFileName:(NSDictionary *)data success:(void (^)(NSString *svgFileName))success failure:(void (^)(void))failure;


/** 获取预览数据（getRealTimeData +  executeDevicePortStatus ）
 * 成功回调：
 *  RealTimeData_yxInfos            遥信列表
 *  RealTimeData_denoterTags   挂牌列表
 *  DevicePortStatus                    设备端子信息  （ status状态，0=无电，1=带电，2=接地，3=带电接地; deviceId 设备ID; terminal 端子）
 */
- (void)getPreviewData:(NSArray *)arrayDeviceID success:(void (^)(NSArray *RealTimeData_yxInfos, NSArray *RealTimeData_denoterTags, NSArray *DevicePortStatus))success failure:(void (^)(void))failure;



#pragma mark - 开票、置位数据请求
/** 获取非实时数据（getOperatorData  +  executeDevicePortStatusNotReal ）
 * 成功回调：
 *  NotRealTimeData_yxInfos            非实时遥信列表
 *  NotRealTimeData_denoterTags   非实时挂牌列表
 *  NotRealDevicePortStatus             非实时设备端子信息  （ status状态，0=无电，1=带电，2=接地，3=带电接地; deviceId 设备ID; terminal 端子）
 */
- (void)getNotRealData:(NSArray *)arrayDeviceID success:(void (^)(NSArray *NotRealTimeData_yxInfos, NSArray *NotRealTimeData_denoterTags, NSArray *NotRealDevicePortStatus))success failure:(void (^)(void))failure;









#pragma mark - 拓扑防误判断请求
/** 执行配网倒闸防误判断*/
- (void)topoExecutePwdzfw:(NSDictionary *)data FWsuccess:(void (^)(void))FWsuccess FWFail:(void (^)( NSArray  *fwResult))FWFail  wrong:(void (^)(NSDictionary *wrong))wrong failure:(void (^)(void))failure;

/** 执行配网挂牌/摘牌防误判断
 * isGuaPai: YES 挂牌   NO摘牌
 */
- (void)topoGPfw:(NSDictionary *)data isGuaPai:(BOOL)isGuaPai FWsuccess:(void (^)(void))FWsuccess FWFail:(void (^)(NSArray *fwResult))FWFail  wrong:(void (^)(NSDictionary *wrong))wrong failure:(void (^)(void))failure;


#pragma mark - 操作
/** 初始化云图操作数据(开倒闸票、状态设置需要调用)
 * 参数：isSet 是否状态设置
 */
- (void)getOperatorInitIsStateSet:(BOOL)isStateSet success:(void (^)(void))success failure:(void (^)( NSString *msg ))failure;

/** 关闭云图操作数据(结束倒闸票、状态设置需要调用)
 * isSetStatus ： 是否状态设置
 */
- (void)getOperatorClose:(BOOL)isSetStatus success:(void (^)(void))success failure:(void (^)(void))failure;

/** 新增挂牌*/
- (void)addTag:(NSArray *)arrTag success:(void (^)(NSArray *arrAddTagSuccess))success failure:(void (^)(void))failure;


/** 删除挂牌信息*/
- (void)deleteTag:(NSString *)TagID success:(void (^)(void))success wrong:(void (^)(NSString *strMsg))wrong failure:(void (^)(void))failure;


/** 更新遥信数据*/
- (void)updateYX:(NSDictionary *)dic success:(void (^)(void))success failure:(void (^)(void))failure;

#pragma mark - 术语
/** 请求操作术语*/
- (void)requestRunTimeTerm:(NSDictionary *)parameters success:(void (^)(NSArray *arrRunTimeTerm))success wrong:(void (^)(NSDictionary *wrong))wrong failure:(void (^)(void))failure;


#pragma mark - 开票/状态设置保存
/** 开票/状态设置保存
 * isStateSet ：  YES状态设置  NO图形开票
 * ticketName： 票名（状态设置也当做票处理）
 */
- (void)saveTicket:(BOOL)isStateSet ticketName:(NSString *)ticketName success:(void (^)(NSDictionary *dicSuccess))success wrong:(void (^)(NSString *strMsg))wrong failure:(void (^)(void))failure;


#pragma mark - 开票数据组织
/** 找到非实时设备的状态 （摘牌需要用到） **/
//- (NSString *)findNotRealDeviceState:(NSString *)deviceID;

/** 找到提示项目
 * isBefore： 是：前置Before    否：后置After
 * dicItemBase：项内容 （提示项的数据组装，需要依赖项内容的部分字段）
 */
- (NSArray *)findTips:(NSArray *)termTips isBefore:(BOOL)isBefore dicItemBase:(NSDictionary *)dicItemBase;

/** 生成钥匙操作项（把提示项拆分 -请求用）
 *  isStateSet：是否状态设置。 状态设置不需要生成tips数据
 */
- (NSArray *)makeKeyOperItem:(BOOL)isStateSet;


/** 组织下传到 JS 的遥信数据*/
- (NSString *)makeJSstring_YXData:(NSArray *)yxInfos;
/** 组织下传到 JS 的端子带电状态数据*/
- (NSString *)makeJSstring_DevicePortStatusData:(NSArray *)DevicePortStatus;
/** 组织下传到 JS 的挂牌数据*/
- (NSString *)makeJSstring_DenoterTags:(NSArray *)denoterTags;


/** 设备电压值记录*/
- (void)deviceWithVoltlevelSetting:(NSArray *)arrayData;

/** 去空格 处理传递给JS的字符串*/
- (NSString *)noWhiteSpaceString:(NSString *)newString;


@end

NS_ASSUME_NONNULL_END




///** 请求：获取设备实时状态 预览状态/置位状态调用GetDeviceInfoByPage2 开票状态调用 GetGraphSBState*/
//- (void)GetCurrentDeviceStatus:(NSString *)stationNo fileNo:(NSString *)fileNo success:(void (^)(NSArray * arrayStatus))success failure:(void (^)(void))failure;
//
///** 设备变位请求请求*/
//- (void)DeviceChange:(NSDictionary *)dicDeviceSelect resultBlock:(void (^)(BOOL IsSucess, NSString *Message))resultBlock;
//
//
//#pragma mark - 数据存取
///** 单个保存操作项*/
//- (void)saveItem:(NSDictionary *)dicItem;
//
///** 处理推送获取到的操作项，用于显示*/
//- (void)makeItemListFromWebSocket:(NSArray *)items;
//
///** 去空格 处理传递给JS的字符串*/
//- (NSString *)noWhiteSpaceString:(NSString *)newString;
//

//
///** 查找设备 MainType 传值JS用*/
//- (NSString *)findDeviceMainTypeData;
//
//#pragma mark - 退出状态
///** 退出开票*/
////- (void)endCreateTicket;
///** 退出置位状态*/
//- (void)endStateSet;
//
//
//#pragma mark - 推送逻辑处理
///** 进入开票状态*/
//- (void)wsCreateTicket:(NSDictionary *)dicSVGSelect;
//
///** 切换svg图片，回调是否需要推送（开票、置位状态下需要推送，预留状态不需要推送）*/
//- (void)wsChangeSVG:(NSDictionary *)dicSVGSelect wsNeedBlock:(void (^)(BOOL wsNeed))wsNeedBlock;
//
///** 退出开票 （退出类型：0，作废票(TaskName传"")；1，保存票）*/
//- (void)wsExitTicket:(NSInteger)ExitType TaskName:(NSString *)TaskName;
//
///** 开始状态设置请求*/
//- (void)wsStartStateSet:(NSDictionary *)dicSVGSelect;
//
///** 退出状态设置状态*/
//- (void)wsQuitStateSet;
//
///** 防误校验*/
//- (void)wsFWRequest:(NSDictionary *)dicDeviceSelect;
//
///** 获取操作项列表*/
//- (void)wsItemList;
//
///** 操作回步*/
//- (void)wsStepBack;
//
///** 设备变位请求请求*/
//- (void)wsDeviceChange:(NSDictionary *)dicDeviceSelect;
