//
//  BluetoothConfignVC.m
//  jssdk
//
//  Created by lu peihan on 2025/4/22.
//

#import "BluetoothConfignVC.h"
#import "BluetoothTool.h"
#import "BleModel.h"
#import "DefineColor.h"
#import "BluetoothConfignTableViewCell.h"
#import "UserModel.h"
#import "SVGFileListCell.h"
#import "BlueToothItemCell.h"

@interface BluetoothConfignVC ()<UITableViewDelegate,UITableViewDataSource,BluetoothDelegate>

/** 菜单列表*/
@property (nonatomic,strong) UITableView *tab;

/** 数据源*/
@property (nonatomic,strong) NSMutableArray *arrayData;

@end

/** UITableView section 数量*/
static NSInteger sectionCount = 2;

/** UILabel文字大小*/
static float lblnFontSize = 14.0f;
/** SectionView 高度*/
static float sectionViewHeight = 30.0f;
/** Cell 高度*/
static float cellHeight = 55.0f;

/** key : ble 蓝牙数据的key */
static NSString *keyBle = @"ble";

@implementation BluetoothConfignVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    [BluetoothTool shareInstance].delegate = self;
    
    [BluetoothTool startBluetooth];
    
    [self confignDataSource];
    
    [self confignUI];

}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    
//    [BluetoothTool stopBluetooth];
    
    [BluetoothTool shareInstance].delegate = self;
    
    [BluetoothTool startBluetooth];
}
#pragma mark - BluetoothTool 代理

/** 重连解锁器*/
- (void)bluetoothReconnect:(CBPeripheral *)peripheral
{}

- (void)bluetoothOrderResponse:(NSData *)response
{}
- (void)connectTimeOut:(BtConnectState)state{
//    [UTMessageShow ShowErrorString:NSLocalizedString(@"NoConnectDefaultJSQ", nil)]; //winn change
}
// BluetoothTool 代理
- (void)searchDeviceArray:(NSMutableArray *)array
{
    self.arrayData = array;
    
    [self.tab reloadData];
}


#pragma mark - 数据源 - - - - - - - - - - - - -
- (void)confignDataSource
{
    self.arrayData = [[NSMutableArray alloc] init];
}

#pragma mark - 导航栏按钮点击事件 - - - - - - - - - - - - -
/** 返回按钮点击事件*/
- (void)back
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - UI 配置 - - - - - - - - - - - - -
/** 配置UI*/
- (void)confignUI
{
    [self confignTableView];
    
    [self confignNavigation];
}

/** 配置导航栏*/
- (void)confignNavigation
{
//    [self titleSetting:NSLocalizedString(@"BTSettings", nil)];
    self.title = @"蓝牙设置";
//    [self initBackBar];
}

/** 配置UITableview*/
- (void)confignTableView
{
    self.tab = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    
    self.tab.delegate = self;
    
    self.tab.dataSource = self;
    
    self.tab.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    self.tab.tableFooterView = [UIView new];
    
    self.tab.backgroundColor = COLOR_BACKGROUND;
    
    [self.view addSubview:self.tab];
    
    [_tab registerClass:[BlueToothItemCell class] forCellReuseIdentifier:@"BlueToothItemCell"]; // :ml-citation{ref="5,8" data="citationList"}
    
//    [self.tab mas_makeConstraints:^(MASConstraintMaker *make) {
//        
//        make.edges.equalTo(self.view).with.insets(UIEdgeInsetsMake(0, 10, 0, 10));
//    }]; //winn change

   
    
}

#pragma mark UITableView Delegate&&Datasource methods
- (nullable UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    switch (section) {
        case 0:
        {
            return [self createSectionView:@"已设置的默认钥匙"];
            break;
        }case 1:
        {
            return [self createSectionView:@"可配置的蓝牙设备列表"];
            break;
        }
        default:
            return nil;
            break;
    }
}

/** 创建SectionView*/
- (UILabel *)createSectionView:(NSString *)title
{
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.tab.frame.size.width, 30)];
    
    lbl.text = title;
    lbl.backgroundColor = [UIColor clearColor];
    lbl.textColor = COLOR_MAIN;
    lbl.font = [UIFont systemFontOfSize:lblnFontSize];
    lbl.textAlignment = NSTextAlignmentCenter;
    return lbl;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return sectionViewHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return cellHeight;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return sectionCount;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    switch (section) {
        case 0:
        {
            return 1;
            break;
        }
        case 1:
        {
            return self.arrayData.count;
            break;
        }
    }
    
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    static NSString * cellIdebtifier = @"BlueToothItemCell";
    BlueToothItemCell * cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    if (!cell) {
        [tableView registerNib:[UINib nibWithNibName:cellIdebtifier bundle:nil] forCellReuseIdentifier:cellIdebtifier];
        cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    }
    cell.titleLabel.text = @"texttttttttttt";
    
//    static NSString * cellIdebtifier = @"BluetoothConfignTableViewCell";
//    BluetoothConfignTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"BluetoothConfignTableViewCell" forIndexPath:indexPath];
//   
//    cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
//    cell.lblMain.text = @"tettttttt";
    NSLog(@"section:%ld",(long)indexPath.section);
    switch (indexPath.section) {
        case 0:
        {
            BleModel *ble = [BleModel new];
            ble.name = UserModel.sharedInstance.defaultBleName;
            ble.kCBAdvDataLocalName = UserModel.sharedInstance.kCBAdvDataLocalName;
            ble.UUID = UserModel.sharedInstance.defaultBleUUID;
            ble.MAC = UserModel.sharedInstance.defaultBleMAC;
            
            if(ble.name.length < 1)
            {
                cell.titleLabel.text = @"未配置默认蓝牙设备";
                cell.subtitleLabel.text = @"请在下方列表中点击设置";
                cell.titleLabel.textColor = COLOR_MAIN;
                cell.subtitleLabel.textColor = COLOR_MAIN;
            }else
            {
                if(ble.kCBAdvDataLocalName != nil && ble.kCBAdvDataLocalName.length > 0){
                    cell.titleLabel.text = ble.kCBAdvDataLocalName;
                }else{
                    cell.titleLabel.text = ble.name;
                }
                
                if(ble.MAC.length > 0)
                {
                    cell.subtitleLabel.text = ble.MAC;
                }else
                {
                    cell.subtitleLabel.text = ble.UUID;
                }
                
                cell.titleLabel.textColor = [UIColor blackColor];
            }
            
            cell.checkBoxButton.hidden = YES;
           
            break;
        }
        case 1:
        {
            BleModel *bleModel = self.arrayData[indexPath.row];
            if(bleModel.kCBAdvDataLocalName != nil && bleModel.kCBAdvDataLocalName.length > 0){
                NSLog(@"kCBAdvDataLocalName:%@",bleModel.kCBAdvDataLocalName);
                cell.titleLabel.text = bleModel.kCBAdvDataLocalName;
            }else{
                NSLog(@"bleName:%@",bleModel.name);
                cell.titleLabel.text = bleModel.name;
            }

            if(bleModel.MAC.length > 0)
            {
                cell.subtitleLabel.text = bleModel.MAC;
            }else
            {
                cell.subtitleLabel.text = bleModel.UUID;
            }
                
            if(bleModel.UUID.length < 1)
            {
                cell.checkBoxButton.hidden = YES;
            }else
            {
                cell.checkBoxButton.hidden = NO;
            }
            
            if([cell.titleLabel.text isEqualToString:UserModel.sharedInstance.defaultBleName])
            {
                cell.checkBoxButton.selected = YES;
            }else
            {
                cell.checkBoxButton.selected = NO;
            }
            
            __weak typeof(self) weakSelf = self;
            
            cell.selectBlock = ^{
                [weakSelf selectBle:indexPath.row];
            };
            
            break;
        }
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    switch (indexPath.section) {

        case 0:
        {
            break;
        }
        case 1:
        {
           
            [self selectBle:indexPath.row];
            break;
        }
    }
}



- (void)selectBle:(NSInteger)index
{
    // 修改默认蓝牙设备
    BleModel *bleDefault = self.arrayData[index];
    NSLog(@"select ble:%@",bleDefault.name);
   
    [[UserModel sharedInstance] updateBleInfo:bleDefault.name bleUUID:bleDefault.UUID bleMac:bleDefault.MAC localName:bleDefault.kCBAdvDataLocalName];
    
    [self.tab reloadData];
    
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


@end
