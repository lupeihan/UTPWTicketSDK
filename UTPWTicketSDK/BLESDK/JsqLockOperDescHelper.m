//
//  JsqLockOperDescHelper.m
//  UTMobileProject
//
//  Created by fangny on 04/12/2018.
//  Copyright © 2018 wujunyang. All rights reserved.
//

#import "JsqLockOperDescHelper.h"

@implementation JsqLockOperDescHelper


/// <summary>
/// 判断锁具类型是否为验电锁
/// </summary> GSN2DJ是二合一锁具，是否需要验电要用户选择
/// <param name="jsqLockType">解锁器规约锁具类型</param>
/// <returns></returns>
+ (BOOL) isYDLock:(JsqLockType)type{
    BOOL needYD = NO;
    if (type == WXSGSN2L || type == GSN2
        || type == WYYD || type == YYYD
        || type == GSN2YDQ || type == GYD1D
        || type == DDZSQ ) {
        needYD = YES;
    }
    return needYD;
}

/// <summary>
/// 获取锁具操作描述
/// </summary>
/// <param name="jsqLockType">解锁器规约锁具类型</param>
/// <param name="needYd">是否需要验电</param>
/// <param name="opTimes">解锁次数</param>
/// <returns></returns>
+ (NSUInteger)GetJsqOperationDescByte:(JsqLockType)jsqLockType needYd:(BOOL)needYd  opTimes:(int)opTimes{
    return [JsqLockOperDescHelper GetJsqOperationDescByte:jsqLockType needYd:needYd leadYd:NO opTimes:opTimes];
}
/// <summary>
/// 获取锁具操作描述
/// </summary>
/// <param name="jsqLockType">解锁器规约锁具类型</param>
/// <param name="needYd">是否需要验电</param>
/// <param name="leadYd">针对验电锁 是否需要强制验电还是普通验电</param>
/// <param name="opTimes">解锁次数</param>
/// <returns></returns>
+ (NSUInteger)GetJsqOperationDescByte:(JsqLockType)jsqLockType needYd:(BOOL)needYd leadYd:(BOOL)leadYd opTimes:(int)opTimes{
    Byte descByte[2] = {0x00};
    if (needYd)
    {
        if ( jsqLockType == WXSGSN2L)
        {
            ////20190717 调试SDK时更改，不然前导向出错
            if (leadYd){//需要强制验电
                descByte[1] = 0x02;
                descByte[0] = 0x03;
            }else{
                descByte[1] = 0x01;
                descByte[0] = 0x03;
            }
        }else if (jsqLockType == DDZSQ)//带电指示器
        {
            descByte[1] = 0x02;
            descByte[0] = 0x03;
        }
        else if (jsqLockType == WXSJXS || jsqLockType == WXSDBMS || jsqLockType == WXZNFHMS || jsqLockType == WXZNMBS || jsqLockType == WXSWZSZNMS || jsqLockType == WXDZBQ
                 || jsqLockType == WXDBSJXS)
        {//无线锁-机械锁 无线智能面板锁
            descByte[0] = 0x00;//验电 2A解锁器 00/03 都可以
            descByte[1] = 0x02;//强制验电闭锁操作
        }
        else if (jsqLockType == DDS || jsqLockType == WMS || jsqLockType == KGS || jsqLockType == MS || jsqLockType == DZBQ)
        {//地刀锁 开关锁
            descByte[0] = 0x01;
            descByte[1] = 0x02;
        }
        else if (jsqLockType == JXS || jsqLockType == XHJGS || jsqLockType == SLGS
                 ||jsqLockType == LTS ||jsqLockType == BSQS ||jsqLockType == BSS
                 ||jsqLockType == CXS ||jsqLockType == FDHS ||jsqLockType == PMS
                 ||jsqLockType == LGS ||jsqLockType == YKS || jsqLockType == ZNMBS)
        { //机械锁 // E匙通机械锁具
            descByte[0] = 0x00;
            descByte[1] = 0x02;
        }else if(jsqLockType == SGWZNMS){
            //双杆-外装式门锁
            descByte[0] = 0x00;
            descByte[1] = 0x02;
        }else if(jsqLockType == GSN2DJ){
            //状态检测和验电二合一
            descByte[0] = 0x03;//验电
            descByte[1] = 0x01;//正常操作
        }
    }
    else
    {
        if (jsqLockType == WXSGSN2L )
        {
            descByte[1] = 0x01;
            descByte[0] = 0x00;
        }else if (jsqLockType == DDZSQ)//带电指示器
        {
            descByte[1] = 0x01;
            descByte[0] = 0x01;
        }
        else if (jsqLockType == WXSJXS || jsqLockType == WXSDBMS || jsqLockType == WXZNFHMS || jsqLockType == WXZNMBS || jsqLockType == WXSWZSZNMS || jsqLockType == WXDZBQ
                 || jsqLockType == WXDBSJXS)
        {//无线锁-机械锁 无线智能面板锁
            descByte[1] = 0x01;
            descByte[0] = 0x00;//解锁0 闭锁1
        }
        else if (jsqLockType == DDS || jsqLockType == WMS || jsqLockType == KGS || jsqLockType == MS || jsqLockType == DZBQ)
        {//公开锁
            descByte[1] = 0x01;
            descByte[0] = 0x01;
        }
        else if (jsqLockType == JXS || jsqLockType == XHJGS || jsqLockType == SLGS
                 ||jsqLockType == LTS ||jsqLockType == BSQS ||jsqLockType == BSS
                 ||jsqLockType == CXS ||jsqLockType == FDHS ||jsqLockType == PMS
                 ||jsqLockType == LGS ||jsqLockType == YKS || jsqLockType == ZNMBS)
        {//E匙通机械锁具
            descByte[0] = 0x00;
            descByte[1] = 0x01;
        }else if(jsqLockType == SGWZNMS){
            //双杆-外装式门锁
            descByte[1] = 0x01;
            descByte[0] = 0x00;
        }else if(jsqLockType == GSN2DJ){
            //状态检测和验电二合一
            descByte[0] = 0x04;//状态检测
            descByte[1] = 0x01;//正常操作
        }
    }
    int bit56 = (Byte)opTimes << 4;
    descByte[1] = (Byte)(bit56) | descByte[1];
    //    NSUInteger optDesc = (ushort)BytesToInt16(descByte, 0);
    return descByte[1] * 256 + descByte[0] ;
}
@end
