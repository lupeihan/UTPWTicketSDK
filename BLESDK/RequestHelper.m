/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   RequestHelper.m
 生成日期：  18/7/29.
 作者：     王芳
 文件说明： 网络请求工具类
 修改人：
 修改日期：
 ****************************************************************************************/
#import "RequestHelper.h"
//#import "AFURLPostRequestSerialization.h"
@interface RequestHelper()

@end


@implementation RequestHelper



+ (instancetype)shareHelper{
   
//    return [self shareHelperWithOverTime:[USER_INFOR.Timeout_SyncData integerValue]];
    
    return [self shareHelperWithOverTime:15.f];
}


+ (instancetype)shareHelperWithShortTime{

    return [self shareHelperWithOverTime:15.f];
}


+ (instancetype)shareHelperWithOverTime:(NSTimeInterval)timeoutInterval{
    
    //为保证http和https可以随时切换，不做成单例模式
//    RequestHelper * _requestHelper = [[RequestHelper alloc] init];
//    _requestHelper.requestSerializer = [AFHTTPRequestSerializer serializer];// 请求
//    _requestHelper.responseSerializer = [AFHTTPResponseSerializer serializer];// 响应
//    _requestHelper.requestSerializer.timeoutInterval = timeoutInterval;
//    _requestHelper.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json",@"text/json", @"text/plain", @"text/html",@"application/xml", nil];


    
    RequestHelper * _requestHelper = [[RequestHelper alloc] init];
       _requestHelper.requestSerializer.timeoutInterval = 10.f;
       _requestHelper.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json",@"text/json", @"text/plain", @"text/html", nil];
        [_requestHelper.requestSerializer setValue:@"application/x-www-form-urlencoded; charset=utf-8" forHTTPHeaderField:@"Content-Type"];

//       [AFURLPostRequestSerialization exchangeAFRequestSerialization];

//       _requestHelper.requestSerializer = [AFHTTPRequestSerializer serializer];// 请求
    
       _requestHelper.responseSerializer = [AFHTTPResponseSerializer serializer];// 响应
       _requestHelper.requestSerializer.timeoutInterval = 10.f;
    
    _requestHelper.requestSerializer = [AFJSONRequestSerializer serializer];
    
//    if ([USER_INFOR.UseHttps intValue]){
//        AFSecurityPolicy * policy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
//        policy.allowInvalidCertificates = YES;
//        policy.validatesDomainName = NO;
//        _requestHelper.securityPolicy = policy;
//    }
    return _requestHelper;
}






@end
