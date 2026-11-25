import React, {Component} from 'react';
import {
  SafeAreaView,
  ScrollView,
  StatusBar,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from 'react-native';
import type {StyleProp, ViewStyle} from 'react-native';
import Sns from 'react-native-sns-share';
import type {
  SnsOAuthParams,
  SnsOAuthType,
  SnsPaymentParams,
  SnsPaymentType,
  SnsShareType,
} from 'react-native-sns-share';

class App extends Component {
  private share = async (type: SnsShareType): Promise<void> => {
    try {
      const result = await Sns.snsShare.share({
        webpageUrl: 'https://www.baidu.com',
        title: '分享一下',
        description: '分享就用我',
        imageUrl: 'https://www.baidu.com/img/flexible/logo/pc/result.png',
        shareType: type,
      });
      console.log('分享成功', result);
    } catch (error) {
      console.error('分享失敗', error);
    }
  };

  private pay = async (type: SnsPaymentType): Promise<void> => {
    let params: SnsPaymentParams;

    if (type === Sns.snsPayment.TYPES.ALIPAY) {
      params = {
        order: '由伺服器產生並加簽的訂單字串',
        scheme: 'snssharedemo',
      };
    } else {
      params = {
        partnerId: '由伺服器提供',
        prepayId: '由伺服器提供',
        package: 'Sign=WXPay',
        nonceStr: '由伺服器提供',
        timeStamp: '由伺服器提供',
        sign: '由伺服器提供',
      };
    }

    try {
      const result = await Sns.snsPayment.pay(type, params);
      console.log('支付成功', result);
    } catch (error) {
      // 支付結果不明時，應以伺服器查單結果為準。
      console.error('支付失敗或结果待確認', error);
    }
  };

  private oAuth = async (type: SnsOAuthType): Promise<void> => {
    const params: SnsOAuthParams =
      type === Sns.snsOAuth.TYPES.ALIPAY
        ? {authLink: '由伺服器產生並加簽的授權字串', scheme: 'snssharedemo'}
        : {};

    try {
      const result = await Sns.snsOAuth.auth(type, params);
      console.log('授權成功', result);
    } catch (error) {
      console.error('授權失敗', error);
    }
  };

  private renderButton<T extends number>(
    title: string,
    type: T,
    onPress: (buttonType: T) => Promise<void>,
    style: StyleProp<ViewStyle>,
  ) {
    return (
      <TouchableOpacity
        activeOpacity={0.8}
        onPress={() => {
          onPress(type);
        }}>
        <View style={[styles.button, style]}>
          <Text style={styles.title}>{title}</Text>
        </View>
      </TouchableOpacity>
    );
  }

  render() {
    const shareTypes = Sns.snsShare.TYPES;
    const payTypes = Sns.snsPayment.TYPES;
    const authTypes = Sns.snsOAuth.TYPES;

    return (
      <SafeAreaView style={styles.container}>
        <StatusBar barStyle="dark-content" />
        <ScrollView contentContainerStyle={styles.content}>
          {this.renderButton('分享微信好友', shareTypes.WECHAT_SESSION, this.share, styles.share)}
          {this.renderButton('分享朋友圈', shareTypes.WECHAT_TIMELINE, this.share, styles.share)}
          {this.renderButton('分享微博', shareTypes.WEIBO, this.share, styles.share)}
          {this.renderButton('分享QQ', shareTypes.QQ_SESSION, this.share, styles.share)}
          {this.renderButton('微信支付', payTypes.WECHAT, this.pay, styles.payment)}
          {this.renderButton('支付宝支付', payTypes.ALIPAY, this.pay, styles.payment)}
          {this.renderButton('微信授权', authTypes.WECHAT, this.oAuth, styles.auth)}
          {this.renderButton('支付宝授权', authTypes.ALIPAY, this.oAuth, styles.auth)}
          {this.renderButton('微博授权', authTypes.WEIBO, this.oAuth, styles.auth)}
          {this.renderButton('QQ授权', authTypes.QQ, this.oAuth, styles.auth)}
        </ScrollView>
      </SafeAreaView>
    );
  }
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  content: {
    padding: 30,
  },
  button: {
    minHeight: 44,
    width: '100%',
    borderRadius: 20,
    marginBottom: 25,
    justifyContent: 'center',
  },
  share: {
    backgroundColor: '#e62117',
  },
  payment: {
    backgroundColor: '#06417d',
  },
  auth: {
    backgroundColor: '#0c2f39',
  },
  title: {
    color: '#fff',
    fontSize: 16,
    textAlign: 'center',
    lineHeight: 44,
  },
});

export default App;
