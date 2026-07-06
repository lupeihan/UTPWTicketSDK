//
//  JsqOperateResult.m
//  jssdk
//
//  Created by lu peihan on 2025/4/24.
//
#import "JsqOperateResult.h"

@implementation JsqOperateResult
- (instancetype)initJsqOperateResult:(NSData *)contentData{
    self = [super init];
    if (self) {
        _rfid = [contentData subdataWithRange:NSMakeRange(0, 6)];
        _operateTime = [contentData subdataWithRange:NSMakeRange(6, 6)];
        [contentData getBytes:&_operateDeviceId range:NSMakeRange(12, 1)];
        [contentData getBytes:&_operResultDesHigh range:NSMakeRange(13, 2)];
        [contentData getBytes:&_operResultDesLow range:NSMakeRange(15, 1)];
        if ([contentData length] > 16) {
            [contentData getBytes:&_AVoltagePercentage range:NSMakeRange(16, 1)];
            [contentData getBytes:&_BVoltagePercentage range:NSMakeRange(17, 1)];
            [contentData getBytes:&_CVoltagePercentage range:NSMakeRange(18, 1)];
            [contentData getBytes:&_voltageCondition range:NSMakeRange(19, 1)];
            [contentData getBytes:&_calibrationValue range:NSMakeRange(20, 1)];
            [contentData getBytes:&_deviceType range:NSMakeRange(21, 1)];
        }
    }
    
    return self;
}
- (instancetype)initElectricCheckResult:(NSData *)contentData{
    self = [super init];
    if (self) {
        [contentData getBytes:&_AVoltagePercentage range:NSMakeRange(0, 1)];
        [contentData getBytes:&_BVoltagePercentage range:NSMakeRange(1, 1)];
        [contentData getBytes:&_CVoltagePercentage range:NSMakeRange(2, 1)];
        [contentData getBytes:&_voltageCondition range:NSMakeRange(3, 1)];
        [contentData getBytes:&_calibrationValue range:NSMakeRange(4, 1)];
        [contentData getBytes:&_deviceType range:NSMakeRange(5, 1)];
    }
    
    return self;
}
- (instancetype)initCalibrationResult:(NSData *)contentData{
    self = [super init];
    if (self) {
        [contentData getBytes:&_AVoltagePercentage range:NSMakeRange(0, 1)];
        [contentData getBytes:&_BVoltagePercentage range:NSMakeRange(1, 1)];
        [contentData getBytes:&_CVoltagePercentage range:NSMakeRange(2, 1)];
        [contentData getBytes:&_voltageCondition range:NSMakeRange(3, 1)];
        [contentData getBytes:&_calibrationValue range:NSMakeRange(4, 1)];
        [contentData getBytes:&_deviceType range:NSMakeRange(5, 1)];
        [contentData getBytes:&_calibrationResult range:NSMakeRange(6, 1)];
    }
    
    return self;
}
@end
