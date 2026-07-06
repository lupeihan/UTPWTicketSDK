
/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   DefineInterface.h
 生成日期：  16/8/4.
 作者：     卢沛翰
 文件说明： 网络请求URL定义文件
 修改人：
 修改日期：
 ****************************************************************************************/
#import "UIKit/UIKit.h"
#import "Foundation/Foundation.h"


#ifndef DefineInterface_h
#define DefineInterface_h

// 是否显示请求错误信息
static NSInteger const rIsRequestWrongMsg = 0;

// 图形维护APP
//static NSString *const rTXWHServer  = @"http://61.145.230.151:8880";
//static NSString *const rTXWHServer  = @"http://192.168.44.210:30000 ";

// 图形维护APP四楼演示
static NSString *const rTXWHServer  = @"http://192.168.44.199:30000";

// 图形维护APP token
//static NSString *const rTXWHServerToken  = @"61ea13fa0cf2546c2a7c6f97";

//配网云图应用手机APP后台服务目前已提供登录和自学的相关接口
//
//服务地址为：
//http://192.168.44.156:19093
//
// web
// http://192.168.59.148:18681/#/home    lupeihan   Yuntu2020
// 后台管理    admin   yuntu2020
//http://192.168.44.156:8088/pcmspftool/index.html#/login
// 兑换图形维护app
//https://store.utapp.cn/v1/app/abm/cc475d39-03de-486a-b99e-87e8bc72e364


//swagger
//手机APP服务swagger:   http://192.168.59.148:19093/swagger-ui/index.html#/
//锁控服务swagger: http://192.168.59.148:19099/swagger-ui/index.html#/
//地线服务swagger: http://192.168.59.148:19097/swagger-ui/index.html#/
//操作票服务swagger: http://192.168.59.148:19091/swagger-ui/index.html#/


// 合并景洪配网
//锁控服务 : http://192.168.59.106:18682/sk/swagger-ui/index.html#/
//配网服务:http://192.168.59.106:18682/czp/swagger-ui/index.html#/
//配网云图手机APP服务:http://192.168.59.106:18682/czpapp/swagger-ui/index.html#/



//    Client-Id,    来源于登记客户端的AppId
//
//    Client-Agent,     app
//
//    x-token,  用户token，登录返回
//
//    tenant-id  tenantId有接口获取


// 请求成功响应数据的 KEY(服务器写错单词，这里做统一KEY使用)
static NSString *const rKeySuccess = @"success";

// 请求数据成功
static NSInteger const rRqeuestSuccess = 1;
// 请求数据失败
static NSInteger const rRequestFail    = 0;
// 分页数据量(默认)
static NSString *const rPacketCount    = @"20";

// 请求异常（连接不上服务器）
static NSString *const rServerFail = @"连接服务器失败，请检查网络";

static NSString *const rCodeReLogin = @"401";

static NSInteger const RequestTimeOut    = 10;



//// 测试的服务器
//static NSString *const rDefaultServer                = @"http://192.168.45.35:18682";
//static NSString *const rDefaultSocket               = @"ws://192.168.45.35:8083";


// 新疆演示的服务器
//static NSString *const rDefaultServer                = @"http://192.168.59.33:18682";
//static NSString *const rDefaultSocket               = @"ws://192.168.69.29:8083";


// 四楼实验室演示地址（peiwang2 / 123456）
//static NSString *const rDefaultServer                = @"http://192.168.44.162:18682";
//static NSString *const rDefaultSocket               = @"ws://192.168.44.199:8083";



// 合并景洪 张涛的服务器
//static NSString *const rDefaultServer                = @"http://192.168.45.35:18682";
//static NSString *const rDefaultSocket               = @"ws://192.168.44.199:8083";


// 调试地线管理
//static NSString *const rDefaultServer                = @"http://192.168.59.203:19096";
//static NSString *const rDefaultSocket               = @"ws://192.168.44.156:8883";
// 演示
// http:
//static NSString *const rDefaultIP                = @"pw.utpf.cn";
//static NSString *const rDefaultPort              = @"8880";
//static NSString *const rDefaultServer                = @"http://pw.utpf.cn:8880";
//static NSString *const rDefaultSocket               = @"ws://pwmqtt.utpf.cn:8880";

// https:
//static NSString *const rDefaultIP                = @"pw.utpf.cn";
//static NSString *const rDefaultPort              = @"8443";
//static NSString *const rDefaultServer                = @"https://pw.utpf.cn:8443";
//static NSString *const rDefaultSocket               = @"ws://pwmqtt.utpf.cn:8880";

// 调试
//static NSString *const rDefaultServer                = @"http://192.168.59.148:19093";
//static NSString *const rDefaultSocket               = @"ws://192.168.44.156:8883";



// 云图后台给马来西亚
static NSString *const rDefaultServer                = @"http://39.108.136.254:18681";
static NSString *const rDefaultSocket               = @"ws://192.168.44.199:8083";


// 配网云图手机APP服务前缀
#define CZP_PREFIX @"/czpapp"
// 配网云图手机APP服务前缀
#define CZP_ONLY_PREFIX @"/czp"
// 锁控服务前缀
#define SK_PREFIX @"/sk"
// 地线管理服务前缀
#define DX_PREFIX @"/dx"




//░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░配网云图手机APP服务░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
#pragma mark - 登录
// 登录(POST)
#define rlogin_login [CZP_PREFIX stringByAppendingString:@"/login/login"]
// 注销(POST)
#define rlogin_logout          [CZP_PREFIX stringByAppendingString: @"/login/logout"]
// 是否在线(POST)
#define rlogin_online         [CZP_PREFIX stringByAppendingString: @"/login/online"]
// 贵阳南网获取token(POST)
#define rlogin_getAccessToken         [CZP_ONLY_PREFIX stringByAppendingString: @"/login/getAccessToken"]

#pragma mark - 厂区
// 通过token厂区信息（GET）
#define rtenant_getByToken          [CZP_PREFIX stringByAppendingString: @"/tenant/getByToken"]


#pragma mark - 操作票
// 获取指定操作票的所有钥匙操作项（GET）
#define rticket_queryKeyOpItems          [CZP_PREFIX stringByAppendingString: @"/ticket/queryKeyOpItems"]
// 获取指定操作票的所有操作项（GET）
#define rticket_queryOpItems          [CZP_PREFIX stringByAppendingString: @"/ticket/queryOpItems"]
// 操作项在线防误（GET）
#define rticket_executeOpItemfw          [CZP_PREFIX stringByAppendingString: @"/ticket/executeOpItemfw"]
// 获取当前任务（GET）
#define rticket_queryOpTicketPage          [CZP_PREFIX stringByAppendingString: @"/ticket/queryOpTicketPage"]
// 作废票（GET）
#define rticket_invalid          [CZP_PREFIX stringByAppendingString: @"/ticket/invalid"]
// 上传操作结果（POST）
#define rticket_uploadExecuteResult          [CZP_PREFIX stringByAppendingString: @"/ticket/uploadExecuteResult"]
// 传票（GET）
#define rticket_tokey          [CZP_PREFIX stringByAppendingString: @"/ticket/tokey"]
// 获取操作票的操作结果（GET）
#define rticket_getRetroData          [CZP_PREFIX stringByAppendingString: @"/ticket/getRetroData"]
// 保存操作票（POST）
#define rticket_save          [CZP_PREFIX stringByAppendingString: @"/ticket/save"]
// 获取操作票（GET）
#define rticket_getOpTicket          [CZP_PREFIX stringByAppendingString: @"/ticket/getOpTicket"]
// 票模拟成功（GET）
#define rticket_simulateSucess          [CZP_PREFIX stringByAppendingString: @"/ticket/simulateSucess"]
// 获取指定图形文件中的操作票设备（GET）
#define rticket_queryTicketDevices          [CZP_PREFIX stringByAppendingString: @"/ticket/queryTicketDevices"]


#pragma mark - 自学
// 获取用户菜单列表
#define rselfstudy_getMenuList          [CZP_PREFIX stringByAppendingString: @"/selfstudy/getMenuList"]
// 获取厂站信息（GET）
#define rselfstudy_getStation          [CZP_PREFIX stringByAppendingString: @"/selfstudy/getStation"]
// 获取指定页数的部门信息（GET）
#define rselfstudy_queryDeptPage          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryDeptPage"]
//获取指定页数的设备信息（GET）
#define rselfstudy_queryDevicePage          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryDevicePage"]
//获取指定页数的设备锁码信息（GET）
#define rselfstudy_queryDeviceRfidPage          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryDeviceRfidPage"]
// 获取指定页数的设备锁码信息(普通锁具)（GET）
#define rselfstudy_queryDeviceRfidPageCommon         [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryDeviceRfidPageCommon"]
// 获取指定页数的设备锁码信息（蓝牙锁具）（GET）
#define rselfstudy_queryDeviceRfidPageBlue         [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryDeviceRfidPageBlue"]
//获取指定页数的设备类型信息（GET）
#define rselfstudy_queryDeviceTypePage          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryDeviceTypePage"]
//获取指定页数的操作单元信息（GET）
#define rselfstudy_queryDrawUnitPage          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryDrawUnitPage"]
//获取所有操作单元信息（GET）
#define rselfstudy_getAllUnit          [SK_PREFIX stringByAppendingString: @"/device/getAllUnit"]
//获取指定页数的人员信息（GET）
#define rselfstudy_queryStaffPage          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryStaffPage"]
//获取指定页数的强制验单前导项信息（GET）
#define rselfstudy_queryYDLeadPage          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryYDLeadPage"]
// 获取电压等级
#define rselfstudy_queryVoltages          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryVoltages"]
// 获取钥匙类型
#define rselfstudy_queryKeyTypes          [CZP_PREFIX stringByAppendingString: @"/selfstudy/queryKeyTypes"]



// 修改用户密码(POST)
#define ruser_changePwd          [CZP_PREFIX stringByAppendingString: @"/user/changePwd"]
// 修改用户密码(POST)
#define ruser_resetPwd          [CZP_PREFIX stringByAppendingString: @"/user/resetPassword"]
// 重置用户密码(POST)
#define ruser_forgotPwd          [CZP_PREFIX stringByAppendingString: @"/user/forgotPswCheck"]



#pragma mark - 锁码
// 获取某设备对应的锁码信息(GET)
#define rrfid_queryDeviceRfid  [CZP_PREFIX stringByAppendingString: @"/rfid/queryDeviceRfid"]
// 上传锁码(POST)
#define rrfid_upload  [CZP_PREFIX stringByAppendingString: @"/rfid/upload"]
// 删除锁码(GET)
#define rrfid_delete  [CZP_PREFIX stringByAppendingString: @"/rfid/delete"]

#pragma mark - 模拟预演服务
// 创建断面（模拟预演） GET
#define rsimulation_createSnap  [CZP_PREFIX stringByAppendingString: @"/simulation/createSnap"]
// 删除断面（模拟预演） GET
#define rsimulation_deleteSnap  [CZP_PREFIX stringByAppendingString: @"/simulation/deleteSnap"]
// 新增挂牌信息（模拟预演）(POST）
#define rsimulation_addTag  [CZP_PREFIX stringByAppendingString: @"/simulation/addTag"]
// 删除挂牌信息（模拟预演）(POST）
#define rsimulation_deleteTag  [CZP_PREFIX stringByAppendingString: @"/simulation/deleteTag"]
// 模拟预演获取设备、挂牌数据、端子带电状态(POST）
#define rsimulation_getSimulationData  [CZP_PREFIX stringByAppendingString: @"/simulation/getSimulationData"]
// 模拟预演获取设备、挂牌数据 (POST）
#define rsimulation_getSimulationDeviceInfo  [CZP_PREFIX stringByAppendingString: @"/simulation/getSimulationDeviceInfo"]
// 模拟预演获取端子带电状态(POST）
#define rsimulation_getSimulationDevicePort  [CZP_PREFIX stringByAppendingString: @"/simulation/getSimulationDevicePort"]
// 更新遥信数据（模拟预演）(POST）
#define rsimulation_updateYx  [CZP_PREFIX stringByAppendingString: @"/simulation/updateYx"]


#pragma mark - 图形
// 获取默认的Svg图形内容
#define rgraphics_getDefaultSvg  [CZP_PREFIX stringByAppendingString: @"/graphics/getDefaultSvg"]
// 根据设备ID获取设备、挂牌数据(倒闸票、状态设置操作时的数据) POST
#define rgraphics_getOperatorData  [CZP_PREFIX stringByAppendingString: @"/graphics/getOperatorData"]
// 根据设备ID获取设备、挂牌数据(第一次加载图形、刷新图形的实时数据) POST
#define rgraphics_getRealTimeData  [CZP_PREFIX stringByAppendingString: @"/graphics/getRealTimeData"]
// 根据设备ID获取设备、挂牌数据、端子带电状态(第一次加载图形、刷新图形的实时数据)
#define rgraphics_getRealTimeDataAndDevicePort  [CZP_PREFIX stringByAppendingString: @"/graphics/getRealTimeDataAndDevicePort"]

// 获取SVG文件 (GET)
#define rgraphics_getSvg  [CZP_PREFIX stringByAppendingString: @"/graphics/getSvg"]
// 查询厂区所有图形文件 (GET)
#define rgraphics_queryAllFile  [CZP_PREFIX stringByAppendingString: @"/graphics/queryAllFile"]
// 查询下级树形结构列表，厂区-项目-（目录与文件） (GET)
#define rgraphics_queryTreeNodeByParentId  [CZP_PREFIX stringByAppendingString: @"/graphics/queryTreeNodeByParentId"]


#pragma mark - 拓扑
// 查询端子带电状态（实时拓扑着色，第一次加载图形、刷新图形的实时数据) POST
#define rtopo_executeDevicePortStatus  [CZP_PREFIX stringByAppendingString: @"/topo/executeDevicePortStatus"]
// 查询端子带电状态(非实时状态，倒闸票、状态设置操作时的数据) POST
#define rtopo_executeDevicePortStatusNotReal  [CZP_PREFIX stringByAppendingString: @"/topo/executeDevicePortStatusNotReal"]
// 执行配网倒闸防误判断(GET)
#define rtopo_executePwdzfw  [CZP_PREFIX stringByAppendingString: @"/topo/executePwdzfw"]
// 执行配网挂牌防误判断(GET)
#define rtopo_executePwgpfw  [CZP_PREFIX stringByAppendingString: @"/topo/executePwgpfw"]
// 执行配网摘牌防误判断(GET)
#define rtopo_executePwzpfw  [CZP_PREFIX stringByAppendingString: @"/topo/executePwzpfw"]


#pragma mark - 操作
// 初始化云图操作数据(开倒闸票、状态设置需要调用) GET
#define roperator_init  [CZP_PREFIX stringByAppendingString: @"/operator/init"]
// 新增挂牌信息（开倒闸票、状态设置更新挂牌，需要先执行拓扑防误判断） POST
#define roperator_addTag  [CZP_PREFIX stringByAppendingString: @"/operator/addTag"]
// 删除挂牌信息（开倒闸票、状态设置更新挂牌，需要先执行拓扑防误判断） GET
#define roperator_deleteTag  [CZP_PREFIX stringByAppendingString: @"/operator/deleteTag"]
// 更新遥信数据（开倒闸票、状态设置更新设备，需要先执行拓扑防误判断） POST
#define roperator_updateYx  [CZP_PREFIX stringByAppendingString: @"/operator/updateYx"]
// 关闭云图操作数据(结束倒闸票、状态设置需要调用) GET
#define roperator_close  [CZP_PREFIX stringByAppendingString: @"/operator/close"]
// 通过票ID更新实时数据(保存状态设置需要调用) GET
#define roperator_updateDeviceStateById  [CZP_PREFIX stringByAppendingString: @"/operator/updateDeviceStateById"]


#pragma mark - 术语
// 获取指定设备的调度术语 GET
#define rterm_getDispatchTerm  [CZP_PREFIX stringByAppendingString: @"/term/getDispatchTerm"]
// 获取指定设备的操作术语以及提示项 GET
#define rterm_getRunTimeTerm  [CZP_PREFIX stringByAppendingString: @"/term/getRunTimeTerm"]



//░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░锁控服务░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
// 获取数据版本
#define rGetDataVersion [SK_PREFIX stringByAppendingString:  @"/dataversion/getVersion"]

//  锁控任务 - 得到系统参数配置和用户的权限等信息 (GET)
#define rclient_getConfig [SK_PREFIX stringByAppendingString:  @"/client/getConfig"]
//  锁控任务 - 分页查询锁控任务 POST
#define rtask_queryTaskPageApp [SK_PREFIX stringByAppendingString:  @"/task/queryTaskPageApp"]
// 锁控任务 - 分页查询锁控任务操作项 GET
#define rtask_queryTaskQueryItemPage [SK_PREFIX stringByAppendingString:  @"/task/queryItemPage"]
// 锁控任务 - 根据票id获取锁控票 GET
#define rtask_getTaskEx [SK_PREFIX stringByAppendingString:  @"/task/getTaskEx"]
// 锁控任务 - 查询指定锁控任务下的操作项 GET
#define rtask_queryTaskQueryItems [SK_PREFIX stringByAppendingString:  @"/task/queryItems"]
// 锁控任务 - 添加锁控任务(包含操作项)，返回锁控任务ID  POST
#define rtask_saveTaskEx [SK_PREFIX stringByAppendingString: @"/task/saveTaskEx"]
// 锁控任务 - 修改锁控任务(包含操作项)  POST
#define rtask_updateTaskEx [SK_PREFIX stringByAppendingString: @"/task/updateTaskEx"]
// 锁控任务 - 删除锁控任务 GET
#define rtask_deleteTask [SK_PREFIX stringByAppendingString: @"/task/deleteTask"]
// 锁控任务 - 提交锁控任务, 成功返回时 data 的值为任务状态值  GET
#define rtask_commitTask [SK_PREFIX stringByAppendingString: @"/task/commitTask"]
// 锁控任务 - 审核锁控任务 POST
#define rtask_auditTask [SK_PREFIX stringByAppendingString:  @"/task/auditTask"]
// 锁控任务 - 锁控任务是否需要审核 GET
#define rtask_getNeedAudit   [SK_PREFIX stringByAppendingString: @"/task/getNeedAudit"]
// 锁控任务 - 获取人员的授权设备信息
#define rauthitem_queryStaffDevicePage          [SK_PREFIX stringByAppendingString: @"/authitem/queryStaffDevicePage"]  // 原：/selfstudy/queryStaffDevicePage

// 锁控任务 - 获取锁控任务关联的设备锁码
#define rtask_queryRfidList   [SK_PREFIX stringByAppendingString: @"/task/queryRfidList"]
// 锁控任务 - 根据操作人ID查询操作的设备
#define rtask_queryStaffDeviceByPage   [SK_PREFIX stringByAppendingString: @"/task/queryStaffDeviceByPage"]
// 锁控任务 - 锁控任务执行完成, 成功返回时 data 的值为任务状态值
#define rtask_finishTask   [SK_PREFIX stringByAppendingString: @"/task/finishTask"]
// 锁控任务 - 查询离站拍照内容  (GET)
#define rtask_queryLeaveInfos   [SK_PREFIX stringByAppendingString: @"/task/queryLeaveInfos"]
// 锁控任务 - 上传离站拍照内容, 在请求URL路径上添加taskId和itemId的内容 (POST)
#define rtask_uploadLeaveInfo   [SK_PREFIX stringByAppendingString: @"/task/uploadLeaveInfo"]
// 锁控任务 - 删除离站信息, （POST）
#define rtask_deleteLeaveInfo   [SK_PREFIX stringByAppendingString: @"/task/deleteLeaveInfo"]

//  分页查询指定操作单元下的设备
#define rdevice_queryDeviceOfDrawUnitId   [SK_PREFIX stringByAppendingString: @"/device/queryDeviceOfDrawUnitId"]

// 设备和操作单元 -新增设备锁码 (POST)
#define rdev_addRfid   [SK_PREFIX stringByAppendingString: @"/device/addRfid"]
// 设备和操作单元 -删除设备锁码(GET)
#define rdev_deleteRfid         [SK_PREFIX stringByAppendingString: @"/device/deleteRfid"]
// 设备和操作单元 -校准设备
#define rdev_adjustDevice         [SK_PREFIX stringByAppendingString: @"/device/adjustDevice"]
// 设备和操作单元 -获取单个设备（包括锁码列表，扩展属性列表）, 返回Result对象，当 success=true 时 data 值为 DeviceEx(GET)
#define rdev_getDeviceEx         [SK_PREFIX stringByAppendingString: @"/device/getDeviceEx"]
// 设备和操作单元 -手动闭锁(GET)
#define rdev_manualClose         [SK_PREFIX stringByAppendingString: @"/device/manualClose"]
// 设备和操作单元 -气体采集(GET)
#define rdev_collectData         [SK_PREFIX stringByAppendingString: @"/device/collectData"]
// 设备和操作单元 -分页获取设备遥测历史信息(GET)
#define rdev_queryDeviceHisPage         [SK_PREFIX stringByAppendingString: @"/device/queryDeviceHisPage"]
// 设备和操作单元 -分页获取设备信息(GET)
#define rdev_queryPage         [SK_PREFIX stringByAppendingString: @"/device/queryPage"]
// 设备和操作单元 -分页获取设备扩展属性信息(GET)
#define rdev_queryPropPage         [SK_PREFIX stringByAppendingString: @"/device/queryPropPage"]
// 设备和操作单元 -获取设备遥测值(GET)
#define rdev_queryProps         [SK_PREFIX stringByAppendingString: @"/device/queryProps"]
// 设备和操作单元 -分页获取设备锁码信息, 返回Result对象，当 success=true 时 data 值为 List<DeviceRfid>(GET)
#define rdev_queryRfidPage         [SK_PREFIX stringByAppendingString: @"/device/queryRfidPage"]
// 设备和操作单元 -分页模糊查询操作单元下的所有设备信息(GET)
#define rdev_queryTreeChildPage         [SK_PREFIX stringByAppendingString: @"/device/queryTreeChildPage"]
// 设备和操作单元 -分页获取设备信息(GET)
#define rdev_queryTreePage         [SK_PREFIX stringByAppendingString: @"/device/queryTreePage"]
// 设备和操作单元 -分页获取设备告警记录(GET)
#define rdev_queryWarnPage         [SK_PREFIX stringByAppendingString: @"/device/queryWarnPage"]
// 设备和操作单元 -遥控开锁(GET)
#define rdev_remoteOpen         [SK_PREFIX stringByAppendingString: @"/device/remoteOpen"]
// 设备和操作单元 -复归设备(GET)
#define rdev_reset         [SK_PREFIX stringByAppendingString: @"/device/reset"]
// 设备和操作单元 -修改设备 (POST)
#define rdev_updateDevice         [SK_PREFIX stringByAppendingString: @"/device/updateDevice"]
// 设备和操作单元 -修改设备地理坐标信息 (POST)
#define rdev_updateLngLat             [SK_PREFIX stringByAppendingString: @"/device/updateLngLat"]
// 设备和操作单元 -修改设备锁码 (POST)
#define rdev_updateRfid             [SK_PREFIX stringByAppendingString: @"/device/updateRfid"]
// 设备和操作单元 -修改设备的第二身份信息, 返回Result对象 (POST)
#define rdev_updateSecondInfo             [SK_PREFIX stringByAppendingString: @"/device/updateSecondInfo"]
// 设备和操作单元 -分页上传设备地理坐标信息, 参数list的值为 List<DeviceLngLat>, 返回Result对象 (POST)
#define rdev_uploadLngLat             [SK_PREFIX stringByAppendingString: @"/device/uploadLngLat"]
// 设备和操作单元 -上传设备锁码信息, 参数list的值为 List<DeviceRfid>, 返回Result对象 (POST)
#define rdev_uploadRfids             [SK_PREFIX stringByAppendingString: @"/device/uploadRfids"]
// 设备和操作单元 -查询指定设备的照片 (GET)
#define rdev_queryDevicePhotos             [SK_PREFIX stringByAppendingString: @"/device/queryDevicePhotos"]
// 上传设备照片内容（可传多张，不会覆盖之前的）, 在请求URL路径上添加deviceId内容 (POST)
#define rdev_uploadDevicePhotos             [SK_PREFIX stringByAppendingString: @"/device/uploadDevicePhotos"]
// 删除设备照片 (POST)
#define rdev_deletePhotos             [SK_PREFIX stringByAppendingString: @"/device/deletePhotos"]
// 设备和操作单元 - 上传设备锁码信息(不会覆盖), 参数list的值为 List<DeviceRfid> (POST)
#define rdev_uploadRfidList             [SK_PREFIX stringByAppendingString: @"/device/uploadRfidList"]

// 设备和操作单元 - 获取当前锁具状态(GET)
#define rdev_getLockStatus             [SK_PREFIX stringByAppendingString: @"/device/getLockStatus"]



#pragma mark - 锁控任务-操作记录
// 删除设备操作记录  GET
#define r_op_del [SK_PREFIX stringByAppendingString:  @"/op/del"]
// 分页获取操作记录  GET （作废）
#define r_op_queryPage [SK_PREFIX stringByAppendingString:  @"/op/queryPage"]
// 根据任务id分页获取操作记录 GET
#define r_op_queryPageForApp [SK_PREFIX stringByAppendingString:  @"/op/queryPageForApp"]
// 上传单个锁控操作记录  POST
#define r_op_save [SK_PREFIX stringByAppendingString:  @"/op/save"]
// 分页上传锁控操作记录  POST
#define r_op_upload [SK_PREFIX stringByAppendingString:  @"/op/upload"]



#pragma mark - 锁控任务-锁具异常记录
// 锁具异常的总条数
#define r_errorlog_queryLockErrorLogCount [SK_PREFIX stringByAppendingString:  @"/errorlog/queryLockErrorLogCount"]
// 分页查询锁具异常日志
#define r_errorlog_queryLockErrorLogPageApp [SK_PREFIX stringByAppendingString:  @"/errorlog/queryLockErrorLogPageApp"]
// 清除锁具异常
#define r_errorlog_solveLockError [SK_PREFIX stringByAppendingString:  @"/errorlog/solveLockError"]
// 上传单个锁具异常记录  POST
#define r_errorlog_uploadRfidError [SK_PREFIX stringByAppendingString:  @"/errorlog/uploadRfidError"]
// 上传多个锁具异常记录 POST
#define r_errorlog_uploadRfidErrors [SK_PREFIX stringByAppendingString:  @"/errorlog/uploadRfidErrors"]


//░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░地线服务░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
#pragma mark - 地线任务服务
// 完成地线任务 GET
#define rgroundwire_task_completeTask [DX_PREFIX stringByAppendingString: @"/groundwire/task/completeTask"]
// 删除地线任务（同时删除对应地线任务记录） GET
#define rgroundwire_task_delete [DX_PREFIX stringByAppendingString: @"/groundwire/task/delete"]
// 中止地线任务 GET
#define rgroundwire_task_forceCompleteTask [DX_PREFIX stringByAppendingString: @"/groundwire/task/forceCompleteTask"]
// 根据ID查询地线任务详情 GET
#define rgroundwire_task_getTaskInfoById [DX_PREFIX stringByAppendingString: @"/groundwire/task/getTaskInfoById"]
// 查询地线任务关联设备列表 GET
#define rgroundwire_task_queryDeviceList [DX_PREFIX stringByAppendingString: @"/groundwire/task/queryDeviceList"]
// 分页查询地线任务关联设备 GET
#define rgroundwire_task_queryDevicePage [DX_PREFIX stringByAppendingString: @"/groundwire/task/queryDevicePage"]
//   分页查询已完成的地线任务 GET
#define rgroundwire_task_queryFinishTaskPage [DX_PREFIX stringByAppendingString: @"/groundwire/task/queryFinishTaskPage"]
// 查询地线任务关联地线灯列表 GET
#define rgroundwire_task_queryLampList [DX_PREFIX stringByAppendingString: @"/groundwire/task/queryLampList"]
// 分页查询地线任务关联地线灯 GET
#define rgroundwire_task_queryLampPage [DX_PREFIX stringByAppendingString: @"/groundwire/task/queryLampPage"]
// 查询地线任务列表 GET
#define rgroundwire_task_queryTaskList [DX_PREFIX stringByAppendingString: @"/groundwire/task/queryTaskList"]
//  分页查询地线任务 GET
#define rgroundwire_task_queryTaskPage [DX_PREFIX stringByAppendingString:  @"/groundwire/task/queryTaskPage"]
//  分页查询待操作的地线任务 GET
#define rgroundwire_task_queryTodoTaskPage [DX_PREFIX stringByAppendingString:  @"/groundwire/task/queryTodoTaskPage"]
// 通过imei获取地线信息（GET）
#define rticket_getDxByImei          [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/getByImei"]

// 新增地线任务（包含挂接设备和地线灯信息） POST
#define rgroundwire_task_save [DX_PREFIX stringByAppendingString: @"/groundwire/task/save"]
// 编辑地线任务（包含挂接设备和地线灯信息）  POST
#define rgroundwire_task_update [DX_PREFIX stringByAppendingString: @"/groundwire/task/update"]
// 查询未完成任务关联设备
#define rgroundwire_task_queryNotCompleteTaskDeviceId [DX_PREFIX stringByAppendingString: @"/groundwire/task/queryNotCompleteTaskDeviceId"]



#pragma mark - 地线柜服务

// 删除地线柜 GET
#define rgroundwire_cabinet_delete [DX_PREFIX stringByAppendingString: @"/groundwire/cabinet/delete"]
// 根据ID查询地线柜 GET
#define rgroundwire_cabinet_getById [DX_PREFIX stringByAppendingString: @"/groundwire/cabinet/getById"]
// 查询地线柜列表 GET
#define rgroundwire_cabinet_queryList [DX_PREFIX stringByAppendingString: @"/groundwire/cabinet/queryList"]
// 分页查询地线柜 GET
#define rgroundwire_cabinet_queryPage [DX_PREFIX stringByAppendingString: @"/groundwire/cabinet/queryPage"]
// 新增地线柜 POST
#define rgroundwire_cabinet_save [DX_PREFIX stringByAppendingString: @"/groundwire/cabinet/save"]
// 编辑地线柜 POST
#define rgroundwire_cabinet_update [DX_PREFIX stringByAppendingString: @"/groundwire/cabinet/update"]


#pragma mark - 地线灯服务
// 删除地线灯 GET
#define rgroundwire_lamp_delete [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/delete"]
// 根据ID查询地线灯 GET
#define rgroundwire_lamp_getById [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/getById"]
// 查询可用的地线灯列表 GET
#define rgroundwire_lamp_queryActiveList [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/queryActiveList"]
// 查询地线灯列表 GET
#define rgroundwire_lamp_queryList [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/queryList"]
// 分页查询地线灯 GET
#define rgroundwire_lamp_queryPage [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/queryPage"]
//  分页查询地线灯和线夹 GET
#define rgroundwire_lamp_queryPageAndClip [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/queryPageAndClip"]
// 查询已取走地线灯列表 GET
#define rgroundwire_lamp_queryTakeAwayList [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/queryTakeAwayList"]
// 查询电压等级列表 GET
#define rgroundwire_lamp_queryVoltageList [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/queryVoltageList"]
// 新增地线灯 POST
#define rgroundwire_lamp_save [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/save"]
// 根据地线柜统计地线灯信息 GET
#define rgroundwire_lamp_statistics [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/statistics"]
// 地线灯解锁,(取地线和归还地线前调用) POST
#define rgroundwire_lamp_unLockLamps [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/unLockLamps"]
// 取消占用地线灯 GET
//#define rgroundwire_lamp_unUseLamp [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/unUseLamp"]
// 编辑地线灯  POST
#define rgroundwire_lamp_update [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/update"]
// 批量更新地线灯锁码 POST
#define rgroundwire_lamp_updateRfid [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/updateRfid"]
// 占用地线灯 GET
//#define rgroundwire_lamp_useLamp [DX_PREFIX stringByAppendingString: @"/groundwire/lamp/useLamp"]



#pragma mark - 地线任务记录服务
// 创建地线任务记录（挂接信息）   POST
#define rgroundwire_taskrecord_createHookRecord [DX_PREFIX stringByAppendingString: @"/groundwire/taskrecord/createHookRecord"]
// 删除地线挂接记录  GET
#define rgroundwire_taskrecord_deleteRecord [DX_PREFIX stringByAppendingString: @"/groundwire/taskrecord/deleteRecord"]
// 查询地线任务记录列表  GET
#define rgroundwire_taskrecord_queryRecordList [DX_PREFIX stringByAppendingString: @"/groundwire/taskrecord/queryRecordList"]
// 分页查询地线任务记录  GET
#define rgroundwire_taskrecord_queryRecordPage [DX_PREFIX stringByAppendingString: @"/groundwire/taskrecord/queryRecordPage"]
// 更新地线拆除记录（拆除信息，状态会自动变为已完成）  GET
#define rgroundwire_taskrecord_updateDismantleRecord [DX_PREFIX stringByAppendingString: @"/groundwire/taskrecord/updateDismantleRecord"]




#pragma mark - 采点服务
// 绑定采点数据  POST
#define rgroundwire_collectpoint_bindCollectPoint [DX_PREFIX stringByAppendingString: @"/groundwire/collectpoint/bindCollectPoint"]
// 根据设备ID查询采点信息  GET
#define rgroundwire_collectpoint_queryList [DX_PREFIX stringByAppendingString: @"/groundwire/collectpoint/queryList"]
// 分页查询采点信息  GET
#define rgroundwire_collectpoint_queryPage [DX_PREFIX stringByAppendingString: @"/groundwire/collectpoint/queryPage"]
// 取消绑定采点数据  GET
#define rgroundwire_collectpoint_unbindCollectPoint [DX_PREFIX stringByAppendingString: @"/groundwire/collectpoint/unbindCollectPoint"]


#pragma mark - （地线模块）配网云图数据服务
// 根据ID获取设备信息  GET
#define ryuntu_getDeviceById [DX_PREFIX stringByAppendingString: @"/yuntu/getDeviceById"]

// 根据ID获取设备业务信息（包含是否支持地线挂接信息和是否被地线任务占用）
#define ryuntu_getDeviceBoById [DX_PREFIX stringByAppendingString: @"/yuntu/getDeviceBoById"]



// 根据图形文件ID获取SVG数据  GET
#define ryuntu_getSvgByFileId [DX_PREFIX stringByAppendingString: @"/yuntu/getSvgByFileId"]
// 判断是否为地线挂接设备  GET
#define ryuntu_isGroundWireHookDevice [DX_PREFIX stringByAppendingString: @"/yuntu/isGroundWireHookDevice"]
// 获取所有的图形文件  GET
#define ryuntu_queryAllGraphFile [DX_PREFIX stringByAppendingString: @"/yuntu/queryAllGraphFile"]
// 查询操作单元下可挂接地线的设备  GET
#define ryuntu_queryGroundWireDeviceByDrawUnitId [DX_PREFIX stringByAppendingString: @"/yuntu/queryGroundWireDeviceByDrawUnitId"]
// 获取下级操作单元  GET
#define ryuntu_querySubDrawUnit [DX_PREFIX stringByAppendingString: @"/yuntu/querySubDrawUnit"]


#pragma mark - （地线模块）参数服务
// 系统使用的支持地线挂接的设备类型，多个值之间以英文逗号分隔
#define rparam_getUseGroundWireTypes [DX_PREFIX stringByAppendingString: @"/param/getUseGroundWireTypes"]

#pragma mark - （地线模块）设备类型服务
// 解锁地线是否需要判断地线任务存在
#define rdeviceType_queryList [DX_PREFIX stringByAppendingString: @"/deviceType/queryList"]


#pragma mark - （地线模块）地线日志服务
// 查询日志列表 GET
#define rgroundwire_warnlog_queryList [DX_PREFIX stringByAppendingString: @"/groundwire/warnlog/queryList"]
// 分页查询日志 GET
#define rgroundwire_warnlog_queryPage [DX_PREFIX stringByAppendingString: @"/groundwire/warnlog/queryPage"]

#pragma mark - （地线模块）地线任务照片服务
// 删除地线照片
#define rgroundwire_taskphoto_delete [DX_PREFIX stringByAppendingString: @"/groundwire/taskphoto/delete"]
// 根据ID查询照片
#define rgroundwire_taskphoto_getById [DX_PREFIX stringByAppendingString: @"/groundwire/taskphoto/getById"]
// 查询地线任务照片列表
#define rgroundwire_taskphoto_queryList [DX_PREFIX stringByAppendingString: @"/groundwire/taskphoto/queryList"]
// 分页查询地线任务照片
#define rgroundwire_taskphoto_queryPage [DX_PREFIX stringByAppendingString: @"/groundwire/taskphoto/queryPage"]
// 上传地线任务照片
#define rgroundwire_taskphoto_uploadPhoto [DX_PREFIX stringByAppendingString: @"/groundwire/taskphoto/uploadPhoto"]

#endif /* DefineInterface_h */




