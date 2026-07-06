//
//  KeyOpItem.h
//  jssdk
//
//  Created by lu peihan on 2025/4/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface KeyOpItem : NSObject


@property (nonatomic,strong) NSString *ticketId;
@property (nonatomic,strong) NSString *itemId;

@property (nonatomic,strong) NSString *authPassWord;
@property (nonatomic,strong) NSString *danger;  // 危险点
@property (nonatomic,strong) NSString *deviceId;
@property (nonatomic,strong) NSString *deviceName;  // 设备名称


@property (nonatomic,strong) NSString *dnbsKey ;  // 闭锁属性
@property (nonatomic,strong) NSString *finishTime; // 操作时间
@property (nonatomic,strong) NSString *measure; // 控制措施
@property (nonatomic,strong) NSString *opDesc; // 操作描述
@property (nonatomic,strong) NSString *Operator; // 操作人operator = "\U6768\U5bb6\U624d";
@property (nonatomic,strong) NSString *skipPassword; // 跳步授权密码
@property (nonatomic,strong) NSString *tempHint;
@property (nonatomic,strong) NSString *operatorId; // 操作人ID
@property (nonatomic,strong) NSString *toLocalPassword; // 转就地操作授权密码

//@property (nonatomic,strong) NSString *rfidList; // 锁码（字典数组转字符串保存）

@property (nonatomic,assign) NSInteger finished; // 是否已操作
@property (nonatomic,assign) NSInteger fromState; // 操作前状态
@property (nonatomic,assign) NSInteger sequence; // 执行顺序
@property (nonatomic,assign) NSInteger descInfo; // 项描述信息 2字节、先高后低
@property (nonatomic,assign) NSInteger matrixCode; // 内码
@property (nonatomic,assign) NSInteger operType; // 操作类型   解锁器规约 0: 提示项   1：操作项 ；  1D规约：-1
@property (nonatomic,assign) NSInteger toKey;  // 是否已传票
@property (nonatomic,assign) NSInteger toPrint; // 是否已打印
@property (nonatomic,assign) NSInteger toState; // 操作后状态

@property (nonatomic,strong) NSString *opitemType; // 操作类型



// 基础属性
//@property (nonatomic, copy) NSString *ticketId;
//@property (nonatomic, copy) NSString *itemId;
//@property (nonatomic, assign) NSInteger sequence;
//@property (nonatomic, assign) NSInteger matrixCode;
//@property (nonatomic, copy) NSString *deviceId;
//@property (nonatomic, copy) NSString *deviceName;
@property (nonatomic, copy) NSString *appDeviceDesc;
//@property (nonatomic, copy) NSString *opDesc;

// 状态与操作类型
//@property (nonatomic, assign) NSInteger fromState;
//@property (nonatomic, assign) NSInteger toState;
//@property (nonatomic, copy) NSString *dnbsKey;
//@property (nonatomic, assign) NSInteger operType;
//@property (nonatomic, assign) BOOL toKey;
//@property (nonatomic, assign) BOOL toPrint;
//@property (nonatomic, assign) BOOL finished;
//@property (nonatomic, strong) NSDate *finishTime;

// 权限与描述
//@property (nonatomic, copy) NSString *operatorId;
@property (nonatomic, copy) NSString *operator;
//@property (nonatomic, copy) NSString *authPassWord;
//@property (nonatomic, copy) NSString *skipPassword;
//@property (nonatomic, copy) NSString *toLocalPassword;
//@property (nonatomic, assign) NSInteger descInfo;

// 设备与安全信息
//@property (nonatomic, copy) NSString *danger;
//@property (nonatomic, copy) NSString *measure;
@property (nonatomic, copy) NSString *cabinetId;
@property (nonatomic, assign) NSInteger dxNo;
@property (nonatomic, copy) NSString *dxImei;
@property (nonatomic, copy) NSString *targetDevice;

// 集合类型
@property (nonatomic, strong) NSArray *rfidList; // 需根据实际元素类型定义泛型

// 类型标识符
@property (nonatomic, assign) NSInteger mainType;
@property (nonatomic, assign) NSInteger subType; // 需确认类型是否兼容:ml-citation{ref="1,5" data="citationList"}
@property (nonatomic, copy) NSString *opItemType;
@property (nonatomic, copy) NSString *graphId;

// 指示灯控制
@property (nonatomic, copy) NSString *pilotLampId;
@property (nonatomic, assign) NSInteger pilotLampState;

// 上传标识
@property (nonatomic, assign) NSInteger needUploadRfid;
@property (nonatomic, assign) BOOL needUploadPilot;

@end

NS_ASSUME_NONNULL_END
