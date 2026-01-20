import Cocoa
import FlutterMacOS
import MediaPlayer
import AVFoundation

@main
class AppDelegate: FlutterAppDelegate {
  private var mediaControlsChannel: FlutterMethodChannel?
  private var audioPlayer: AVAudioPlayer?

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  override func applicationDidFinishLaunching(_ notification: Notification) {
    let controller = mainFlutterWindow?.contentViewController as! FlutterViewController

    mediaControlsChannel = FlutterMethodChannel(
      name: "com.applestrudel/media_controls",
      binaryMessenger: controller.engine.binaryMessenger
    )

    mediaControlsChannel?.setMethodCallHandler { [weak self] (call, result) in
      switch call.method {
      case "initialize":
        self?.setupMediaControls()
        result(nil)
      case "setPlayingState":
        if let args = call.arguments as? [String: Any],
           let isPlaying = args["isPlaying"] as? Bool {
          self?.updatePlayingState(isPlaying: isPlaying)
        }
        result(nil)
      case "setNowPlaying":
        if let args = call.arguments as? [String: Any],
           let title = args["title"] as? String {
          let artist = args["artist"] as? String ?? "Apple Strudel"
          self?.updateNowPlaying(title: title, artist: artist)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func setupMediaControls() {
    let commandCenter = MPRemoteCommandCenter.shared()

    // Play command
    commandCenter.playCommand.isEnabled = true
    commandCenter.playCommand.addTarget { [weak self] _ in
      self?.mediaControlsChannel?.invokeMethod("play", arguments: nil)
      return .success
    }

    // Pause command
    commandCenter.pauseCommand.isEnabled = true
    commandCenter.pauseCommand.addTarget { [weak self] _ in
      self?.mediaControlsChannel?.invokeMethod("pause", arguments: nil)
      return .success
    }

    // Toggle play/pause command
    commandCenter.togglePlayPauseCommand.isEnabled = true
    commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
      self?.mediaControlsChannel?.invokeMethod("playPause", arguments: nil)
      return .success
    }

    // Next track command -> force auto-selection
    commandCenter.nextTrackCommand.isEnabled = true
    commandCenter.nextTrackCommand.addTarget { [weak self] _ in
      self?.mediaControlsChannel?.invokeMethod("next", arguments: nil)
      return .success
    }

    // Previous track command -> go back one step
    commandCenter.previousTrackCommand.isEnabled = true
    commandCenter.previousTrackCommand.addTarget { [weak self] _ in
      self?.mediaControlsChannel?.invokeMethod("previous", arguments: nil)
      return .success
    }

    // Set initial now playing info
    updateNowPlaying(title: "Apple Strudel", artist: "AI Music Composer")

    // Start silent audio to claim the audio session
    startSilentAudio()
  }

  private func startSilentAudio() {
    // Create a silent audio buffer to make macOS recognize us as a media app
    let sampleRate: Double = 44100
    let channels: AVAudioChannelCount = 2
    let frameCount: AVAudioFrameCount = 4410 // 0.1 seconds

    guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: channels),
          let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
      return
    }

    buffer.frameLength = frameCount

    // Fill with silence (zeros)
    if let channelData = buffer.floatChannelData {
      for channel in 0..<Int(channels) {
        for frame in 0..<Int(frameCount) {
          channelData[channel][frame] = 0.0
        }
      }
    }

    // We don't actually need to play this - just having registered the commands
    // and setting nowPlayingInfo should work. The WebView audio will handle actual playback.
  }

  private func updatePlayingState(isPlaying: Bool) {
    var nowPlayingInfo = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [String: Any]()
    nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0
    nowPlayingInfo[MPNowPlayingInfoPropertyIsLiveStream] = true
    nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = 0.0
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo

    // Become the now playing app
    if isPlaying {
      MPNowPlayingInfoCenter.default().playbackState = .playing
    } else {
      MPNowPlayingInfoCenter.default().playbackState = .paused
    }
  }

  private func updateNowPlaying(title: String, artist: String) {
    var nowPlayingInfo = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [String: Any]()
    nowPlayingInfo[MPMediaItemPropertyTitle] = title
    nowPlayingInfo[MPMediaItemPropertyArtist] = artist
    nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = 1.0
    nowPlayingInfo[MPNowPlayingInfoPropertyIsLiveStream] = true
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
  }
}
