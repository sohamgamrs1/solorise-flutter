package com.solorise.solorise

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * The home screen card: a streak, today's count, and one tap into the app.
 * It reads the same record the app writes, so it is never out of date.
 */
class SoloriseWidget : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray
    ) {
        ids.forEach { id -> manager.updateAppWidget(id, build(context)) }
    }

    private fun build(context: Context): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_solorise)

        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val name = prefs.getString("flutter.solorise-profile", "")?.trim().orEmpty()
        val stats = prefs.getString("flutter.solorise-stats", "{}") ?: "{}"

        var streak = 0
        var level = 1
        var quests = 0
        try {
            val json = JSONObject(stats)
            streak = json.optInt("streak", 0)
            level = json.optInt("level", 1)
            quests = json.optInt("quests", 0)
        } catch (_: Exception) {
            // a broken record still gets a card
        }

        views.setTextViewText(
            R.id.widget_greeting,
            if (name.isEmpty()) "Solorise" else name
        )
        views.setTextViewText(R.id.widget_streak, streak.toString())
        views.setTextViewText(R.id.widget_level, "LEVEL $level")
        views.setTextViewText(R.id.widget_quests, "$quests quests kept")

        val open = Intent(context, MainActivity::class.java)
        val pending = PendingIntent.getActivity(
            context,
            0,
            open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_root, pending)

        return views
    }
}
