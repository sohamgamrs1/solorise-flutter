package com.solorise.solorise

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONObject

/// The crimson streak card.
class CrimsonWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray,
    ) {
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_crimson)
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val stats = prefs.getString("flutter.solorise-widget", "{}") ?: "{}"

            var streak = 0
            var level = 1
            var cleared = 0
            var total = 0
            try {
                val json = JSONObject(stats)
                streak = json.optInt("streak", 0)
                level = json.optInt("level", 1)
                cleared = json.optInt("cleared", 0)
                total = json.optInt("total", 0)
            } catch (_: Exception) {
            }

            views.setTextViewText(R.id.widget_streak, streak.toString())
            views.setTextViewText(R.id.widget_level, "LEVEL $level")
            views.setTextViewText(R.id.widget_line, "$cleared of $total kept today")

            val open = Intent(context, MainActivity::class.java)
            val pending = PendingIntent.getActivity(
                context, 0, open,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            manager.updateAppWidget(id, views)
        }
    }
}
