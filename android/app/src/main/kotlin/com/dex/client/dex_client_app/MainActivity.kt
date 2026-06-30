package com.dex.client.dex_client_app

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngineCache

/**
 * MainActivity — تطبيق Flutter الرئيسي.
 * بتستخدم الـ Flutter engine المسخَّن مسبقاً في SplashActivity
 * عشان تظهر فوراً بدون أي تأخير أو شاشة سودا.
 *
 * FlutterFragmentActivity مطلوبة لعمل local_auth (البيومترية) بشكل صحيح.
 */
class MainActivity : FlutterFragmentActivity() {

    override fun getCachedEngineId(): String? {
        // نستخدم الـ engine لو كان موجود في الـ cache فعلاً.
        // لو preWarmFlutter فشل بصمت → نرجع null عشان Flutter يعمل cold start
        // بدلاً من يـ crash بـ IllegalStateException.
        return if (FlutterEngineCache.getInstance().contains(SplashActivity.ENGINE_ID)) {
            SplashActivity.ENGINE_ID
        } else {
            null
        }
    }
}
