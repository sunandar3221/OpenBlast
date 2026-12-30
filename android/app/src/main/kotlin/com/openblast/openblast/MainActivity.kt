package com.openblast.openblast

import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin
import kotlin.math.tanh
import kotlin.random.Random

class MainActivity : FlutterActivity() {
    private val channelName = "com.openblast/platform"
    private val prefsName = "openblast_prefs"
    private val sfxExecutor = Executors.newSingleThreadExecutor()

    @Volatile
    private var bgmRunning = false
    private var bgmThread: Thread? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences(prefsName, Context.MODE_PRIVATE)
        val vault = DiamondVault(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "loadVault" -> {
                        result.success(vault.toMap(vault.load()))
                    }

                    "earnDiamonds" -> {
                        val amount = (call.argument<Int>("amount") ?: 0).coerceIn(0, 100)
                        val current = vault.load()
                        val updated = vault.save(current.copy(diamonds = current.diamonds + amount))
                        result.success(vault.toMap(updated))
                    }

                    "claimAdventureReward" -> {
                        val levelNumber = call.argument<Int>("levelNumber") ?: 0
                        val amount = (call.argument<Int>("amount") ?: 10).coerceIn(0, 100)
                        val current = vault.load()
                        val maxReachable = if (current.adventurePackUnlocked) 200 else 96
                        val nextUnlocked = if (levelNumber in 1..200) {
                            maxOf(current.highestUnlockedLevel, (levelNumber + 1).coerceAtMost(maxReachable))
                        } else {
                            current.highestUnlockedLevel
                        }
                        if (levelNumber in 1..200 && !current.rewardedLevels.contains(levelNumber)) {
                            val updated = vault.save(
                                current.copy(
                                    diamonds = current.diamonds + amount,
                                    rewardedLevels = current.rewardedLevels + levelNumber,
                                    highestUnlockedLevel = nextUnlocked,
                                )
                            )
                            result.success(mapOf("awarded" to true) + vault.toMap(updated))
                        } else {
                            result.success(mapOf("awarded" to false) + vault.toMap(current))
                        }
                    }

                    "spendDiamonds" -> {
                        val amount = (call.argument<Int>("amount") ?: 0).coerceAtLeast(0)
                        val unlockType = call.argument<String>("unlockType") ?: ""
                        val current = vault.load()
                        if (current.diamonds < amount) {
                            result.success(mapOf("ok" to false) + vault.toMap(current))
                        } else {
                            val advPack = current.adventurePackUnlocked || unlockType == "adventurePack"
                            val nextUnlocked = if (advPack) maxOf(current.highestUnlockedLevel, 97) else current.highestUnlockedLevel
                            val next = current.copy(
                                diamonds = current.diamonds - amount,
                                blitzUnlocked = current.blitzUnlocked || unlockType == "blitz",
                                adventurePackUnlocked = advPack,
                                highestUnlockedLevel = nextUnlocked,
                            )
                            val saved = vault.save(next)
                            result.success(mapOf("ok" to true) + vault.toMap(saved))
                        }
                    }

                    "loadProgress" -> {
                        result.success(
                            mapOf(
                                "bestScore" to prefs.getInt("bestScore", 0),
                                "unlockedLevel" to prefs.getInt("unlockedLevel", 1),
                                "completedLevels" to (prefs.getString("completedLevels", "") ?: ""),
                                "dailyStreak" to prefs.getInt("dailyStreak", 0),
                                "lastPlayDate" to (prefs.getString("lastPlayDate", "") ?: ""),
                                "totalLinesCleared" to prefs.getInt("totalLinesCleared", 0),
                                "maxCombo" to prefs.getInt("maxCombo", 0),
                                "gamesPlayed" to prefs.getInt("gamesPlayed", 0),
                            )
                        )
                    }

                    "saveProgress" -> {
                        val editor = prefs.edit()
                        editor.putInt("bestScore", call.argument<Int>("bestScore") ?: 0)
                        editor.putInt("unlockedLevel", call.argument<Int>("unlockedLevel") ?: 1)
                        editor.putString("completedLevels", call.argument<String>("completedLevels") ?: "")
                        editor.putInt("dailyStreak", call.argument<Int>("dailyStreak") ?: 0)
                        editor.putString("lastPlayDate", call.argument<String>("lastPlayDate") ?: "")
                        editor.putInt("totalLinesCleared", call.argument<Int>("totalLinesCleared") ?: 0)
                        editor.putInt("maxCombo", call.argument<Int>("maxCombo") ?: 0)
                        editor.putInt("gamesPlayed", call.argument<Int>("gamesPlayed") ?: 0)
                        editor.apply()
                        result.success(null)
                    }

                    "loadSettings" -> {
                        result.success(
                            mapOf(
                                "soundEnabled" to prefs.getBoolean("soundEnabled", true),
                                "bgmEnabled" to prefs.getBoolean("bgmEnabled", true),
                                "hapticsEnabled" to prefs.getBoolean("hapticsEnabled", true),
                                "languageCode" to (prefs.getString("languageCode", "auto") ?: "auto"),
                            )
                        )
                    }

                    "saveSettings" -> {
                        prefs.edit()
                            .putBoolean("soundEnabled", call.argument<Boolean>("soundEnabled") ?: true)
                            .putBoolean("bgmEnabled", call.argument<Boolean>("bgmEnabled") ?: true)
                            .putBoolean("hapticsEnabled", call.argument<Boolean>("hapticsEnabled") ?: true)
                            .putString("languageCode", call.argument<String>("languageCode") ?: "auto")
                            .apply()
                        result.success(null)
                    }

                    "resetAllData" -> {
                        prefs.edit().clear().commit()
                        result.success(null)
                    }

                    "saveGameSession" -> {
                        val key = call.argument<String>("key") ?: ""
                        val json = call.argument<String>("json") ?: ""
                        if (key.isNotEmpty()) {
                            prefs.edit().putString("session_$key", json).commit()
                        }
                        result.success(null)
                    }

                    "loadGameSession" -> {
                        val key = call.argument<String>("key") ?: ""
                        val json = if (key.isNotEmpty()) prefs.getString("session_$key", null) else null
                        result.success(json)
                    }

                    "clearGameSession" -> {
                        val key = call.argument<String>("key") ?: ""
                        if (key.isNotEmpty()) {
                            prefs.edit().remove("session_$key").commit()
                        }
                        result.success(null)
                    }

                    "openUrl" -> {
                        val url = call.argument<String>("url") ?: ""
                        val opened = try {
                            if (url.startsWith("https://") || url.startsWith("http://")) {
                                val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                                true
                            } else {
                                false
                            }
                        } catch (_: Throwable) {
                            false
                        }
                        result.success(opened)
                    }

                    "playSfx" -> {
                        val type = call.argument<String>("type") ?: "click"
                        sfxExecutor.execute { playToneEffect(type) }
                        result.success(null)
                    }

                    "setBgm" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        updateBgmState(enabled)
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    override fun onPause() {
        super.onPause()
        stopBgm()
    }

    override fun onResume() {
        super.onResume()
        val prefs = getSharedPreferences(prefsName, Context.MODE_PRIVATE)
        if (prefs.getBoolean("bgmEnabled", true)) {
            startBgm()
        }
    }

    override fun onDestroy() {
        stopBgm()
        sfxExecutor.shutdown()
        super.onDestroy()
    }

    private fun updateBgmState(enabled: Boolean) {
        if (enabled) startBgm() else stopBgm()
    }

    private fun startBgm() {
        if (bgmRunning) return
        bgmRunning = true
        bgmThread = Thread {
            val sampleRate = 22050
            // Soft pentatonic chime sequence
            val notes = doubleArrayOf(261.63, 329.63, 392.00, 523.25, 392.00, 329.63, 293.66, 392.00)
            var noteIndex = 0
            while (bgmRunning) {
                try {
                    val freq = notes[noteIndex % notes.size]
                    noteIndex++
                    val durationMs = 520
                    val samples = synthesizeTone(sampleRate, freq, durationMs, 0.045, decay = 3.5)
                    writePcm(sampleRate, samples)
                    Thread.sleep(240)
                } catch (_: Throwable) {
                    break
                }
            }
        }.apply {
            isDaemon = true
            start()
        }
    }

    private fun stopBgm() {
        bgmRunning = false
        bgmThread?.interrupt()
        bgmThread = null
    }

    private fun playToneEffect(type: String) {
        val sampleRate = 22050
        try {
            when (type) {
                "pickup" -> writePcm(sampleRate, synthesizeTone(sampleRate, 460.0, 65, 0.22, decay = 6.0))
                "place" -> writePcm(sampleRate, synthesizeTone(sampleRate, 320.0, 90, 0.28, decay = 5.5))
                "click" -> writePcm(sampleRate, synthesizeTone(sampleRate, 620.0, 45, 0.16, decay = 8.0))
                "clear" -> {
                    writePcm(sampleRate, synthesizeTone(sampleRate, 523.25, 95, 0.25, decay = 4.0))
                    writePcm(sampleRate, synthesizeTone(sampleRate, 659.25, 110, 0.26, decay = 3.5))
                }
                "combo" -> {
                    writePcm(sampleRate, synthesizeTone(sampleRate, 523.25, 80, 0.26, decay = 3.5))
                    writePcm(sampleRate, synthesizeTone(sampleRate, 659.25, 80, 0.26, decay = 3.5))
                    writePcm(sampleRate, synthesizeTone(sampleRate, 783.99, 150, 0.30, decay = 2.8))
                }
                "win" -> {
                    writePcm(sampleRate, synthesizeTone(sampleRate, 523.25, 100, 0.28, decay = 3.2))
                    writePcm(sampleRate, synthesizeTone(sampleRate, 659.25, 100, 0.28, decay = 3.2))
                    writePcm(sampleRate, synthesizeTone(sampleRate, 783.99, 110, 0.30, decay = 2.8))
                    writePcm(sampleRate, synthesizeTone(sampleRate, 1046.5, 220, 0.32, decay = 2.4))
                }
                "gameover" -> {
                    writePcm(sampleRate, synthesizeTone(sampleRate, 349.23, 140, 0.25, decay = 3.0))
                    writePcm(sampleRate, synthesizeTone(sampleRate, 261.63, 240, 0.25, decay = 2.5))
                }
                "nuke" -> {
                    writePcm(sampleRate, synthesizeNuclearBoom(sampleRate))
                }
            }
        } catch (_: Throwable) {
            // Audio device unavailable; ignore safely.
        }
    }

    /**
     * Synthesizes a loud, punchy nuclear explosion (~1.45s):
     * - Sharp detonation transient crack
     * - Deep sub-bass pitch-dropping boom (135 Hz -> 28 Hz)
     * - Low-pass filtered roaring shockwave noise + rolling rumble tail
     * Soft-clipped with tanh() for maximum loudness without harsh digital distortion.
     */
    private fun synthesizeNuclearBoom(sampleRate: Int): ShortArray {
        val durationMs = 1450
        val count = (sampleRate * durationMs) / 1000
        val out = ShortArray(count)
        val rng = Random(1337)
        var phase = 0.0
        var lowPass = 0.0

        for (i in 0 until count) {
            val progress = i.toDouble() / count
            val t = i.toDouble() / sampleRate

            // Instant sharp detonation crack in first 40ms
            val crackEnv = exp(-48.0 * progress)
            val crack = (rng.nextDouble() * 2.0 - 1.0) * crackEnv * 1.15

            // Massive sweeping sub-bass boom (135 Hz -> 28 Hz)
            val freq = 28.0 + 107.0 * exp(-5.2 * progress)
            phase += 2.0 * PI * freq / sampleRate
            val subEnv = exp(-2.8 * progress) * (1.0 - exp(-90.0 * t))
            val sub = sin(phase) * subEnv * 1.25

            // Roaring low-pass noise shockwave & thunder rumble
            val white = rng.nextDouble() * 2.0 - 1.0
            val cutoff = 0.28 * exp(-2.4 * progress) + 0.045
            lowPass += cutoff * (white - lowPass)
            val roarEnv = exp(-2.15 * progress) * (1.0 - exp(-40.0 * t))
            val roar = lowPass * roarEnv * 2.35

            // Combine and soft-saturate for loud, clean impact
            val mixed = tanh((crack + sub + roar) * 1.35) * 0.96
            out[i] = (mixed * Short.MAX_VALUE)
                .toInt()
                .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                .toShort()
        }
        return out
    }

    private fun synthesizeTone(
        sampleRate: Int,
        freq: Double,
        durationMs: Int,
        volume: Double,
        decay: Double,
    ): ShortArray {
        val count = (sampleRate * durationMs) / 1000
        val out = ShortArray(count)
        for (i in 0 until count) {
            val t = i.toDouble() / sampleRate
            val env = exp(-decay * (i.toDouble() / count))
            val sample = sin(2.0 * PI * freq * t) * env * volume
            out[i] = (sample * Short.MAX_VALUE).toInt().coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt()).toShort()
        }
        return out
    }

    private fun writePcm(sampleRate: Int, pcm: ShortArray) {
        val minBuf = AudioTrack.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_OUT_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        ).coerceAtLeast(pcm.size * 2)

        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(sampleRate)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(minBuf)
            .build()

        track.write(pcm, 0, pcm.size)
        track.play()
        val sleepMs = ((pcm.size.toLong() * 1000L) / sampleRate) + 12L
        Thread.sleep(sleepMs)
        track.stop()
        track.release()
    }
}
