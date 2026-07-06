/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   SVGGPView.m
 生成日期： 2021/11/24.
 作者：     卢沛翰
 文件说明：  图形操作 挂牌操作
 修改人：
 修改日期：
 ****************************************************************************************/

#import "SVGGPView.h"
#import "Masonry.h"
#import "SVGGPViewCell.h"


@interface SVGGPView()

@property (nonatomic,strong) UICollectionView *coll;
@property (nonatomic,strong) NSMutableArray *datasource;

@property (nonatomic,copy) SVGGPViewSelectBlock block;

@property (nonatomic,assign) NSInteger selectIndex;

@end

@implementation SVGGPView




- (void)showData:(NSArray *)array selectBlock:(SVGGPViewSelectBlock)block
{
    
    [self.datasource removeAllObjects];
    [self.datasource addObjectsFromArray:array];
    self.block = block;
    self.selectIndex = -1;
    
    [self.coll reloadData];
}


- (void)clearSelect
{
    NSMutableArray *newArr = [[NSMutableArray alloc] initWithArray:self.datasource.copy];
    [self.datasource removeAllObjects];
    
    for(NSInteger i=0; i<newArr.count; i++)
    {
        NSMutableDictionary *dic = [[NSMutableDictionary alloc] initWithDictionary:newArr[i]];
        [dic setValue:@"0" forKey:@"IsSelect"];
        [self.datasource addObject:dic];
    }
    
    self.selectIndex = -1;
    [self.coll reloadData];
}


- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
  
    if (self) {
        self.backgroundColor = [UIColor clearColor];
    }
    
    return self;
}





#pragma mark UICollectionView Delegate&&Datasource methods - - - - - - - - - - -
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section
{
    return 0;
}
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    
    return 0;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    return CGSizeMake(90 , 80);
}
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.datasource.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    
    static NSString *cellIdentifier = @"SVGGPViewCell";
    
    SVGGPViewCell *cell = [self.coll dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    
    [cell showGPData:self.datasource[indexPath.row]];
    
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    [self reloadUISelect:indexPath.row];
    
    NSDictionary *dic = self.datasource[indexPath.row];
    NSString *IsSelect = [NSString stringWithFormat:@"%@",dic[@"IsSelect"]];
    
    BOOL isselect = NO;
    
    if([IsSelect isEqualToString:@"1"])
    {
        isselect = YES;
    }
        
    self.block(self.selectIndex, self.datasource[indexPath.row], isselect);
    
}


- (void)reloadUISelect:(NSInteger)index
{

    NSMutableDictionary *dic = [[NSMutableDictionary alloc] initWithDictionary:self.datasource[index]];
    NSString *IsSelect = dic[@"IsSelect"];
    
    if([IsSelect isEqualToString:@"1"])
    {
        // 表示选中，要取消
        [dic setValue:@"0" forKey:@"IsSelect"];
        [self.datasource replaceObjectAtIndex:index withObject:dic];
        self.selectIndex = -1;
    }else
    {
        // 表示选中其他项
        self.selectIndex = index;
        for(NSInteger i=0; i<self.datasource.count; i++)
        {
            NSMutableDictionary *dic = [[NSMutableDictionary alloc] initWithDictionary:self.datasource[i]];
            [dic setValue:@"0" forKey:@"IsSelect"];
            [self.datasource replaceObjectAtIndex:i withObject:dic];
        }
        
        NSMutableDictionary *dic = self.datasource[index];
        [dic setValue:@"1" forKey:@"IsSelect"];
        [self.datasource replaceObjectAtIndex:index withObject:dic];
    }
    
    [self.coll reloadData];
}


- (UICollectionView *)coll{
    
    if(!_coll)
    {
        UICollectionViewFlowLayout *flowLayout=[[UICollectionViewFlowLayout alloc]init];
        [flowLayout setItemSize:CGSizeMake(90, 80)];
        [flowLayout setScrollDirection:UICollectionViewScrollDirectionHorizontal];
        flowLayout.sectionInset=UIEdgeInsetsMake(0, 0, 0, 0);
        
        _coll = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 0, 0) collectionViewLayout:flowLayout];
        _coll.dataSource = self;
        _coll.delegate = self;
        _coll.backgroundColor = [UIColor colorWithRed:240/255.0f green:240/255.0f blue:240/255.0f alpha:1];
        
        
        [self addSubview:_coll];
        
                
        UINib *cellNib=[UINib nibWithNibName:@"SVGGPViewCell" bundle:nil];
        [_coll registerNib:cellNib forCellWithReuseIdentifier:@"SVGGPViewCell"];
        

        [_coll mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.bottom.mas_equalTo(self);
        }];
    }
    
    return _coll;
    
}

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
