package com.snssharedemo

import android.content.Intent
import com.evan.sns.share.QQManager
import com.evan.sns.share.WeiboManager
import com.facebook.react.ReactActivity
import com.facebook.react.ReactActivityDelegate
import com.facebook.react.defaults.DefaultNewArchitectureEntryPoint.fabricEnabled
import com.facebook.react.defaults.DefaultReactActivityDelegate

class MainActivity : ReactActivity() {
  override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
    super.onActivityResult(requestCode, resultCode, data)
    WeiboManager.getInstance().doResultIntent(this, requestCode, resultCode, data)
    QQManager.getInstance().doResultIntent(requestCode, resultCode, data)
  }

  override fun getMainComponentName(): String = "SnsShareDemo"

  override fun createReactActivityDelegate(): ReactActivityDelegate =
    DefaultReactActivityDelegate(this, mainComponentName, fabricEnabled)
}
