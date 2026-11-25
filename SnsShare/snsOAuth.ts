import { NativeModules } from 'react-native';

const TYPES = {
  WECHAT: 0,
  ALIPAY: 1,
  QQ: 2,
  WEIBO: 3,
} as const;

export type SnsOAuthType = (typeof TYPES)[keyof typeof TYPES];
export type SnsOAuthResult = string;

export interface AlipayOAuthParams {
  authLink: string;
  scheme: string;
}

export type SnsOAuthParams = AlipayOAuthParams | Record<string, string>;

interface RNSnsOAuthNativeModule {
  auth(type: SnsOAuthType, params: SnsOAuthParams): Promise<SnsOAuthResult>;
}

const RNSnsOAuth = NativeModules.RNSnsOAuth as RNSnsOAuthNativeModule | undefined;

async function auth(
  type: SnsOAuthType,
  params: SnsOAuthParams = {},
): Promise<SnsOAuthResult> {
  if (!RNSnsOAuth) {
    throw new Error('[react-native-sns-share] RNSnsOAuth native module is not linked.');
  }

  const result = await RNSnsOAuth.auth(type, params);
  return result;
}

export default {
  TYPES,
  auth,
};
