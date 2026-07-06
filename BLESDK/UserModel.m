//
//  UserModel.m
//  jssdk
//
//  Created by lu peihan on 2025/4/15.
//

#import "UserModel.h"

@implementation UserModel

+ (instancetype)sharedInstance {
    static UserModel *_sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInstance = [[self alloc] init];
        // 从 UserDefaults 加载数据
        [_sharedInstance loadSavedData];
    });
    return _sharedInstance;
}

// 防止多次实例化
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    static UserModel *_sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInstance = [super allocWithZone:zone];
    });
    return _sharedInstance;
}

// 防止拷贝
- (id)copyWithZone:(NSZone *)zone {
    return self;
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    return self;
}

#pragma mark - 数据持久化
- (void)loadSavedData {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    self.token = [defaults stringForKey:@"UserToken"];
    self.serverAddress = [defaults stringForKey:@"ServerAddress"];
    self.defaultBleUUID = [defaults stringForKey:@"defaultBleUUID"];
    self.defaultBleName = [defaults stringForKey:@"defaultBleName"];
    self.defaultBleMAC = [defaults stringForKey:@"defaultBleMAC"];
    self.kCBAdvDataLocalName = [defaults stringForKey:@"kCBAdvDataLocalName"];
}

- (void)saveUserInfo {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:self.token forKey:@"UserToken"];
    [defaults setObject:self.serverAddress forKey:@"ServerAddress"];
    [defaults setObject:self.userName forKey:@"userName"];
    [defaults setObject:self.defaultBleUUID forKey:@"defaultBleUUID"];
    [defaults setObject:self.defaultBleName forKey:@"defaultBleName"];
    [defaults setObject:self.defaultBleMAC forKey:@"defaultBleMAC"];
    [defaults setObject:self.kCBAdvDataLocalName forKey:@"kCBAdvDataLocalName"];
    [defaults synchronize];
}

#pragma mark - 操作方法
- (void)updateServerAddress:(NSString *)serverAddress {
    self.serverAddress = serverAddress;
    [self saveUserInfo];
}

#pragma mark - 操作方法
- (void)updateToken:(NSString *)token {
    self.token = token;
    [self saveUserInfo];
}
- (void)updateUserName:(NSString *)userName {
    self.userName = userName;
    [self saveUserInfo];
}

- (void)updateBleInfo:(NSString *)bleName bleUUID:(NSString *)bleUUID bleMac:(NSString *)bleMac localName:(NSString *)localName{
    self.defaultBleUUID = bleUUID;
    self.defaultBleName = bleName;
    self.defaultBleMAC = bleMac;
    self.kCBAdvDataLocalName = localName;
    [self saveUserInfo];
}

- (void)clearUserInfo {
    self.token = nil;
    self.serverAddress = nil;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults removeObjectForKey:@"UserToken"];
    [defaults removeObjectForKey:@"ServerAddress"];
    [defaults synchronize];
}

- (BOOL)isLoggedIn {
    return (self.token.length > 0 && self.serverAddress.length > 0);
}

@end
