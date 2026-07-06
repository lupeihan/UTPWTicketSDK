/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   DefineColor.h
 生成日期：  16/11/3.
 作者：     卢沛翰
 文件说明： 配置项目颜色
 修改人：
 修改日期：
 ****************************************************************************************///


#ifndef DefineColor_h
#define DefineColor_h

#define RGBA(R,G,B,A) [UIColor colorWithRed: R/255.0f green:G/255.0f blue:B/255.0f alpha:A]

#define RGB(r,g,b)               RGBA(r,g,b,1.0)

#define UIColorFromRGB(rgbValue) [UIColor colorWithRed:((float)((rgbValue & 0xFF0000) >> 16))/255.0 green:((float)((rgbValue & 0xFF00) >> 8))/255.0 blue:((float)(rgbValue & 0xFF))/255.0 alpha:1.0]


#define HEXCOLOR(hex) [UIColor colorWithRed:((float)((hex & 0xFF0000) >> 16)) / 255.0 green:((float)((hex & 0xFF00) >> 8)) / 255.0 blue:((float)(hex & 0xFF)) / 255.0 alpha:1]

#define COLOR_RGB(rgbValue,a) [UIColor colorWithRed:((float)(((rgbValue) & 0xFF0000) >> 16))/255.0 green:((float)(((rgbValue) & 0xFF00)>>8))/255.0 blue: ((float)((rgbValue) & 0xFF))/255.0 alpha:(a)]


#define RGBA(R,G,B,A) [UIColor colorWithRed: R/255.0f green:G/255.0f blue:B/255.0f alpha:A]

#define RGB(r,g,b)               RGBA(r,g,b,1.0)

#define UIColorFromRGB(rgbValue) [UIColor colorWithRed:((float)((rgbValue & 0xFF0000) >> 16))/255.0 green:((float)((rgbValue & 0xFF00) >> 8))/255.0 blue:((float)(rgbValue & 0xFF))/255.0 alpha:1.0]


#define HEXCOLOR(hex) [UIColor colorWithRed:((float)((hex & 0xFF0000) >> 16)) / 255.0 green:((float)((hex & 0xFF00) >> 8)) / 255.0 blue:((float)(hex & 0xFF)) / 255.0 alpha:1]

#define COLOR_RGB(rgbValue,a) [UIColor colorWithRed:((float)(((rgbValue) & 0xFF0000) >> 16))/255.0 green:((float)(((rgbValue) & 0xFF00)>>8))/255.0 blue: ((float)((rgbValue) & 0xFF))/255.0 alpha:(a)]



// 主色调
#define COLOR_MAIN RGBA(73,115,182,1.0)
// 主色调波浪
#define COLOR_MAIN2 RGBA(9,151,247,1.0)


// 副色调
#define COLOR_SECOND RGBA(253,130,74,1.0)
// 背景颜色
#define COLOR_BACKGROUND RGBA(240, 240, 240,1.0)
// 按钮可点击颜色
#define COLOR_BUTTON RGBA(64, 158, 255,1.0)
// 按钮不可点击颜色
#define COLOR_BUTTON_FORBID RGBA(220, 220, 220,1.0)
// 列表选择颜色
#define COLOR_TabSelect RGBA(207, 231, 255,1.0)
//按钮选择颜色
#define COLOR_BUTTONSelect RGBA(18, 193, 149,1.0)

// 边框颜色
#define COLOR_BORDER RGBA(197,212,244,1.0)

// 提示视图背景颜色(蓝色)
#define COLOR_NOTICE RGBA(85,123,247,1.0)


// 分割线
#define COLOR_SPLIT_LINE RGBA(238,238,238,1.0)
// 边框颜色（灰）
#define COLOR_BORDER_GRAY RGB(229, 229, 229)

// 地线灯 - 地线总数
#define COLOR_DX_TOTAL [UIColor darkTextColor]
// 地线灯 - 地线借用
#define COLOR_DX_JIEYONG RGBA(232, 115, 0,1.0)
// 地线灯 - 地线挂设
#define COLOR_DX_GUASHE RGBA(230, 40, 25,1.0)
// 地线灯 - 地线空闲
#define COLOR_DX_KONGXIAN  RGBA(0, 124, 252,1.0)
// 地线灯 - 在线
#define COLOR_DX_ONLINE  RGBA(15, 180, 127,1.0)
// 地线灯 - 离线
#define COLOR_DX_OFFLINE  [UIColor darkTextColor]


// 锁控任务状态 新建-蓝色，审批-红色，执行-黄色，完成-红色
#define COLOR_TASK_NEW RGBA(85,123,247,1.0)
#define COLOR_TASK_AUDIT RGBA(255,180,0,1.0)
#define COLOR_TASK_EXECUTE RGBA(255,156,0,1.0)
#define COLOR_TASK_FINISH RGBA(13,192,149,1.0)


// 地线任务状态 未操作-蓝色，中止-红色，执行-黄色，完成-红色
#define COLOR_DX_TASK_NEW RGBA(85,123,247,1.0)
#define COLOR_DX_TASK_STOP RGBA(255,180,0,1.0)
#define COLOR_DX_TASK_EXECUTE RGBA(255,156,0,1.0)
#define COLOR_DX_TASK_FINISH RGBA(13,192,149,1.0)


// 蓝牙 已连接
#define COLOR_BLE_CONNECT RGBA(13,192,149,1.0)
// 蓝牙 未连接
#define COLOR_BLE_DISCONNECT RGBA(240,84,65,1.0)



// 主颜色（绿色）
#define COLOR_MAIN_GREEN RGBA(27, 182, 130,1.0)


#endif /* DefineColor_h */
