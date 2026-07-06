/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   CRCTool.h
 生成日期：  16/8/25.
 作者：     卢沛翰
 文件说明： CRC工具类,调用CRCCheck 实现获取 CRC验证码以及验证码检查是否正确的功能
 修改人：
 修改日期：
 ****************************************************************************************/


#import <Foundation/Foundation.h>

typedef void(^CRCToolBlock)(NSString *high,NSString*low);

@interface CRCTool : NSObject


/* 调用示例 - - - - - - - - - - - - - - - - - - - - - - - -

[CRCTool GetCRCCode:@"4A5351434F4D312E303200000016000900010000" 
         block:^(NSString *high, NSString *low) {
    
      NSLog(@"结果是： 高位 :%@,低位： %@",high,low);
}];

- - - - - - - - - - - - - - - - - - - - - - - - - - - */
/**
 *  通过规约数据字符串（不包含最后2位的校验码），计算获取CRC 验证码
 *
 *  @param checkData 规约数据字符串
 *  @param block     回调Block
 */
+ (void)GetCRCCode:(NSString *)checkData block:(CRCToolBlock)block;



/* 调用示例 - - - - - - - - - - - - - - - - - - - - - - - -
 
 BOOL b = [CRCTool VerifyCRCCode:@"4A5351434F4D312E3032000000160009000100008616"];
 
 if(b)
 {
    NSLog(@"校验成功");
 }else
 {
    NSLog(@"校验失败");
 }

  - - - - - - - - - - - - - - - - - - - - - - - - - - - */
/**
 *  通过规约数据字符串（包含最后2位的校验码），验证其CRC校验码是否匹配
 *
 *  @param checkData 规约数据字符串
 *
 *  @return 匹配结果
 */
+ (BOOL)VerifyCRCCode:(NSString *)checkData;

@end
