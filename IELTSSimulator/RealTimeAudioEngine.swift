import AVFoundation

final class RealTimeAudioEngine {
    private var engine: AVAudioEngine?
    private var mixerNode: AVAudioMixerNode?

    private let outputFormat: AVAudioFormat = AVAudioFormat(commonFormat: .pcmFormatInt16,
                                                            sampleRate: 16000.0,
                                                            channels: 1,
                                                            interleaved: true)!

    private var converter: AVAudioConverter?
    private var reusableOutBuffer: AVAudioPCMBuffer?
    private var isTapInstalled = false

    var onAudioBuffer: ((Data) -> Void)?

    private func setupAudioGraph() {
        let newEngine = AVAudioEngine()
        let newMixer = AVAudioMixerNode()

        newEngine.attach(newMixer)
        newEngine.connect(newEngine.inputNode, to: newMixer, format: nil)
        newEngine.connect(newMixer, to: newEngine.mainMixerNode, format: nil)

        self.engine = newEngine
        self.mixerNode = newMixer
    }

    func startCapturing() throws {
        guard !isTapInstalled else {
            throw NSError(domain: "RealTimeAudioEngine", code: -2, userInfo: [NSLocalizedDescriptionKey: "Tap already installed"])
        }

        setupAudioGraph()

        guard let engine = engine, let mixerNode = mixerNode else {
            throw NSError(domain: "RealTimeAudioEngine", code: -3, userInfo: [NSLocalizedDescriptionKey: "Engine not initialized"])
        }

        engine.prepare()
        try engine.start()

        let inFormat = mixerNode.outputFormat(forBus: 0)
        guard inFormat.sampleRate > 0 else {
            throw NSError(domain: "RealTimeAudioEngine", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid sample rate: \(inFormat.sampleRate)"])
        }

        self.converter = AVAudioConverter(from: inFormat, to: outputFormat)
        let safeCapacity: AVAudioFrameCount = 4096
        self.reusableOutBuffer = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: safeCapacity)

        mixerNode.installTap(onBus: 0, bufferSize: 2048, format: nil) { [weak self] buffer, _ in
            self?.convertToOutputFormat(buffer: buffer)
        }
        isTapInstalled = true
    }

    func stopCapturing() {
        guard isTapInstalled else { return }
        mixerNode?.removeTap(onBus: 0)
        isTapInstalled = false
        engine?.stop()
        converter = nil
        reusableOutBuffer = nil
        engine = nil
        mixerNode = nil
    }

    private func convertToOutputFormat(buffer: AVAudioPCMBuffer) {
        guard let converter = self.converter else { return }
        guard let outBuffer = self.reusableOutBuffer else { return }

        var error: NSError?
        let inputBlock: AVAudioConverterInputBlock = { _, outStatus in
            outStatus.pointee = .haveData
            return buffer
        }

        outBuffer.frameLength = 0
        let status = converter.convert(to: outBuffer, error: &error, withInputFrom: inputBlock)
        if status == .error || error != nil {
            print("[Audio] Errore di conversione: \(error?.localizedDescription ?? "sconosciuto")")
            return
        }

        guard outBuffer.frameLength > 0 else { return }

        let bytesPerFrame = Int(outputFormat.streamDescription.pointee.mBytesPerFrame)
        let byteLength = Int(outBuffer.frameLength) * bytesPerFrame
        if let channelData = outBuffer.int16ChannelData?.pointee {
            let data = Data(bytes: channelData, count: byteLength)
            onAudioBuffer?(data)
        }
    }
}