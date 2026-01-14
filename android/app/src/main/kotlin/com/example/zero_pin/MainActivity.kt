package com.example.zero_pin

import android.content.Context
import android.location.Location
import android.location.LocationManager
import android.os.Bundle
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "zero_pin/fake_gps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "setFakeLocation") {
                    val latitude = call.argument<Double>("latitude")
                    val longitude = call.argument<Double>("longitude")

                    if (latitude != null && longitude != null) {
                        try {
                            setFakeLocation(latitude, longitude)
                            result.success("Fake location updated")
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    } else {
                        result.error("INVALID", "Latitude or Longitude null", null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    // ======================================
    // 📍 REAL FAKE GPS (ROOT / SYSTEM LEVEL)
    // ======================================
    private fun setFakeLocation(lat: Double, lon: Double) {
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager

        try {
            // Hapus provider jika sudah ada
            if (locationManager.getProvider(LocationManager.GPS_PROVIDER) != null) {
                locationManager.removeTestProvider(LocationManager.GPS_PROVIDER)
            }
        } catch (_: Exception) {}

        // Tambah test provider
        locationManager.addTestProvider(
            LocationManager.GPS_PROVIDER,
            false, false, false, false,
            true, true, true,
            android.location.Criteria.POWER_LOW,
            android.location.Criteria.ACCURACY_FINE
        )

        locationManager.setTestProviderEnabled(LocationManager.GPS_PROVIDER, true)

        // Buat lokasi palsu
        val location = Location(LocationManager.GPS_PROVIDER)
        location.latitude = lat
        location.longitude = lon
        location.accuracy = 1f
        location.time = System.currentTimeMillis()
        location.elapsedRealtimeNanos = SystemClock.elapsedRealtimeNanos()

        // Set sebagai lokasi sistem
        locationManager.setTestProviderLocation(LocationManager.GPS_PROVIDER, location)
    }
}