package com.github.h4ckuna_matata.artapp

import android.app.WallpaperManager
import android.content.Context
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
import java.net.HttpURLConnection
import java.net.URI
import java.net.URL
import java.util.concurrent.TimeUnit
import kotlin.random.Random

class RandomWallpaperWorker(
    context: Context,
    params: WorkerParameters,
) : Worker(context, params) {
    override fun doWork(): Result {
        val apiBaseUrl = inputData.getString(KEY_API_BASE_URL) ?: run {
            Log.e(TAG, "The scheduled wallpaper work has no API base URL.")
            return Result.failure()
        }

        return try {
            val candidates = fetchArtworkImageUrls(apiBaseUrl)
            if (candidates.isEmpty()) {
                Log.w(TAG, "The artwork feed contains no images; retrying later.")
                Result.retry()
            } else {
                setWallpaper(applicationContext, candidates[Random.nextInt(candidates.size)])
                Result.success()
            }
        } catch (error: Exception) {
            Log.e(TAG, "Could not update the random wallpaper.", error)
            Result.retry()
        }
    }

    private fun fetchArtworkImageUrls(apiBaseUrl: String): List<String> {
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
                        val imagePath = artworks.getJSONObject(index).optString("image_url")
                        if (imagePath.isNotBlank() && imagePath != "null") {
                            add(resolveImageUrl(apiBaseUrl, imagePath))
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
        private const val NETWORK_TIMEOUT_MS = 30_000

        fun schedule(
            context: Context,
            apiBaseUrl: String,
            intervalMinutes: Int,
            setNow: Boolean,
        ) {
            val input = Data.Builder()
                .putString(KEY_API_BASE_URL, apiBaseUrl)
                .build()
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()
            val manager = WorkManager.getInstance(context)
            manager.enqueueUniquePeriodicWork(
                PERIODIC_WORK,
                ExistingPeriodicWorkPolicy.UPDATE,
                PeriodicWorkRequestBuilder<RandomWallpaperWorker>(
                    intervalMinutes.toLong(),
                    TimeUnit.MINUTES,
                ).setInputData(input).setConstraints(constraints).build(),
            )
            if (setNow) {
                manager.enqueueUniqueWork(
                    INITIAL_WORK,
                    ExistingWorkPolicy.REPLACE,
                    OneTimeWorkRequestBuilder<RandomWallpaperWorker>()
                        .setInputData(input)
                        .setConstraints(constraints)
                        .build(),
                )
            }
        }

        fun setWallpaper(context: Context, imageUrl: String) {
            val connection = URL(imageUrl).openConnection() as HttpURLConnection
            connection.connectTimeout = NETWORK_TIMEOUT_MS
            connection.readTimeout = NETWORK_TIMEOUT_MS
            try {
                val bitmap = connection.inputStream.use { stream ->
                    BitmapFactory.decodeStream(stream)
                }
                    ?: throw IllegalStateException("The artwork image could not be decoded.")
                try {
                    WallpaperManager.getInstance(context).setBitmap(bitmap)
                } finally {
                    bitmap.recycle()
                }
            } finally {
                connection.disconnect()
            }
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
