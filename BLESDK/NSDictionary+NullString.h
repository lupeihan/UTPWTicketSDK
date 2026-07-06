
/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   NSDictionary+NullString.h
 生成日期：  16/8/4.
 作者：     卢沛翰
 文件说明： 网络请求结果数据处理分类
 
 该方法设计前景：
 
 服务器交互，返回的 NSDictionary 中包含 nil空数据，在iOS平台下，该数据会变成(null)、<null> 等类型的字符串
 
 处理方式：
 
 1.如果传进来的字典是 key、value(value是字符串/NSNumber等当个值)，将为空的字符串转为@""，并返回；
 2.如果传进来的字典是 key、value(value是 NSArray数组，数组每一个Item都是字典)，遍历数组，
 将Item转为字典，再对为空的字符串转为@""，并返回。

 修改人：
 修改日期：
 ****************************************************************************************/



#import <Foundation/Foundation.h>

@interface NSDictionary (NullString)

/**
 *  处理服务器返回数据为(null)、<null> 等类型的字符串，返回处理好的字典
 */
- (NSDictionary *)dataWithoutNullData;

@end
