package com.github.h4ckuna_matata.artapp

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.widget.RemoteViews

class ArtworkWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        RandomWallpaperWorker.showCurrentWidget(context, appWidgetIds)
        RandomWallpaperWorker.scheduleFromSavedSettings(context, refreshWidget = true)
    }

    override fun onDisabled(context: Context) {
        RandomWallpaperWorker.scheduleFromSavedSettings(context)
    }

    companion object {
        const val EXTRA_ARTWORK_ID = "artwork_id"

        internal fun updateWidgets(
            context: Context,
            appWidgetIds: IntArray,
            artwork: ArtworkChoice?,
            bitmap: Bitmap?,
        ) {
            if (appWidgetIds.isEmpty()) return
            val manager = AppWidgetManager.getInstance(context)
            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, R.layout.artwork_widget)
                if (artwork != null && bitmap != null) {
                    views.setImageViewBitmap(R.id.widget_image, bitmap)
                    views.setTextViewText(R.id.widget_title, artwork.title)
                    views.setTextViewText(R.id.widget_artist, artwork.artist)
                } else {
                    views.setTextViewText(R.id.widget_title, "Open artapp")
                    views.setTextViewText(R.id.widget_artist, "Set up artwork updates in Settings")
                }

                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    if (artwork != null && artwork.id.isNotBlank()) {
                        putExtra(EXTRA_ARTWORK_ID, artwork.id)
                    }
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    appWidgetId,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                manager.updateAppWidget(appWidgetId, views)
            }
        }
    }
}
