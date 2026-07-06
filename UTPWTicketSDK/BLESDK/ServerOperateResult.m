/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   ServerOperateResult.m
 生成日期： 2019/3/20.
 作者：   王芳
 文件说明：  在线倒闸票 操作结果
 修改人：
 修改日期：
 ****************************************************************************************/

#import "ServerOperateResult.h"
#import<objc/runtime.h>
@implementation ServerOperateResult
- (NSDictionary *)dicFromObject{
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    unsigned int count;
    objc_property_t *propertyList = class_copyPropertyList([self class], &count);
    
    for (int i = 0; i < count; i++) {
        objc_property_t property = propertyList[i];
        const char *cName = property_getName(property);
        NSString *name = [NSString stringWithUTF8String:cName];
        NSObject *value = [self valueForKey:name];//valueForKey返回的数字和字符串都是对象
        
        if (value == nil) {
            //null
            //[dic setObject:[NSNull null] forKey:name];//这行可以注释掉?????
            
        } else {
            //model
            [dic setObject:value forKey:name];
        }
    }
    
    return [dic copy];
}



- (NSString *)description{
    
    
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    
    uint count;
    
    objc_property_t *pro = class_copyPropertyList([self class], &count);
    
    for(int i=0; i<count; i++)
    {
        objc_property_t property = pro[i];
        NSString *name = @(property_getName(property));
        
        id value = [self valueForKey:name]?:@"nil";
        
        [dic setValue:value forKey:name];
    }
    free(pro);
    
    return [NSString stringWithFormat:@"<%@:%p> -- %@",[self class],self,dic];
}


@end
