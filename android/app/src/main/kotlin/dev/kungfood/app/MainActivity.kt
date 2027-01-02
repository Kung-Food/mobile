package dev.kungfood.app

import android.content.Intent
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Shows the app, and opens its sign-in page and holds the screen on when Dart asks. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null

    // An answer that came to an app which had been stopped, kept until asked for.
    private var unclaimed: String? = null

    // Set when the app was stopped with the page open: the question waits for its answer.
    private var isExpecting = false
    private var asker: MethodChannel.Result? = null

    /** Notes whether a page was open when Android stopped the app. */
    override fun onCreate(savedInstanceState: Bundle?) {
        isExpecting = savedInstanceState?.getBoolean(EXPECTING) ?: false
        super.onCreate(savedInstanceState)
    }

    /** Remembers that a page is open, should Android stop the app. */
    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putBoolean(EXPECTING, pending != null || isExpecting)
    }

    /** Answers Dart's channels for the sign-in page and the screen. */
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.kungfood.app/sign_in")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "open" -> openSignInPage(call.arguments as String, result)
                    "takeRedirect" -> if (isExpecting) asker = result else giveUnclaimed(result)
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.kungfood.app/screen")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "keepOn" -> {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    "letSleep" -> {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Takes the redirect, or nothing when the page was closed. */
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != SIGN_IN) return super.onActivityResult(requestCode, resultCode, data)
        val redirect = data?.dataString
        val waiting = pending
        pending = null
        isExpecting = false
        when {
            waiting == null -> {
                unclaimed = redirect
                asker?.let { giveUnclaimed(it) }
                asker = null
            }
            resultCode == RESULT_FIRST_USER -> waiting.error("failed", null, null)
            else -> waiting.success(redirect)
        }
    }

    /** Answers with the redirect nobody has taken yet, once. */
    private fun giveUnclaimed(result: MethodChannel.Result) {
        result.success(unclaimed)
        unclaimed = null
    }

    /** Opens the page, unless one is open. */
    private fun openSignInPage(address: String, result: MethodChannel.Result) {
        if (pending != null) return result.error("busy", null, null)
        pending = result
        startActivityForResult(
            Intent(this, SignInActivity::class.java).putExtra(SignInActivity.PAGE, address),
            SIGN_IN,
        )
    }

    private companion object {
        const val SIGN_IN = 1
        const val EXPECTING = "expecting"
    }
}
