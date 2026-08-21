package com.sheersh.zap

import android.app.Application
import android.util.Log
import com.google.firebase.FirebaseApp
import com.google.firebase.database.DatabaseException
import com.google.firebase.database.FirebaseDatabase

class ZapApplication : Application() {
    override fun onCreate() {
        super.onCreate()

        try {
            if (FirebaseApp.getApps(this).isNotEmpty()) {
                FirebaseDatabase.getInstance().setPersistenceEnabled(true)
                Log.d(TAG, "Firebase RTDB persistence enabled natively")
            } else {
                Log.d(TAG, "Firebase RTDB persistence deferred (FirebaseApp not initialized yet)")
            }
        } catch (error: DatabaseException) {
            Log.w(TAG, "Firebase RTDB persistence already configured", error)
        } catch (error: Exception) {
            Log.w(TAG, "Firebase RTDB persistence unavailable during startup", error)
        }
    }

    companion object {
        private const val TAG = "ZapApplication"
    }
}
