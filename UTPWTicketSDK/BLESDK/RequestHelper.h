/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   RequestHelper.h
 生成日期：  18/7/29.
 作者：     王芳
 文件说明： 网络请求工具类
 修改人：
 修改日期：
 ****************************************************************************************/
#import <AFNetworking/AFNetworking.h>




@interface RequestHelper : AFHTTPSessionManager


+ (instancetype)shareHelper;

+ (instancetype)shareHelperWithShortTime;



+ (instancetype)shareHelperWithOverTime:(NSTimeInterval)timeoutInterval;


@end
