import { NativeModules } from 'react-native';

export interface SnsSocialAppIds {
  wechart?: string | null;
  weibo?: string | null;
  qq?: string | null;
}

export interface SnsSocialRedirectUrls {
  weibo?: string | null;
}

interface RNSnsSocialNativeModule {
  registerApp(
    appIds: SnsSocialAppIds,
    redirectUrls: SnsSocialRedirectUrls,
    universalLink: string,
  ): void;
}

const RNSnsSocial = NativeModules.RNSnsSocial as RNSnsSocialNativeModule | undefined;

function registerApp(
  appIds: SnsSocialAppIds,
  redirectUrls: SnsSocialRedirectUrls = {},
  universalLink = '',
): void {
  if (!RNSnsSocial) {
    throw new Error('[react-native-sns-share] RNSnsSocial native module is not linked.');
  }

  RNSnsSocial.registerApp(appIds, redirectUrls, universalLink);
}

export default {
  registerApp,
};
