/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   LPSelectListView.h
 生成日期：  17/11/9.
 作者：     卢沛翰
 文件说明：  弹出列表视图让用户点击选择
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>

// 完成选择
typedef void(^LPSelectBlock)(NSMutableArray *arraySelect);

@interface LPSelectListView : NSObject



// 单选
+ (void)showListWithData:(NSArray *)arrray
                 showKey:(NSString *)key
                   title:(NSString *)title
            SuccessBlock:(LPSelectBlock)SuccessBlock
               FailBlock:(void (^)(void))failBlock;



// 是否多选
+ (void)showListWithData:(NSArray *)arrray
                 showKey:(NSString *)key
                   title:(NSString *)title
              isMultiple:(BOOL)isMultiple
            SuccessBlock:(LPSelectBlock)SuccessBlock
               FailBlock:(void (^)(void))failBlock;

// 是否多选（默认全选）
+ (void)showListWithData:(NSArray *)arrray
                 showKey:(NSString *)key
                   title:(NSString *)title
              isMultiple:(BOOL)isMultiple
             isAllSelect:(BOOL)isAllSelect
            SuccessBlock:(LPSelectBlock)SuccessBlock
               FailBlock:(void (^)(void))failBlock;


@property (nonatomic,copy) LPSelectBlock selectBlock;


@end
