package com.packping.pack_ping

import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.*
import org.junit.Assert.*
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class PackStoreTest {

    private val context = InstrumentationRegistry.getInstrumentation().targetContext
    private val fixture = """{"schema":1,"revision":1,"places":[{"id":"home","name":"집","enabled":true},{"id":"cafe","name":"카페","enabled":true}],"items":[{"id":"laptop","name":"노트북","placeId":"home","done":false},{"id":"badge","name":"사원증","placeId":"home","done":false},{"id":"charger","name":"충전기","placeId":"cafe","done":false}]}"""
    @Before fun seed() {
        InstrumentationRegistry.getInstrumentation().uiAutomation.grantRuntimePermission(context.packageName, android.Manifest.permission.POST_NOTIFICATIONS)
        context.getSharedPreferences("pack_ping", 0).edit().clear().commit()
        assertTrue(PackStore.save(context, 0, fixture))
    }
    @After fun clean() { context.getSystemService(android.app.NotificationManager::class.java).cancelAll(); context.getSharedPreferences("pack_ping", 0).edit().clear().commit() }
    @Test fun widgetCompletionLeavesOnlyBadgeForHomeExit() {
        CompleteReceiver().onReceive(context, android.content.Intent().putExtra("itemId", "laptop"))
        val remaining = PackStore.exit(context, "home")
        assertEquals(listOf("사원증"), remaining.map { it.getString("name") })
    }
    @Test fun completedHomeNeverIncludesCafe() {
        PackStore.complete(context, "laptop"); PackStore.complete(context, "badge")
        assertTrue(PackStore.exit(context, "home").isEmpty())
        assertEquals(1, PackStore.exit(context, "cafe").size)
    }
    @Test fun duplicateExitIsSilentUntilEnter() {
        assertEquals(2, PackStore.exit(context, "home").size)
        assertTrue(PackStore.exit(context, "home").isEmpty())
        PackStore.enter(context, "home")
        assertEquals(2, PackStore.exit(context, "home").size)
    }
    @Test fun staleAppSaveCannotOverwriteWidgetCompletion() {
        PackStore.complete(context, "laptop")
        assertFalse(PackStore.save(context, 1, fixture.replace("\"revision\":1", "\"revision\":2")))
        assertTrue(PackStore.read(context).getJSONArray("items").getJSONObject(0).getBoolean("done"))
    }
    @Test fun checklistDoesNotRequireLocationPermission() {
        assertNotEquals(android.content.pm.PackageManager.PERMISSION_GRANTED,
            context.checkSelfPermission(android.Manifest.permission.ACCESS_FINE_LOCATION))
        assertEquals(3, PackStore.pending(PackStore.read(context)).size)
        PackStore.complete(context, "badge")
        assertEquals(2, PackStore.pending(PackStore.read(context)).size)
    }
    @Test fun widgetCollectionIncludesEveryPendingItemAndRefreshesById() {
        val state = PackStore.read(context)
        for (n in 0 until 10) state.getJSONArray("items").put(org.json.JSONObject()
            .put("id", (1000 + n).toString()).put("name", "Item $n").put("done", false))
        state.put("revision", 2)
        assertTrue(PackStore.save(context, 1, state.toString()))
        val factory = PackingListFactory(context)
        factory.onCreate()
        assertEquals(13, factory.getCount())
        assertEquals(1009L, factory.getItemId(12))
        assertNotNull(factory.getViewAt(12))
        CompleteReceiver().onReceive(context, android.content.Intent().putExtra("itemId", "1009"))
        factory.onDataSetChanged()
        assertEquals(12, factory.getCount())
        assertEquals(1008L, factory.getItemId(11))
    }

    @Test fun testNotificationNamesPlaceAndActionsWithoutConsumingExit() {
        val state = PackStore.read(context)
        state.getJSONArray("items").getJSONObject(0).put("kind", "action").put("registrations", 3).put("name", "창문 닫기")
        state.put("revision", 2)
        assertTrue(PackStore.save(context, 1, state.toString()))
        PackGeofences.notify(context, "home", PackStore.pending(state, "home", true), true)
        val manager = context.getSystemService(android.app.NotificationManager::class.java)
        val notification = manager.activeNotifications.single { it.tag == "test:home" }.notification
        assertEquals("[테스트] 집에서 확인할 2개", notification.extras.getString(android.app.Notification.EXTRA_TITLE))
        assertTrue(notification.extras.getString(android.app.Notification.EXTRA_TEXT)!!.contains("할 일 1개: 창문 닫기"))
        assertFalse(notification.extras.getString(android.app.Notification.EXTRA_TEXT)!!.contains("충전기"))
        assertEquals(2, PackStore.exit(context, "home").size)
        assertTrue(PackStore.exit(context, "home").isEmpty())
        CompleteReceiver().onReceive(context, android.content.Intent().putExtra("itemId", "laptop"))
        val action = PackStore.read(context).getJSONArray("items").getJSONObject(0)
        assertEquals("action", action.getString("kind"))
        assertEquals(3, action.getInt("registrations"))
    }
    @Test fun notificationGroupsMultipleItemsWithoutRepeatingLabels() {
        val state = PackStore.read(context)
        val items = PackStore.pending(state, "home", true) + org.json.JSONObject()
            .put("id", "window").put("name", "창문 닫기").put("kind", "action")
        PackGeofences.notify(context, "home", items, true)
        val manager = context.getSystemService(android.app.NotificationManager::class.java)
        val notification = manager.activeNotifications.single { it.tag == "test:home" }.notification
        val expected = "챙길 물건 2개: 노트북, 사원증\n할 일 1개: 창문 닫기"
        assertEquals(expected, notification.extras.getString(android.app.Notification.EXTRA_TEXT))
        assertEquals(expected, notification.extras.getCharSequence(android.app.Notification.EXTRA_BIG_TEXT).toString())
        assertEquals("[테스트] 집에서 확인할 3개", notification.extras.getString(android.app.Notification.EXTRA_TITLE))
    }

}
