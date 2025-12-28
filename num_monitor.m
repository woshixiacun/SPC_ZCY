clear
clc
close all
%%
%each fault
te_nor=200;
te_ab=200;
%%
%fea
spe_all=[];
t2_all=[];
spe_FAR=[];
t2_FAR=[];
%KNN
FDR_RD_all=[];
FDR_D_all=[];
FAR_RD_all=[];
FAR_D_all=[];
%PCA
pcaspe_all=[];
pcat2_all=[];
pcaspe_FAR=[];
pcat2_FAR=[];
%LGPCA
LGspe_all=[];
LGt2_all=[];
LGspe_FAR=[];
LGt2_FAR=[];
%KPCA
Kspe_all=[];
Kt2_all=[];
Kspe_FAR=[];
Kt2_FAR=[];
%SDAE
SDAEspe_all=[];
SDAEt2_all=[];
SDAEspe_FAR=[];
SDAEt2_FAR=[];


casename=3;
c=2;
faultnum=2;
%%
%load train data
datapath=['C:\Zhangchengyi\MYcode\MR_SAE\data\case',num2str(casename),'\num0',num2str(c),'.mat'];
load(datapath)
train_x=normal;
test_x=fault2;
%load teain feature
featurepath=['C:\Zhangchengyi\MYcode\MR_SAE\feature_for_monitoring\case',num2str(casename),'\fea_num0',num2str(c),'.mat'];
load(featurepath)
train_fea=fea_normal;
test_fea=fea_fault2;

%% KPCA模型建立
%load train data

Xtrain=train_x;
[XX_row,XX_col]=size(Xtrain);%取训练数据阵的行和列数
%% 计算训练数据的核矩阵
for i=1:XX_row
    for j=1:XX_row
        kX(i,j)=exp(-(norm(Xtrain(i,:)-Xtrain(j,:))).^2/480);
    end
end
lmX=1/XX_row*ones(XX_row);%定义训练数据的IN
Kp=kX-lmX*kX-kX*lmX+lmX*kX*lmX;%对训练数据的核矩阵K均值中心化处理
%% 奇异值分解
[U,S,V]=svd(Kp/XX_row);
lamda=S;
P=V;
lamda=diag(lamda);
%% 求主元个数
npc=1;
while sum(lamda(1:npc))/sum(lamda)<0.9
    npc=npc+1;
end
lamda=diag(lamda);
for i=1:XX_row
    P(:,i)=P(:,i)/(norm(P(:,i))*sqrt(XX_row*S(i,i)));
end

%% 计算控制限
% %求置信度分别在99%的T2统计量的T2控制限
%T2统计量
tnew=P(:,1:npc)'*Kp;
tnew1=tnew';
for i=1:XX_row
    T20(i)=tnew1(i,:)*inv(lamda(1:npc,1:npc))*tnew1(i,:)';
end

tX=Kp*P;%计算SPE时要用到
for i=1:XX_row
    spe0(i)=sum(tX(i,npc+1:XX_col).^2);
end

%% 在线监测
%load test data
Xtest =test_x;%载入检测数据
[XC_row,XC_col]=size(Xtest);%取测试数据阵的行和列数

%求新核矩阵
for i=1:XC_row
    for j=1:XX_row
        Ky(i,j)=exp(-(norm(Xtest(i,:)-Xtrain(j,:)))^2/480);
    end
end
%对测试数据的核矩阵K均值中心化处理
lmC=1/XC_row*ones(XC_row);
kp1=Ky'-kX*lmC-lmC*Ky'+lmC*kX*lmX;
%T2统计量
tnew=P(:,1:npc)'*kp1;
tnew1=tnew';
for i=1:XC_row
    T2(i)=tnew1(i,:)*inv(lamda(1:npc,1:npc))*tnew1(i,:)';
end
%SPE统计量
tnew=P(:,npc+1:XC_col)'*kp1;
tnew1=tnew';
for i=1:XC_row
    spe(i)=sum( tnew1(i,:).^2);
end
%设置阈值
[SPEControlLimit, FDR_S, FAR_S] = KDE_zcy(spe0, spe, te_nor, te_ab, 0.99);
[T2ControlLimit, FDR_T, FAR_T] = KDE_zcy(T20, T2, te_nor, te_ab, 0.99);
Kspe_all=[Kspe_all;FDR_S*100];
Kt2_all=[Kt2_all;FDR_T*100];
Kspe_FAR=[Kspe_FAR;FAR_S*100];
Kt2_FAR=[Kt2_FAR;FAR_T*100];

%% 画图
figure('Visible','off');%
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,spe(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)* SPEControlLimit,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'LooseInset',get(gca,'TightInset'))
set(gca,'FontSize',36,'Fontname','Times');
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'KPCA_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');%
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,T2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)*T2ControlLimit,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'LooseInset',get(gca,'TightInset'))
set(gca,'FontSize',36,'Fontname','Times');
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'KPCA_T2.png'];
saveas(gcf,savepath)


figure('Visible','off');%
plot(1:te_nor,spe(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,spe(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(spe,2))* SPEControlLimit,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times','Fontname','Times');
ylabel('SPE','FontSize',36,'Fontname','Times');
title('KPCA-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'KPCA_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');%
plot(1:te_nor,T2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,T2(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(T2,2))*T2ControlLimit,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('T-square','FontSize',36,'Fontname','Times');
title('KPCA-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'KPCA_T2.png'];
saveas(gcf,savepath)

%% SDAE
% train
load('E:\MYcode\SDAE_t2_spe\data\models\num_sae_case3')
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
    %      t2_0=[t2_0 (data-mv)*((mc)^-1)*(data-mv)'];
    t2_0=[t2_0 (data-mv)*pinv(mc)*(data-mv)'];
end
%test
%% 直接用SDAE的重构值做spe图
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
    %      t2=[t2 (data-mv)*((mc)^-1)*(data-mv)'];
    t2=[t2 (data-mv)*pinv(mc)*(data-mv)'];
end
% %%%%%%%%%%%%%设置阈值%%%%%%%%%%%%%%%%%
[spe_thr,FDR_S,FAR_S]= KDE_zcy(rr_0',rr',te_nor,te_ab,0.999);
[t2_thr,FDR_T,FAR_T]= KDE_zcy(t2_0,t2,te_nor,te_ab,0.999);
SDAEspe_all=[SDAEspe_all;FDR_S*100];
SDAEspe_FAR=[SDAEspe_FAR;FAR_S*100];
SDAEt2_all=[SDAEt2_all;FDR_T*100];
SDAEt2_FAR=[SDAEt2_FAR;FAR_T*100];
% 画图
figure('Visible','off')
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'LooseInset',get(gca,'TightInset'))
set(gca,'FontSize',36,'Fontname','Times');
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'SDAE_fea_spe.png'];
saveas(gcf,savepath)

figure('Visible','off')
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'LooseInset',get(gca,'TightInset'))
set(gca,'FontSize',36,'Fontname','Times');
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'SDAE_fea_T2.png'];
saveas(gcf,savepath)

figure('Visible','off')
plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,rr(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(rr,1))*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('SPE','FontSize',36,'Fontname','Times');
title('SDAE-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'SDAE_fea_spe.png'];
saveas(gcf,savepath)

figure('Visible','off')
plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,t2(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(t2,2))*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('T-square','FontSize',36,'Fontname','Times');
title('SDAE-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'SDAE_fea_T2.png'];
saveas(gcf,savepath)

%% MRSAE
%% spe
xx1 = train_x;
xx2 = train_fea;
residual_0 = xx1-xx2;
rr_0 = sum((xx1-xx2).^2,2);
%% t2
mv=mean(train_fea);
mc=cov(train_fea);
t2_0=[];
for i=1:size(train_fea,1)
    data=train_fea(i,:);
    %      t2_0=[t2_0 (data-mv)*((mc)^-1)*(data-mv)'];
    t2_0=[t2_0 (data-mv)*pinv(mc)*(data-mv)'];
end
%test
%% spe
xx1 = test_x;
xx2 = test_fea;
residual=xx1-xx2;
rr= sum((xx1-xx2).^2,2);
%% t2
t2=[];
for i=1:size(test_fea,1)
    data=test_fea(i,:);
    %          t2=[t2 (data-mv)*((mc)^-1)*(data-mv)'];
    t2=[t2 (data-mv)*pinv(mc)*(data-mv)'];
end
%%%%%%%%%%%%%设置阈值%%%%%%%%%%%%%%%%%
[spe_thr,FDR_S,FAR_S]= KDE_zcy(rr_0',rr',te_nor,te_ab,0.975);
[t2_thr,FDR_T,FAR_T]= KDE_zcy(t2_0,t2,te_nor,te_ab,0.975);
spe_all=[spe_all;FDR_S*100];
spe_FAR=[spe_FAR;FAR_S*100];
t2_all=[t2_all;FDR_T*100];
t2_FAR=[t2_FAR;FAR_T*100];

%画图
figure('Visible','off');%
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'MRSAE_fea_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');%
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'MRSAE_fea_T2.png'];
saveas(gcf,savepath)

figure('Visible','off');%
plot(1:te_nor,rr(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,rr(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(rr,1))*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('SPE','FontSize',36,'Fontname','Times');
title('MRSAE-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'MRSAE_fea_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');
plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,t2(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(t2,2))*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('T-square','FontSize',36,'Fontname','Times');
title('MRSAE-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'MRSAE_fea_T2.png'];
saveas(gcf,savepath)

%% 用特征做最后一层 KNN
%%%% 残差空间 %注：算KNN要列向量
RD_0=KNN_zcy(residual_0,residual_0,10);
RD=KNN_zcy(residual_0,residual,10);

%%%% 特征空间
D_0=KNN_zcy(train_fea,train_fea,10);
D=KNN_zcy(train_fea,test_fea,10);

[RD_thr,FDR_RD,FAR_RD]= KDE_zcy(RD_0',RD',te_nor,te_ab,0.975);
[D_thr,FDR_D,FAR_D]= KDE_zcy(D_0',D',te_nor,te_ab,0.975);

FDR_RD_all=[FDR_RD_all;FDR_RD*100];
FDR_D_all=[FDR_D_all;FDR_D*100];
FAR_RD_all=[FAR_RD_all;FAR_RD*100];
FAR_D_all=[FAR_D_all;FAR_D*100];

%画图
figure('Visible','off');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,RD(1:te_nor),'m','Linewidth',1.5)
hold on;
plot(ones(1,te_nor)*RD_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'MRSAE_KNN_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,D(1:te_nor),'m','Linewidth',1.5)
hold on;
plot(ones(1,te_nor)*D_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'MRSAE_KNN_T2.png'];
saveas(gcf,savepath)

figure('Visible','off');
plot(1:te_nor,RD(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,RD(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(RD,1))*RD_thr,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('RD-square','FontSize',36,'Fontname','Times');
title('MRSAE-kNN-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'MRSAE_KNN_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');
plot(1:te_nor,D(1:te_nor),'m','Linewidth',1.5)
hold on
plot(te_nor+1:te_nor+te_ab,D(te_nor+1:end),'b','Linewidth',1.5)
hold on;
plot(ones(1,size(D,1))*D_thr,'r--','Linewidth',1.5);%画出threshold的线
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('FD-square','FontSize',36,'Fontname','Times');
title('MRSAE-kNN-based monitoring','FontSize',36,'Fontname','Times')
legend('Normal','Fault','Threshold','Location','Northeast','Fontname','Times');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'MRSAE_KNN_T2.png'];
saveas(gcf,savepath)


%% pca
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
[pcat2_thr,FDR_pcat2,FAR_pcat2]= KDE_zcy(pcat2_0,pcat2,te_nor,te_ab,0.9);
FDR_pcaspe=FDR_pcaspe*100;
FAR_pcaspe=FAR_pcaspe*100;
FDR_pcat2=FDR_pcat2*100;
FAR_pcat2=FAR_pcat2*100;

figure('Visible','off');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,pcaspe(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)* pcaspe_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'PCA_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,pcat2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)*pcat2_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'PCA_t2.png'];
saveas(gcf,savepath)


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
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'PCA_spe.png'];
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
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'PCA_t2.png'];
saveas(gcf,savepath)

%% LGPCA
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
LGspe_all=[LGspe_all;FDR_S*100];
LGt2_all=[LGt2_all;FDR_T*100];
LGspe_FAR=[LGspe_FAR;FAR_S*100];
LGt2_FAR=[LGt2_FAR;FAR_T*100];

%% 画图
figure('Visible','off');%
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,spe(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)* SPEControlLimit,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'LGPCA_spe.png'];
saveas(gcf,savepath)

figure('Visible','off');%
set(gcf,'Position',[5,5,1600,800])%设置图片大小
plot(1:te_nor,t2(1:te_nor),'m','Linewidth',1.5)
hold on
plot(ones(1,te_nor)*T2ControlLimit,'r--','Linewidth',1.5);%画出threshold的线
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\0',num2str(faultnum),'LGPCA_T2.png'];
saveas(gcf,savepath)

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
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'LGPCA_spe.png'];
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
savepath=['C:\Users\Clavi\Desktop\论文&综述\MR-SAE\result\num\',num2str(faultnum),'LGPCA_T2.png'];
saveas(gcf,savepath)