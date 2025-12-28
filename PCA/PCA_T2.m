clear all
clc
close all

casenum=3
Time=[];

filename=['C:\Zhangchengyi\MYcode\sparseCNN\data\tep',num2str(casenum),'_original.mat'];
load (filename) %%加载原始数据 %数据不太对，load label
fea_label=label;
train_normal=input(1:800,:);
test_fea=input;
%%%%%%%%%%%%%%%%%normalization 归一化数据%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
num=size(train_normal,1);
max_trainx=max(train_normal);
min_trainx=min(train_normal);
train_fea=(train_normal-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
num=size(test_fea,1);
test_fea=(test_fea-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));

%%%%%%消除NaN的值%%%%%%%%%%%%%
train_fea(isnan(train_fea))=0;%判断数组中的元素是否包含 Notanumber 的值。如果 A 的某些元素是 NaN，TF = isnan(A) 返回大小与 A 相同，相应位置包含逻辑值 1 (true) 而其他位置为逻辑值 0 (false) 的数组。
train_fea(train_fea==Inf)=0;%Inf  无穷大
test_fea(isnan(test_fea))=0;
test_fea(test_fea==Inf)=0;

tic
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%LDA%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
[mappedX, mapping, eigvalue] = LDA(label,test_fea); 
train_data=mappedX(1:800,:);
mv=mean(train_fea);
mc=cov(train_fea);  %矩阵协方差矩阵
%train
t2_0=[];
for i=1:size(train_fea,1)
    data=train_fea(i,:);
    t2_0=[t2_0 (data-mv)*((mc)^-1)*(data-mv)'];
end
%test
t2=[]; 
for i=1:size(test_fea,1)
    data=test_fea(i,:);%取一个原始样本 train_data已经是降维以后的数据
    t2=[t2 (data-mv)*((mc)^-1)*(data-mv)'];
end    

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%PCA%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% COEFF=[];
% SCORE=[]; 
% latent=[];
% 
% [COEFF,SCORE,latent,tsquare] = pca(train_fea);
% aa=cumsum(latent)./sum(latent);%245 %cumsum计算元素累加的函数
% dim=2; %2个维度
% P=COEFF(:,1:dim); %%降维降到dim=2维。（原矩阵X*coeff（：；1：dim））得到新数据） (降维：取分数最高的重要的前dim个特征数据？？)
% latent1=eye(dim,dim).*repmat(latent(1:dim,:)',dim,1); %eye()单位矩阵 latent：贡献率矩阵
% %%%%%%%%%%%%%%训练数据%%%%%%%%%%%%%%%
% 
% t2_0=[];
% for i=1:size(train_fea,1)
%     data=train_fea(i,:);%取一个样本
%     t=data*P; 
%     t2_0=[t2_0 t*(latent1^-1)*t'];
% end
% %%%%%%%%%%%%%%测试数据%%%%%%%%%%%%%%%%
% 
% t2=[];
% for i=1:size(test_fea,1)%遍历每一行train_fea数据
%     data=test_fea(i,:);%取每一行数据
%     t=data*P; %得到一个转换数据
%     t2=[t2 t*(latent1^-1)*t'];
% end

%%
[t2_thr,FDR_T,FAR_T]= KDE_zcy(t2_0,t2,800,800*2,0.99);

Time=toc
xlswrite('C:\Zhangchengyi\MYcode\sparseCNN\result_T2\shijian\time.xls', Time, 'lda','A3');
