//
//  DefineBase.h
//  UTZNDT
//
//  Created by lupeihan on 8/3/17.
//  Copyright © 2017 lupeihan. All rights reserved.
//

#ifndef DefineBase_h
#define DefineBase_h


//中文字体
#define CHINESE_FONT_NAME  @"Heiti SC"
#define CHINESE_SYSTEM(x) [UIFont fontWithName:CHINESE_FONT_NAME size:x]

//不同屏幕尺寸字体适配（320，568是因为效果图为IPHONE5 如果不是则根据实际情况修改）
#define kScreenWidthRatio  (SCREEN_WIDTH / 320.0)
#define kScreenHeightRatio (SCREEN_HEIGHT / 568.0)
#define AdaptedWidth(x)  ceilf((x) * kScreenWidthRatio)
#define AdaptedHeight(x) ceilf((x) * kScreenHeightRatio)
#define kFontSize(R)     CHINESE_SYSTEM(AdaptedWidth(R))

#define UNICODETOUTF16(x) (((((x - 0x10000) >>10) | 0xD800) << 16)  | (((x-0x10000)&3FF) | 0xDC00))
#define MULITTHREEBYTEUTF16TOUNICODE(x,y) (((((x ^ 0xD800) << 2) | ((y ^ 0xDC00) >> 8)) << 8) | ((y ^ 0xDC00) & 0xFF)) + 0x10000

// App Frame Height&Width
#define App_Frame_Height        [[UIScreen mainScreen] applicationFrame].size.height
#define App_Frame_Width         [[UIScreen mainScreen] applicationFrame].size.width

//获取View的属性
#define GetViewWidth(view)  view.frame.size.width
#define GetViewHeight(view) view.frame.size.height
#define GetViewX(view)      view.frame.origin.x
#define GetViewY(view)      view.frame.origin.y

// MainScreen Height&Width
#define Main_Screen_Height      [[UIScreen mainScreen] bounds].size.height
#define Main_Screen_Width       [[UIScreen mainScreen] bounds].size.width

// MainScreen bounds
#define Main_Screen_Bounds [[UIScreen mainScreen] bounds]

// 字体大小(常规/粗体)
#define BOLDSYSTEMFONT(FONTSIZE)[UIFont boldSystemFontOfSize:FONTSIZE]
#define SYSTEMFONT(FONTSIZE)    [UIFont systemFontOfSize:FONTSIZE]
#define FONT(NAME, FONTSIZE)    [UIFont fontWithName:(NAME) size:(FONTSIZE)]

// 当前版本
#define FSystemVersion          ([[[UIDevice currentDevice] systemVersion] floatValue])
#define DSystemVersion          ([[[UIDevice currentDevice] systemVersion] doubleValue])
#define SSystemVersion          ([[UIDevice currentDevice] systemVersion])


// 是否IOS9 以下
#define isIOS9_Below             ([[[UIDevice currentDevice]systemVersion]floatValue] < 9.0)
// 是否IOS9 以上
#define isIOS9_OVER                  ([[[UIDevice currentDevice]systemVersion]floatValue] >=9.0)


// 是否iPad
#define isPad                   (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
// 是否iPhone
#define isPhone                   (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPhone)


#pragma mark 是否是IPHONE尺寸
//iPhoneXs
#define IS_IPHONE_Xs ([UIScreen instancesRespondToSelector:@selector(currentMode)] ? CGSizeEqualToSize(CGSizeMake(1125, 2436), [[UIScreen mainScreen] currentMode].size) && !isPad : NO)
//IPHONEX  宽：375  高：812
#define IPHONEX (CGSizeEqualToSize(CGSizeMake(375.f, 812.f), [UIScreen mainScreen].bounds.size) || CGSizeEqualToSize(CGSizeMake(812.f, 375.f), [UIScreen mainScreen].bounds.size))
//IPHONE6 Plus 宽：414  高：736
#define IPHONE6PLUS (Main_Screen_Bounds.size.height >= 736 && Main_Screen_Bounds.size.height < 812 ? YES : NO)
//IPHONE6
#define IPHONE6 (Main_Screen_Bounds.size.height >= 667 && Main_Screen_Bounds.size.height < 736 ? YES : NO)
//IPHONE5
#define IPHONE5 (Main_Screen_Bounds.size.height >= 568 && Main_Screen_Bounds.size.height < 667 ? YES : NO)
//IPHONE4
#define IPHONE4 (Main_Screen_Bounds.size.height >= 480 && Main_Screen_Bounds.size.height < 568 ? YES : NO)

// iPad尺寸
#define isPad_768_1024 (Main_Screen_Width == 768)
#define isPad_1024_1366 (Main_Screen_Width == 1024)

// 是否空对象
#define IS_NULL_CLASS(OBJECT) [OBJECT isKindOfClass:[NSNull class]]

// selfWeak
#define WeakObj(o) try{}@finally{} __weak typeof(o) Weak##o = o;


// 宏
#define UTkeyWindow        [UIApplication sharedApplication].keyWindow





// 打印日志
#define NSLog(format, ...) do { \
fprintf(stderr, "\n- - - - - - - - - - - - - - - - - - - - - - - - - -\n <%s : %d> %s\n", \
[[[NSString stringWithUTF8String:__FILE__] lastPathComponent] UTF8String], \
__LINE__, __func__); \
(NSLog)((format), ##__VA_ARGS__); \
fprintf(stderr, "\n- - - - - - - - - - - - - - - - - - - - - - - - - -\n"); \
} while (0)


#define NSLogRect(rect) NSLog(@"%s x:%.4f, y:%.4f, w:%.4f, h:%.4f", #rect, rect.origin.x, rect.origin.y, rect.size.width, rect.size.height)

#define NSLogSize(size) NSLog(@"%s w:%.4f, h:%.4f", #size, size.width, size.height)

#define NSLogPoint(point) NSLog(@"%s x:%.4f, y:%.4f", #point, point.x, point.y)


//App版本号
#define appMPVersion [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"]

//AppDelegate对象
#define AppDelegateInstance (AppDelegate *)[[UIApplication sharedApplication] delegate]

//获取图片资源
#define GetImage(imageName) [UIImage imageNamed:[NSString stringWithFormat:@"%@",imageName]]

//Library/Caches 文件路径
#define FilePath ([[NSFileManager defaultManager] URLForDirectory:NSCachesDirectory inDomain:NSUserDomainMask appropriateForURL:nil create:YES error:nil])

//在Main线程上运行
#define DISPATCH_ON_MAIN_THREAD(mainQueueBlock) dispatch_async(dispatch_get_main_queue(), mainQueueBlock);

//主线程上Demo
//DISPATCH_ON_MAIN_THREAD(^{
//更新UI
//})


#define dispatch_main_sync_safe(block)\
if ([NSThread isMainThread]) {\
block();\
} else {\
dispatch_sync(dispatch_get_main_queue(), block);\
}

//在Global Queue上运行
#define DISPATCH_ON_GLOBAL_QUEUE_HIGH(globalQueueBlocl) dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), globalQueueBlocl);
#define DISPATCH_ON_GLOBAL_QUEUE_DEFAULT(globalQueueBlocl) dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), globalQueueBlocl);
#define DISPATCH_ON_GLOBAL_QUEUE_LOW(globalQueueBlocl) dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), globalQueueBlocl);
#define DISPATCH_ON_GLOBAL_QUEUE_BACKGROUND(globalQueueBlocl) dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_BACKGROUND, 0), globalQueueBlocl);

//Global Queue
//DISPATCH_ON_GLOBAL_QUEUE_DEFAULT(^{
//异步耗时任务
//})




// 《图形操作》JS 方法定义
// JS 回调设备ID列表
#define wb_JSGetSVGDeviceID @"jsGetSVGDeviceID"
// JS 回调点击的设备信息jsClickDeviceInfo
#define wb_JSClickDeviceInfo @"jsClickDeviceInfo"
// JS 回调点击的挂牌信息jsClickGuapaiInfo
#define wb_JSClickGuapaiInfo @"jsClickGuapaiInfo"
// JS 回调点击切换接线图
#define wb_JSUnitClickMessage @"jsUnitClickMessage"
// 打印JS日志
#define  wb_JSLog @"iOSLogger"
// JS回调原生传SVG文件数据到JS(加载SVG文件用)
#define  wb_NativePassValueToJS_LoadSVGData @"nativePassValueToJS_LoadSVGData"
// 原生唤起JS调用原生(加载SVG文件用)
#define  wb_RunNativeCallJS @"window.runNativeCallJS();  "
// 开票SVG设备锁定状态 > 1000
#define svg_lock_State_over 1000


// 《图形操作》开票/置位，添加操作项的方式
// 添加操作项类型KEY
#define AddItemType_KEY @"AddItemTypeKEY"
// 普通设备操作
#define AddItem_Normal @"AddItemNormal"
// 挂牌
#define AddItem_AddTag @"AddItemAddTag"
// 摘牌
#define AddItem_DelTag @"AddItemDelTag"


// 请求操作术语：挂牌0  摘牌1
#define DenoterTag_GuaPai_RunTimeTerm @"0"
#define DenoterTag_ZhaiPai_RunTimeTerm @"1"



#endif /* DefineBase_h */
