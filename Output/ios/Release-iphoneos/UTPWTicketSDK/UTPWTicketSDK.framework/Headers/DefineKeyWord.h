/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   DefineKeyWord.h
 生成日期：  16/11/11.
 作者：     卢沛翰
 文件说明： 项目运用到的关键词定义
 修改人：
 修改日期：
 ****************************************************************************************/


#ifndef DefineKeyWord_h
#define DefineKeyWord_h


typedef NS_ENUM (NSInteger, SwitchingTaskOperatorMode){
    Normal    = 0x00,  // 正常操作
    Remote    = 0x10,  // 监控（也称远方或者盘面)操作
    Repeat    = 0x20,  // 重复操作
    Error     = 0x40,  // 走错间隔
    Skip      = 0x80,  // 跳步
    NoOperate = 0xA0,  // 未操作
    Break     = 0xB0,  // 中止操作
    Delete    = 0xC0,  // 清票操作
    Reset     = 0xD0,  // 复位操作
};


// 开票SVG设备锁定状态 > 1000
#define svg_lock_State_over 1000

// 默认SVG文件名称
#define DefaultSVGFile @"DefaultSVGFile"


// 锁控操作类型
#define opType_None @"None"
#define opType_Taske @"Task"
#define opType_Authorize @"Authorize"
#define opType_Urgent @"Urgent"
#define opType_Other       @"Other"  // 其他
#define opType_None_str @"未知类型"
#define opType_Taske_str @"任务解锁"
#define opType_Authorize_str @"授权解锁"
#define opType_Urgent_str @"紧急解锁"
#define opType_Other_str      @"其他"  // 其他


// 《图形操作》JS 方法定义
// JS 回调设备ID列表
#define wb_JSGetSVGDeviceID @"jsGetSVGDeviceID"
// JS 回调点击的设备信息jsClickDeviceInfo
#define wb_JSClickDeviceInfo @"jsClickDeviceInfo"
// JS 回调点击的挂牌信息jsClickGuapaiInfo
#define wb_JSClickGuapaiInfo @"jsClickGuapaiInfo"
// JS 回调点击切换接线图
#define wb_JSUnitClickMessage @"jsUnitClickMessage"
// 打印JS日志
#define  wb_JSLog @"iOSLogger"
// JS回调原生传SVG文件数据到JS(加载SVG文件用)
#define  wb_NativePassValueToJS_LoadSVGData @"nativePassValueToJS_LoadSVGData"
// 原生唤起JS调用原生(加载SVG文件用)
#define  wb_RunNativeCallJS @"window.runNativeCallJS();  "




// 《图形操作》开票/置位，添加操作项的方式
// 添加操作项类型KEY
#define AddItemType_KEY @"AddItemTypeKEY"
// 普通设备操作
#define AddItem_Normal @"AddItemNormal"
// 挂牌
#define AddItem_AddTag @"AddItemAddTag"
// 摘牌
#define AddItem_DelTag @"AddItemDelTag"


// 倒闸票状态
#define state_None @"None"             //
#define state_New @"New"               // 新建
#define state_Flowing @"Flowing"       // 流动
#define state_Executing @"Executing"   // 执行
#define state_Finish @"Finish"         // 完成
#define state_Abort @"Abort"           // 中止
#define state_Invalid @"Invalid"       // 无效

#define state_SimulateSucess @"SimulateSucess" // 模拟完成（MQTT使用）


// 倒闸操作票  opResult 说明
#define opResult_None @"None"             // (-1)无
#define opResult_Normal @"Normal"             // 正常操作
#define opResult_Remote @"Remote"             // 监控（也称为远方或者盘面）操作
#define opResult_Repeat @"Repeat"             // 重复操作
#define opResult_Error @"Error"             // 走错间隔
#define opResult_Skip @"Skip"             // 跳步
#define opResult_NoOperate @"NoOperate"             // 未操作
#define opResult_Break @"Break"             // 中止操作
#define opResult_Delete @"Delete"             // 清票操作
#define opResult_Reset @"Reset"             // 复位操作，如对电控锁的复位操作



// 挂牌1  摘牌0
#define DenoterTag_GuaPai @"1"
#define DenoterTag_ZhaiPai @"0"

// 请求操作术语：挂牌0  摘牌1
#define DenoterTag_GuaPai_RunTimeTerm @"0"
#define DenoterTag_ZhaiPai_RunTimeTerm @"1"


// MDDZKeyItem 的 operType定义
#define OperType_Tips  0     // 提示项
#define OperType_Operate 1  // 操作项


// MDDZItems 的 itemType定义
#define ItemType_Operate  @"Operate" // 操作项（解锁/验电）
#define ItemType_Tips @"Tips"  // 提示项
#define ItemType_DenoterTag @"DenoterTag"  // 挂牌


// 倒闸操作记录 操作结果 opResult
#define JSQ_opResult_Error @"16" // 0X10 走错间隔
#define JSQ_opResult_SkipSuccess @"65" // 0X41 跳步成功
#define JSQ_opResult_SkipFail @"66" // 0X42 跳步失败
#define JSQ_opResult_Tips @"32" // 0X20 正常操作(提示项)

// 倒闸操作记录 操作结果 rfidProperty_None
#define JSQ_rfidProperty_None @"-1" //  跳步、提示项、走错间隔   传-1


// 锁码操作类型是否上传
// 0 - 未上传
#define OperationType_UnUpload        0
// 1 - 已上传
#define OperationType_Upload          1


// 锁控任务审核状态： None, Audit, Pass, Reject
#define SKTaskAudit_None @"None"
#define SKTaskAudit_Audit @"Audit"
#define SKTaskAudit_Pass @"Pass"
#define SKTaskAudit_Reject @"Reject"

// 锁控任务状态： None, New, Audit, Execute, Finish
#define SKTaskState_None @"None"
#define SKTaskState_New @"New"
#define SKTaskState_Audit @"Audit"
#define SKTaskState_Execute @"Execute"
#define SKTaskState_Finish @"Finish"


// 锁控开票：设备选择类型    设备：Device   单元：Unit
#define deviceCls_Device @"Device"
#define deviceCls_Unit @"Unit"
#define deviceCls_Device_Str @"设备"
#define deviceCls_Unit_Str  @"单元"



// 锁码任务锁具操作类型
// 0 蓝牙锁具
#define SKTask_LockType_BlueLock        0
// 1 普通锁具
#define SKTask_LockType_CommonLock          1



// 蓝牙锁状态
// 蓝牙锁状态 - 打开
#define BleLockOpenState @"1"
// 蓝牙锁状态 - 关闭
#define BleLockCloseState @"0"
// 蓝牙锁舌状态状态 - 打开
#define BleLockBoltOpenState @"1"
// 蓝牙锁锁舌状态状态 - 关闭
#define BleLockBoltCloseState @"0"
// 蓝牙锁锁门状态状态 - 打开
#define BleLockDoorOpenState @"1"
// 蓝牙锁门状态状态 - 关闭
#define BleLockDoorCloseState @"0"




// 锁控任务名字长度限制
#define JSQ_TaskName_limit 20
// 锁控任务审批意见长度限制
#define JSQ_Authid_limit 50


// 锁码固定长度12位
#define RFID_Length 12



// 门锁分类 - 防误类
#define Category_FW @0
// 门锁分类 - 门锁类
#define Category_MS @1


// RFID为000000000000 获取不到锁码
#define LockNO_Zero @"000000000000"


// 是否需要授权审批
#define JSQTask_IsNeedAudit_YES @1
#define JSQTask_IsNeedAudit_NO @0

//  是否需要临时授权任务相关的设备，支持在线解锁（不需要开票）
#define JSQTask_OnlineUnlock_YES @1
#define JSQTask_OnlineUnlock_NO @0

// 临时授权状态
// 0 - 未审核
#define AuthState_UnAuth        0
#define AuthState_UnAuthStr     @"0"
// 1 - 审核通过
#define AuthState_Pass          1
#define AuthState_PassStr       @"1"
// 2 - 审核未通过
#define AuthState_UnPass        2
#define AuthState_UnPassStr    @"2"


// 登录状态 - - - - - - - - - - - - - - -
// @0 - 未登录
#define LoginState_UnLogin          @0
// @1 - 登录
#define LoginState_Login            @1

// @0 - 不是首次登录
#define LoginState_NOFirst_Login            @0
// @1 - 首次登录
#define LoginState_First_Login            @1



// 设备操作类型权限
#define deviceType_BleYdUnlock @"BleYdUnlock" // 蓝牙验电解锁
#define deviceType_BlueOp @"BlueOp" // 蓝牙操作
#define deviceType_Call @"Call" // 电话
#define deviceType_Locate @"Locate" // 定位
#define deviceType_ManualClose @"ManualClose" // 手动闭锁
#define deviceType_Navigate @"Navigate" // 导航
#define deviceType_RemoteOp @"RemoteOp" // 遥控操作
#define deviceType_Reset @"Reset" // 复归
#define deviceType_SecondId @"SecondId" // 工井ID
#define deviceType_ThreeAxis @"ThreeAxis" // 三轴校准
#define deviceType_CollectData @"CollectData" // 采集气体浓度

#define deviceType_BleYdUnlock_str  @"蓝牙验电解锁"
#define deviceType_BlueOp_str       @"蓝牙操作"
#define deviceType_Call_str         @"电话"
#define deviceType_Locate_str       @"定位"
#define deviceType_ManualClose_str  @"手动闭锁"
#define deviceType_Navigate_str     @"导航"
#define deviceType_RemoteOp_str     @"遥控操作"
#define deviceType_Reset_str        @"复归"
#define deviceType_SecondId_str     @"工井ID"
#define deviceType_ThreeAxis_str    @"三轴校准"
#define deviceType_CollectData_str    @"采集气体浓度"



// 蓝牙相关 - - - - - - - - - - - - - - - -
// 未找到默认蓝牙电子钥匙
#define NODefaultBleConnect @"未找到默认电子钥匙"
#define BleConnectFail @"电子钥匙连接失败"
#define BleConnectTimeOut @"钥匙连接超时"

// E匙通操作记录分段值 - 蓝牙回传操作记录，每96帧数据为一段；每到96帧，需要再发送一次link，以前遗留下来的设计思想
#define EstRecordSection 96



//数据同步成功消息
#define SYNCDataSucess @"SYNCDataSucess"


// 蓝牙收发报文记录存储文件路径
#define bleRecordPath [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject] stringByAppendingPathComponent:@"framedata.text"]


#endif /* DefineKeyWord_h */
