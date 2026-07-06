/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：  SVGFileListView.m
 生成日期：  2021/8/26.
 作者：     卢沛翰
 文件说明： 开票选择SVG文件视图
 修改人：
 修改日期：
 ****************************************************************************************/

#import "SVGFileListView.h"
#import "SVGFileListCell.h"
#import "Masonry.h"
@interface SVGFileListView()



@property (nonatomic,strong) NSMutableArray *datasource;


/** 图形列表更新*/
@property (nonatomic,strong) UIButton *btnSVGUpdate;

@property (nonatomic,strong) NSString *strKEY;

@property (nonatomic,copy) SVGFileListSelectBlock block;

@property (nonatomic,copy) SVGFileUpdateBlock updateBlock;


@end


@implementation SVGFileListView



- (void)showData:(NSArray *)array key:(NSString *)key selectBlock:(SVGFileListSelectBlock)block updateBlock:(SVGFileUpdateBlock)updateBlock
{
    [self.datasource removeAllObjects];
    [self.datasource addObjectsFromArray:array];
    self.strKEY = key;
    self.block = block;
    self.updateBlock = updateBlock;
    [self.tab reloadData];
    
//    NSIndexPath *ip=[NSIndexPath indexPathForRow:0 inSection:0];
//     [self.tab selectRowAtIndexPath:ip animated:YES scrollPosition:UITableViewScrollPositionBottom];
}





- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
  
    if (self) {
        
        self.backgroundColor = [UIColor clearColor];
    }
    
    return self;
}


- (void)btnUpdateAction
{
    if(self.updateBlock)
    {
        self.updateBlock();
    }
}



#pragma mark UITableView代理
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{

    if(UITableViewAutomaticDimension < 50)
    {
        return  50;
    }
        
    return UITableViewAutomaticDimension;

}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.datasource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString * cellIdebtifier = @"SVGFileListCell";
    SVGFileListCell * cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    if (!cell) {
        [tableView registerNib:[UINib nibWithNibName:cellIdebtifier bundle:nil] forCellReuseIdentifier:cellIdebtifier];
        cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    }


    if (self.strKEY.length > 0)
    {
        NSDictionary *dic = self.datasource[indexPath.row];
        cell.lblName.text = dic[self.strKEY];
    }else
    {
        cell.lblName.text = self.datasource[indexPath.row];
    }

//    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    cell.selectedBackgroundView = [[UIView alloc] initWithFrame:cell.frame];

    cell.selectedBackgroundView.backgroundColor = [UIColor colorWithRed:207/255.0f green:231/255.0f blue:255/255.0f alpha:1];

  
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(self.block)
    {
        self.block(indexPath.row);
    }
}





- (UITableView *)tab{
    
    if(!_tab)
    {
        _tab = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, 0, 0) style:UITableViewStylePlain];
        _tab.dataSource = self;
        _tab.delegate = self;
        _tab.rowHeight = UITableViewAutomaticDimension;
        _tab.estimatedRowHeight = 100;
        _tab.tableFooterView = [[UIView alloc] init];
        _tab.backgroundColor = [UIColor clearColor];
        [self addSubview:_tab];
        

        [_tab mas_makeConstraints:^(MASConstraintMaker *make) {

            make.left.right.top.mas_equalTo(self);
            make.bottom.mas_equalTo(self.btnSVGUpdate.mas_top);
            
//            make.left.right.top.bottom.mas_equalTo(self);
        }];
    }
    
    return _tab;
    
}

- (UIButton *)btnSVGUpdate {
    if (!_btnSVGUpdate) {
        _btnSVGUpdate = [[UIButton alloc] init];
        [_btnSVGUpdate setImage:[UIImage imageNamed:@"TXKP_ListUpdate"] forState:UIControlStateNormal];
        [_btnSVGUpdate setTitle:@" 图形列表更新" forState:UIControlStateNormal];
        [_btnSVGUpdate setTitleColor:[UIColor colorWithRed:64/255.0f green:158/255.0f blue:255/255.0f alpha:1] forState:UIControlStateNormal];
        [_btnSVGUpdate addTarget:self action:@selector(btnUpdateAction) forControlEvents:UIControlEventTouchUpInside];
        _btnSVGUpdate.backgroundColor = [UIColor whiteColor];
        [self addSubview:_btnSVGUpdate];
        
        [_btnSVGUpdate mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.mas_equalTo(self);
            make.height.mas_equalTo(60);
        }];
    }
    return _btnSVGUpdate;
}







#pragma mark - lazy load - - - - - - - - - - - - - - - -
/** datasource*/
- (NSMutableArray *)datasource
{
    if(!_datasource)
    {
        _datasource = [[NSMutableArray alloc] init];
    }
    return _datasource;
}


@end
