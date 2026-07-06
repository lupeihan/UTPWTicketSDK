//
//  SDKRequest.h
//  jssdk
//
//  Created by lu peihan on 2025/4/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SDKRequest : NSObject


- (void)testAAA;

// 初始化配网服务地址
- (void)serverAddressInit:(NSString *)serverAddress withToken:(NSString *)token withResponse:(void (^)(id responseObject))response;

// 在线防误校验
- (void)onlineFWCheck:(NSString *)ticketId withIndex:(NSInteger *)index withResponse:(void (^)(id responseObject))response;

// 上传操作结果
- (void)resolveOperRecord:(NSString *)user userId:(NSString *)userId ticketId:(NSString *)ticketId sequence:(NSInteger *)sequence state:(NSString *)state dxImei:(NSString *)dxImei response:(void (^)(id responseObject))response;

// 解析地线数据
- (void)resolveDXData:(NSDictionary *)data response:(void (^)(id responseObject))response;


@end

NS_ASSUME_NONNULL_END
