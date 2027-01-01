package dev.kungfood.app

import android.app.Activity
import android.app.ActivityManager
import android.content.Intent
import android.os.Bundle

/** Takes the redirect from the browser to the SignInActivity in the app's own task. */
class RedirectActivity : Activity() {
    /** Hands the redirect over, closing the browser tab above, and is gone. */
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        SignInActivity.redirect = intent.data
        val back = Intent(this, SignInActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        getSystemService(ActivityManager::class.java).appTasks
            .firstOrNull { it.taskInfo.baseActivity?.className == MainActivity::class.java.name }
            ?.startActivity(this, back, null)
        finish()
    }
}
