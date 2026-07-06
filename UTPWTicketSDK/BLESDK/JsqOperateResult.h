//
//  JsqOperateResult.h
//  jssdk
//
//  Created by lu peihan on 2025/4/24.
//

#import <Foundation/Foundation.h>

@interface JsqOperateResult : NSObject
/** rfid 6byte*/
@property (nonatomic,strong) NSData *rfid;
/** 操作时间 6byte*/
@property (nonatomic,strong) NSData *operateTime;
/** 操作设备ID 1byte*/
@property (nonatomic,assign) NSInteger operateDeviceId;
/** 操作结果描述高2字节(操作属性) - 锁具操作描述自己后2个字节  2byte*/
@property (nonatomic,assign) NSInteger operResultDesHigh;
/** 操作结果描述低1字节(操作属性) - 高4位：操作类型描述   低4位：操作结果描述*/
@property (nonatomic,assign) NSInteger operResultDesLow;
/** 当前操作票序号*/
@property (nonatomic,assign) NSInteger curSerialNumber;
/** A项电压百分比1字节*/
@property (nonatomic,assign) NSInteger AVoltagePercentage;
/** B项电压百分比1字节*/
@property (nonatomic,assign) NSInteger BVoltagePercentage;
/** C项电压百分比1字节*/
@property (nonatomic,assign) NSInteger CVoltagePercentage;
/** 电压状态1字节*/
@property (nonatomic,assign) NSInteger voltageCondition;
/** 标定值1字节*/
@property (nonatomic,assign) NSInteger calibrationValue;
/** 设备类型1字节*/
@property (nonatomic,assign) NSInteger deviceType;
/** 标定结果1字节*/
@property (nonatomic,assign) NSInteger calibrationResult;

- (instancetype)initJsqOperateResult:(NSData *)contentData;
- (instancetype)initElectricCheckResult:(NSData *)contentData;
- (instancetype)initCalibrationResult:(NSData *)contentData;
@end
