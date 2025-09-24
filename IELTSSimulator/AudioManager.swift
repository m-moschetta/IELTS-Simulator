import AVFoundation

final class AudioManager {
    private let session = AVAudioSession.sharedInstance()

    func configureAudioSession() throws {
        // Configura la sessione con impostazioni sicure per il simulatore e adatte al device reale
        #if targetEnvironment(simulator)
        let mode: AVAudioSession.Mode = .measurement // evita Voice Processing non disponibile su simulatore
        let options: AVAudioSession.CategoryOptions = [.defaultToSpeaker, .mixWithOthers]
        #else
        let mode: AVAudioSession.Mode = .voiceChat // buona per AEC su device reali
        let options: AVAudioSession.CategoryOptions = [.defaultToSpeaker, .allowBluetooth]
        #endif

        try session.setCategory(.playAndRecord, mode: mode, options: options)
        // Preferenze per allineare il nostro pipeline (16kHz, ~20ms)
        try session.setPreferredSampleRate(16000)
        try session.setPreferredIOBufferDuration(0.02)
        // Attiva dopo aver impostato le preferenze
        try session.setActive(true)
    }

    func deactivateAudioSession() throws {
        try session.setActive(false)
    }
}