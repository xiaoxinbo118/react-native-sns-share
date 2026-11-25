import { NativeModules } from 'react-native';

const TYPES = {
  WECHAT_SESSION: 1,
  WECHAT_TIMELINE: 2,
  QQ_SESSION: 3,
  WEIBO: 4,
} as const;

export type SnsShareType = (typeof TYPES)[keyof typeof TYPES];
export type SnsShareResult = string | boolean;

export interface SnsShareParams {
  webpageUrl: string;
  title: string;
  description: string;
  imageUrl: string;
  shareType?: SnsShareType;
}

interface RNSnsShareNativeModule {
  share(
    shareType: SnsShareType,
    webpageUrl: string,
    title: string,
    description: string,
    imageUrl: string,
  ): Promise<SnsShareResult>;
}

const RNSnsShare = NativeModules.RNSnsShare as RNSnsShareNativeModule | undefined;

async function share({
  webpageUrl,
  title,
  description,
  imageUrl,
  shareType = TYPES.WECHAT_SESSION,
}: SnsShareParams): Promise<SnsShareResult> {
  if (!RNSnsShare) {
    throw new Error('[react-native-sns-share] RNSnsShare native module is not linked.');
  }

  const result = await RNSnsShare.share(
    shareType,
    webpageUrl,
    title,
    description,
    imageUrl,
  );
  return result;
}

export default {
  TYPES,
  share,
};
