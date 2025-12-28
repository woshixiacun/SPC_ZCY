clear 
clc
close all

%each fault
te_nor=2000;
te_ab=4000;

%load train data
load('C:\Zhangchengyi\MYcode\MR_SAE\data\pen\pen.mat')

% %% KPCA
% Kspe_FDR=[];
% Kt2_FDR=[];
% Kspe_FAR=[];
% Kt2_FAR=[];
% %%模型建立

% Xtrain=train_x;
% [XX_row,XX_col]=size(Xtrain);%取训练数据阵的行和列数
% %%计算训练数据的核矩阵
% for i=1:XX_row
%  for j=1:XX_row
%     kX(i,j)=exp(-(norm(Xtrain(i,:)-Xtrain(j,:))).^2/3000);
%  end
% end
% lmX=1/XX_row*ones(XX_row);%定义训练数据的IN
% Kp=kX-lmX*kX-kX*lmX+lmX*kX*lmX;%对训练数据的核矩阵K均值中心化处理
% %%奇异值分解
% [U,S,V]=svd(Kp/XX_row);
% lamda=S;
% P=V;
% lamda=diag(lamda);
% %%求主元个数
% npc=1;
% while sum(lamda(1:npc))/sum(lamda)<0.9
%     npc=npc+1;
% end
% lamda=diag(lamda);
% for i=1:XX_row
%     P(:,i)=P(:,i)/(norm(P(:,i))*sqrt(XX_row*S(i,i)));
% end
% %%计算控制限
% %T2统计量
% tnew=P(:,1:npc)'*Kp;
% tnew1=tnew';
% for i=1:XX_row
%         T20(i)=tnew1(i,:)*inv(lamda(1:npc,1:npc))*tnew1(i,:)';  
% end
% tX=Kp*P;%计算SPE时要用到
% for i=1:XX_row
%        spe0(i)=sum(tX(i,npc+1:XX_col).^2);
% end
% %%在线监测
% for k=1:5
%     k
%     %load test data
%     eval(['Xtest=fault',num2str(k),';'])%载入检测数据
%     [XC_row,XC_col]=size(Xtest);%取测试数据阵的行和列数
%     
%     %求新核矩阵
%     for i=1:XC_row
%             for j=1:XX_row
%       Ky(i,j)=exp(-(norm(Xtest(i,:)-Xtrain(j,:)))^2/3000);   
%             end
%     end
%     %对测试数据的核矩阵K均值中心化处理
%     lmC=1/XC_row*ones(XC_row);
%     kp1=Ky'-kX*lmC-lmC*Ky'+lmC*kX*lmX;
%     %T2统计量
%     tnew=P(:,1:npc)'*kp1;
%     tnew1=tnew';
%     for i=1:XC_row
%             T2(i)=tnew1(i,:)*inv(lamda(1:npc,1:npc))*tnew1(i,:)';  
%     end
%     %SPE统计量
%      tnew=P(:,npc+1:XC_col)'*kp1;
%      tnew1=tnew';
%     for i=1:XC_row
%            spe(i)=sum( tnew1(i,:).^2);
%     end
%     %设置阈值
%     [SPEControlLimit, FDR_S, FAR_S] = KDE_zcy(spe0, spe, te_nor, te_ab, 0.99);
%     [T2ControlLimit, FDR_T, FAR_T] = KDE_zcy(T20, T2, te_nor, te_ab, 0.99);
%     Kspe_FDR=[Kspe_FDR;FDR_S];
%     Kt2_FDR=[Kt2_FDR;FDR_T];
%     Kspe_FAR=[Kspe_FAR;FAR_S];
%     Kt2_FAR=[Kt2_FAR;FAR_T];
%     
%     %% 画图
% %     figure('Visible','off');%
% %     plot(1:te_nor,spe(1:te_nor),'m','Linewidth',1.5)
% %     hold on
% %     plot(ones(1,te_nor)* SPEControlLimit,'r--','Linewidth',1.5);%画出threshold的线
% %     set(gcf,'Position',[5,5,1600,800])
% %     set(gca,'LooseInset',get(gca,'TightInset'))
% %     set(gca,'FontSize',36,'Fontname','Times');
% %     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\KPCA\0',num2str(k),'KPCA_spe.png'];
% %     saveas(gcf,savepath)
% %     
% %     figure('Visible','off');
% %     plot(1:te_nor,T2(1:te_nor),'m','Linewidth',1.5)
% %     hold on
% %     plot(ones(1,te_nor)*T2ControlLimit,'r--','Linewidth',1.5);%画出threshold的线
% %     set(gcf,'Position',[5,5,1600,800])
% %     set(gca,'LooseInset',get(gca,'TightInset'))
% %     set(gca,'FontSize',36,'Fontname','Times');
% %     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\KPCA\0',num2str(k),'KPCA_T2.png'];
% %     saveas(gcf,savepath)
% 
%     
%     figure('Visible','off');%
%     plot(1:te_nor,spe(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(te_nor+1:te_nor+te_ab,spe(te_nor+1:end),'b','Linewidth',1.5)
%     hold on;
%     plot(ones(1,size(spe,2))* SPEControlLimit,'r--','Linewidth',1.5);%画出threshold的线
%     xlabel('Sample','FontSize',36,'Fontname','Times');
%     ylabel('SPE','FontSize',36,'Fontname','Times');
%     title('KPCA-based monitoring','FontSize',36,'Fontname','Times')
%     legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\KPCA\',num2str(k),'KPCA_spe.png'];
%     saveas(gcf,savepath)
%     
%     figure('Visible','off');%
%     plot(1:te_nor,T2(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(te_nor+1:te_nor+te_ab,T2(te_nor+1:end),'b','Linewidth',1.5)
%     hold on;
%     plot(ones(1,size(T2,2))*T2ControlLimit,'r--','Linewidth',1.5);%画出threshold的线
%     xlabel('Sample','FontSize',36,'Fontname','Times');
%     ylabel('T-square','FontSize',36,'Fontname','Times');
%     title('KPCA-based monitoring','FontSize',36,'Fontname','Times')
%     legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\KPCA\',num2str(k),'KPCA_T2.png'];
%     saveas(gcf,savepath)
%     
%     close all
%     
% end
% 
% result_KPCA=[Kspe_FAR Kspe_FDR Kt2_FAR Kt2_FDR]*100
% ave=mean(result_KPCA);
% save('C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\KPCA\KPCA.mat','result_KPCA','ave')

%% PCA 
pcaspe_FDR=[];
pcat2_FDR=[];
pcaspe_FAR=[];
pcat2_FAR=[];
%train
[COEFF,SCORE,latent,tsquare] = pca(train_x);%
dim=2;
P=COEFF(:,1:dim);
latent1=eye(dim,dim).*repmat(latent(1:dim,:)',dim,1);
%%%% train
pcaspe_0=[];
pcat2_0=[];
for i=1:size(train_x,1)
    data=train_x(i,:);
    t=data*P;
    x_bar=t*P';
    e=data-x_bar;
    pcaspe_0=[pcaspe_0 e*e'];
    pcat2_0=[pcat2_0 t*(latent1^-1)*t'];
end

for k=1:5
    k
    %load test data
 eval(['test_x=fault',num2str(k),';'])%载入检测数据;
    
    %%%% test
    pcaspe=[];
    pcat2=[];
    for i=1:size(test_x,1)
        data=test_x(i,:);
        t=data*P;
        x_bar=t*P';
        e=data-x_bar;
        pcaspe=[pcaspe e*e'];
        pcat2=[pcat2 t*(latent1^-1)*t'];
    end
%设置阈值
    [pcaspe_thr,FDR_pcaspe,FAR_pcaspe]= KDE_zcy(pcaspe_0,pcaspe,te_nor,te_ab,0.99);
    [pcat2_thr,FDR_pcat2,FAR_pcat2]= KDE_zcy(pcat2_0,pcat2,te_nor,te_ab,0.99);
    pcaspe_FDR=[pcaspe_FDR;FDR_pcaspe];
    pcaspe_FAR=[pcaspe_FAR;FAR_pcaspe];
    pcat2_FDR=[pcat2_FDR;FDR_pcat2];
    pcat2_FAR=[pcat2_FAR;FAR_pcat2];

%     figure('Visible','off');
%     plot(1:te_nor,pcaspe(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(ones(1,te_nor)* pcaspe_thr,'r--','Linewidth',1.5);%画出threshold的线
%     set(gcf,'Position',[5,5,1600,800])
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\PCA\0',num2str(k),'PCA_spe.png'];
%     saveas(gcf,savepath)
%     
%     figure('Visible','off');
%     plot(1:te_nor,pcat2(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(ones(1,te_nor)*pcat2_thr,'r--','Linewidth',1.5);%画出threshold的线
%     set(gcf,'Position',[5,5,1600,800])
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\PCA\0',num2str(k),'PCA_t2.png'];
%     saveas(gcf,savepath)

    
    figure('Visible','off');
    plot(1:te_nor,pcaspe(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(te_nor+1:te_nor+te_ab,pcaspe(te_nor+1:end),'b','Linewidth',1.5)
    hold on;
    plot(ones(1,size(pcaspe,2))* pcaspe_thr,'r--','Linewidth',1.5);%画出threshold的线
    xlabel('Sample','FontSize',36,'Fontname','Times');
    ylabel('SPE','FontSize',36,'Fontname','Times');
    title('PCA-based monitoring','FontSize',36,'Fontname','Times')
    legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
    set(gcf,'Position',[5,5,1600,800])%设置图片大小
    set(gca,'FontSize',36,'Fontname','Times');
    set(gca,'LooseInset',get(gca,'TightInset'))
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\PCA\',num2str(k),'PCA_spe.png'];
    saveas(gcf,savepath)
    
    figure('Visible','off');
    plot(1:te_nor,pcat2(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(te_nor+1:te_nor+te_ab,pcat2(te_nor+1:end),'b','Linewidth',1.5)
    hold on;
    plot(ones(1,size(pcat2,2))*pcat2_thr,'r--','Linewidth',1.5);%画出threshold的线
    xlabel('Sample','FontSize',36,'Fontname','Times');
    ylabel('T-square','FontSize',36,'Fontname','Times');
    title('PCA-based monitoring','FontSize',36,'Fontname','Times')
    legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
    set(gcf,'Position',[5,5,1600,800])%设置图片大小
    set(gca,'FontSize',36,'Fontname','Times');
    set(gca,'LooseInset',get(gca,'TightInset'))
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\PCA\',num2str(k),'PCA_t2.png'];
    saveas(gcf,savepath)
    
    close all
end
result_PCA=[pcaspe_FAR pcaspe_FDR pcat2_FAR pcat2_FDR]*100
ave=mean(result_PCA);
save('C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\PCA\PCA.mat','result_PCA','ave')

%% SDAE
%SDAE
SDAEspe_FDR=[];
SDAEt2_FDR=[];
SDAEspe_FAR=[];
SDAEt2_FAR=[];
data_length=size(train_x,2);
% %%训练sae，分别对训练样本和测试样本建模，计算重构误差  
% rand('state',0)
% sae = saesetup([data_length 150 100 80]);
% sae.ae{1}.activation_function       = 'sigm';
% sae.ae{1}.learningRate              = 0.1;
% sae.ae{1}.inputZeroMaskedFraction   = 0.1;
% sae.ae{2}.activation_function       = 'sigm';
% sae.ae{2}.learningRate              = 0.1;
% sae.ae{2}.inputZeroMaskedFraction   = 0.1;
% sae.ae{3}.activation_function       = 'sigm';
% sae.ae{3}.learningRate              = 0.1;
% sae.ae{3}.inputZeroMaskedFraction   = 0.1;
% sae.ae{2}.output                    ='linear';%%
% opts.numepochs = 500;
% opts.batchsize = 50;
% sae = saetrain(sae, train_x, opts);%
% save('C:\Zhangchengyi\MYcode\MR_SAE\模型\tep_sae.mat','sae','opts')
load('C:\Zhangchengyi\MYcode\MR_SAE\模型\tep_sae.mat')
%%get feature
[ ~,  ~, train_x_fea, xb1,  ~,  ~]= sae_output_zcy(sae, train_x, opts);
%%%% train spe
xx=xb1.t; 
xx10=xx.a{1};
xx1 = xx10(:,2:end);
xx2=xx.a{3}; 
residual_0=xx1-xx2;
rr_0= sum((xx1-xx2).^2,2); 
%%%% Train t2
mv=mean(train_x_fea);
mc=cov(train_x_fea);
t2_0=[];
for i=1:size(train_x_fea,1)
     data=train_x_fea(i,:);
     t2_0=[t2_0 (data-mv)*pinv(mc)*(data-mv)'];
end
%test
for k=1:5
    k
eval(['test_x=fault',num2str(k),';'])%载入检测数据;
    
    %%get feature
    [~, ~, test_x_fea, xb2, ~, ~]= sae_output_zcy(sae, test_x, opts);
    %取test集的特征 
    xx=xb2.t; 
    xx10=xx.a{1};
    xx1 = xx10(:,2:end); 
    xx2=xx.a{3};
    residual=xx1-xx2;
    rr= sum((xx1-xx2).^2,2); 

    t2=[];
    for i=1:size(test_x_fea,1)
        data=test_x_fea(i,:);
        t2=[t2 (data-mv)*pinv(mc)*(data-mv)'];
    end
    % %%%%%%%%%%%%%设置阈值%%%%%%%%%%%%%%%%%
    [spe_thr,FDR_S,FAR_S]= KDE_zcy(rr_0',rr',te_nor,te_ab,0.999);
    [t2_thr,FDR_T,FAR_T]= KDE_zcy(t2_0,t2,te_nor,te_ab,0.999);
    SDAEspe_FDR=[SDAEspe_FDR;FDR_S];
    SDAEspe_FAR=[SDAEspe_FAR;FAR_S];
    SDAEt2_FDR=[SDAEt2_FDR;FDR_T];
    SDAEt2_FAR=[SDAEt2_FAR;FAR_T];

    figure('Visible','off')
    plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(ones(1,te_nor)*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
    set(gcf,'Position',[5,5,1600,800])
    set(gca,'LooseInset',get(gca,'TightInset'))
    set(gca,'FontSize',36,'Fontname','Times');
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\SDAE\0',num2str(k),'SDAE_fea_spe.png'];
    saveas(gcf,savepath)
    
    figure('Visible','off')
    plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(ones(1,te_nor)*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
    set(gcf,'Position',[5,5,1600,800])
    set(gca,'LooseInset',get(gca,'TightInset'))
    set(gca,'FontSize',36,'Fontname','Times');
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\SDAE\0',num2str(k),'SDAE_fea_T2.png'];
    saveas(gcf,savepath)
    
    figure('Visible','off')
    plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(te_nor+1:te_nor+te_ab,rr(te_nor+1:end),'b','Linewidth',1.5)
    hold on;
    plot(ones(1,size(rr,1))*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
    xlabel('Sample','FontSize',36,'Fontname','Times');
    ylabel('SPE','FontSize',36,'Fontname','Times');
    title('SDAE','FontSize',36,'Fontname','Times')
    legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
    set(gcf,'Position',[5,5,1600,800])
    set(gca,'FontSize',36,'Fontname','Times');
    set(gca,'LooseInset',get(gca,'TightInset'))
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\SDAE\',num2str(k),'SDAE_fea_spe.png'];
    saveas(gcf,savepath)
    
    figure('Visible','off')
    plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(te_nor+1:te_nor+te_ab,t2(te_nor+1:end),'b','Linewidth',1.5)
    hold on;
    plot(ones(1,size(t2,2))*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
    xlabel('Sample','FontSize',36,'Fontname','Times');
    ylabel('T-square','FontSize',36,'Fontname','Times');
    title('SDAE','FontSize',36,'Fontname','Times')
    legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
    set(gcf,'Position',[5,5,1600,800])
    set(gca,'FontSize',36,'Fontname','Times');
    set(gca,'LooseInset',get(gca,'TightInset'))
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\SDAE\',num2str(k),'SDAE_fea_T2.png'];
    saveas(gcf,savepath)
    
    close all
end
result_SDAE=[SDAEspe_FAR SDAEspe_FDR SDAEt2_FAR SDAEt2_FDR]*100
ave=mean(result_SDAE);
save('C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\SDAE\SDAE.mat','result_SDAE','ave')

%% LGPCA
LGspe_FDR=[];
LGt2_FDR=[];
LGspe_FAR=[];
LGt2_FAR=[];

sigma=2;
k=10;
no_dims=2;
[mapped, map] = lgpca(train_x, no_dims, k, sigma);
PP=map.M(:,1:2);
%%LGPCA 后得到的特征train
fea_train=train_x*PP;
%train
mv=mean(fea_train);
mc=cov(fea_train);  %矩阵协方差矩阵
spe0=[];
t20=[];
for i=1:size(train_x,1)%遍历每一行train_fea数据
    data=train_x(i,:);%取每一行数据
    t=data*PP;
    x_bar=t*PP';
    e=data-x_bar;
    spe0=[spe0 e*e'];
    t20=[t20 (t-mv)*inv(mc)*(t-mv)'];
end
%test
for k=1:5
eval(['test_x=fault',num2str(k),';'])%载入检测数据;

    spe=[];
    t2=[];
    for i=1:size(test_x,1)%遍历每一行train_fea数据
        data=test_x(i,:);%取每一行数据
        t=data*PP;
        x_bar=t*PP';
        e=data-x_bar;
        spe=[spe e*e'];
        t2=[t2 (t-mv)*inv(mc)*(t-mv)'];
    end

    [SPEControlLimit, FDR_S, FAR_S] = KDE_zcy(spe0, spe, te_nor, te_ab, 0.98);
    [T2ControlLimit, FDR_T, FAR_T] = KDE_zcy(t20, t2, te_nor, te_ab, 0.98);
    LGspe_FDR=[LGspe_FDR;FDR_S];
    LGt2_FDR=[LGt2_FDR;FDR_T];
    LGspe_FAR=[LGspe_FAR;FAR_S];
    LGt2_FAR=[LGt2_FAR;FAR_T];
    
    %%画图
%     figure('Visible','off');%
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     plot(1:te_nor,spe(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(ones(1,te_nor)* SPEControlLimit,'r--','Linewidth',1.5);%画出threshold的线
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\LGPCA\0',num2str(k),'LGPCA_spe.png'];
%     saveas(gcf,savepath)
%     
%     figure('Visible','off');%
%     set(gcf,'Position',[5,5,1600,800])%设置图片大小
%     plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
%     hold on
%     plot(ones(1,te_nor)*T2ControlLimit,'r--','Linewidth',1.5);%画出threshold的线
%     set(gca,'FontSize',36,'Fontname','Times');
%     set(gca,'LooseInset',get(gca,'TightInset'))
%     savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\LGPCA\0',num2str(k),'LGPCA_T2.png'];
%     saveas(gcf,savepath)
    
    figure('Visible','off');%
    plot(1:te_nor,spe(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(te_nor+1:te_nor+te_ab,spe(te_nor+1:end),'b','Linewidth',1.5)
    hold on;
    plot(ones(1,size(spe,2))* SPEControlLimit,'r--','Linewidth',1.5);%画出threshold的线
    xlabel('Sample','FontSize',36,'Fontname','Times');
    ylabel('SPE','FontSize',36,'Fontname','Times');
    title('LGPCA-based monitoring','FontSize',36,'Fontname','Times')
    legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
    set(gcf,'Position',[5,5,1600,800])%设置图片大小
    set(gca,'FontSize',36,'Fontname','Times');
    set(gca,'LooseInset',get(gca,'TightInset'))
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\LGPCA\',num2str(k),'LGPCA_spe.png'];
    saveas(gcf,savepath)
    
    figure('Visible','off');%
    plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
    hold on
    plot(te_nor+1:te_nor+te_ab,t2(te_nor+1:end),'b','Linewidth',1.5)
    hold on;
    plot(ones(1,size(t2,2))*T2ControlLimit,'r--','Linewidth',1.5);%画出threshold的线
    xlabel('Sample','FontSize',36,'Fontname','Times');
    ylabel('T-square','FontSize',36,'Fontname','Times');
    title('LGPCA-based monitoring','FontSize',36,'Fontname','Times')
    legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
    set(gcf,'Position',[5,5,1600,800])%设置图片大小
    set(gca,'FontSize',36,'Fontname','Times');
    set(gca,'LooseInset',get(gca,'TightInset'))
    savepath=['C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\LGPCA\',num2str(k),'LGPCA_T2.png'];
    saveas(gcf,savepath)
    close all
end
result_LGPCA=[LGspe_FAR LGspe_FDR LGt2_FAR LGt2_FDR]*100
ave=mean(result_LGPCA);
save('C:\Zhangchengyi\MYcode\MR_SAE\result_monitor\pen_new\LGPCA\LGPCA.mat','result_LGPCA','ave')