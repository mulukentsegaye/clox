package com.example.s_tracker

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.s_tracker/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidgetData" -> {
                    val data = call.argument<String>("data")
                    if (data != null) {
                        UpcomingTasksWidgetProvider.saveData(context, data)
                        UpcomingTasksWidgetProvider.updateAllWidgets(context)
                        result.success(true)
                    } else {
                        result.error("INVALID_DATA", "Payload data was null", null)
                    }
                }
                "syncWidget" -> {
                    UpcomingTasksWidgetProvider.updateAllWidgets(context)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
