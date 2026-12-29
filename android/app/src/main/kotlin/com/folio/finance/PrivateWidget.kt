package com.folio.finance

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

// Launchers may persist RemoteViews. Only static labels and the gated launch
// intent are ever passed across that boundary.
class PrivateWidget : AppWidgetProvider() {
    override fun onUpdate(c: Context, manager: AppWidgetManager, ids: IntArray) {
        val open = PendingIntent.getActivity(c, 0, Intent(c, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        for (id in ids) {
            val view = RemoteViews(c.packageName, R.layout.private_widget)
            view.setOnClickPendingIntent(R.id.open_vault, open)
            manager.updateAppWidget(id,view)
        }
    }
}
