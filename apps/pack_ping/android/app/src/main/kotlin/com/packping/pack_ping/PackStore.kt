package com.packping.pack_ping

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

// Activity, widget and receivers run in the default application process.
// One monitor serializes read-modify-write and compare-and-set operations.
object PackStore {
    private fun prefs(c: Context) = c.getSharedPreferences("pack_ping", Context.MODE_PRIVATE)
    @Synchronized fun read(c: Context): JSONObject = JSONObject(prefs(c).getString("state",
        """{"schema":1,"revision":0,"places":[],"items":[]}""")!!)
    @Synchronized fun save(c: Context, expected: Int, raw: String): Boolean {
        if (read(c).getInt("revision") != expected) return false
        val next = JSONObject(raw)
        require(next.getInt("schema") == 1 && next.getInt("revision") == expected + 1)
        check(prefs(c).edit().putString("state", raw).commit())
        cancelOldNotifications(c)
        return true
    }
    @Synchronized fun complete(c: Context, id: String) {
        val state = read(c)
        val items = state.getJSONArray("items")
        var changed = false
        for (n in 0 until items.length()) {
            val item = items.getJSONObject(n)
            if (item.getString("id") == id && !item.optBoolean("done")) {
                item.put("done", true); changed = true
            }
        }
        if (changed) {
            state.put("revision", state.getInt("revision") + 1)
            check(prefs(c).edit().putString("state", state.toString()).commit())
        }
        cancelOldNotifications(c)
    }
    fun pending(state: JSONObject, place: String? = null, filterPlace: Boolean = false): List<JSONObject> {
        val items = state.getJSONArray("items")
        return (0 until items.length()).map { items.getJSONObject(it) }
            .filter { !it.optBoolean("done") && (!filterPlace || it.optString("placeId") == place) }
    }
    @Synchronized fun enter(c: Context, id: String) {
        check(prefs(c).edit().putBoolean("outside:$id", false).commit())
    }
    // An ENTER event rearms a place. Duplicate EXIT deliveries remain silent,
    // even if the user changes items while still outside the place.
    @Synchronized fun exit(c: Context, id: String): List<JSONObject> {
        val state = read(c)
        val places = state.getJSONArray("places")
        val place = (0 until places.length()).map { places.getJSONObject(it) }
            .find { it.getString("id") == id && it.optBoolean("enabled") } ?: return emptyList()
        if (prefs(c).getBoolean("outside:$id", false)) return emptyList()
        check(prefs(c).edit().putBoolean("outside:$id", true).commit())
        return pending(state, place.getString("id"), true)
    }
    fun cancelOldNotifications(c: Context) {
        c.getSystemService(android.app.NotificationManager::class.java).cancelAll()
    }
    @Synchronized fun reconcileMetadata(c: Context) {
        val places = read(c).getJSONArray("places")
        val ids = (0 until places.length()).map { places.getJSONObject(it).getString("id") }.toSet()
        val edit = prefs(c).edit()
        for (key in prefs(c).all.keys) {
            if (key.startsWith("outside:") && key.removePrefix("outside:") !in ids) edit.remove(key)
        }
        check(edit.commit())
    }
}
