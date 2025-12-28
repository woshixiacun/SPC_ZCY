clear
clc


%% TEP
load('E:\MYcode\MR_SAE\data\TEP\train_data.mat')

max_trainx=max(train_x);
min_trainx=min(train_x);

num=size(train_x,1);
train_x=(train_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
train_x = double(train_x(:,:));

save('E:\MYcode\MR_SAE\data\TEP\d0','train_x')

for k=1:21
    if (k>=1)&&(k<=9)
        filename=['E:\MYcode\TE_process\d0',num2str(k),'_te.dat'];
        test_x=load(filename);
        
        num=size(test_x,1);
        test_x=(test_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
        test_x = double(test_x(:,:));
        
        savepath=['E:\MYcode\MR_SAE\data\TEP\d',num2str(k),'_te.mat'];
        save(savepath,'test_x')
    end

    if k>=10
        filename=['E:\MYcode\TE_process\d',num2str(k),'_te.dat'];
        test_x=load(filename);
        
        num=size(test_x,1);
        test_x=(test_x-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
        test_x = double(test_x(:,:));
        
        savepath=['E:\MYcode\MR_SAE\data\TEP\d',num2str(k),'_te.mat'];
        save(savepath,'test_x')

    end
end