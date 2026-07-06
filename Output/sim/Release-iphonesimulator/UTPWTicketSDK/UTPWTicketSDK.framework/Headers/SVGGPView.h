/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   SVGGPView.h
 生成日期： 2021/11/24.
 作者：     卢沛翰
 文件说明：  图形操作 挂牌操作
 修改人：
 修改日期：
 ****************************************************************************************/
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN


typedef void(^SVGGPViewSelectBlock)(NSInteger selectIndex, NSDictionary *dic, BOOL isSelect);

@interface SVGGPView : UIView<UICollectionViewDelegate,UICollectionViewDataSource>



/** block返回选中的下标， 当返回的是-1，表示没选挂牌*/
- (void)showData:(NSArray *)array selectBlock:(SVGGPViewSelectBlock)block;


/** 清除选择*/
- (void)clearSelect;

@end

NS_ASSUME_NONNULL_END
