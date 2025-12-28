import numpy as np
import tensorflow as tf
from sklearn.preprocessing import MinMaxScaler
import scipy.io as scio
import input

# graph = tf.Graph()  # 获取当前的默认计算图
# sess = tf.Session(graph=graph)
# with sess.as_default():
#     with graph.as_default():
#         # TODO: 修改两个路径
#         path1 = 'E:/MYcode/MR_SAE/模型/model_semi02/model.meta'
#         saver = tf.train.import_meta_graph(path1)
#         path2 = 'E:/MYcode/MR_SAE/模型/model_semi02/model'
#         saver.restore(sess, path2)
#
# x = graph.get_tensor_by_name("x:0")  # 返回给定名称的tensor
# placeholder = graph.get_tensor_by_name('Placeholder:0')
# # 获得重构层的tensor
# fc4_feature = graph.get_tensor_by_name('fully_connected_3/Relu:0')
#
# datapath = 'E:/MYcode/MR_SAE/data/semi/semi_zcy02.mat'
# train_normal = (scio.loadmat(datapath)['train_x']).astype(np.float32)
# test_x1 = (scio.loadmat(datapath)['test_x']).astype(np.float32)
#
# normal = sess.run(fc4_feature, feed_dict={x: train_normal})
# fault1 = sess.run(fc4_feature, feed_dict={x: test_x1})
# path = 'E:/MYcode/MR_SAE/feature_for_monitoring/fea_semi02.mat'
# scio.savemat(path, dict(fea_train=normal,fea_test=fault1,))



'''
####pen & num
casename=3
c=2
##########################加载CNN模型##################################
graph = tf.Graph()  # 获取当前的默认计算图
sess = tf.Session(graph=graph)
with sess.as_default():
    with graph.as_default():
        # TODO: 修改两个路径
        # path1='E:/MYcode/MR_SAE/模型/case'+str(casename)+'/model_num01/model.meta'
        path1 = 'C:/Zhangchengyi/MYcode/MR_SAE/模型/model_pen3/model.meta'
        saver = tf.train.import_meta_graph(path1)
        # path2= 'E:/MYcode/MR_SAE/模型/case'+str(casename)+'/model_num01/model'
        path2 = 'C:/Zhangchengyi/MYcode/MR_SAE/模型/model_pen3/model'
        saver.restore(sess,path2)

#打印tensor的名字
names = [tensor.name for tensor in graph.as_graph_def().node]
for name in names:
    print(name)
# exit()
x = graph.get_tensor_by_name("x:0")  # 返回给定名称的tensor
placeholder = graph.get_tensor_by_name('Placeholder:0')
#获得重构层的tensor
fc4_feature=graph.get_tensor_by_name('fully_connected_3/Relu:0')
# #num
# # datapath='E:/MYcode/MR_SAE/data/case'+str(casename)+'/num0'+str(c+1)+'.mat'
datapath='C:/Zhangchengyi/MYcode/MR_SAE/data/penicillin/pen2.mat'
train_normal=(scio.loadmat(datapath)['normal']).astype(np.float32)
train_normal0=(scio.loadmat(datapath)['normal0']).astype(np.float32)
test_x1=(scio.loadmat(datapath)['fault1']).astype(np.float32)
test_x2=(scio.loadmat(datapath)['fault2']).astype(np.float32)
test_x3 = (scio.loadmat(datapath)['fault3']).astype(np.float32)
# test_x4 = (scio.loadmat(datapath)['fault4']).astype(np.float32)
# test_x5 = (scio.loadmat(datapath)['fault5']).astype(np.float32)
# test_x6 = (scio.loadmat(datapath)['fault6']).astype(np.float32)
# test_x7 = (scio.loadmat(datapath)['fault7']).astype(np.float32)
test_x8 = (scio.loadmat(datapath)['fault8']).astype(np.float32)
test_x9 = (scio.loadmat(datapath)['fault9']).astype(np.float32)
normal=sess.run(fc4_feature,feed_dict={x: train_normal})
normal0=sess.run(fc4_feature,feed_dict={x: train_normal0})
fault1=sess.run(fc4_feature,feed_dict={x: test_x1})
fault2=sess.run(fc4_feature,feed_dict={x: test_x2})
fault3 = sess.run(fc4_feature, feed_dict={x: test_x3})
# fault4 = sess.run(fc4_feature, feed_dict={x: test_x4})
# fault5 = sess.run(fc4_feature, feed_dict={x: test_x5})
# fault6 = sess.run(fc4_feature, feed_dict={x: test_x6})
# fault7 = sess.run(fc4_feature, feed_dict={x: test_x7})
fault8 = sess.run(fc4_feature, feed_dict={x: test_x8})
fault9 = sess.run(fc4_feature, feed_dict={x: test_x9})
# # path = 'E:/MYcode/MR_SAE/feature_for_monitoring/case'+str(casename)+'/fea_num0'+str(c+1)+'.mat'
# # scio.savemat(path, dict(fea_normal=normal,fea_fault1=fault1,fea_fault2=fault2))
path='C:/Zhangchengyi/MYcode/MR_SAE/feature_for_monitoring/penicillin/fea_pen3.mat'
scio.savemat(path, dict(fea_normal=normal,fea_fault1=fault1,fea_fault2=fault2,fea_fault3=fault3,fea_fault8=fault8,fea_fault9=fault9,fea_normal0=normal0)) #
'''


###tep
graph = tf.Graph()  # 获取当前的默认计算图
sess = tf.Session(graph=graph)
with sess.as_default():
    with graph.as_default():
        # TODO: 修改两个路径
        path1='C:/Zhangchengyi/MYcode/MR_SAE/模型/model_tep/model.meta'
        saver = tf.train.import_meta_graph(path1)
        path2= 'C:/Zhangchengyi/MYcode/MR_SAE/模型/model_tep/model'
        saver.restore(sess,path2)

##打印tensor的名字
# names = [tensor.name for tensor in graph.as_graph_def().node]
# for name in names:
#     print(name)
# exit()
x = graph.get_tensor_by_name("x:0")  # 返回给定名称的tensor
placeholder = graph.get_tensor_by_name('Placeholder:0')
#获得重构层的tensor
fc4_feature=graph.get_tensor_by_name('fully_connected_3/Relu:0')
#tep
##############train normal##############
train_normal=(scio.loadmat('C:/Zhangchengyi/MYcode/MR_SAE/data/TEP/d0')['train_x']).astype(np.float32)
# data = MinMaxScaler().fit_transform(train_normal)
# print(train_normal.shape)
feed_dict = {x: train_normal}#, placeholder: labels
FC4=sess.run(fc4_feature,feed_dict)
print('reconstructed feature',FC4.shape)
path = 'C:/Zhangchengyi/MYcode/MR_SAE/feature_for_monitoring/TEP/fea0.mat'
scio.savemat(path, dict(fea=FC4))
##############test ##############
for k in range(21):
    print(k+1)
    path= 'C:/Zhangchengyi/MYcode/MR_SAE/data/TEP/d'+str(k+1)+'_te.mat'
    data = (scio.loadmat(path)['test_x']).astype(np.float32)
    # data = MinMaxScaler().fit_transform(data)
    # print(data.shape)
    feed_dict = {x: data}#, placeholder: labels
    FC4=sess.run(fc4_feature,feed_dict)
    # print('reconstructed feature',FC4.shape)
    path = 'C:/Zhangchengyi/MYcode/MR_SAE/feature_for_monitoring/TEP/fea'+str(k+1)+'.mat'
    scio.savemat(path, dict(fea=FC4)) 
