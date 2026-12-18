package com.sleeperhq.rozenite.input

import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.view.View
import com.facebook.react.ReactPackage
import com.facebook.react.bridge.NativeModule
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.uimanager.ReactShadowNode
import com.facebook.react.uimanager.ViewManager

/**
 * Registers InputInjector in debuggable builds, and in release builds whose manifest opts in with
 * `<meta-data android:name="com.sleeperhq.rozenite.input.IN_RELEASE" android:value="true" />`.
 */
class InputInjectorPackage : ReactPackage {
    override fun createViewManagers(
        reactContext: ReactApplicationContext
    ): MutableList<ViewManager<View, ReactShadowNode<*>>> = mutableListOf()

    override fun createNativeModules(reactContext: ReactApplicationContext): MutableList<NativeModule> {
        val debuggable = (reactContext.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        return if (debuggable || optedInForRelease(reactContext)) mutableListOf(InputInjector(reactContext)) else mutableListOf()
    }

    private fun optedInForRelease(context: ReactApplicationContext): Boolean =
        context.packageManager
            .getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
            .metaData
            ?.getBoolean(RELEASE_META_DATA, false) == true

    companion object {
        const val RELEASE_META_DATA = "com.sleeperhq.rozenite.input.IN_RELEASE"
    }
}
