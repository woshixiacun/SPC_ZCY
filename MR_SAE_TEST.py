from tensorflow.contrib.layers import fully_connected as full
import tensorflow as tf
import numpy as np
import input
from laplace import compute_Lap
from laplace import graph_lv
from laplace import graph_gv
import matplotlib.pyplot as plt
from tensorflow.contrib.layers import softmax
from scipy.io import loadmat
from scipy.io import savemat
from sklearn import preprocessing
# import conff_zcy as conff
####tep case
train_x=(loadmat('./data/pen/pen.mat')['train_x']).astype(np.float32)
# fault1=(loadmat('./data/pen/pen.mat')['fault1']).astype(np.float32)
# fault2=(loadmat('./data/pen/pen.mat')['fault2']).astype(np.float32)
# fault3=(loadmat('./data/pen/pen.mat')['fault3']).astype(np.float32)
# fault4=(loadmat('./data/pen/pen.mat')['fault4']).astype(np.float32)
# fault5=(loadmat('./data/pen/pen.mat')['fault5']).astype(np.float32)
test_x=train_x
train_labels=np.zeros(len(train_x))
test_labels=np.ones(len(train_x))
# exit()
###num /pen
# casenum=3
# numnum=1
# datapath='E:/MYcode/MR_SAE/data/case'+str(casenum)+'/num0'+str(numnum)+'.mat'
# datapath='./data/penicillin/pen2.mat'
# train_x =(scio.loadmat(datapath)['normal']).astype(np.float32)
# t2=(scio.loadmat(datapath)['normal0']).astype(np.float32)
# train_x=np.vstack((t1,t2))
# test_x=train_x
# train_labels=np.zeros(400)
# test_labels=np.ones(400)


data_length= train_x.shape[1]
label_num=2
pack = input.read_data_sets(label_num, train_x, train_labels, test_x, test_labels,one_hot=True)
alpha=0 #0.02

x = tf.placeholder(tf.float32, [None, data_length],name='x')
y = tf.placeholder(tf.int32, [None,label_num])
Lap = tf.placeholder(tf.float32, [None,None])
L = tf.placeholder(tf.float32, [None,None])
G = tf.placeholder(tf.float32, [None,None])
x1 = tf.reshape(x, [-1, data_length])
f1 = full(x1,1024)
f2 = full(f1,512)
f3 = full(f2,1024)
f4 = full(f3,data_length)

print('f2',f2.shape)

reg = tf.contrib.layers.apply_regularization(tf.contrib.layers.l2_regularizer(0.0001),tf.trainable_variables())
mse = tf.reduce_sum(tf.pow(x - f4, 2))

##manifold
mani = tf.trace(tf.matmul(tf.matmul(f2, Lap, transpose_a=True), f2)) #f2(转置)*Lap*f2  #tf.trace 计算张量 x 的轨迹(trace) transpose_a=True第一个矩阵转置 transpose_b=True 第二个矩阵转置
J_lv = tf.trace(tf.matmul(tf.matmul(f2, L, transpose_a=True), f2)) #local information
J_gv =tf.trace(tf.matmul(tf.matmul(f2, G, transpose_a=True), f2)) #global information

# loss = mse + 0.1*mani
loss = mse + alpha*(mani/(J_gv+J_lv))
optimizer = tf.train.AdamOptimizer(learning_rate=0.003).minimize(loss) #0.0003
saver = tf.train.Saver()
losses = []
###########################
# pre = tf.argmax(logits,1)

with tf.Session() as sess:
    sess.run(tf.global_variables_initializer())

    for i in range(10000):
        batch = pack.train.next_batch(50)
        batch_loss,batch_mse,batch_mani, batch_lv,batch_gv,_ = sess.run([loss,mse,mani,J_gv,J_lv,optimizer], feed_dict={x: batch[0],
                                                      Lap: compute_Lap(batch[0],5), L: graph_lv(batch[0],5), G: graph_gv(batch[0])}) #
        #losses.append(batch_loss)
        # if i%1000== 0:
        #     out = sess.run(output, feed_dict={x: batch[0]})
        #     plot_wave(batch[0][0, :], out[0, :])
        if i % 100 == 0:
            print('step:%d, loss:%g,mse:%g,mani:%g,gv:%g,lv:%g'%(i,batch_loss,batch_mse,batch_mani, batch_gv,batch_lv))

#############################
    # # # savepath='E:/MYcode/MR_SAE/模型/case'+str(casenum)+'/model_num0'+str(numnum)+'/model'
    savepath = 'C:/Zhangchengyi/MYcode/MR_SAE/模型/model_pen_new/model'
    saver.save(sess, savepath)
        # 特征提取
    ##############train normal##############
    F2=sess.run(f2,feed_dict={x: train_x})
    Reconstructed_feature=sess.run(f4,feed_dict={x: train_x})
    path = './feature_for_monitoring/pen_new/fea0.mat'
    savemat(path, dict(fea=F2,re_fea=Reconstructed_feature))
    ##############test ##############
    for k in range(5):
        print(k+1)
        test_data_path= './data/pen/pen.mat'
        test_data = (loadmat(test_data_path)['fault'+str(k+1)]).astype(np.float32)
        F2=sess.run(f2,feed_dict={x: test_data})
        Reconstructed_feature=sess.run(f4,feed_dict={x: test_data})
        path = './feature_for_monitoring/pen_new/fea'+str(k+1)+'.mat'
        savemat(path, dict(fea=F2,re_fea=Reconstructed_feature))

'''
#############################
    # 特征提取
    ##############train normal##############
    F2=sess.run(f2,feed_dict={x: train_x})
    Reconstructed_feature=sess.run(f4,feed_dict={x: train_x})
    path = './alpah sensitivity/faeture/fea0.mat'
    savemat(path, dict(fea=F2,re_fea=Reconstructed_feature))
    ##############test ##############
    for k in range(21):
        print(k+1)
        test_data_path= './data/TEP/d'+str(k+1)+'_te.mat'
        test_data = (loadmat(test_data_path)['test_x']).astype(np.float32)
        F2=sess.run(f2,feed_dict={x: test_data})
        Reconstructed_feature=sess.run(f4,feed_dict={x: test_data})
        path = './alpah sensitivity/faeture/fea'+str(k+1)+'.mat'
        savemat(path, dict(fea=F2,re_fea=Reconstructed_feature))

    print("extract feature successfully")
'''