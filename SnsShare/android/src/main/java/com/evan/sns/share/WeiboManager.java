package com.evan.sns.share;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;

import com.sina.weibo.sdk.api.WeiboMultiMessage;
import com.sina.weibo.sdk.auth.AuthInfo;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.sina.weibo.sdk.auth.WbAuthListener;
import com.sina.weibo.sdk.common.UiError;
import com.sina.weibo.sdk.openapi.IWBAPI;
import com.sina.weibo.sdk.openapi.WBAPIFactory;
import com.sina.weibo.sdk.share.WbShareCallback;

public class WeiboManager {
    private IWBAPI mWeiboAPI;
    private AsyncWorkHandler mSsoResultHandler;
    private AsyncWorkHandler mShareResultHandler;

    public static final String SCOPE =
            "email,direct_messages_read,direct_messages_write,"
                    + "friendships_groups_read,friendships_groups_write,statuses_to_me_read,"
                    + "follow_app_official_microblog," + "invitation_write";

    private static class SingletonClassInstance{
        private static final WeiboManager instance = new WeiboManager();
    }

    private WeiboManager(){}

    public static WeiboManager getInstance(){
        return WeiboManager.SingletonClassInstance.instance;
    }


    public void registerApp(Context context, String appId, String redirectUrl) {
        mWeiboAPI = WBAPIFactory.createWBAPI(context);
        mWeiboAPI.registerApp(context, new AuthInfo(context, appId, redirectUrl, WeiboManager.SCOPE));
    }

    public void shareMessage(Activity activity, WeiboMultiMessage message, AsyncWorkHandler handler) {
        mShareResultHandler = handler;
        mWeiboAPI.shareMessage(activity, message, false);
    }

    public void authorize(Activity activity, AsyncWorkHandler handler) {
        mSsoResultHandler = handler;
        mWeiboAPI.authorize(activity, new WbSsoResult());
    }

    public void doResultIntent(Activity activity, int requestCode, int resultCode, Intent data) {
        if (mWeiboAPI == null) {
            return;
        }

        if (mShareResultHandler != null && mWeiboAPI.isShareResult(requestCode, resultCode, data)) {
            mWeiboAPI.doResultIntent(data, new WbShareResult());
        }

        if (mSsoResultHandler != null && mWeiboAPI.isAuthorizeResult(requestCode, resultCode, data)) {
            mWeiboAPI.authorizeCallback(activity, requestCode, resultCode, data);
        }
    }

    private class WbShareResult implements WbShareCallback {
        @Override
        public void onComplete() {
            mShareResultHandler.onSuccess("");
            mShareResultHandler = null;
        }

        @Override
        public void onCancel() {
            mShareResultHandler.onError(-1, "has canceled");
            mShareResultHandler = null;
        }

        @Override
        public void onError(UiError error) {
            mShareResultHandler.onError(-2, "has failed");
            mShareResultHandler = null;
        }
    }

    private class WbSsoResult implements WbAuthListener {
        @Override
        public void onComplete(Oauth2AccessToken token) {
            StringBuilder result = new StringBuilder();
            result.append("user_id=");
            result.append(token.getUid());
            result.append("access_token=");
            result.append(token.getAccessToken());
            result.append("expiration_date=");
            result.append(token.getExpiresTime());
            result.append("refresh_token=");
            result.append(token.getRefreshToken());
            mSsoResultHandler.onSuccess(result.toString());
            mSsoResultHandler = null;
        }

        @Override
        public void onCancel() {
            mSsoResultHandler.onError(-1, "has canceled");
            mSsoResultHandler = null;
        }

        @Override
        public void onError(UiError error) {
            mSsoResultHandler.onError(error.errorCode, "has failed");
            mSsoResultHandler = null;
        }
    }
}