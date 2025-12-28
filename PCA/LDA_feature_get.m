clear all;
clc;
load ('E:\MYcode\sparseCNN\data\tep03_original.mat') %%加载原始数据 %数据不太对，load label

%case 1
% load('E:\MYcode\tep数据\d00_te.dat')
% data=d00_te;
% load('E:\MYcode\tep数据\d04_te.dat')
% data=[data;d04_te];
% load('E:\MYcode\tep数据\d13_te.dat')
% data=[data;d13_te];
%case 2
% load('E:\MYcode\tep数据\d00_te.dat')
% data=d00_te;
% load('E:\MYcode\tep数据\d06_te.dat')
% data=[data;d06_te];
% load('E:\MYcode\tep数据\d12_te.dat')
% data=[data;d12_te];
% load('E:\MYcode\tep数据\d13_te.dat')
% data=[data;d13_te];
%case 3
load('E:\MYcode\tep数据\d00_te.dat')
data=d00_te;
load('E:\MYcode\tep数据\d04_te.dat')
data=[data;d04_te];
load('E:\MYcode\tep数据\d09_te.dat')
data=[data;d09_te];
load('E:\MYcode\tep数据\d11_te.dat')
data=[data;d11_te];

[mappedX1, mapping1, eigvalue1] = LDA(label,data); %第一个输出为映射得到的结果，第二个输出为映射方式（矩阵）
save ('E:\MYcode\T2\data\LDAdata03.mat','mappedX1','mapping1','eigvalue1');

% t_data=data*mapping1;
% mappedX2=t_data;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%LDA 说明%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% LDA: Linear Discriminant Analysis 
%       [Y, eigvector, eigvalue] = LDA(gnd, data)
%             Input:
%               data  - Data matrix. Each row vector of fea is a data point.
%               gnd   - Colunm vector of the label information for each
%                       data point. 
%
%             Output:
%               eigvector - Each column is an embedding function, for a new
%                           data point (row vector) x,  y = x*eigvector
%                           will be the embedding result of x.
%               eigvalue  - The sorted eigvalue of LDA eigen-problem. 
%               Y         - Y = data*eigvector 