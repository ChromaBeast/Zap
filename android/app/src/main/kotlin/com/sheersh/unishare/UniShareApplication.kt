package com.sheersh.unishare

import android.app.Application
import android.util.Log
import com.google.firebase.database.DatabaseException
import com.google.firebase.database.FirebaseDatabase

class UniShareApplication : Application() {
    override fun onCreate() {
        super.onCreate()

        try {
            FirebaseDatabase.getInstance().setPersistenceEnabled(true)
            Log.d(TAG, "Firebase RTDB persistence enabled natively")
        } catch (error: DatabaseException) {
            Log.w(TAG, "Firebase RTDB persistence already configured", error)
        } catch (error: IllegalStateException) {
            Log.w(TAG, "Firebase RTDB persistence unavailable during startup", error)
        }
    }

    companion object {
        private const val TAG = "UniShareApplication"
    }
}
