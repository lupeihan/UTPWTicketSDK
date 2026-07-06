
#import <Foundation/Foundation.h>
#import "AFNetworking.h"
#import "AFURLPostRequestSerialization.h"

@interface RequestTool : NSObject


+ (RequestTool *)shareInstance;

+ (NSString *)ttttt:(NSString *)url;

#pragma mark - 字符串拼接
/** 拼接URL,IP、端口*/
+ (NSString *)completeURLString:(NSString *)url;



/**
*  发送post请求
*
*  @param URLString  请求的基本的url
*  @param parameters 请求的参数字典/字符串
*  @param success    请求成功的回调
*  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
*  @param failure    请求失败的回调（请求不成功）
*/
+ (void)POST:(NSString *)URLString
  parameters:(id)parameters
     success:(void (^)(id responseObject))success
       wrong:(void (^)(NSDictionary *dicWrong))wrong
     failure:(void (^)(NSError *error))failure;

/**
 *  GET方法请求
 *
 *  @param URLString 请求的URL地址
 *  @param parameters 请求的参数
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 *  @param success   请求成功的回调代码块
 *  @param failure   请求失败
 */
+ (void)GET:(NSString *)URLString
 parameters:(id)parameters
    success:(void (^)(id responseObject))success
      wrong:(void (^)(NSDictionary *dicWrong))wrong
    failure:(void (^)(NSError *error))failure;



/**
 *  发送post请求（+图片）
 *
 *  @param URLString  请求的基本的url
 *  @param images     图片集合
 *  @param parameters 请求的参数字典/字符串
 *  @param hud        是否显示加载提示框
 *  @param success    请求成功的回调
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 *  @param failure    请求失败的回调（请求不成功）
 */
+ (void)POSTWithImage:(NSString *)URLString
               images:(NSArray *)images
       parameters:(id)parameters
              hud:(BOOL)hud
          success:(void (^)(id responseObject))success
          wrong:(void (^)(NSDictionary *dicWrong))wrong
              failure:(void (^)(NSError *error))failure;

@end
