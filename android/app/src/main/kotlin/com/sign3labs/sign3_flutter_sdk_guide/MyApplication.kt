package com.sign3labs.sign3_flutter_sdk_guide

import android.os.Build
import com.sign3.intelligence.fraud_sdk_flutter.OptionsBuilder
import com.sign3.intelligence.fraud_sdk_flutter.Sign3IntelligencePlugin
import io.flutter.app.FlutterApplication

// Sign3 SDK init, as per the fraud_sdk_flutter integration guide.
class MyApplication : FlutterApplication() {
    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val sign3IntelligencePlugin = Sign3IntelligencePlugin()
            OptionsBuilder.build(
                clientId = "<SIGN3_CLIENT_ID>",
                secret = "<SIGN3_CLIENT_SECRET>",
                env = OptionsBuilder.ENV_DEV,
                baseUrl = "https://intelligence-internal.sign3.in",
                sslPinning = false
            )
            sign3IntelligencePlugin.initAsync(this)
        }
    }
}
