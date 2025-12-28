clear all
clc
close all

%%%%%%%%%%%%%sparse CNN%%%%%%%%%%%%
casenum=3
% Time=[];
% % for casenum=1:3
    
    filename=['C:\Zhangchengyi\MYcode\sparseCNN\data\tep',num2str(casenum),'_original.mat'];
    load (filename) %%加载原始数据 %数据不太对，load label
    fea_label=label;
    filename=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\1-DCNN-0',num2str(casenum),'\tep0',num2str(casenum),'_feature.mat']; %%加载提取到的feature map
    load (filename)
    test_fea=double(feature);

    [test_fea, mapping, eigvalue] = LDA(label,test_fea); %第一个输出为映射得到的结果，第二个输出为映射方式（矩阵）
    normal_fea=test_fea(1:800,:);

    %%%%%%%%%%%%%%%%%normalization 归一化数据%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    num=size(normal_fea,1);
    max_trainx=max(normal_fea);
    min_trainx=min(normal_fea);
    normal_fea=(normal_fea-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));
    num=size(test_fea,1);
    test_fea=(test_fea-repmat(min_trainx,num,1))./(repmat(max_trainx,num,1)-repmat(min_trainx,num,1));

    % normal_fea = double(normal_fea(:,:));
    % test_fea = double(test_fea(:,:));
    %%%%%%消除NaN的值
    normal_fea(isnan(normal_fea))=0;%判断数组中的元素是否包含 Notanumber 的值。如果 A 的某些元素是 NaN，TF = isnan(A) 返回大小与 A 相同，相应位置包含逻辑值 1 (true) 而其他位置为逻辑值 0 (false) 的数组。
    normal_fea(normal_fea==Inf)=0;%Inf  无穷大
    test_fea(isnan(test_fea))=0;
    test_fea(test_fea==Inf)=0;

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    numnor=1:800; %正常数据数
    num1=801:800*2;%错误1数
    num2=(800*2+1):800*3;%错误2数
    num3=(800*3+1):800*4;%错误3数

    normal_num=800;
    %%%%%%%%%%%% T 2 控制图%%%%%%%%%% %计算平均值和协方差
    mv=mean(normal_fea(1:normal_num,:));
    mc=cov(normal_fea(1:normal_num,:));  %矩阵协方差矩阵
    %%%%%%%%%%%%%% train %%%%%%%%%%%

    tic
    t2_0=[];
    for i=1:size(normal_fea,1)
         data=normal_fea(i,:);
         t2_0=[t2_0 (data-mv)*pinv(mc)*(data-mv)'];
    end
    %%%%%%%%%%%%%% test %%%%%%%%%%%
    %% t2
    t2=[];
    for i=1:size(test_fea,1)
         data=test_fea(i,:);
         t2=[t2 (data-mv)*pinv(mc)*(data-mv)'];
    end
    %%%%%%%%%%%%%设置阈值%%%%%%%%%%

    [t2_thr,FDR_T,FAR_T]= KDE_zcy(t2_0,t2,normal_num,normal_num*2,0.99);
    Time=toc
xlswrite('C:\Zhangchengyi\MYcode\sparseCNN\result_T2\shijian\time.xls', Time, '1dcnn','A3');

%     Time=[Time;toc]; %记录计算时间
%     end
% Time
% save('C:\Zhangchengyi\MYcode\sparseCNN\result_T2\shijian\t_s1dcnn2.mat','Time')


















% %%%%%%%%%%%%画 T 2%%%%%%%%%%%%%%%%%
% figure();%'Visible','off'
% plot(numnor,t2(numnor),'m','LineWidth',1.5); %正常数据
% hold on
% plot(ones(1,normal_num)*t2_thr,'r--','Linewidth',1.5);%画出threshold的线
% set(gcf,'Position',[5,5,1600,800])%设置图片大小
% set(gca,'FontSize',36,'Fontname','Times');
% set(gca,'LooseInset',get(gca,'TightInset'))
% savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\1-DCNN-0',num2str(casenum),'\new_normal_fea_T2.png'];
% saveas(gcf,savepath)
% 
% figure();%'Visible','off'
% plot(numnor,t2(numnor),'m','LineWidth',1.5); %正常数据
% hold on
% plot(num1,t2(num1),'c');%错误1
% hold on
% plot(num2,t2(num2),'g');%错误2
% hold on
% % plot(num3,t2(num3),'b');%错误3
% % hold on;
% plot(ones(size(t2,2))*t2_thr,'r--');
% hold on
% plot([800 800], get(gca, 'YLim'), 'm')  %画一条竖着的分割线
% hold on
% plot([2*800 2*800], get(gca, 'YLim'), 'c') 
% % hold on
% % plot([3*800 3*800], get(gca, 'YLim'), 'g')
% legend('Normal','Faults 4','Faults 13','Threshold','Location','Northwest');
% % legend('Normal','Faults 6','Faults 12','Faults 13','Threshold','Location','Northwest');
% % legend('Normal','Faults 4','Faults 9','Faults 11','Threshold','Location','Northwest');
% xlabel('Sample','FontSize',36,'Fontname','Times');
% ylabel('T-square','FontSize',36,'Fontname','Times');
% title('(f)','FontSize',36,'Fontname','Times')
% set(gcf,'Position',[5,5,1600,800])%设置图片大小
% set(gca,'FontSize',36,'Fontname','Times');
% set(gca,'LooseInset',get(gca,'TightInset'))
% savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\1-DCNN-0',num2str(casenum),'\new_test_fea_T2.png'];
% saveas(gcf,savepath)
% 
% 
% S1=size(find(t2(1:800)>t2_thr),2);
% S2=size(find(t2(801:800*2)>t2_thr),2);
% S3=size(find(t2((800*2+1):800*3)>t2_thr),2);
% % S4=size(find(t2((800*3+1):800*4)>t2_thr),2);
% savepath=['C:\Zhangchengyi\MYcode\sparseCNN\result_T2\1-DCNN-0',num2str(casenum),'\new_num.mat'];
% save(savepath,'S1','S2','S3','t2_thr','t2')
% % save(savepath,'S1','S2','S3','S4','t2_thr','t2')



