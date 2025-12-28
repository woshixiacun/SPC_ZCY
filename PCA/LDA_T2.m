clear all
clc
close all
%%%%%把所有的数据做mapping以后，用前960正常数据作为训练求协方差和均值
%case 1
% load ('E:\MYcode\sparseCNN\data\tep01_original.mat') %%加载原始数据的label
% load('E:\MYcode\tep数据\d00_te.dat')
% data=d00_te;
% load('E:\MYcode\tep数据\d04_te.dat')
% data=[data;d04_te];
% load('E:\MYcode\tep数据\d13_te.dat')
% data=[data;d13_te];

%case 2
% load ('E:\MYcode\sparseCNN\data\tep02_original.mat') %%加载原始数据的label
% load('E:\MYcode\tep数据\d00_te.dat')
% data=d00_te;
% load('E:\MYcode\tep数据\d06_te.dat')
% data=[data;d06_te];
% load('E:\MYcode\tep数据\d12_te.dat')
% data=[data;d12_te];
% load('E:\MYcode\tep数据\d13_te.dat')
% data=[data;d13_te];

%case 3
load ('E:\MYcode\sparseCNN\data\tep03_original.mat') %%加载原始数据的label
load('E:\MYcode\tep数据\d00_te.dat')
data=d00_te;
load('E:\MYcode\tep数据\d04_te.dat')
data=[data;d04_te];
load('E:\MYcode\tep数据\d09_te.dat')
data=[data;d09_te];
load('E:\MYcode\tep数据\d11_te.dat')
data=[data;d11_te];
%%%%%%%%%%%%%%%
% train_original=data(1:960,:);
% test_original=data;
%%%%%%%%%%%%%%%把所有的数据做LDA 降维
[mappedX, mapping, eigvalue] = LDA(label,data); %第一个输出为映射得到的结果，第二个输出为映射方式（矩阵）
%mappedX1=data*mapping1
%%投影矩阵应该由训练数据求得还是全部数据求得？？
P=mapping; 
%%%%%%%%%%%%%%%
train_normal=mappedX(1:960,:);%正常的测试数据 
test_data=mappedX;
%%%%%%%%%%%%%%%%%normalization 归一化数据%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
num=size(train_normal,1);
max_trainx=max(train_normal);
min_trainx=min(train_normal);
train_data=(train_normal-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
num=size(test_data,1);
test_data=(test_data-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));

%%%%%%消除NaN的值
train_data(isnan(train_data))=0;%判断数组中的元素是否包含 Notanumber 的值。如果 A 的某些元素是 NaN，TF = isnan(A) 返回大小与 A 相同，相应位置包含逻辑值 1 (true) 而其他位置为逻辑值 0 (false) 的数组。
train_data(train_data==Inf)=0;%Inf  无穷大
test_data(isnan(test_data))=0;
test_data(test_data==Inf)=0;

%%%%%%%%%%%%%
numnor=1:960; %正常数据数
num1=961:960*2;%错误1数
num2=(960*2+1):960*3;%错误2数
num3=(960*3+1):960*4;%错误3数

train_num=960;
%%%%%%%%%%%% T 2 控制图%%%%%%%%%%
mv=mean(train_data);
mc=cov(train_data);  %矩阵协方差矩阵
%%%%%%%%%%%%%% train %%%%%%%%%%%
t2=[];
% spe=[];
for i=1:train_num
    
    data=train_data(i,:);%取一个样本 train_data已经是降维以后的数据
    t2=[t2 (data-mv)*((mc)^-1)*(data-mv)']; %求t2控制图应该用投影到低维的数据做
   
%     %%%%基于LDA的SPE
%     x_bar=data*P'; %预测数据/重构以后的数据
%     e=train_original(i,:)-x_bar;
%     spe=[spe e*e'];

end    
dim=size(P,2);
% g=std(spe)*std(spe)/(2*mean(spe)); 
% h=2*mean(spe)*mean(spe)/(std(spe)*std(spe));
% log_thr=g*chi2inv(0.99,h);%SPE的控制界限，0.99是使用者选择的参数

t2_thr=dim*(train_num*train_num-1)*finv(0.99,dim,(train_num-dim))/(train_num*(train_num-dim));%t2的控制界限

% %%%%%%%%%%%%画 SPE%%%%%%%%%%%%%%%%%
% figure(1)
% xlim([0,train_num]);%对x轴设定显示范围 
% plot(numnor,spe(numnor),'m','LineWidth',1.5); %正常数据
% hold on;
% plot(ones(size(spe,2))*log_thr,'r--');
% legend('Normal','Threshold','Location','Northwest');
% set(gcf,'Position',[50,60,1000,600]);%设置图片大小
% set(gca,'FontSize',14);%设置坐标轴的字体和大小
% xlabel('Sample','FontSize',20);
% ylabel('SPE','FontSize',20);
% saveas(gcf,'E:\MYcode\T2\result\LDA_spe_nor.png')

%%%%%%%%%%%%画 T 2%%%%%%%%%%%%%%%%%
figure(2)
plot(numnor,t2(numnor),'m','LineWidth',1.5); %正常数据
hold on;
plot(ones(size(t2,2))*t2_thr,'r--');
legend('Normal','Threshold','Location','Northwest');

set(gcf,'Position',[50,60,1000,600]);%设置图片大小
set(gca,'FontSize',14);%设置坐标轴的字体和大小
xlabel('Sample','FontSize',20);
ylabel('T-square','FontSize',20);
% saveas(gcf,'E:\MYcode\T2\result\LDA_t2_nor.png')

%%%%%%%%%%%%%%%%% test %%%%%%%%%%%%%%%
t2=[]; 
spe=[];
for i=1:size(test_data,1)
    
    data=test_data(i,:);%取一个原始样本 train_data已经是降维以后的数据
    t2=[t2 (data-mv)*((mc)^-1)*(data-mv)'];
    %%%%基于LDA的SPE
%     x_bar=data*P'; %预测数据/重构以后的数据
%     e=test_original(i,:)-x_bar;
%     spe=[spe e*e'];

end    
save('E:\MYcode\T2\result\testdataset.mat','t2','t2_thr') %,'spe','log_thr'
% D1=size(find(spe(1:960)>log_thr),2); % spe图找出大于阈值的值
% D2=size(find(spe(961:960*2)>log_thr),2);
% D3=size(find(spe((960*2+1):960*3)>log_thr),2);
% D4=size(find(spe((960*3+1):960*4)>log_thr),2);
 
S1=size(find(t2(1:960)>t2_thr),2);% t2 图找出大于阈值的值
S2=size(find(t2(961:960*2)>t2_thr),2);
S3=size(find(t2((960*2+1):960*3)>t2_thr),2);
S4=size(find(t2((960*3+1):960*4)>t2_thr),2);
save('E:\MYcode\T2\result\num.mat','S1','S2','S3','t2_thr','S4')%,'D1','D2','D3','log_thr','D4'
% %%%%%%%%%%%%画 SPE%%%%%%%%%%%%%%%%%
% figure(3)
% plot(numnor,spe(numnor),'m','LineWidth',1.5); %正常数据
% hold on
% plot(num1,spe(num1),'c');%错误1
% hold on
% plot(num2,spe(num2),'g');%错误2
% hold on
% plot(num3,spe(num3),'b');%错误3
% hold on;
% plot(ones(size(spe,2))*log_thr,'r--');
% % legend('Normal','Faults 4','Faults 13','Threshold','Location','Northwest');
% % legend('Normal','Faults 6','Faults 12','Faults 13','Threshold','Location','Northwest');
% legend('Normal','Faults 4','Faults 9','Faults 11','Threshold','Location','Northwest');
% hold on
% plot([960 960], get(gca, 'YLim'), 'm')  %画一条竖着的分割线
% hold on
% plot([2*960 2*960], get(gca, 'YLim'), 'c') 
% hold on
% plot([3*960 3*960], get(gca, 'YLim'), 'g')
% title('(b)');
% set(gcf,'Position',[50,60,1000,600]);%设置图片大小
% set(gca,'FontSize',14);%设置坐标轴的字体和大小
% xlabel('Sample','FontSize',20);
% ylabel('SPE','FontSize',20);
% saveas(gcf,'E:\MYcode\T2\result\LDA_spe.png')

%%%%%%%%%%%%画 T 2%%%%%%%%%%%%%%%%%
figure(4)
plot(numnor,t2(numnor),'m','LineWidth',1.5); %正常数据
hold on
plot(num1,t2(num1),'c');%错误1
hold on
plot(num2,t2(num2),'g');%错误2
hold on
plot(num3,t2(num3),'b');%错误3
hold on;
plot(ones(size(t2,2))*t2_thr,'r--');
% legend('Normal','Faults 4','Faults 13','Threshold','Location','Northwest');
% legend('Normal','Faults 6','Faults 12','Faults 13','Threshold','Location','Northwest');
legend('Normal','Faults 4','Faults 9','Faults 11','Threshold','Location','Northwest');
hold on
plot([960 960], get(gca, 'YLim'), 'm')  %画一条竖着的分割线
hold on
plot([2*960 2*960], get(gca, 'YLim'), 'c') 
hold on
plot([3*960 3*960], get(gca, 'YLim'), 'g')
title('(c)');
set(gcf,'Position',[50,60,1000,600]);%设置图片大小
set(gca,'FontSize',14);%设置坐标轴的字体和大小
xlabel('Sample','FontSize',20);
ylabel('T-square','FontSize',20);

% saveas(gcf,'E:\MYcode\T2\result\LDA_t2.png')





%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% LDA: Linear Discriminant Analysis 
%
%       [Y, eigvector, eigvalue] = LDA(gnd, data)
% 
%             Input:
%               data  - Data matrix. Each row vector of data is a data point.
%               gnd   - Colunm vector of the label information for each
%                       data point. 
%
%             Output:
%               eigvector - Each column is an embedding function, for a new
%                           data point (row vector) x,  y = x*eigvector
%                           will be the embedding result of x.
%               eigvalue  - The sorted eigvalue of LDA eigen-problem. 
%               Y         - Y = data*eigvector 
%


