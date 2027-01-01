package dev.kungfood.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.browser.customtabs.CustomTabsIntent

/** Keeps the browser tab above it, and answers with the redirect, or nothing when it was closed. */
class SignInActivity : Activity() {
    private var opened = false

    /** Closes at once when a redirect nobody waited for started it. */
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        opened = savedInstanceState?.getBoolean(OPENED) ?: false
        if (!opened && intent.hasExtra(PAGE)) redirect = null
        if (!opened && !intent.hasExtra(PAGE)) finish()
    }

    /** Opens the page the first time; coming back again answers and closes. */
    override fun onResume() {
        super.onResume()
        if (isFinishing) return
        if (opened) return answerCaller()
        opened = true
        try {
            CustomTabsIntent.Builder().build().launchUrl(this, Uri.parse(intent.getStringExtra(PAGE)))
        } catch (e: ActivityNotFoundException) {
            setResult(RESULT_FIRST_USER)
            finish()
        }
    }

    /** Answers when RedirectActivity comes back to a page still open. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        answerCaller()
    }

    /** Remembers that the page was opened, should Android stop the app. */
    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putBoolean(OPENED, opened)
    }

    /** Closes with the redirect, or with nothing when the page was closed. */
    private fun answerCaller() {
        redirect?.let { setResult(RESULT_OK, Intent().setData(it)) }
        redirect = null
        finish()
    }

    companion object {
        // Not taken from the new intent: an app Android had stopped is resumed before that comes.
        var redirect: Uri? = null

        const val PAGE = "page"
        private const val OPENED = "opened"
    }
}
