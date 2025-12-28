import numpy as np
import os
import numpy.linalg as la # 线性代数库
import tensorflow as tf
import scipy.io as scio

def L2_distance(matrix):
    '''matrix's shape is n*m, where n is the num of sample, m is the dimension'''
    distance = np.zeros((matrix.shape[0], matrix.shape[0]), dtype=np.float32)
    for i in range(matrix.shape[0]):
        distance[i, :] = np.sqrt(np.sum(np.square(matrix - matrix[i, :]), axis=1)) # 每个xi和其他一百个点的距离存一行
    return distance

def get_kNN(X, k):
    '''
    This function return the k nearest neighbors of each elements,
    which measured by cosine distance or L2_distance
    '''
    #compute cosine distance, 1st need normalize X

    # X_norm = X / la.norm(X, axis=1, keepdims=True) #la.norm计算每一行的范数（默认2范数）
    # dist = X_norm.dot(X_norm.T)

    dist = L2_distance(X)
    # patially sort the dist to find knn
    ind = np.argpartition(dist, -k-1, axis=1) #这个函数输出结果是，将成绩比第K名好的索引号放在K前面（时间短），差的放在K后面。（无序放置）
    M = np.zeros((X.shape[0], X.shape[0]), dtype=np.float64)
    M[np.arange(X.shape[0]).reshape((-1, 1)), ind[:, -k-1:]] = 1. #
    M[ind[:, -k-1:], np.arange(X.shape[0]).reshape((-1, 1))] = 1.#
    M[range(X.shape[0]), range(X.shape[0])] = 0. #

    return M, ind

def compute_Lap(data, k):
    M, ind = get_kNN(data, k) # 算KNN
    D = np.zeros([M.shape[0],M.shape[1]]) #
    for i in range(M.shape[0]):
        D[i,i] = np.sum(M[i,:], axis=0)
    D = D - M
    return D



def graph_lv(data, k):
    #######################local#####################
    M,ind = get_kNN(data, k)
    k_Nearest_Neghbor = ind[:, :k]
    local_mean_center = np.zeros((data.shape[0], data.shape[1]), dtype=np.float32)
    for i in range(data.shape[0]):
        local_mean_center[i, :] = np.mean(data[k_Nearest_Neghbor[i, :], :], axis=0)  # 计算每一个样本的local mean center
    L = (data - local_mean_center).dot((data - local_mean_center).T) #
    return L

def graph_gv(data):
    #######################global#####################
    mean_data = np.mean(data, axis=0)  # 求每个变量的均值i.e.,每一列的均值
    G = ((data - mean_data).dot((data - mean_data).T))/len(data)
    return G

# datapath = 'C:/Zhangchengyi/MYcode/MR_SAE/data/penicillin/pen2.mat'
# data = (scio.loadmat(datapath)['normal']).astype(np.float32)
# print(data.shape)
# data1 = data[0:100,:]
# print(data1.shape)
# D = compute_Lap(data1, 5)
# print(D.shape)
# L = graph_lv(data1, 5)
# print(L.shape)
# G = graph_gv(data1)
# print(G.shape)
# np.save('testfile.npy',L)
# print((np.transpose(L)==L).all())
# print(L)
# data = np.load('testfile.npy')
# for i in range(data.shape[0]):
#     print(data[i,:])

##manifold
Lap = tf.placeholder(tf.float32, [None,None])
L = tf.placeholder(tf.float32, [None,None])
G = tf.placeholder(tf.float32, [None,None])
mani = tf.trace(tf.matmul(tf.matmul(f2, Lap, transpose_a=True), f2)) #f2(转置)*Lap*f2  #tf.trace 计算张量 x 的轨迹(trace) transpose_a=True第一个矩阵转置 transpose_b=True 第二个矩阵转置
J_lv = tf.trace(tf.matmul(tf.matmul(f2, L, transpose_a=True), f2)) #local information
J_gv =tf.trace(tf.matmul(tf.matmul(f2, G, transpose_a=True), f2)) #global information

# loss = mse + 0.1*mani
mani_loss =mani/(J_gv+J_lv)

batch_loss,batch_mse,batch_mani, batch_lv,batch_gv,_ = sess.run([loss,mse,mani,J_gv,J_lv,optimizer], feed_dict={x: batch[0],
                                                      Lap: compute_Lap(batch[0],5), L: graph_lv(batch[0],5), G: graph_gv(batch[0])}) #


