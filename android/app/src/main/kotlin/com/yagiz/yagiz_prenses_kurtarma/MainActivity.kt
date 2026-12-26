package com.yagiz.yagiz_prenses_kurtarma

import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.yagiz.prenseskurtarma/audio"
    private var soundPool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()
    private var bgmPlayer: MediaPlayer? = null
    private var muted = false
    private var bgmShouldPlay = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        initAudio()
    }

    private fun initAudio() {
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        soundPool = SoundPool.Builder()
            .setMaxStreams(8)
            .setAudioAttributes(attrs)
            .build()

        val sfxKeys = listOf(
            "click", "jump", "spring", "slash", "shield",
            "hit", "hurt", "star", "meow", "boss_dizzy",
            "level_clear", "victory"
        )
        for (key in sfxKeys) {
            try {
                val afd = assets.openFd("audio/sfx_$key.wav")
                soundIds[key] = soundPool!!.load(afd, 1)
                afd.close()
            } catch (_: Exception) {
                // Ignore missing sound gracefully
            }
        }
    }

    private fun startBgm() {
        bgmShouldPlay = true
        if (muted) return
        try {
            if (bgmPlayer == null) {
                val afd = assets.openFd("audio/bgm_adventure.wav")
                bgmPlayer = MediaPlayer().apply {
                    setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_GAME)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build()
                    )
                    setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    isLooping = true
                    setVolume(0.32f, 0.32f)
                    prepare()
                }
                afd.close()
            }
            if (bgmPlayer?.isPlaying == false) {
                bgmPlayer?.start()
            }
        } catch (_: Exception) {
            // Gracefully ignore audio errors on headless/no-audio devices
        }
    }

    private fun stopBgm() {
        bgmShouldPlay = false
        try {
            if (bgmPlayer?.isPlaying == true) {
                bgmPlayer?.pause()
            }
        } catch (_: Exception) {
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playSfx" -> {
                        val name = call.argument<String>("name")
                        if (!muted && name != null) {
                            val id = soundIds[name]
                            if (id != null) {
                                soundPool?.play(id, 0.85f, 0.85f, 1, 0, 1.0f)
                            }
                        }
                        result.success(null)
                    }
                    "startBgm" -> {
                        startBgm()
                        result.success(null)
                    }
                    "stopBgm" -> {
                        stopBgm()
                        result.success(null)
                    }
                    "setMuted" -> {
                        muted = call.argument<Boolean>("muted") ?: false
                        if (muted) {
                            try {
                                if (bgmPlayer?.isPlaying == true) bgmPlayer?.pause()
                            } catch (_: Exception) {
                            }
                        } else if (bgmShouldPlay) {
                            startBgm()
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onPause() {
        super.onPause()
        try {
            if (bgmPlayer?.isPlaying == true) bgmPlayer?.pause()
        } catch (_: Exception) {
        }
    }

    override fun onResume() {
        super.onResume()
        if (bgmShouldPlay && !muted) {
            startBgm()
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        try {
            bgmPlayer?.release()
            bgmPlayer = null
            soundPool?.release()
            soundPool = null
        } catch (_: Exception) {
        }
    }
}
