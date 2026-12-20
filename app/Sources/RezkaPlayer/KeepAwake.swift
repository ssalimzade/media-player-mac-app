import AVFoundation
import Combine
import IOKit.pwr_mgt

/// Keeps the Mac's display (and so the Mac) awake while the player is playing.
///
/// AVKit only does this while it draws the video on the Mac itself. Over AirPlay the
/// Mac draws nothing, so macOS idled out mid-episode, turned the screen off and locked
/// it (and with a proxy, a sleeping Mac stops the relay the TV is fetching from). So
/// this holds a "prevent idle display sleep" assertion whenever the shared player
/// plays or is buffering, on the Mac or the TV. Paused means normal sleep rules again.
@MainActor
final class KeepAwake {
    private var assertion: IOPMAssertionID = 0
    private var held = false
    private var observer: AnyCancellable?

    init(player: AVPlayer) {
        observer = player.publisher(for: \.timeControlStatus)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in self?.set(status != .paused) }
    }

    private func set(_ on: Bool) {
        guard on != held else { return }
        if on {
            let reason = "RezkaPlayer is playing video" as CFString
            held = IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                                               IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                               reason, &assertion) == kIOReturnSuccess
        } else {
            IOPMAssertionRelease(assertion)
            held = false
        }
    }
}
