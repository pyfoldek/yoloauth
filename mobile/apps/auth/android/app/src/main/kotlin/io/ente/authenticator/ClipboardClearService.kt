package io.ente.auth

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ClipData
import android.content.ClipboardManager
import android.content.ComponentName
import android.content.Context
import android.os.Build

/**
 * Empties the clipboard some time after a code was copied, even if the app was
 * closed meanwhile.
 *
 * Background apps may not read the clipboard, so this cannot tell whether the
 * code is still there: it wipes whatever it finds.
 */
class ClipboardClearService : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            clipboard.clearPrimaryClip()
        } else {
            clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
        }
        return false
    }

    override fun onStopJob(params: JobParameters): Boolean = false

    companion object {
        private const val JOB_ID = 0x59A1
        private const val SLACK_MS = 5_000L

        /** Each copy restarts the countdown; 0 cancels it. */
        fun schedule(context: Context, seconds: Int) {
            val jobs = context.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
            jobs.cancel(JOB_ID)
            if (seconds <= 0) return
            val delay = seconds * 1000L
            jobs.schedule(
                JobInfo.Builder(JOB_ID, ComponentName(context, ClipboardClearService::class.java))
                    .setMinimumLatency(delay)
                    .setOverrideDeadline(delay + SLACK_MS)
                    .build(),
            )
        }
    }
}
