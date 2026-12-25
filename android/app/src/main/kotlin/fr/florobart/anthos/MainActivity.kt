package fr.florobart.anthos

import com.ryanheise.audioservice.AudioServiceActivity

/**
 * The screen of Anthos. It shares its Flutter engine with the playback service of audio_service,
 * which keeps playing once the screen is closed, and which the widget and Android Auto start alone.
 */
class MainActivity : AudioServiceActivity()
