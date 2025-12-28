import os
import tensorflow as tf
from math import floor
import numpy as np
import scipy.io as scio
import pywt
import matplotlib.pyplot as plt
from sklearn.preprocessing import MinMaxScaler
datapath='E:/MYcode/MCCNN/data/data_pen/pen_ori_wgn.mat'
train_x = (scio.loadmat(datapath).get('train_x')).astype(np.float32)
train_label = (scio.loadmat(datapath).get('train_label')).astype(np.float32)
test_x = (scio.loadmat(datapath).get('test_x')).astype(np.float32)
test_label = (scio.loadmat(datapath).get('test_label')).astype(np.float32)
# train_x = MinMaxScaler().fit_transform(train_x0)
# test_x = MinMaxScaler().fit_transform(test_x0)
#########################################################################
mode = pywt.Modes.smooth
def plot_signal_decomp(data, w, title,n):
    w = pywt.Wavelet(w)#选取小波函数
    a = data

    ca = []#近似分量
    cd = []#细节分量
    for i in range(n):
        (a, d) = pywt.dwt(a, w, mode) #进行n阶离散小波变换
        ca.append(a)
        cd.append(d)
    # print("finish decomposition")

    rec_a = []#重构近似分量
    rec_d = []#重构细节分量
    for i, coeff in enumerate(ca):
        coeff_list = [coeff, None] + [None] * i
        rec_a.append(pywt.waverec(coeff_list, w))#重构近似分量


    for i, coeff in enumerate(cd):
        coeff_list = [None, coeff] + [None] * i
        # if i ==3:
        #     print(len(coeff))
        #     print(len(coeff_list))
        rec_d.append(pywt.waverec(coeff_list, w)) #重构细节分量
    # print("finish recontruction")
# #####################画图###########################
#     fig = plt.figure()
#     ax_main = fig.add_subplot(len(rec_a) + 1, 1, 1)
#     ax_main.set_title(title)
#     ax_main.plot(data)
#     ax_main.set_xlim(0, len(data) - 1)
#
#     for i, y in enumerate(rec_a):
#         ax = fig.add_subplot(len(rec_a) + 1, 2, 3 + i * 2)
#         ax.plot(y, 'r')
#         ax.set_xlim(0, len(y) - 1)
#         ax.set_ylabel("A%d" % (i + 1))
#
#     for i, y in enumerate(rec_d):
#         ax = fig.add_subplot(len(rec_d) + 1, 2, 4 + i * 2)
#         ax.plot(y, 'g')
#         ax.set_xlim(0, len(y) - 1)
#         ax.set_ylabel("D%d" % (i + 1))
# ################################################
    return ca,cd,rec_a,rec_d


#########################################################################

##计算 max level
wave = pywt.Wavelet('db1')  # 选取小波函数
maxlev = pywt.dwt_max_level(len(train_x[1]), wave)  # 计算最大分解阶数
# lev=floor(maxlev/2) #取level=max level/2
lev=2
print("maximum level is " + str(maxlev)+" and choose lvel "+str(lev))  #

##分别对train_x和test_x进行小波分解
coeffs_train=[]
coeffs_test=[]
traindata=[]
testdata=[]
for i in range(0,len(train_x)): #分解训练数据
    # print(i)
    data=train_x[i]
    ca0,cd0,rec_a0,rec_d0=plot_signal_decomp(data, 'db1',  "DWT", lev) #若没有进行绘图，图的标题没有用，用的时候再改吧
    # ReC=[rec_a0[4],rec_d0[4],rec_d0[3],rec_d0[2],rec_d0[1],rec_d0[0]]
    ReC = [rec_a0[1], rec_d0[1], rec_d0[0]]
    coeffs_train.append(ReC)
# plt.show()

for i in range(0,len(test_x)):#分解测试数据
    # print(i)
    data=test_x[i]
    ca1,cd1,rec_a1,rec_d1=plot_signal_decomp(data, 'db1',  "DWT", lev)
    # ReC=[rec_a1[4],rec_d1[4],rec_d1[3],rec_d1[2],rec_d1[1],rec_d1[0]]
    ReC = [rec_a1[1], rec_d1[1], rec_d1[0]]
    coeffs_test.append(ReC)
# plt.show()

train_x_wave=np.array(coeffs_train)
test_x_wave=np.array(coeffs_test)
print(train_x_wave.shape)#
print(test_x_wave.shape)

#小波分解后的矩阵形状为（样本数*通道数*信号长度），需要对以上矩阵进行reshape 成（样本数*信号长度*通道数）
train_num=train_x_wave.shape[0]
test_num=test_x_wave.shape[0]
sig_len=train_x_wave.shape[2]
channel_num=lev+1 #也等于train_x_wave.shape[1]

traindata=np.zeros((train_num,sig_len,channel_num))
testdata=np.zeros((test_num,sig_len,channel_num))
for i in range(train_x_wave.shape[1]):
    # print(i)
    traindata[:,:,i]=train_x_wave[:,i,:]
    testdata[:,:,i]=test_x_wave[:,i,:]
# print(traindata.shape) #样本数*（窗口大小*变量数）*通道数
# print(testdata.shape)

#归一化（对每一个通道的进行归一化处理）
for i in range(channel_num):
    # print(i)
    traindata[:,:,i] = MinMaxScaler().fit_transform(traindata[:,:,i])
    testdata[:,:,i] = MinMaxScaler().fit_transform(testdata[:,:,i])
print(traindata.shape) #样本数*（窗口大小*变量数）*通道数
print(testdata.shape)

path = 'E:/MYcode/MCCNN/data/data_pen/pen_wave_wgn'
scio.savemat(path, {'train_x': traindata, 'train_label': train_label, 'test_x': testdata, 'test_label': test_label,})
