//
//  JsqLockOperDescHelper.h
//  UTMobileProject
//
//  Created by fangny on 04/12/2018.
//  Copyright © 2018 wujunyang. All rights reserved.
//

#import <Foundation/Foundation.h>
typedef NS_ENUM(NSUInteger, JsqLockType){
    
    /// <summary>
    /// 机械锁
    /// </summary>
    JXS = 0x01,
    /// <summary>
    /// 电编码锁
    /// </summary>
    DBMS = 0x02,
    /// <summary>
    /// 电控锁
    /// </summary>
    DKS = 0x03,
    /// <summary>
    /// 单向电控锁
    /// </summary>
    DXDKS = 0x04,
    /// <summary>
    /// GSN2验电
    /// </summary>
    GSN2 = 0x05,
    /// <summary>
    /// 无源验电
    /// </summary>
    WYYD = 0x06,
    /// <summary>
    /// 有源验电
    /// </summary>
    YYYD = 0x07,
    /// <summary>
    /// 超级防空锁
    /// </summary>
    CJFKS = 0x08,
    /// <summary>
    /// 反馈式电编码锁
    /// </summary>
    FKSDBMS = 0x09,
    /// <summary>
    /// 智能锁具
    /// </summary>
    ZNSJ = 0x0A,
    /// <summary>
    /// 智能压板
    /// </summary>
    ZNYB = 0x0B,
    /// <summary>
    /// 有源电位置检测
    /// </summary>
    YYDWZJC = 0x0C,
    /// <summary>
    /// 无源电位置检测
    /// </summary>
    WYDWZJC = 0x0D,
    /// <summary>
    /// 机械锁+电编码锁
    /// </summary>
    JXSDBMS = 0x0E,
    /// <summary>
    /// 电编码锁2H
    /// </summary>
    DBMS2H = 0x0F,
    /// <summary>
    /// 电编码锁3H
    /// </summary>
    DBMS3H = 0x10,
    /// <summary>
    /// 无线锁-电编码锁
    /// </summary>
    WXSDBMS = 0x12,
    /// <summary>
    /// 无线锁-机械锁
    /// </summary>
    WXSJXS = 0x13,
    /// <summary>
    /// 无线锁-高压带电显示闭锁装置(GSN2L)
    /// </summary>
    WXSGSN2L = 0x14,
    /// <summary>
    /// 无线智能面板锁
    /// </summary>
    WXZNMBS = 0x15,
    /// <summary>
    /// 无线智能防火门锁
    /// </summary>
    WXZNFHMS = 0x16,
    /// <summary>
    /// 智能户外门锁
    /// </summary>
    ZNMBS = 0x17,
    /// <summary>
    /// GSN2E  
    /// </summary>
//    ZNFHMS = 0x18,
    GSN2E = 0x18,
    /// <summary>
    /// GSN2验电器
    /// </summary>
    GSN2YDQ = 0x19,
    /// <summary>
    /// 无线锁-外装式智能门锁
    /// </summary>
    WXSWZSZNMS = 0x1A,
    /// <summary>
    /// 电子标签
    /// </summary>
    DZBQ = 0x1B,
    /// <summary>
    /// 无线锁-带闭锁机械锁
    /// </summary>
    WXDBSJXS = 0x1C,
    /// <summary>
    /// 双杆外装置门锁
    /// </summary>
    SGWZNMS = 0x1D,
    /// <summary>
    /// 状态检测和验电二合一
    /// </summary>
    GSN2DJ = 0x1E,
    /// <summary>
    /// 跳步钥匙
    /// </summary>
    TBYS = 0x79,
    /// <summary>
    /// 锌合金挂锁
    /// </summary>
    XHJGS = 0x80,
    /// <summary>
    /// 塑料挂锁
    /// </summary>
    SLGS = 0x81,
    /// <summary>
    /// 链条锁
    /// </summary>
    LTS = 0x82,
    /// <summary>
    /// 把手球锁
    /// </summary>
    BSQS = 0x83,
    /// <summary>
    /// 把手锁
    /// </summary>
    BSS = 0x84,
    /// <summary>
    /// 插芯锁
    /// </summary>
    CXS = 0x85,
    /// <summary>
    /// 防盗盒锁
    /// </summary>
    FDHS = 0x86,
    /// <summary>
    /// 平面锁
    /// </summary>
    PMS = 0x87,
    /// <summary>
    /// 连杆锁
    /// </summary>
    LGS = 0x88,
    /// <summary>
    /// 防火门锁
    /// </summary>
    FHMS = 0x89,
    /// <summary>
    /// 圆孔锁
    /// </summary>
    YKS = 0x8A,
    /// <summary>
    /// 交流高压验电器
    /// </summary>
    GYD1D = 0x8C,
    /// <summary>
    /// 地刀锁
    /// </summary>
    DDS = 0xB0,
    /// <summary>
    /// 网门锁
    /// </summary>
    WMS = 0xB1,
    /// <summary>
    /// 开关锁
    /// </summary>
    KGS = 0xB2,
    /// <summary>
    /// 门锁
    /// </summary>
    MS = 0xB3,
    /// <summary>
    /// 带电指示器
    /// </summary>
    DDZSQ = 0xB4,
    /// <summary>
    /// 盒锁
    /// </summary>
    HS = 0xB5,
    /// <summary>
    /// 无线电子标签
    /// </summary>
    WXDZBQ = 0xB6,
};
@interface JsqLockOperDescHelper : NSObject

+ (BOOL) isYDLock:(JsqLockType)type;
/// <summary>
/// 获取锁具操作描述
/// </summary>
/// <param name="jsqLockType">解锁器规约锁具类型</param>
/// <param name="needYd">是否需要验电</param>
/// <param name="leadYd">针对验电锁 是否需要强制验电还是普通验电</param>
/// <param name="opTimes">解锁次数</param>
/// <returns></returns>
+ (NSUInteger)GetJsqOperationDescByte:(JsqLockType)jsqLockType needYd:(BOOL)needYd leadYd:(BOOL)leadYd opTimes:(int)opTimes;
+ (NSUInteger)GetJsqOperationDescByte:(JsqLockType)jsqLockType needYd:(BOOL)needYd opTimes:(int)opTimes;
@end
