clear 
clc
close all

%%
%each fault
te_nor=160;
te_ab=800;
%%
%fea
spe_all=[];
t2_all=[];
spe_FAR=[];
t2_FAR=[];
name=0
%%
%load train data
load('C:\Zhangchengyi\MYcode\MR_SAE\data\TEP\d0.mat')

%load teain feature
path=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\faeture\',num2str(name),'\fea0.mat'];
load(path)
train_fea=re_fea; %  % encoded feature 
train_re_fea=re_fea; %reconstructed feature


%% spe
xx1 = train_x; 
xx2 = train_re_fea; 
residual_0 = xx1-xx2;
rr_0 = sum((xx1-xx2).^2,2); 
%% t2
mv=mean(train_fea);
mc=cov(train_fea);
t2_0=[];
for i=1:size(train_fea,1)
     data=train_fea(i,:);
     t2_0=[t2_0 (data-mv)*pinv(mc)*(data-mv)'];
end

%test
for k=1:21
    %% 
    %load test data
    filename1= ['C:\Zhangchengyi\MYcode\MR_SAE\data\TEP\d',num2str(k),'_te.mat'];
    load(filename1);

    %load test feature
    filename2=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\faeture\',num2str(name),'\fea',num2str(k),'.mat'];
    load(filename2);
    test_fea=re_fea; %
    test_re_fea=re_fea;

%% spe
    xx1 = test_x; 
    xx2 = test_re_fea;
    residual=xx1-xx2;
    rr= sum((xx1-xx2).^2,2); 
%% t2
    t2=[];
    for i=1:size(test_fea,1)
         data=test_fea(i,:);
         t2=[t2 (data-mv)*pinv(mc)*(data-mv)'];
    end

    %%%%%%%%%%%%%设置阈值%%%%%%%%%%%%%%%%%
    [spe_thr,FDR_S,FAR_S]= KDE_zcy(rr_0',rr',te_nor,te_ab,0.99); 
    [t2_thr,FDR_T,FAR_T]= KDE_zcy(t2_0,t2,te_nor,te_ab,0.99);
    
    spe_all=[spe_all;FDR_S*100];
    spe_FAR=[spe_FAR;FAR_S*100];
    t2_all=[t2_all;FDR_T*100];
    t2_FAR=[t2_FAR;FAR_T*100];
    
    
%% 画图
%     %正常部分
%     figure('Visible','off');%
%     plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(ones(1,te_nor)*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\SMR_DS_CAE\result\TEP_smrdsCAE\0',num2str(k),'MRSAE_fea_spe.png'];
%     saveas(gcf,savepath)
%     
%     figure('Visible','off');%
%     plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(ones(1,te_nor)*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\SMR_DS_CAE\result\TEP_smrdsCAE\0',num2str(k),'MRSAE_fea_T2.png'];
%     saveas(gcf,savepath)
%     
%     % %全部
%     figure('Visible','off');%
%     plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(te_nor+1:te_nor+te_ab,rr(te_nor+1:end),'b','Linewidth',1.5)
%     hold on;
%     plot(ones(1,size(rr,1))*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
%     xlabel('Sample','FontSize',36,'Fontname','Times');
%     ylabel('SPE','FontSize',36,'Fontname','Times');
%     title('SMR-DS-CAE','FontSize',36,'Fontname','Times')
%     legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\SMR_DS_CAE\result\TEP_smrdsCAE\',num2str(k),'MRSAE_fea_spe.png'];
%     saveas(gcf,savepath)
%     
%     figure('Visible','off');
%     plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(te_nor+1:te_nor+te_ab,t2(te_nor+1:end),'b','Linewidth',1.5)
%     hold on;
%     plot(ones(1,size(t2,2))*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
%     xlabel('Sample','FontSize',36,'Fontname','Times');
%     ylabel('T-square','FontSize',36,'Fontname','Times');
%     title('SMR-DS-CAE','FontSize',36,'Fontname','Times')
%     legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\SMR_DS_CAE\result\TEP_smrdsCAE\',num2str(k),'MRSAE_fea_T2.png'];
%     saveas(gcf,savepath)
%     
%     close all
end
result=[spe_FAR,spe_all,t2_FAR,t2_all]
ave=mean(result,1)
savepath=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\result_',num2str(name),'.mat'];
save(savepath,'result','ave')

