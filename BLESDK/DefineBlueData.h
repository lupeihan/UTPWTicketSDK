//
//  UTInitDefine.h
//  UTBluetoothFramework
//
//  Created by fangny on 2019/7/26.
//  Copyright © 2019 ut. All rights reserved.
//

//#import <Foundation/Foundation.h>
//
//NS_ASSUME_NONNULL_BEGIN
//
//@interface UTInitDefine : NSObject
//
//@end
//
//NS_ASSUME_NONNULL_END
#import <UIKit/UIKit.h>

#define PERFRAMELENGTH 256
#define NODATA 0xFF

static NSString *const InitDataBufferKey = @"InitDataBufferKey";
static NSString *const InitDataInfoKey  = @"InitDataInfoKey";
static NSString *const InitDataCountKey  =  @"InitDataCountKey";
static NSString *const TicketInfo = @"TicketInfo";
static NSString *const TicketData  = @"TicketData";
static NSString *const TicketDataCount  =  @"TicketDataCount";

//JSQ
static const Byte JSQ_HEAD[] = {0x4a,0x53,0x51,0x43,0x4f,0x4d};
//static const Byte S_HEAD[] = {0x4A,0x53,0x51,0x43,0x4f,0x4d};
//EST
static const Byte SYNC_HEAD[] = {0xA5,0x5A,0xA5,0x5A};

typedef enum : NSUInteger {
    History_Op_Sucess,
    History_Op_Empty,
    History_Op_Fail_BT,
    History_Op_Fail_NetWork,
} HistoryOpResult;
