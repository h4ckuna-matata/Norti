package com.github.h4ckuna_matata.artapp

import android.app.WallpaperManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Log
import androidx.work.Constraints
import androidx.work.Data
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URI
import java.net.URL
import java.util.concurrent.TimeUnit

internal data class ArtworkChoice(
    val id: String,
    val imageUrl: String,
    val title: String,
    val artist: String,
)

class RandomWallpaperWorker(
    context: Context,
    params: WorkerParameters,
) : Worker(context, params) {
    override fun doWork(): Result {
        val preferences = preferences(applicationContext)
        val apiBaseUrl = preferences.getString(KEY_API_BASE_URL, null)
            ?: inputData.getString(KEY_API_BASE_URL)
            ?: run {
                Log.e(TAG, "The scheduled wallpaper work has no API base URL.")
                return Result.failure()
            }
        val wallpaperEnabled = preferences.getBoolean(KEY_WALLPAPER_ENABLED, false)
        val updateWallpaper = wallpaperEnabled &&
            inputData.getBoolean(KEY_UPDATE_WALLPAPER, true)

        return try {
            val candidates = fetchArtworkChoices(apiBaseUrl)
            if (candidates.isEmpty()) {
                Log.w(TAG, "The artwork feed contains no images; retrying later.")
                Result.retry()
            } else {
                val wallpaperArtwork = if (updateWallpaper) candidates.random() else null
                wallpaperArtwork?.let { setWallpaper(applicationContext, it.imageUrl, it.id) }

                val widgetIds = widgetIds(applicationContext)
                if (widgetIds.isNotEmpty()) {
                    val wallpaperImage = wallpaperArtwork?.imageUrl
                        ?: if (wallpaperEnabled) {
                            preferences.getString(KEY_LAST_WALLPAPER_URL, null)
                        } else {
                            null
                        }
                    val widgetArtwork = candidates
                        .filter { it.imageUrl != wallpaperImage }
                        .randomOrNull()
                    if (widgetArtwork == null) {
                        Log.w(TAG, "No artwork differs from the wallpaper; keeping the widget image.")
                    } else {
                        updateWidget(applicationContext, widgetIds, widgetArtwork)
                    }
                }
                Result.success()
            }
        } catch (error: Exception) {
            Log.e(TAG, "Could not update the random wallpaper.", error)
            Result.retry()
        }
    }

    private fun fetchArtworkChoices(apiBaseUrl: String): List<ArtworkChoice> {
        val connection = URL("${apiBaseUrl.trimEnd('/')}/artworks?limit=100")
            .openConnection() as HttpURLConnection
        connection.connectTimeout = NETWORK_TIMEOUT_MS
        connection.readTimeout = NETWORK_TIMEOUT_MS
        connection.requestMethod = "GET"
        return try {
            connection.inputStream.bufferedReader().use { reader ->
                val artworks = org.json.JSONArray(reader.readText())
                buildList {
                    for (index in 0 until artworks.length()) {
                        val artwork = artworks.getJSONObject(index)
                        val imagePath = artwork.optString("image_url")
                        if (imagePath.isNotBlank() && imagePath != "null") {
                            val artist = artwork.optJSONObject("artist")
                            val description = artwork.optString("description")
                            add(
                                ArtworkChoice(
                                    id = artwork.optString("id"),
                                    imageUrl = resolveImageUrl(apiBaseUrl, imagePath),
                                    title = description.lineSequence()
                                        .firstOrNull()
                                        ?.trim()
                                        ?.ifEmpty { "Untitled" } ?: "Untitled",
                                    artist = artist?.optString("display_name")
                                        ?.takeIf { it.isNotBlank() && it != "null" }
                                        ?: "Unknown artist",
                                ),
                            )
                        }
                    }
                }
            }
        } finally {
            connection.disconnect()
        }
    }

    companion object {
        const val PERIODIC_WORK = "random-wallpaper-periodic"
        const val INITIAL_WORK = "random-wallpaper-initial"
        private const val TAG = "RandomWallpaperWorker"
        private const val KEY_API_BASE_URL = "api_base_url"
        private const val PREFERENCES_NAME = "wallpaper_settings"
        private const val KEY_INTERVAL_MINUTES = "interval_minutes"
        private const val KEY_WALLPAPER_ENABLED = "wallpaper_enabled"
        private const val KEY_LAST_WALLPAPER_URL = "last_wallpaper_url"
        private const val KEY_UPDATE_WALLPAPER = "update_wallpaper"
        private const val KEY_WALLPAPER_ARTWORK_ID = "wallpaper_artwork_id"
        private const val KEY_WALLPAPER_SYSTEM_ID = "wallpaper_system_id"
        private const val KEY_WIDGET_ARTWORK_ID = "widget_artwork_id"
        private const val KEY_WIDGET_IMAGE_URL = "widget_image_url"
        private const val KEY_WIDGET_TITLE = "widget_title"
        private const val KEY_WIDGET_ARTIST = "widget_artist"
        private const val WIDGET_IMAGE_FILE = "artapp_widget_artwork.jpg"
        private const val NETWORK_TIMEOUT_MS = 30_000
        private const val WIDGET_IMAGE_MAX_SIZE = 512

        fun updateSchedule(
            context: Context,
            apiBaseUrl: String,
            intervalMinutes: Int,
            wallpaperEnabled: Boolean,
            runNow: Boolean,
        ) {
            require(intervalMinutes in 15..(30 * 24 * 60))
            val saved = preferences(context).edit()
                .putString(KEY_API_BASE_URL, apiBaseUrl)
                .putInt(KEY_INTERVAL_MINUTES, intervalMinutes)
                .putBoolean(KEY_WALLPAPER_ENABLED, wallpaperEnabled)
                .commit()
            check(saved) { "Could not save the wallpaper widget settings." }
            enqueueForSettings(
                context,
                apiBaseUrl,
                intervalMinutes,
                wallpaperEnabled,
                runNow,
                refreshWidget = false,
            )
        }

        fun scheduleFromSavedSettings(
            context: Context,
            runNow: Boolean = false,
            refreshWidget: Boolean = false,
        ) {
            val preferences = preferences(context)
            val apiBaseUrl = preferences.getString(KEY_API_BASE_URL, null)
            if (apiBaseUrl.isNullOrBlank()) {
                Log.w(TAG, "Open wallpaper settings once before adding the artwork widget.")
                return
            }
            val intervalMinutes = preferences.getInt(KEY_INTERVAL_MINUTES, 24 * 60)
            val wallpaperEnabled = preferences.getBoolean(KEY_WALLPAPER_ENABLED, false)
            try {
                enqueueForSettings(
                    context,
                    apiBaseUrl,
                    intervalMinutes,
                    wallpaperEnabled,
                    runNow,
                    refreshWidget,
                )
            } catch (error: Exception) {
                Log.e(TAG, "Could not schedule artwork widget updates.", error)
            }
        }

        private fun enqueueForSettings(
            context: Context,
            apiBaseUrl: String,
            intervalMinutes: Int,
            wallpaperEnabled: Boolean,
            runNow: Boolean,
            refreshWidget: Boolean,
        ) {
            val ids = widgetIds(context)
            val manager = WorkManager.getInstance(context)
            if (!wallpaperEnabled && ids.isEmpty()) {
                manager.cancelUniqueWork(PERIODIC_WORK)
                manager.cancelUniqueWork(INITIAL_WORK)
                return
            }

            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()
            val periodicInput = Data.Builder()
                .putString(KEY_API_BASE_URL, apiBaseUrl)
                .putBoolean(KEY_UPDATE_WALLPAPER, true)
                .build()
            manager.enqueueUniquePeriodicWork(
                PERIODIC_WORK,
                ExistingPeriodicWorkPolicy.UPDATE,
                PeriodicWorkRequestBuilder<RandomWallpaperWorker>(
                    intervalMinutes.toLong(),
                    TimeUnit.MINUTES,
                ).setInputData(periodicInput).setConstraints(constraints).build(),
            )

            val widgetImageMissing = ids.isNotEmpty() &&
                !File(context.filesDir, WIDGET_IMAGE_FILE).exists()
            if (runNow || (ids.isNotEmpty() && (refreshWidget || widgetImageMissing))) {
                val oneTimeInput = Data.Builder()
                    .putString(KEY_API_BASE_URL, apiBaseUrl)
                    .putBoolean(KEY_UPDATE_WALLPAPER, runNow)
                    .build()
                manager.enqueueUniqueWork(
                    INITIAL_WORK,
                    if (runNow) ExistingWorkPolicy.REPLACE else ExistingWorkPolicy.KEEP,
                    OneTimeWorkRequestBuilder<RandomWallpaperWorker>()
                        .setInputData(oneTimeInput)
                        .setConstraints(constraints)
                        .build(),
                )
            }
        }

        fun showCurrentWidget(context: Context, appWidgetIds: IntArray) {
            val preferences = preferences(context)
            val imageFile = File(context.filesDir, WIDGET_IMAGE_FILE)
            val bitmap = if (imageFile.exists()) {
                BitmapFactory.decodeFile(imageFile.absolutePath)
            } else {
                null
            }
            val artwork = if (bitmap == null) {
                null
            } else {
                ArtworkChoice(
                    id = preferences.getString(KEY_WIDGET_ARTWORK_ID, "").orEmpty(),
                    imageUrl = preferences.getString(KEY_WIDGET_IMAGE_URL, "").orEmpty(),
                    title = preferences.getString(KEY_WIDGET_TITLE, "Artwork").orEmpty(),
                    artist = preferences.getString(KEY_WIDGET_ARTIST, "Artapp").orEmpty(),
                )
            }
            try {
                ArtworkWidgetProvider.updateWidgets(context, appWidgetIds, artwork, bitmap)
            } finally {
                bitmap?.recycle()
            }
        }

        private fun widgetIds(context: Context): IntArray =
            AppWidgetManager.getInstance(context).getAppWidgetIds(
                ComponentName(context, ArtworkWidgetProvider::class.java),
            )

        private fun preferences(context: Context) =
            context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

        private fun updateWidget(
            context: Context,
            appWidgetIds: IntArray,
            artwork: ArtworkChoice,
        ) {
            val bitmap = downloadWidgetBitmap(artwork.imageUrl)
            try {
                val imageFile = File(context.filesDir, WIDGET_IMAGE_FILE)
                FileOutputStream(imageFile).use { output ->
                    check(bitmap.compress(Bitmap.CompressFormat.JPEG, 88, output)) {
                        "Could not save the artwork widget image."
                    }
                }
                val saved = preferences(context).edit()
                    .putString(KEY_WIDGET_ARTWORK_ID, artwork.id)
                    .putString(KEY_WIDGET_IMAGE_URL, artwork.imageUrl)
                    .putString(KEY_WIDGET_TITLE, artwork.title)
                    .putString(KEY_WIDGET_ARTIST, artwork.artist)
                    .commit()
                check(saved) { "Could not save the artwork widget details." }
                ArtworkWidgetProvider.updateWidgets(context, appWidgetIds, artwork, bitmap)
            } finally {
                bitmap.recycle()
            }
        }

        private fun downloadWidgetBitmap(imageUrl: String): Bitmap {
            val original = downloadBitmap(imageUrl)
            val largestDimension = maxOf(original.width, original.height)
            if (largestDimension <= WIDGET_IMAGE_MAX_SIZE) return original
            val scale = WIDGET_IMAGE_MAX_SIZE.toFloat() / largestDimension
            val resized = Bitmap.createScaledBitmap(
                original,
                (original.width * scale).toInt().coerceAtLeast(1),
                (original.height * scale).toInt().coerceAtLeast(1),
                true,
            )
            original.recycle()
            return resized
        }

        private fun downloadBitmap(imageUrl: String): Bitmap {
            val connection = URL(imageUrl).openConnection() as HttpURLConnection
            connection.connectTimeout = NETWORK_TIMEOUT_MS
            connection.readTimeout = NETWORK_TIMEOUT_MS
            return try {
                connection.inputStream.use { stream ->
                    BitmapFactory.decodeStream(stream)
                        ?: throw IllegalStateException("The artwork image could not be decoded.")
                }
            } finally {
                connection.disconnect()
            }
        }

        fun setWallpaper(context: Context, imageUrl: String, artworkId: String?) {
            val bitmap = downloadBitmap(imageUrl)
            try {
                val manager = WallpaperManager.getInstance(context)
                manager.setBitmap(bitmap)
                val editor = preferences(context).edit()
                    .putString(KEY_LAST_WALLPAPER_URL, imageUrl)
                    .putInt(KEY_WALLPAPER_SYSTEM_ID, manager.getWallpaperId(WallpaperManager.FLAG_SYSTEM))
                if (artworkId.isNullOrBlank()) {
                    editor.remove(KEY_WALLPAPER_ARTWORK_ID)
                } else {
                    editor.putString(KEY_WALLPAPER_ARTWORK_ID, artworkId)
                }
                editor.apply()
            } finally {
                bitmap.recycle()
            }
        }

        // The user may have picked another wallpaper since; the system id tells us.
        fun currentWallpaperArtworkId(context: Context): String? {
            val preferences = preferences(context)
            val artworkId = preferences.getString(KEY_WALLPAPER_ARTWORK_ID, null)
            if (artworkId.isNullOrBlank()) return null
            val savedId = preferences.getInt(KEY_WALLPAPER_SYSTEM_ID, -1)
            val systemId = WallpaperManager.getInstance(context)
                .getWallpaperId(WallpaperManager.FLAG_SYSTEM)
            return if (savedId == systemId) artworkId else null
        }

        private fun resolveImageUrl(apiBaseUrl: String, imagePath: String): String {
            if (imagePath.startsWith("http://") || imagePath.startsWith("https://")) {
                return imagePath
            }
            val path = when {
                imagePath.startsWith("/media/") -> imagePath
                imagePath.startsWith("media/") -> "/$imagePath"
                else -> "/media/${imagePath.trimStart('/')}"
            }
            return URI("${apiBaseUrl.trimEnd('/')}/").resolve(path).toString()
        }
    }
}
