//
//  TicketOpManager.h
//  jssdk
//
//  Created by lu peihan on 2025/4/21.
//

#import <Foundation/Foundation.h>
#import "BluetoothTool.h"
#import "ServerOperateResult.h"
#import "KeyOpItem.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^TicketOperateBlock)(NSString *msg);
typedef void (^BtConnectStateBlock)(BOOL isConnect ,NSString *msg);


@interface TicketOpManager : NSObject <BluetoothDelegate>


+ (instancetype)sharedInstance;
- (void)setKeyOpItem:(KeyOpItem *)item;

+(void)startConnect;

@property (nonatomic,copy) TicketOperateBlock ticketOperateBlock;
@property (nonatomic,copy) BtConnectStateBlock btConnectStateBlock;
@property (nonatomic, strong) KeyOpItem *mKeyOpItem;
@property (nonatomic, strong) ServerOperateResult *serverOperateResult;
@property (nonatomic,assign) NSInteger rfidProperty;
@property (nonatomic,assign) NSString* dxImei;
@property (nonatomic, assign) BOOL isConnect;


@end


NS_ASSUME_NONNULL_END
