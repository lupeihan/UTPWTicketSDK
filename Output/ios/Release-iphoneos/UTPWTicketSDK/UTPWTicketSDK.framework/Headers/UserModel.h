//
//  UserModel.h
//  jssdk
//
//  Created by lu peihan on 2025/4/15.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface UserModel : NSObject
// 单例入口 	
+ (instancetype)sharedInstance;

// 用户信息属性
@property (nonatomic, copy) NSString *token;
@property (nonatomic, copy) NSString *serverAddress;
@property (nonatomic, copy) NSString *userName;
/** 蓝牙设备名称*/
@property (nonatomic,copy) NSString *defaultBleName;
@property (nonatomic,copy) NSString *defaultBleUUID;
@property (nonatomic,copy) NSString *defaultBleMAC;
@property (nonatomic,copy) NSString *kCBAdvDataLocalName;

// 更新token
- (void)updateToken:(NSString *)token;
// 更新服务器地址
- (void)updateServerAddress:(NSString *)serverAddress;
- (void)updateBleInfo:(NSString *)bleName bleUUID:(NSString *)bleUUID bleMac:(NSString *)bleMac localName:(NSString *)localName;
- (void)clearUserInfo;
- (BOOL)isLoggedIn;

@end

NS_ASSUME_NONNULL_END
