clear 
clc
close all
name1=[0,0.1,0.2,0.3,0.4,0.5,0.6,0.7,0.8,0.9];
name2=[0,0.01,0.02,0.03,0.04,0.05,0.06,0.07,0.08,0.09];
name3=[name2,name1(2:end)];
%%
spe_FAR_all=[];
spe_FDR_all=[];
t2_FAR_all=[];
t2_FDR_all=[];
for i=name1
%     i
    path=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\result_',num2str(i),'.mat'];
    load(path)
    ave=roundn(ave,-2);
    spe_FAR_all=[spe_FAR_all ave(1)];
    spe_FDR_all=[spe_FDR_all ave(2)];
    t2_FAR_all=[t2_FAR_all ave(3)];
    t2_FDR_all=[t2_FDR_all ave(4)];
end

%%
figure();
set(gcf,'Position',[5,5,2500,800])%设置图片大小
set(gca,'LooseInset',get(gca,'TightInset'))
subplot(1,2,1);
plot(name1,spe_FAR_all,'-mo','MarkerFaceColor','m','LineWidth',1)
for i = 1:size(name1,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name1(i),spe_FAR_all(i), num2str(spe_FAR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
hold on
plot(name1,t2_FAR_all,'-bo','MarkerFaceColor','b','LineWidth',1)
for i = 1:size(name1,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name1(i),t2_FAR_all(i), num2str(t2_FAR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
xlabel('Alpha(\alpha)','FontSize',36,'Fontname','Times');
ylabel('FAR','FontSize',36,'Fontname','Times');
% title('SPE','FontSize',36,'Fontname','Times')
legend('SPE-FAR','T2-FAR','Location','Northwest','Fontname','Times');
set(gca,'FontSize',30,'Fontname','Times');

subplot(1,2,2);
plot(name1,spe_FDR_all,'-ro','MarkerFaceColor','r','LineWidth',1)
for i = 1:size(name1,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name1(i),spe_FDR_all(i), num2str(spe_FDR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
hold on;
plot(name1,t2_FDR_all,'-go','MarkerFaceColor','g','LineWidth',1)
for i = 1:size(name1,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name1(i),t2_FDR_all(i), num2str(t2_FDR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
xlabel('Alpha(\alpha)','FontSize',36,'Fontname','Times');
ylabel('FDR','FontSize',36,'Fontname','Times');
% title('SPE','FontSize',36,'Fontname','Times')
legend('SPE-FDR','T2-FDR','Location','Northwest','Fontname','Times');
set(gca,'FontSize',30,'Fontname','Times');
savepath=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\result\0.1.png'];
saveas(gcf,savepath)


%%
spe_FAR_all=[];
spe_FDR_all=[];
t2_FAR_all=[];
t2_FDR_all=[];
for i=name2
%     i
    path=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\result_',num2str(i),'.mat'];
    load(path)
    ave=roundn(ave,-2);
    spe_FAR_all=[spe_FAR_all ave(1)];
    spe_FDR_all=[spe_FDR_all ave(2)];
    t2_FAR_all=[t2_FAR_all ave(3)];
    t2_FDR_all=[t2_FDR_all ave(4)];
end

%%
figure();
set(gcf,'Position',[5,5,2500,800])%设置图片大小
set(gca,'LooseInset',get(gca,'TightInset'))
subplot(1,2,1);
plot(name2,spe_FAR_all,'-mo','MarkerFaceColor','m','LineWidth',1)
for i = 1:size(name2,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name2(i),spe_FAR_all(i), num2str(spe_FAR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
hold on
plot(name2,t2_FAR_all,'-bo','MarkerFaceColor','b','LineWidth',1)
for i = 1:size(name2,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name2(i),t2_FAR_all(i), num2str(t2_FAR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
xlabel('Alpha(\alpha)','FontSize',36,'Fontname','Times');
ylabel('FAR','FontSize',36,'Fontname','Times');
% title('SPE','FontSize',36,'Fontname','Times')
legend('SPE-FAR','T2-FAR','Location','Southeast','Fontname','Times');
set(gca,'FontSize',30,'Fontname','Times');

subplot(1,2,2);
plot(name2,spe_FDR_all,'-ro','MarkerFaceColor','r','LineWidth',1)
for i = 1:size(name2,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name2(i),spe_FDR_all(i), num2str(spe_FDR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
hold on;
plot(name2,t2_FDR_all,'-go','MarkerFaceColor','g','LineWidth',1)
for i = 1:size(name2,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name2(i),t2_FDR_all(i), num2str(t2_FDR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
xlabel('Alpha(\alpha)','FontSize',36,'Fontname','Times');
ylabel('FDR','FontSize',36,'Fontname','Times');
% title('SPE','FontSize',36,'Fontname','Times')
legend('SPE-FDR','T2-FDR','Location','Southeast','Fontname','Times');
set(gca,'FontSize',30,'Fontname','Times');
savepath=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\result\0.01.png'];
saveas(gcf,savepath)


%%
spe_FAR_all=[];
spe_FDR_all=[];
t2_FAR_all=[];
t2_FDR_all=[];
for i=name3
%     i
    path=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\result_',num2str(i),'.mat'];
    load(path)
    ave=roundn(ave,-2);
    spe_FAR_all=[spe_FAR_all ave(1)];
    spe_FDR_all=[spe_FDR_all ave(2)];
    t2_FAR_all=[t2_FAR_all ave(3)];
    t2_FDR_all=[t2_FDR_all ave(4)];
end
%%
figure();
set(gcf,'Position',[5,5,2500,800])%设置图片大小
set(gca,'LooseInset',get(gca,'TightInset'))
subplot(1,2,1);
plot(name3,spe_FAR_all,'-mo','MarkerFaceColor','m','LineWidth',1)
for i = 1:size(name3,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name3(i),spe_FAR_all(i), num2str(spe_FAR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
hold on
plot(name3,t2_FAR_all,'-bo','MarkerFaceColor','b','LineWidth',1)
for i = 1:size(name3,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name3(i),t2_FAR_all(i), num2str(t2_FAR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
xlabel('Alpha(\alpha)','FontSize',36,'Fontname','Times');
ylabel('FAR','FontSize',36,'Fontname','Times');
% title('SPE','FontSize',36,'Fontname','Times')
legend('SPE-FAR','T2-FAR','Location','Southeast','Fontname','Times');
set(gca,'FontSize',30,'Fontname','Times');

subplot(1,2,2);
plot(name3,spe_FDR_all,'-ro','MarkerFaceColor','r','LineWidth',1)
for i = 1:size(name3,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name3(i),spe_FDR_all(i), num2str(spe_FDR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
hold on;
plot(name3,t2_FDR_all,'-go','MarkerFaceColor','g','LineWidth',1)
for i = 1:size(name3,2) %行数4
    %%text(x,y,z,txt) 在三维坐标中定位文本。
    h=text(name3(i),t2_FDR_all(i), num2str(t2_FDR_all(i),'%g%%'), 'VerticalAlignment','bottom','FontSize', 30,'Fontname','Times');
    set(h,'rotation',-30);
end
xlabel('Alpha(\alpha)','FontSize',36,'Fontname','Times');
ylabel('FDR','FontSize',36,'Fontname','Times');
% title('SPE','FontSize',36,'Fontname','Times')
legend('SPE-FDR','T2-FDR','Location','Southeast','Fontname','Times');
set(gca,'FontSize',30,'Fontname','Times');
savepath=['C:\Zhangchengyi\MYcode\MR_SAE\alpah sensitivity\result\3.png'];
saveas(gcf,savepath)
