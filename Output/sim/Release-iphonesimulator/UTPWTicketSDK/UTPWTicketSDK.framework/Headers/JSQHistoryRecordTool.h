//
//  JSQHistoryRecordTool.h
//  jssdk
//
//  Created by lu peihan on 2025/4/24.
//

#import <Foundation/Foundation.h>
#import "ServerOperateResult.h"

NS_ASSUME_NONNULL_BEGIN
@interface JSQHistoryRecordTool : NSObject
/*
 * 将钥匙上传的操作记录的结构体转化成服务器需要的格式
 */
+ (ServerOperateResult *)JSQOpResultParsing:(NSData *)data ticketIndex:(NSInteger)ticketIndex isShow:(BOOL)isShow rfidProperty:(NSInteger)rfidProperty;

@end

NS_ASSUME_NONNULL_END
