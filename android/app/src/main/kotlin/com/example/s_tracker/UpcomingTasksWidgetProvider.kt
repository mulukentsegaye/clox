package com.example.s_tracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject

class UpcomingTasksWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "UpcomingTasksWidgetPrefs"
        private const val KEY_TASKS_DATA = "upcoming_tasks_json"

        fun saveData(context: Context, jsonString: String) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().putString(KEY_TASKS_DATA, jsonString).apply()
        }

        fun updateAllWidgets(context: Context) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val thisWidget = ComponentName(context, UpcomingTasksWidgetProvider::class.java)
            val appWidgetIds = appWidgetManager.getAppWidgetIds(thisWidget)
            for (appWidgetId in appWidgetIds) {
                updateAppWidget(context, appWidgetManager, appWidgetId)
            }
        }

        fun updateAppWidget(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int) {
            val views = RemoteViews(context.packageName, R.layout.tasks_widget)

            // Open app on widget tap
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val jsonString = prefs.getString(KEY_TASKS_DATA, null)

            val tasks = mutableListOf<JSONObject>()
            if (!jsonString.isNullOrEmpty()) {
                try {
                    val root = JSONObject(jsonString)
                    val items = root.optJSONArray("tasks") ?: JSONArray()
                    for (i in 0 until items.length()) {
                        tasks.add(items.getJSONObject(i))
                    }
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }

            val itemLayouts = intArrayOf(
                R.id.widget_task_item_1,
                R.id.widget_task_item_2,
                R.id.widget_task_item_3,
                R.id.widget_task_item_4
            )
            val courseViews = intArrayOf(
                R.id.widget_task_course_1,
                R.id.widget_task_course_2,
                R.id.widget_task_course_3,
                R.id.widget_task_course_4
            )
            val titleViews = intArrayOf(
                R.id.widget_task_title_1,
                R.id.widget_task_title_2,
                R.id.widget_task_title_3,
                R.id.widget_task_title_4
            )
            val badgeViews = intArrayOf(
                R.id.widget_task_badge_1,
                R.id.widget_task_badge_2,
                R.id.widget_task_badge_3,
                R.id.widget_task_badge_4
            )

            if (tasks.isEmpty()) {
                views.setViewVisibility(R.id.widget_empty_view, View.VISIBLE)
                views.setViewVisibility(R.id.widget_tasks_container, View.GONE)
                views.setViewVisibility(R.id.widget_footer_text, View.GONE)
                views.setTextViewText(R.id.widget_status_badge, "0 PENDING")
            } else {
                views.setViewVisibility(R.id.widget_empty_view, View.GONE)
                views.setViewVisibility(R.id.widget_tasks_container, View.VISIBLE)
                views.setTextViewText(R.id.widget_status_badge, "${tasks.size} PENDING")

                for (i in 0..3) {
                    if (i < tasks.size) {
                        val task = tasks[i]
                        val courseCode = task.optString("course_code", "").ifEmpty { "TASK" }
                        val title = task.optString("title", "Untitled")
                        val countdown = task.optString("countdown", "")
                        val isUrgent = task.optBoolean("is_urgent", false)

                        views.setViewVisibility(itemLayouts[i], View.VISIBLE)
                        views.setTextViewText(courseViews[i], "[$courseCode]")
                        views.setTextViewText(titleViews[i], title)
                        views.setTextViewText(badgeViews[i], countdown)

                        // High-contrast color styling for countdown badge
                        if (isUrgent) {
                            views.setTextColor(badgeViews[i], 0xFF00E599.toInt()) // Phosphor emerald
                        } else {
                            views.setTextColor(badgeViews[i], 0xFF94A3B8.toInt()) // Slate grey
                        }
                    } else {
                        views.setViewVisibility(itemLayouts[i], View.GONE)
                    }
                }

                if (tasks.size > 4) {
                    views.setViewVisibility(R.id.widget_footer_text, View.VISIBLE)
                    views.setTextViewText(R.id.widget_footer_text, "+${tasks.size - 4} more in app • Tap to view all")
                } else {
                    views.setViewVisibility(R.id.widget_footer_text, View.VISIBLE)
                    views.setTextViewText(R.id.widget_footer_text, "Tap to open tracker")
                }
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
