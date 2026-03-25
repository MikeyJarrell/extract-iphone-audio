import AVFoundation
import Foundation

guard CommandLine.arguments.count > 1 else {
    print("Usage: extract_iphone_audio <file1.mov> [file2.mov] ...")
    exit(1)
}

let filePaths = Array(CommandLine.arguments.dropFirst())

for inputPath in filePaths {
    let inputURL = URL(fileURLWithPath: inputPath)

    // Output: same directory, same name, _audio.wav
    let directory = inputURL.deletingLastPathComponent()
    let baseName = inputURL.deletingPathExtension().lastPathComponent
    let outputURL = directory.appendingPathComponent("\(baseName)_audio.wav")

    try? FileManager.default.removeItem(at: outputURL)

    print("Processing: \(inputURL.lastPathComponent)")

    let asset = AVURLAsset(url: inputURL)
    let semaphore = DispatchSemaphore(value: 0)
    var success = false

    asset.loadTracks(withMediaType: .audio) { tracks, error in
        guard let audioTracks = tracks, !audioTracks.isEmpty else {
            print("  ERROR: No audio tracks found. \(error?.localizedDescription ?? "")")
            semaphore.signal()
            return
        }

        // Find the track with the most channels (spatial audio if available, otherwise AAC)
        var bestTrack = audioTracks[0]
        var bestChannels: UInt32 = 0

        for track in audioTracks {
            let descriptions = track.formatDescriptions as! [CMFormatDescription]
            for desc in descriptions {
                let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(desc)?.pointee
                let channels = asbd?.mChannelsPerFrame ?? 0
                if channels > bestChannels {
                    bestChannels = channels
                    bestTrack = track
                }
            }
        }

        guard let reader = try? AVAssetReader(asset: asset) else {
            print("  ERROR: Could not create asset reader")
            semaphore.signal()
            return
        }

        // Decode to 24-bit 48kHz stereo PCM
        let pcmSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVLinearPCMBitDepthKey: 24,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false,
            AVSampleRateKey: 48000.0,
            AVNumberOfChannelsKey: 2
        ]

        let readerOutput = AVAssetReaderTrackOutput(track: bestTrack, outputSettings: pcmSettings)
        reader.add(readerOutput)

        guard let writer = try? AVAssetWriter(outputURL: outputURL, fileType: .wav) else {
            print("  ERROR: Could not create asset writer")
            semaphore.signal()
            return
        }

        let writerInput = AVAssetWriterInput(mediaType: .audio, outputSettings: pcmSettings)
        writer.add(writerInput)

        reader.startReading()
        writer.startWriting()
        writer.startSession(atSourceTime: .zero)

        let queue = DispatchQueue(label: "audio.processing")
        writerInput.requestMediaDataWhenReady(on: queue) {
            while writerInput.isReadyForMoreMediaData {
                if let sampleBuffer = readerOutput.copyNextSampleBuffer() {
                    writerInput.append(sampleBuffer)
                } else {
                    writerInput.markAsFinished()
                    if reader.status == .failed {
                        print("  ERROR: \(reader.error?.localizedDescription ?? "unknown")")
                        semaphore.signal()
                        return
                    }
                    writer.finishWriting {
                        if writer.status == .completed {
                            print("  OK: \(outputURL.lastPathComponent)")
                            success = true
                        } else {
                            print("  ERROR: \(writer.error?.localizedDescription ?? "unknown")")
                        }
                        semaphore.signal()
                    }
                    return
                }
            }
        }
    }

    semaphore.wait()
    if !success { print("  FAILED") }
}
