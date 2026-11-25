import { NativeModules } from 'react-native';

const TYPES = {
  WECHAT: 0,
  ALIPAY: 1,
} as const;

export type SnsPaymentType = (typeof TYPES)[keyof typeof TYPES];
export type SnsPaymentResult = string | boolean;

export interface WechatPaymentParams {
  partnerId: string;
  prepayId: string;
  package: string;
  nonceStr: string;
  timeStamp: string;
  sign: string;
}

export interface AlipayPaymentParams {
  order: string;
  scheme: string;
}

export type SnsPaymentParams = WechatPaymentParams | AlipayPaymentParams;

interface RNSnsPaymentNativeModule {
  pay(type: SnsPaymentType, params: SnsPaymentParams): Promise<SnsPaymentResult>;
}

const RNSnsPayment = NativeModules.RNSnsPayment as RNSnsPaymentNativeModule | undefined;

async function pay(
  type: SnsPaymentType,
  params: SnsPaymentParams,
): Promise<SnsPaymentResult> {
  if (!RNSnsPayment) {
    throw new Error('[react-native-sns-share] RNSnsPayment native module is not linked.');
  }

  const result = await RNSnsPayment.pay(type, params);
  return result;
}

export default {
  TYPES,
  pay,
};
