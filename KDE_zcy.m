function [Threshold,Faul_Detection_Rate,Faul_Alarm_Rate]=KDE_zcy(T_normal,T_test,normalnum,faultnum,per)
%% 计算探阈值
        y=[];
        [f,si]=ksdensity(T_normal);
%         for i=1:99
%             x=si(i+1)-si(i);
%             y(i)=f(i+1)*x;
%         end
%         sum(y)
        for i=1:1000
            x=si(i+1)-si(i);
            y(i)=f(i+1)*x;
            if sum(y)>per %per=0.99
                Threshold=si(i);
                break
            end
        end
%% 计算探测率
%FDR
num=size(find(T_test(normalnum+1:end)>Threshold),2);
Faul_Detection_Rate=num/faultnum;
%FAR
num2=size(find(T_test(1:normalnum)>Threshold),2);
Faul_Alarm_Rate=num2/normalnum;

