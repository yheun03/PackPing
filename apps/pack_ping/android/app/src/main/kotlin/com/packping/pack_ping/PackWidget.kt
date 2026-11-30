package com.packping.pack_ping

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

class PackWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, manager: AppWidgetManager, ids: IntArray) = refresh(c)
    companion object {
        fun refresh(c: Context) {
            val manager = AppWidgetManager.getInstance(c)
            for (widgetId in manager.getAppWidgetIds(ComponentName(c, PackWidget::class.java))) {
                val remaining = PackStore.pending(PackStore.read(c))
                val first = remaining.firstOrNull()
                val views = RemoteViews(c.packageName, R.layout.pack_widget)
                views.setTextViewText(R.id.item_name, first?.getString("name") ?: "모두 챙겼어요!")
                views.setTextViewText(R.id.remaining, "${remaining.size}개 남음")
                views.setViewVisibility(R.id.complete, if (first == null) android.view.View.GONE else android.view.View.VISIBLE)
                val open = PendingIntent.getActivity(c, 0, Intent(c, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
                views.setOnClickPendingIntent(R.id.widget_root, open)
                if (first != null) {
                    val id = first.getString("id")
                    val intent = Intent(c, CompleteReceiver::class.java).setAction("complete")
                        .setData(Uri.parse("packping://complete/$id")).putExtra("itemId", id)
                    views.setOnClickPendingIntent(R.id.complete, PendingIntent.getBroadcast(c, widgetId, intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
                }
                manager.updateAppWidget(widgetId, views)
            }
        }
    }
}

class CompleteReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(c: Context, intent: Intent) {
        val id = intent.getStringExtra("itemId") ?: return
        PackStore.complete(c, id)
        PackWidget.refresh(c)
    }
}
