package com.packping.pack_ping

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONObject

class PackWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, manager: AppWidgetManager, ids: IntArray) = refresh(c)
    override fun onAppWidgetOptionsChanged(c: Context, manager: AppWidgetManager, id: Int, options: android.os.Bundle) = refresh(c)
    companion object {
        fun refresh(c: Context) {
            val manager = AppWidgetManager.getInstance(c)
            val ids = manager.getAppWidgetIds(ComponentName(c, PackWidget::class.java))
            val state = PackStore.read(c)
            val remaining = PackStore.pending(state)
            for (widgetId in ids) {
                val views = RemoteViews(c.packageName, R.layout.pack_widget)
                val compact = manager.getAppWidgetOptions(widgetId).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 240) < 220
                views.setTextViewTextSize(R.id.widget_title, android.util.TypedValue.COMPLEX_UNIT_SP, if (compact) 14f else 18f)
                views.setTextViewTextSize(R.id.remaining, android.util.TypedValue.COMPLEX_UNIT_SP, if (compact) 10f else 12f)
                views.setViewVisibility(R.id.widget_hint, if (compact) android.view.View.GONE else android.view.View.VISIBLE)
                views.setTextViewText(R.id.remaining, "${remaining.size}개 남음")
                views.setTextViewText(R.id.empty, if (state.getJSONArray("items").length() == 0) "물건이나 할 일을 적어보세요." else "준비 끝. 가볍게 출발!")
                val adapter = Intent(c, PackingListService::class.java).putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                    .setData(Uri.parse("packping://widget/list/$widgetId"))
                views.setRemoteAdapter(R.id.items, adapter)
                views.setEmptyView(R.id.items, R.id.empty)
                val complete = Intent(c, CompleteReceiver::class.java).setAction("complete-list")
                    .setData(Uri.parse("packping://widget/complete/$widgetId"))
                views.setPendingIntentTemplate(R.id.items, PendingIntent.getBroadcast(c, widgetId, complete,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE))
                val open = PendingIntent.getActivity(c, 0, Intent(c, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
                views.setOnClickPendingIntent(R.id.open_app, open)
                manager.updateAppWidget(widgetId, views)
            }
            // Refresh the scrollable collection after any app, widget or notification change.
            manager.notifyAppWidgetViewDataChanged(ids, R.id.items)
        }
    }
}

class PackingListService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory = PackingListFactory(applicationContext)
}

class PackingListFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {
    private var items = emptyList<JSONObject>()
    private var places = emptyMap<String, String>()
    override fun onCreate() = onDataSetChanged()
    override fun onDataSetChanged() {
        val state = PackStore.read(context)
        items = PackStore.pending(state)
        val values = state.getJSONArray("places")
        places = (0 until values.length()).associate {
            val p = values.getJSONObject(it); p.getString("id") to p.getString("name")
        }
    }
    override fun getCount() = items.size
    override fun getViewAt(position: Int): RemoteViews? {
        val item = items.getOrNull(position) ?: return null
        val id = item.getString("id")
        val place = places[item.optString("placeId")] ?: "장소 없음"
        return RemoteViews(context.packageName, R.layout.pack_widget_row).apply {
            setTextViewText(R.id.row_name, item.getString("name"))
            setTextViewText(R.id.row_place, "${place}에서 ${if (item.optString("kind") == "action") "할 일" else "챙기기"}")
            setContentDescription(R.id.row_root, "${place}에서 ${item.getString("name")}, 누르면 완료")
            // Use the displayed row's stable ID, even if another row was just completed.
            setOnClickFillInIntent(R.id.row_root, Intent().putExtra("itemId", id))
        }
    }
    override fun getItemId(position: Int) = items.getOrNull(position)?.getString("id")?.let { it.toLongOrNull() ?: it.hashCode().toLong() } ?: -1L
    override fun hasStableIds() = true
    override fun getViewTypeCount() = 1
    override fun getLoadingView(): RemoteViews? = null
    override fun onDestroy() { items = emptyList(); places = emptyMap() }
}

class CompleteReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(c: Context, intent: Intent) {
        val id = intent.getStringExtra("itemId") ?: return
        PackStore.complete(c, id)
        PackWidget.refresh(c)
    }
}
