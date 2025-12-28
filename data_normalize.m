clear
clc
%% num（仿真数据集预处理）
% for i=1:3
%     filename=['E:\MYcode\MR_SAE\data\case1\没有归一化\num_',num2str(i),'.mat'];
%     load(filename)
%     train_x=normal;
%     test_x1=fault1;
%     test_x2=fault2;
    

% load('E:\MYcode\MR_SAE\data\case3\train_data')
% train_x=train_data;
% load('E:\MYcode\MR_SAE\data\case3\test_data1')
% test_x1=test_data;
% load('E:\MYcode\MR_SAE\data\case3\test_data2')
% test_x2=test_data;
% load('E:\MYcode\MR_SAE\data\case3\test_data3')
% test_x3=test_data;

% load('E:\MYcode\CASE_wafer\data\0\semic_data')
% train_x=training;
% test_x=testing;

data=[];
for i=1:5
    filename=['C:\Zhangchengyi\MYcode\MR_SAE\data\pen\normal\',num2str(i),'.txt'];
    d0=load (filename);
    d0(:,1)=[];
    data=[data;d0];
end
train_x=data;
%
data=[];
for i=1:10
    filename=['C:\Zhangchengyi\MYcode\MR_SAE\data\pen\normal\',num2str(i),'.txt'];
    d0=load (filename);
    d0(:,1)=[];
    data=[data;d0];
end
normal=data;
%

data=[];
for i=1:10
    filename=['C:\Zhangchengyi\MYcode\MR_SAE\data\pen\fault1\',num2str(i),'.txt'];
    d0=load (filename);
    d0(:,1)=[];
    data=[data;d0];
end
test_x1=[normal(1:5*400,:); data];
data=[];
for i=1:10
    filename=['C:\Zhangchengyi\MYcode\MR_SAE\data\pen\fault2\',num2str(i),'.txt'];
    d0=load (filename);
    d0(:,1)=[];
    data=[data;d0];
end
test_x2=[normal(1*400+1:6*400,:); data];
data=[];
for i=1:10
    filename=['C:\Zhangchengyi\MYcode\MR_SAE\data\pen\fault3\',num2str(i),'.txt'];
    d0=load (filename);
    d0(:,1)=[];
    data=[data;d0];
end
test_x3=[normal(2*400+1:7*400,:); data];
data=[];
for i=1:10
    filename=['C:\Zhangchengyi\MYcode\MR_SAE\data\pen\fault4\',num2str(i),'.txt'];
    d0=load (filename);
    d0(:,1)=[];
    data=[data;d0];
end
test_x4=[normal(3*400+1:8*400,:); data];;
data=[];
for i=1:10
    filename=['C:\Zhangchengyi\MYcode\MR_SAE\data\pen\fault5\',num2str(i),'.txt'];
    d0=load (filename);
    d0(:,1)=[];
    data=[data;d0];
end
test_x5=[normal(4*400+1:9*400,:); data];;
%% std归一化
% % meanv=mean(train_x);
% % meanstd=std(train_x);
% % datanum=size(train_x,1);
% % 
% % train_x=(train_x-repmat(meanv,datanum,1))./repmat(meanstd,datanum,1);
% % datanum=size(test_x,1);
% % test_x=(test_x-repmat(meanv,datanum,1))./repmat(meanstd,datanum,1);
% %
% max_trainx=max(train_x);
% min_trainx=min(train_x);
% num=size(train_x,1);
% train_x=(train_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
% %
% num=size(test_x,1);
% test_x=(test_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
% 
% %%%%%%消除NaN的值%%%%%%%%%%%%%
% train_x(isnan(train_x))=0;
% train_x(train_x==Inf)=0;
% test_x(isnan(test_x))=0;
% test_x(test_x==Inf)=0;
% 
% save('E:\MYcode\CASE_wafer\data\semi_4','train_x','test_x')

    %%
    max_trainx=max(train_x);
    min_trainx=min(train_x);
    num=size(train_x,1);
    train_x=(train_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));

    %%%%%%消除NaN的值%%%%%%%%%%%%%
    train_x(isnan(train_x))=0;
    train_x(train_x==Inf)=0;

    %
    num=size(test_x1,1);
    test_x1=(test_x1-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
    fault1=test_x1;
    %%%%%%消除NaN的值%%%%%%%%%%%%%    
    fault1(isnan(fault1))=0;
    fault1(fault1==Inf)=0;
    %
    num=size(test_x2,1);
    test_x2=(test_x2-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
    fault2=test_x2;
    %%%%%%消除NaN的值%%%%%%%%%%%%%    
    fault2(isnan(fault2))=0;
    fault2(fault2==Inf)=0;
    %
    num=size(test_x3,1);
    test_x3=(test_x3-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
    fault3=test_x3;
    %%%%%%消除NaN的值%%%%%%%%%%%%%    
    fault3(isnan(fault3))=0;
    fault3(fault3==Inf)=0;
    %
    num=size(test_x4,1);
    test_x4=(test_x4-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
    fault4=test_x4;
    %%%%%%消除NaN的值%%%%%%%%%%%%%    
    fault4(isnan(fault4))=0;
    fault4(fault4==Inf)=0;
        %
    num=size(test_x5,1);
    test_x5=(test_x5-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
    fault5=test_x5;
    %%%%%%消除NaN的值%%%%%%%%%%%%%    
    fault5(isnan(fault5))=0;
    fault5(fault5==Inf)=0;
    save('C:\Zhangchengyi\MYcode\MR_SAE\data\pen\pen.mat','train_x','fault1','fault2','fault3','fault4','fault5')
%     savepath=['E:\MYcode\MR_SAE\data\case1\num0',num2str(i),'.mat'];
%     save(savepath,'normal','fault1','fault2')
% save('E:\MYcode\MR_SAE\data\case3\num01','normal','fault1','fault2','fault3')
% end


%% TEP
% load('E:\MYcode\MR_SAE\data\TEP\train_data.mat')
% 
% max_trainx=max(train_x);
% min_trainx=min(train_x);
% 
% num=size(train_x,1);
% train_x=(train_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
% train_x = double(train_x(:,:));
% 
% save('E:\MYcode\MR_SAE\data\TEP\d0','train_x')
% 
% for k=1:21
%     if (k>=1)&&(k<=9)
%         filename=['E:\MYcode\TE_process\d0',num2str(k),'_te.dat'];
%         test_x=load(filename);
%         
%         num=size(test_x,1);
%         test_x=(test_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
%         test_x = double(test_x(:,:));
%         
%         savepath=['E:\MYcode\MR_SAE\data\TEP\d',num2str(k),'_te.mat'];
%         save(savepath,'test_x')
%     end
% 
%     if k>=10
%         filename=['E:\MYcode\TE_process\d',num2str(k),'_te.dat'];
%         test_x=load(filename);
%         
%         num=size(test_x,1);
%         test_x=(test_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
%         test_x = double(test_x(:,:));
%         
%         savepath=['E:\MYcode\MR_SAE\data\TEP\d',num2str(k),'_te.mat'];
%         save(savepath,'test_x')
% 
%     end
% end