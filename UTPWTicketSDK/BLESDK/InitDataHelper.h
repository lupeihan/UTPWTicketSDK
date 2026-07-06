/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   InitDataHelper.h
 生成日期：  2017/6/8
 作者：     fangny
 文件说明： Est规约获取自学数据
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>

@interface InitDataHelper : NSObject

/**
 *返回NSDictionary
 *InitDataBufferKey 自学数据的数据帧
 *InitDataInfoKey   自学数据的信息帧
 *InitDataCountKey  自学数据的数据帧的数量
*/
+ (NSDictionary *)getInitData;

//获取自学数据的MD5值，在获取的过程中，已保存
+ (NSData *)getInitDataMD5Value;

@end
