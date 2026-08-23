package com.ibrahimzengin.zikirmatik

import android.app.Activity
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.View
import android.view.WindowManager
import android.text.TextUtils
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView

class LockCounterActivity : Activity() {
    private lateinit var nameView: TextView
    private lateinit var arabicView: TextView
    private lateinit var countView: TextView
    private lateinit var targetView: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        configureLockScreenVisibility()
        setContentView(createContent())
        renderState()
    }

    override fun onResume() {
        super.onResume()
        if (!CounterNotification.isActive(this)) {
            finish()
            return
        }
        renderState()
    }

    private fun configureLockScreenVisibility() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(false)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
        }
        window.statusBarColor = backgroundColor
        window.navigationBarColor = backgroundColor
    }

    private fun createContent(): View {
        val root = FrameLayout(this).apply {
            setBackgroundColor(backgroundColor)
            isClickable = true
            isFocusable = true
            contentDescription = "Kilit ekranı zikir sayacı. Bir artırmak için dokun."
            setOnClickListener { view -> increment(view) }
        }

        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            isClickable = false
        }
        nameView = textView(26f, Color.rgb(225, 241, 235)).apply {
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
        }
        arabicView = textView(30f, Color.rgb(225, 241, 235)).apply {
            textDirection = View.TEXT_DIRECTION_RTL
            maxLines = 3
            setPadding(0, dp(18), 0, 0)
        }
        countView = textView(counterTextSize(), Color.WHITE).apply {
            maxLines = 1
            setPadding(0, dp(28), 0, dp(12))
        }
        targetView = textView(20f, Color.rgb(158, 206, 190))
        val hintView = textView(17f, Color.rgb(180, 199, 192)).apply {
            text = "Ekranın herhangi bir yerine dokun"
            setPadding(0, dp(50), 0, 0)
        }
        content.addView(nameView, linearParams())
        content.addView(arabicView, linearParams())
        content.addView(countView, linearParams())
        content.addView(targetView, linearParams())
        content.addView(hintView, linearParams())
        root.addView(
            content,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.CENTER,
            ).apply { setMargins(dp(28), 0, dp(28), 0) },
        )

        val close = textView(16f, Color.rgb(225, 241, 235)).apply {
            text = "Sayacı kapat"
            setPadding(dp(18), dp(14), dp(18), dp(14))
            contentDescription = "Kilit ekranı sayacını kapat"
            setOnClickListener {
                CounterNotification.deactivate(this@LockCounterActivity)
                finish()
            }
        }
        root.addView(
            close,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.TOP or Gravity.END,
            ).apply { setMargins(0, dp(18), dp(12), 0) },
        )
        return root
    }

    private fun increment(view: View) {
        view.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
        CounterNotification.increment(this)
        renderState()
        countView.announceForAccessibility("${countView.text} zikir")
    }

    private fun renderState() {
        val state = CounterNotification.readState(this) ?: return
        nameView.text = state.name
        arabicView.text = state.arabicText
        arabicView.visibility = if (state.arabicText.isBlank()) View.GONE else View.VISIBLE
        countView.text = state.count.toString()
        targetView.text = "Hedef ${state.target}"
        countView.contentDescription = "Bugünkü sayı ${state.count}"
    }

    private fun textView(size: Float, color: Int) = TextView(this).apply {
        textSize = size
        setTextColor(color)
        gravity = Gravity.CENTER
        importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_YES
    }

    private fun linearParams() = LinearLayout.LayoutParams(
        LinearLayout.LayoutParams.MATCH_PARENT,
        LinearLayout.LayoutParams.WRAP_CONTENT,
    )

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()

    private fun counterTextSize(): Float {
        val widthDp = resources.configuration.screenWidthDp
        return if (widthDp < 360) 76f else 96f
    }

    private companion object {
        val backgroundColor: Int = Color.rgb(9, 22, 18)
    }
}
