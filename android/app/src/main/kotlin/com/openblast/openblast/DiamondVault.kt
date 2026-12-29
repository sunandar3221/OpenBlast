package com.openblast.openblast

import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import android.util.Base64
import org.json.JSONObject
import java.io.File
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.Mac
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

/**
 * Tamper-resistant encrypted & HMAC-SHA256 signed vault for OpenBlast Diamonds
 * and diamond-unlocked content (Mode Ledakan, Adventure Levels 97-200).
 *
 * Security & persistence layers:
 * 1. AES-256-GCM authenticated encryption (key derived from app salt + device ANDROID_ID).
 * 2. HMAC-SHA256 envelope signature verified BEFORE decryption; tampered blobs are rejected.
 * 3. Stored across redundant replicas:
 *    - Private SharedPreferences ("openblast_vault") backed up by Android Auto Backup
 *    - Private internal file (filesDir/.ob_vault)
 *    - Best-effort Documents/OpenBlast/.ob_vault.dat via MediaStore (Android 10+)
 */
class DiamondVault(private val context: Context) {
    data class VaultState(
        val diamonds: Int = 0,
        val blitzUnlocked: Boolean = false,
        val adventurePackUnlocked: Boolean = false,
        val rewardedLevels: Set<Int> = emptySet(),
        val highestUnlockedLevel: Int = 1,
        val updatedAt: Long = 0L,
        val tamperedDetected: Boolean = false,
    )

    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    private val internalFile = File(context.filesDir, INTERNAL_FILE_NAME)

    private fun deriveKeyBytes(purpose: String): ByteArray {
        val androidId = try {
            Settings.Secure.getString(context.contentResolver, Settings.Secure.ANDROID_ID) ?: "openblast-fallback"
        } catch (_: Throwable) {
            "openblast-fallback"
        }
        val material = "$APP_PEPPER|$purpose|$androidId|${context.packageName}"
        return MessageDigest.getInstance("SHA-256").digest(material.toByteArray(Charsets.UTF_8))
    }

    private fun encryptAndSign(state: VaultState): String {
        val nonce = ByteArray(12).also { SecureRandom().nextBytes(it) }
        val rewardedCsv = state.rewardedLevels.sorted().joinToString(",")
        val payload = JSONObject().apply {
            put("v", 3)
            put("diamonds", state.diamonds.coerceAtLeast(0))
            put("blitz", state.blitzUnlocked)
            put("advPack", state.adventurePackUnlocked)
            put("rewarded", rewardedCsv)
            put("unlockedLvl", state.highestUnlockedLevel.coerceIn(1, 200))
            put("ts", state.updatedAt)
        }.toString().toByteArray(Charsets.UTF_8)

        val encKey = SecretKeySpec(deriveKeyBytes("enc"), "AES")
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, encKey, GCMParameterSpec(128, nonce))
        val ciphertext = cipher.doFinal(payload)

        val bodyB64 = Base64.encodeToString(nonce + ciphertext, Base64.NO_WRAP)
        val sigB64 = computeHmac(bodyB64)
        return "OBV1.$bodyB64.$sigB64"
    }

    private fun computeHmac(data: String): String {
        val mac = Mac.getInstance("HmacSHA256")
        mac.init(SecretKeySpec(deriveKeyBytes("hmac"), "HmacSHA256"))
        val digest = mac.doFinal(data.toByteArray(Charsets.UTF_8))
        return Base64.encodeToString(digest, Base64.NO_WRAP)
    }

    private fun constantTimeEquals(a: String, b: String): Boolean {
        if (a.length != b.length) return false
        var diff = 0
        for (i in a.indices) {
            diff = diff or (a[i].code xor b[i].code)
        }
        return diff == 0
    }

    private fun verifyAndDecrypt(envelope: String?): VaultState? {
        if (envelope.isNullOrBlank()) return null
        return try {
            val parts = envelope.split(".")
            if (parts.size != 3 || parts[0] != "OBV1") return null
            val bodyB64 = parts[1]
            val sigB64 = parts[2]
            val expectedSig = computeHmac(bodyB64)
            if (!constantTimeEquals(sigB64, expectedSig)) {
                return null // signature mismatch / tampered
            }

            val combined = Base64.decode(bodyB64, Base64.NO_WRAP)
            if (combined.size <= 12) return null
            val nonce = combined.copyOfRange(0, 12)
            val ciphertext = combined.copyOfRange(12, combined.size)

            val encKey = SecretKeySpec(deriveKeyBytes("enc"), "AES")
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, encKey, GCMParameterSpec(128, nonce))
            val plain = cipher.doFinal(ciphertext)
            val json = JSONObject(String(plain, Charsets.UTF_8))

            val rewardedSet = json.optString("rewarded", "")
                .split(",")
                .mapNotNull { it.trim().toIntOrNull() }
                .filter { it in 1..200 }
                .toSet()

            val advPack = json.optBoolean("advPack", false)
            val highestCompleted = rewardedSet.maxOrNull() ?: 0
            val derivedUnlocked = maxOf(
                json.optInt("unlockedLvl", 1),
                (highestCompleted + 1).coerceAtMost(if (advPack) 200 else 96),
                if (advPack) 97 else 1,
            ).coerceIn(1, 200)

            VaultState(
                diamonds = json.optInt("diamonds", 0).coerceAtLeast(0),
                blitzUnlocked = json.optBoolean("blitz", false),
                adventurePackUnlocked = advPack,
                rewardedLevels = rewardedSet,
                highestUnlockedLevel = derivedUnlocked,
                updatedAt = json.optLong("ts", 0L),
            )
        } catch (_: Throwable) {
            null
        }
    }

    fun load(): VaultState {
        val candidates = mutableListOf<VaultState>()
        var sawRawButInvalid = false

        val prefRaw = prefs.getString(PREFS_KEY, null)
        if (!prefRaw.isNullOrBlank()) {
            val parsed = verifyAndDecrypt(prefRaw)
            if (parsed != null) candidates.add(parsed) else sawRawButInvalid = true
        }

        val fileRaw = try {
            if (internalFile.exists()) internalFile.readText(Charsets.UTF_8) else null
        } catch (_: Throwable) {
            null
        }
        if (!fileRaw.isNullOrBlank()) {
            val parsed = verifyAndDecrypt(fileRaw)
            if (parsed != null) candidates.add(parsed) else sawRawButInvalid = true
        }

        // Also check the external MediaStore Documents replica if available.
        val externalRaw = readExternalBackupBestEffort()
        if (!externalRaw.isNullOrBlank()) {
            val parsed = verifyAndDecrypt(externalRaw)
            if (parsed != null) candidates.add(parsed) else sawRawButInvalid = true
        }

        val best = candidates.maxByOrNull { it.updatedAt }
        if (best != null) {
            // Self-heal any missing or tampered replica with the newest valid signed state.
            if (sawRawButInvalid || candidates.size < 2) {
                save(best)
            }
            return best.copy(tamperedDetected = sawRawButInvalid)
        }

        return VaultState(tamperedDetected = sawRawButInvalid)
    }

    fun save(state: VaultState): VaultState {
        val stamped = state.copy(
            diamonds = state.diamonds.coerceAtLeast(0),
            updatedAt = System.currentTimeMillis(),
            tamperedDetected = false,
        )
        val envelope = encryptAndSign(stamped)

        // 1. Primary SharedPreferences (covered by Android Auto Backup)
        prefs.edit().putString(PREFS_KEY, envelope).commit()

        // 2. Private internal replica
        try {
            internalFile.writeText(envelope, Charsets.UTF_8)
        } catch (_: Throwable) {
        }

        // 3. Best-effort external MediaStore Documents copy (survives uninstall on supported Android versions)
        writeExternalBackupBestEffort(envelope)
        return stamped
    }

    private fun writeExternalBackupBestEffort(envelope: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        try {
            val resolver = context.contentResolver
            val selection = "${MediaStore.MediaColumns.DISPLAY_NAME}=? AND ${MediaStore.MediaColumns.RELATIVE_PATH}=?"
            val relPath = "${Environment.DIRECTORY_DOCUMENTS}/OpenBlast/"
            val args = arrayOf(EXTERNAL_FILE_NAME, relPath)

            val existingUri = resolver.query(
                MediaStore.Files.getContentUri("external"),
                arrayOf(MediaStore.MediaColumns._ID),
                selection,
                args,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val id = cursor.getLong(0)
                    android.content.ContentUris.withAppendedId(
                        MediaStore.Files.getContentUri("external"),
                        id,
                    )
                } else {
                    null
                }
            }

            val targetUri = existingUri ?: resolver.insert(
                MediaStore.Files.getContentUri("external"),
                ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, EXTERNAL_FILE_NAME)
                    put(MediaStore.MediaColumns.MIME_TYPE, "application/octet-stream")
                    put(MediaStore.MediaColumns.RELATIVE_PATH, relPath)
                },
            )

            targetUri?.let { uri ->
                resolver.openOutputStream(uri, "wt")?.use { out ->
                    out.write(envelope.toByteArray(Charsets.UTF_8))
                }
            }
        } catch (_: Throwable) {
            // Silently ignore if restricted by OS policy.
        }
    }

    private fun readExternalBackupBestEffort(): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        return try {
            val resolver = context.contentResolver
            val selection = "${MediaStore.MediaColumns.DISPLAY_NAME}=? AND ${MediaStore.MediaColumns.RELATIVE_PATH}=?"
            val relPath = "${Environment.DIRECTORY_DOCUMENTS}/OpenBlast/"
            val args = arrayOf(EXTERNAL_FILE_NAME, relPath)

            val existingUri = resolver.query(
                MediaStore.Files.getContentUri("external"),
                arrayOf(MediaStore.MediaColumns._ID),
                selection,
                args,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val id = cursor.getLong(0)
                    android.content.ContentUris.withAppendedId(
                        MediaStore.Files.getContentUri("external"),
                        id,
                    )
                } else {
                    null
                }
            }

            existingUri?.let { uri ->
                resolver.openInputStream(uri)?.use { input ->
                    input.readBytes().toString(Charsets.UTF_8)
                }
            }
        } catch (_: Throwable) {
            null
        }
    }

    fun toMap(state: VaultState): Map<String, Any> {
        return mapOf(
            "diamonds" to state.diamonds,
            "blitzUnlocked" to state.blitzUnlocked,
            "adventurePackUnlocked" to state.adventurePackUnlocked,
            "rewardedLevels" to state.rewardedLevels.sorted().joinToString(","),
            "highestUnlockedLevel" to state.highestUnlockedLevel.coerceIn(1, 200),
            "tamperedDetected" to state.tamperedDetected,
        )
    }

    companion object {
        private const val PREFS_NAME = "openblast_vault"
        private const val PREFS_KEY = "vault_envelope_v1"
        private const val INTERNAL_FILE_NAME = ".ob_vault.dat"
        private const val EXTERNAL_FILE_NAME = "openblast_vault_v1.dat"
        private const val APP_PEPPER = "OB_S3CR3T_V4ULT_2026_SUNANDAR3221_GPLV3"
    }
}
