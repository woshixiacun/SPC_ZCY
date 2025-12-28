clear 
clc
close all
casenum=2;
filename=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\LDA_base0',num2str(casenum),'\testdataset.mat'];
load(filename);

numnor=161:960; %正常数据数 (取八百个)
t2_0=t2(numnor);
spe_0=spe(numnor);
num1=160+961:960*2;%错误1数
t2_1=t2(num1);
spe_1=spe(num1);
num2=160+(960*2+1):960*3;%错误2数
t2_2=t2(num2);
spe_2=spe(num2);
% t2=[t2_0,t2_1,t2_2];
% spe=[spe_0,spe_1,spe_2];

num3=160+(960*3+1):960*4;%错误3数
t2_3=t2(num3);
spe_3=spe(num3);
t2=[t2_0,t2_1,t2_2,t2_3];
spe=[spe_0,spe_1,spe_2,spe_3];

normal_num=800;
[t2_thr,~,~]= KDE_zcy(t2_0,t2,normal_num,normal_num*2,0.99);
[spe_thr,~,~]= KDE_zcy(spe_0,spe,normal_num,normal_num*2,0.99);

numnor=1:800; %正常数据数
num1=801:800*2;%错误1数
num2=(800*2+1):800*3;%错误2数
num3=(800*3+1):800*4;%错误3数


%%%%%%%%%%%%画 T 2%%%%%%%%%%%%%%%%
figure();%'Visible','off'
plot(numnor,t2_0,'m','LineWidth',1.5); %正常数据
hold on
plot(ones(1,normal_num)*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
% savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\LDA_base0',num2str(casenum),'\new_normal_fea_T2.png'];
% saveas(gcf,savepath)
%%%%%%%%%%%%画 spe%%%%%%%%%%%%%%%%
figure();%'Visible','off'
plot(numnor,spe_0,'m','LineWidth',1.5); %正常数据
hold on
plot(ones(1,normal_num)*spe_thr,'r--','Linewidth',1.5);%画出threshold的线
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\LDA_base0',num2str(casenum),'\new_normal_fea_spe.png'];
saveas(gcf,savepath)

% %%%%%%%%%错误2%%%%%%%%%错误3
% figure();%'Visible','off'
% plot(num2,t2_2,'g');%错误2
% hold on
% plot(num3,t2_3,'b');%错误3
% hold on;
% plot([num2,num3],ones(1600)*t2_thr,'r--');
% set(gcf,'Position',[5,5,1600,800])%设置图片大小
% set(gca,'FontSize',36,'Fontname','Times');
% set(gca,'LooseInset',get(gca,'TightInset'))
% savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\LDA_base0',num2str(casenum),'\new_normal_fea_t2_fault2and3.png'];
% saveas(gcf,savepath)


%%%%%%%%%%%%画 T 2%%%%%%%%%%%%%%%%
figure();%'Visible','off'
plot(numnor,t2_0,'m','LineWidth',1.5); %正常数据
hold on
plot(num1,t2_1,'c');%错误1
hold on
plot(num2,t2_2,'g');%错误2
hold on
plot(num3,t2_3,'b');%错误3
hold on;
plot(ones(size(t2,2))*t2_thr,'r--');
hold on
plot([800 800], get(gca, 'YLim'), 'm')  %画一条竖着的分割线
hold on
plot([2*800 2*800], get(gca, 'YLim'), 'c') 
hold on
plot([3*800 3*800], get(gca, 'YLim'), 'g')
% legend('Normal','Faults 4','Faults 13','Threshold','Location','Northwest');
legend('Normal','Faults 6','Faults 12','Faults 13','Threshold','Location','Northwest');
% legend('Normal','Faults 4','Faults 9','Faults 11','Threshold','Location','Northwest');
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('T-square','FontSize',36,'Fontname','Times');
title('(a)','FontSize',36,'Fontname','Times')
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\LDA_base0',num2str(casenum),'\new_test_fea_T2.png'];
saveas(gcf,savepath)
%%%%%%%%%%%%画 spe%%%%%%%%%%%%%%%%
figure();%'Visible','off'
plot(numnor,spe_0,'m','LineWidth',1.5); %正常数据
hold on
plot(num1,spe_1,'c');%错误1
hold on
plot(num2,spe_2,'g');%错误2
hold on
plot(num3,spe_3,'b');%错误3
hold on;
plot(ones(size(spe,2))*spe_thr,'r--');
hold on
plot([800 800], get(gca, 'YLim'), 'm')  %画一条竖着的分割线
hold on
plot([2*800 2*800], get(gca, 'YLim'), 'c') 
hold on
plot([3*800 3*800], get(gca, 'YLim'), 'g')
% legend('Normal','Faults 4','Faults 13','Threshold','Location','Northwest');
legend('Normal','Faults 6','Faults 12','Faults 13','Threshold','Location','Northwest');
% legend('Normal','Faults 4','Faults 9','Faults 11','Threshold','Location','Northwest');
xlabel('Sample','FontSize',36,'Fontname','Times');
ylabel('SPE','FontSize',36,'Fontname','Times');
title('(b)','FontSize',36,'Fontname','Times')
set(gcf,'Position',[5,5,1600,800])%设置图片大小
set(gca,'FontSize',36,'Fontname','Times');
set(gca,'LooseInset',get(gca,'TightInset'))
savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\LDA_base0',num2str(casenum),'\new_test_fea_spe.png'];
saveas(gcf,savepath)


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
D1=size(find(spe(1:800)>spe_thr),2); % spe图找出大于阈值的值
D2=size(find(spe(801:800*2)>spe_thr),2);
D3=size(find(spe((800*2+1):800*3)>spe_thr),2);

S1=size(find(t2(1:800)>t2_thr),2);
S2=size(find(t2(801:800*2)>t2_thr),2);
S3=size(find(t2((800*2+1):800*3)>t2_thr),2);

D4=size(find(spe((800*3+1):800*4)>spe_thr),2);
S4=size(find(t2((800*3+1):800*4)>t2_thr),2);
savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\LDA_base0',num2str(casenum),'\new_num.mat'];
% save(savepath,'S1','S2','S3','t2_thr','t2','D1','D2','D3','spe_thr','spe')
save(savepath,'S1','S2','S3','S4','t2_thr','t2','D1','D2','D3','D4','spe_thr','spe')

