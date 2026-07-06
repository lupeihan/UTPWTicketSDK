//
//  DeviceInfoCell.h
//  YUNTU
//
//  Created by 甘浩旻 on 2021/12/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DeviceInfoCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *number;
@property (weak, nonatomic) IBOutlet UILabel *deviceId;
@property (weak, nonatomic) IBOutlet UILabel *errorLevel;
@property (weak, nonatomic) IBOutlet UILabel *errorInfo;
@property (weak, nonatomic) IBOutlet UILabel *associatedDevice;

@end

NS_ASSUME_NONNULL_END
