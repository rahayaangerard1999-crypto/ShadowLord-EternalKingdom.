extends Node
## Original procedural fantasy ambience and UI sound effects. No external copyrighted audio.

var music_enabled := true
var sfx_enabled := true
var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _music_stream: AudioStreamWAV
var _click_stream: AudioStreamWAV
var _success_stream: AudioStreamWAV
var _combat_stream: AudioStreamWAV

func _ready() -> void:
    # Headless CI has no audio device. Avoid creating playback objects there;
    # Android and desktop builds still initialize the full procedural audio.
    if DisplayServer.get_name() == "headless":
        music_enabled = false
        sfx_enabled = false
        return
    _music_player = AudioStreamPlayer.new()
    _music_player.name = "FantasyMusic"
    add_child(_music_player)
    _sfx_player = AudioStreamPlayer.new()
    _sfx_player.name = "GameSFX"
    add_child(_sfx_player)
    _music_stream = _make_music()
    _click_stream = _make_tone([880.0, 1174.66], 0.075, 0.12)
    _success_stream = _make_tone([523.25, 659.25, 783.99, 1046.5], 0.42, 0.18)
    _combat_stream = _make_tone([180.0, 95.0], 0.18, 0.22)
    _music_player.stream = _music_stream
    _music_player.volume_db = -17.0
    _music_player.finished.connect(_restart_music)
    if music_enabled:
        _music_player.play()
    get_tree().node_added.connect(_on_node_added)

func _exit_tree() -> void:
    # Explicitly stop playback before releasing generated WAV streams. This
    # prevents dangling AudioStreamPlaybackWAV objects on Android app shutdown.
    if is_instance_valid(_music_player):
        _music_player.stop()
        _music_player.stream = null
    if is_instance_valid(_sfx_player):
        _sfx_player.stop()
        _sfx_player.stream = null
    _music_stream = null
    _click_stream = null
    _success_stream = null
    _combat_stream = null

func _restart_music() -> void:
    if music_enabled and is_instance_valid(_music_player):
        _music_player.play()

func set_music_enabled(enabled: bool) -> void:
    music_enabled = enabled
    if not is_instance_valid(_music_player):
        return
    if enabled:
        if not _music_player.playing:
            _music_player.play()
    else:
        _music_player.stop()

func set_sfx_enabled(enabled: bool) -> void:
    sfx_enabled = enabled

func play_click() -> void:
    _play(_click_stream)

func play_success() -> void:
    _play(_success_stream)

func play_combat() -> void:
    _play(_combat_stream)

func _play(stream: AudioStreamWAV) -> void:
    if sfx_enabled and is_instance_valid(_sfx_player):
        # Stop the previous effect before replacing its generated stream.
        _sfx_player.stop()
        _sfx_player.stream = stream
        _sfx_player.play()

func _on_node_added(node: Node) -> void:
    if node is Button and not node.pressed.is_connected(play_click):
        node.pressed.connect(play_click)

func _make_tone(frequencies: Array, duration: float, amplitude: float) -> AudioStreamWAV:
    const RATE := 22050
    var frames := int(RATE * duration)
    var bytes := PackedByteArray()
    bytes.resize(frames * 2)
    for i in range(frames):
        var t := float(i) / RATE
        var envelope := minf(1.0, t * 35.0) * pow(maxf(0.0, 1.0 - t / duration), 1.5)
        var sample := 0.0
        for frequency in frequencies:
            sample += sin(TAU * float(frequency) * t) / frequencies.size()
        bytes.encode_s16(i * 2, int(clampf(sample * amplitude * envelope, -1.0, 1.0) * 32767.0))
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = RATE
    stream.stereo = false
    stream.data = bytes
    return stream

func _make_music() -> AudioStreamWAV:
    const RATE := 22050
    const DURATION := 12.0
    var frames := int(RATE * DURATION)
    var bytes := PackedByteArray()
    bytes.resize(frames * 2)
    var roots := [110.0, 130.81, 146.83, 98.0]
    var melody := [440.0, 523.25, 659.25, 587.33, 523.25, 392.0, 440.0, 349.23]
    for i in range(frames):
        var t := float(i) / RATE
        var chord := int(t / 3.0) % roots.size()
        var beat := int(t / 0.75) % melody.size()
        var slow_breath := 0.72 + 0.28 * sin(TAU * t / DURATION)
        var pad := sin(TAU * roots[chord] * t) * 0.34
        pad += sin(TAU * roots[chord] * 1.5 * t) * 0.13
        pad += sin(TAU * roots[chord] * 2.0 * t) * 0.08
        var note_phase := fposmod(t, 0.75)
        var note_env := minf(1.0, note_phase * 8.0) * maxf(0.0, 1.0 - note_phase / 0.75)
        var note := sin(TAU * melody[beat] * t) * note_env * 0.17
        var sample := (pad + note) * slow_breath * 0.32
        bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = RATE
    stream.stereo = false
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = frames
    stream.data = bytes
    return stream
