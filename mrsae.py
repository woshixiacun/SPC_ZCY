from tensorflow.contrib.layers import fully_connected as full
import tensorflow as tf
import numpy as np
import input
from laplace import compute_Lap
import matplotlib.pyplot as plt
from tensorflow.contrib.layers import softmax
import scipy.io as scio
from scipy.io import loadmat
from sklearn import preprocessing
# import conff_zcy as conff


# data_length = 4096
# label_num = 15
# idx = np.arange(165)
# np.random.shuffle(idx)
# data = scio.loadmat('D:\数据集/Yale_64x64.mat')['fea'][idx[0:150], :]
# labels = scio.loadmat('D:\数据集/Yale_64x64.mat')['gnd'][idx[0:150]]
# test_data = scio.loadmat('D:\数据集/Yale_64x64.mat')['fea'][idx[150:], :]
# test_labels = scio.loadmat('D:\数据集/Yale_64x64.mat')['gnd'][idx[150:]]

datapath='E:/MYcode/SDAE_t2_spe/data/tep21.mat'

data = (scio.loadmat(datapath).get('train_x')).astype(np.float32)
data = preprocessing.MinMaxScaler().fit_transform(data)
labels = (scio.loadmat(datapath).get('train_label')).astype(np.float32)
test_data = (scio.loadmat(datapath).get('test_x')).astype(np.float32)
test_data=preprocessing.MinMaxScaler().fit_transform(test_data)
test_labels = (scio.loadmat(datapath).get('test_label')).astype(np.float32)

data_length = data.shape[1]
label_num = 22
pack = input.read_data_sets(label_num, data, labels, test_data, test_labels,one_hot=True)

def plot_wave(x, y):
    plt.figure(1,figsize=(10,5))
    plt.subplot(2, 1, 1)
    plt.plot(x,'b')
    plt.subplot(2, 1, 2)
    plt.plot(y,'r')
    plt.show()
    plt.close()

x = tf.placeholder(tf.float32, [None, data_length],name='x')
y = tf.placeholder(tf.int32, [None,label_num])
Lap = tf.placeholder(tf.float32, [None,None])
x1 = tf.reshape(x, [-1, data_length])
f1 = full(x1,2048)
f2 = full(f1,1024)
f3 = full(f2,2048)
f4 = full(f3,data_length)

with tf.variable_scope('fine-tuning'):
    full1 = full(f2,512)
    full2 = full(full1, label_num, activation_fn=None)
    logits = softmax(full2)

    loss1 = tf.reduce_sum(tf.nn.softmax_cross_entropy_with_logits(logits=full2, labels=y))
    optimizer1 = tf.train.AdamOptimizer(0.0001).minimize(loss1)
    correct_prediction = tf.equal(tf.argmax(logits, 1), tf.argmax(y, 1))
    accuracy = tf.reduce_mean(tf.cast(correct_prediction, tf.float32))
    train_acc, valid_acc, cross_entropy = [], [], []

reg = tf.contrib.layers.apply_regularization(tf.contrib.layers.l2_regularizer(0.0001),tf.trainable_variables())
mse = tf.reduce_sum(tf.pow(x - f4, 2)) #+tf.reduce_mean(reg)
##manifold
mani = tf.trace(tf.matmul(tf.matmul(f2, Lap, transpose_a=True), f2))
loss = mse + 0.1*mani
optimizer = tf.train.AdamOptimizer(learning_rate=0.0003).minimize(loss)
saver = tf.train.Saver()
losses = []
###########################
saver = tf.train.Saver()
pre = tf.argmax(logits,1)

with tf.Session() as sess:
    sess.run(tf.global_variables_initializer())

    for i in range(3000):
        batch = pack.train.next_batch(50)
        batch_loss,batch_mse,batch_mani, _ = sess.run([loss,mse,mani, optimizer], feed_dict={x: batch[0], Lap: compute_Lap(batch[0],5)})
        #losses.append(batch_loss)
        # if i%1000== 0:
        #     out = sess.run(output, feed_dict={x: batch[0]})
        #     plot_wave(batch[0][0, :], out[0, :])
        if i % 100 == 0:
            print('step:%d, loss:%g,mse:%g,mani:%g'%(i,batch_loss,batch_mse,batch_mani))
    for i in range(1000):
        batch = pack.train.next_batch(50)
        train_accuracy, batch_loss, _ = sess.run([accuracy, loss1, optimizer1],
                                                 feed_dict={x: batch[0], y: batch[1]})

        train_acc.append(train_accuracy)
        cross_entropy.append(batch_loss)
        if i%100==0:
            valid_accuracy = sess.run(accuracy, feed_dict={x: pack.validation.images,
                                                           y: pack.validation.labels,})
            valid_acc.append(valid_accuracy)
            print("For Step%d:\nTraining loss=%g,Training accuracy=%g,Validtion accuracy=%g"
                  % (i, batch_loss, train_accuracy, valid_accuracy))

    test_prediction = sess.run([pre], feed_dict={x: pack.test.images, y: pack.test.labels})
    test_accuracy = sess.run(accuracy, feed_dict={x: pack.test.images, y: pack.test.labels})
    print("test accuracy is %g" % test_accuracy)

#############################
    path='E:/MYcode/Manifold/result/set21.mat'
    scio.savemat(path, dict(train_acc=train_acc, train_loss=cross_entropy, ave_testacc=test_accuracy, pre=test_prediction, ))

    saver.save(sess, 'E:/MYcode/Manifold/result/model21/model')

# #########################################conff##############################
#
#     # la = ['normal', 'fault4', 'fault9', 'fault11']
#     la = ['#1', '#2', '#3', '#4', '#5', '#6', '#7', '#8', '#9', '#10', '#11', '#12',
#               '#13', '#14', '#15', '#16', '#17', '#18', '#19', '#20', '#21']
#     y_t = np.argmax(pack.test.labels, axis=1)
#     y_p = np.transpose(test_prediction)
#     print(y_t.shape)
#     print(y_p.shape)
#     save_path = 'E:/MYcode/Manifold/result/conff21.png'
#     conff.confusion(la, y_t, y_p, save_path),[20,20]