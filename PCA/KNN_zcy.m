function [distance]=KNN_zcy(in,test,k)%target, %out,
% in:       training samples data,n*d matrix
% out:      training samples' class label,n*1
% test:     testing data
% target:   class label given by knn
% k:        the number of neighbors
%% 计算距离
% ClassLabel=unique(out); %获取矩阵A 的不同元素构成的向量，其中B可能是行向量也可能是列向量。%返回所有标签的类别。
% c=length(ClassLabel); %返回标签的类别数
n=size(in,1); %返回样本数
% target=zeros(size(test,1),1);
dist=zeros(size(in,1),1);
distance=[];
for j=1:size(test,1)
%     cnt=zeros(c,1);
    for i=1:n
        dist(i)=norm(in(i,:)-test(j,:)); %求范数, test(j)与所有train(i)之间的距离
    end
    [d,index]=sort(dist);%按升序排序，[d,index] = sort(A) ，排序后，d是排序好的向量，index 是 向量d 中对 A 的索引
    d0=sum(d(1:k));
    distance=[distance;d0];
    
%% 做分类
%     for i=1:k 
%         ind=find(ClassLabel==out(index(i))); 
%         cnt(ind)=cnt(ind)+1;%求出这k个数据里，每个类别分别占几个
%     end
%     [m,ind]=max(cnt); %求出所占比例最大的类别和他的位置
%     target(j)=ClassLabel(ind);
       
end