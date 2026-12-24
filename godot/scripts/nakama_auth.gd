extends Node
## Nakama REST authentication bootstrap. Uses only the public client API key.
## The API key is not an admin credential; never place admin/database secrets here.

signal authentication_succeeded(user_id: String, username: String)
signal authentication_failed(message: String)
signal session_restored(user_id: String)

const DEFAULT_HOST := ""
const SERVER_CONFIG_PATH := "user://nakama_server.cfg"
const DEFAULT_PORT := 7350
const CLIENT_API_KEY := "defaultkey"
const SESSION_PATH := "user://nakama_session.cfg"

var server_host := DEFAULT_HOST
var server_port := DEFAULT_PORT
var server_scheme := "http"
var _http: HTTPRequest
var _pending_action := ""
var _session_token := ""
var _refresh_token := ""
var _user_id := ""
var _username := ""

func _ready() -> void:
    _http = HTTPRequest.new()
    _http.timeout = 15.0
    add_child(_http)
    _http.request_completed.connect(_on_request_completed)
    _restore_saved_session()
    _restore_server_config()

func configure_server(host: String, port: int = DEFAULT_PORT, scheme: String = "http") -> void:
    var clean_host := host.strip_edges()
    if clean_host.is_empty():
        authentication_failed.emit("Alamat server belum diisi.")
        return
    if scheme != "http" and scheme != "https":
        authentication_failed.emit("Skema server harus HTTP atau HTTPS.")
        return
    if port < 1 or port > 65535:
        authentication_failed.emit("Port server tidak valid.")
        return
    server_host = clean_host
    server_port = port
    server_scheme = scheme
    var config := ConfigFile.new()
    config.set_value("server", "host", server_host)
    config.set_value("server", "port", server_port)
    config.set_value("server", "scheme", server_scheme)
    config.save(SERVER_CONFIG_PATH)

func _restore_server_config() -> void:
    var config := ConfigFile.new()
    if config.load(SERVER_CONFIG_PATH) != OK:
        return
    server_host = str(config.get_value("server", "host", DEFAULT_HOST))
    server_port = int(config.get_value("server", "port", DEFAULT_PORT))
    server_scheme = str(config.get_value("server", "scheme", "https"))
    if server_scheme != "http" and server_scheme != "https":
        server_scheme = "https"

func get_server_host() -> String:
    return server_host

func get_server_port() -> int:
    return server_port

func get_server_scheme() -> String:
    return server_scheme

func register_account(email: String, password: String, username: String) -> void:
    _authenticate_email(email, password, username, true)

func login_account(email: String, password: String) -> void:
    _authenticate_email(email, password, "", false)

func _authenticate_email(email: String, password: String, username: String, create: bool) -> void:
    if _http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
        authentication_failed.emit("Permintaan sebelumnya masih diproses.")
        return
    var clean_email := email.strip_edges().to_lower()
    if not clean_email.contains("@") or not clean_email.contains("."):
        authentication_failed.emit("Masukkan alamat email yang valid.")
        return
    if password.length() < 8:
        authentication_failed.emit("Kata sandi minimal 8 karakter.")
        return

    var query := "?create=%s" % ("true" if create else "false")
    if create and not username.strip_edges().is_empty():
        query += "&username=" + username.strip_edges().uri_encode()
    var url := "%s://%s:%d/v2/account/authenticate/email%s" % [server_scheme, server_host, server_port, query]
    var payload := JSON.stringify({"email": clean_email, "password": password})
    var headers := PackedStringArray([
        "Content-Type: application/json",
        "Authorization: Basic " + Marshalls.raw_to_base64(CLIENT_API_KEY.to_utf8_buffer())
    ])
    _pending_action = "authenticate"
    var err := _http.request(url, headers, HTTPClient.METHOD_POST, payload)
    if err != OK:
        _pending_action = ""
        authentication_failed.emit("Tidak dapat memulai koneksi ke server. Kode: %s" % err)

func _restore_saved_session() -> void:
    var config := ConfigFile.new()
    if config.load(SESSION_PATH) != OK:
        return
    _session_token = str(config.get_value("session", "token", ""))
    _refresh_token = str(config.get_value("session", "refresh_token", ""))
    _user_id = str(config.get_value("session", "user_id", ""))
    _username = str(config.get_value("session", "username", ""))
    if not _session_token.is_empty():
        session_restored.emit(_user_id)

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    var action := _pending_action
    _pending_action = ""
    if result != HTTPRequest.RESULT_SUCCESS:
        authentication_failed.emit("Koneksi server gagal. Periksa alamat server dan internet.")
        return
    var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
    if response_code < 200 or response_code >= 300:
        var message := "Server menolak permintaan (HTTP %d)." % response_code
        if parsed is Dictionary and parsed.has("message"):
            message = str(parsed["message"])
        authentication_failed.emit(message)
        return
    if action == "authenticate" and parsed is Dictionary:
        _session_token = str(parsed.get("token", ""))
        _refresh_token = str(parsed.get("refresh_token", ""))
        if _session_token.is_empty():
            authentication_failed.emit("Server tidak mengembalikan token sesi.")
            return
        var claims := _read_jwt_claims(_session_token)
        _user_id = str(claims.get("uid", ""))
        _username = str(claims.get("usn", ""))
        _save_session()
        authentication_succeeded.emit(_user_id, _username)

func _read_jwt_claims(token: String) -> Dictionary:
    var parts := token.split(".")
    if parts.size() < 2:
        return {}
    var payload := parts[1].replace("-", "+").replace("_", "/")
    while payload.length() % 4 != 0:
        payload += "="
    var decoded := Marshalls.base64_to_raw(payload)
    var value: Variant = JSON.parse_string(decoded.get_string_from_utf8())
    return value if value is Dictionary else {}

func _save_session() -> void:
    var config := ConfigFile.new()
    config.set_value("session", "token", _session_token)
    config.set_value("session", "refresh_token", _refresh_token)
    config.set_value("session", "user_id", _user_id)
    config.set_value("session", "username", _username)
    config.save(SESSION_PATH)

func logout() -> void:
    _session_token = ""
    _refresh_token = ""
    _user_id = ""
    _username = ""
    var dir := DirAccess.open("user://")
    if dir != null and dir.file_exists("nakama_session.cfg"):
        dir.remove("nakama_session.cfg")

func is_authenticated() -> bool:
    return not _session_token.is_empty()

func get_user_id() -> String:
    return _user_id

func get_username() -> String:
    return _username

func get_session_token() -> String:
    return _session_token


signal realtime_world_joined(match_id: String)
signal realtime_world_failed(message: String)
signal dungeon_match_joined(match_id: String)
signal dungeon_match_failed(message: String)
signal dungeon_match_state_received(op_code: int, data: String, sender_username: String)
signal dungeon_match_presence_changed(message: String)
signal global_chat_message_received(sender: String, message: String)
signal global_chat_presence_changed(message: String)
signal friends_updated(display_text: String)
signal friends_action_result(message: String)
var _active_session: Variant

var _nakama_client: Variant
var _nakama_socket: Variant
var _multiplayer_bridge: Variant
var _world_match_id := ""
var _global_channel_id := ""
var _dungeon_match_id := ""

func connect_realtime_world(match_name: String = "eternal-kingdom-global") -> void:
    if _session_token.is_empty():
        realtime_world_failed.emit("Login akun terlebih dahulu.")
        return
    if not ResourceLoader.exists("res://addons/com.heroiclabs.nakama/Nakama.gd"):
        realtime_world_failed.emit("SDK Nakama belum terpasang. Jalankan setup SDK proyek.")
        return
    var nakama_singleton := get_node_or_null("/root/Nakama")
    if nakama_singleton == null:
        realtime_world_failed.emit("Autoload Nakama tidak ditemukan.")
        return
    var client_script := load("res://addons/com.heroiclabs.nakama/client/NakamaClient.gd")
    if client_script == null:
        realtime_world_failed.emit("NakamaClient.gd tidak ditemukan.")
        return
    _nakama_client = nakama_singleton.create_client(CLIENT_API_KEY, server_host, server_port, server_scheme)
    var restored_session: Variant = client_script.restore_session(_session_token)
    if restored_session == null or restored_session.expired:
        realtime_world_failed.emit("Sesi akun kedaluwarsa. Silakan login ulang.")
        return
    _active_session = restored_session
    _nakama_socket = nakama_singleton.create_socket_from(_nakama_client)
    _nakama_socket.received_error.connect(_on_realtime_socket_error)
    _nakama_socket.received_channel_message.connect(_on_global_chat_message)
    _nakama_socket.received_channel_presence.connect(_on_global_chat_presence)
    _nakama_socket.closed.connect(_on_realtime_socket_closed)
    _nakama_socket.received_party.connect(_on_native_party_received)
    _nakama_socket.received_party_presence.connect(_on_native_party_presence)
    _nakama_socket.received_party_close.connect(_on_native_party_closed)
    _nakama_socket.received_match_state.connect(_on_dungeon_match_state)
    _nakama_socket.received_match_presence.connect(_on_dungeon_match_presence)
    var connected_result: Variant = await _nakama_socket.connect_async(restored_session)
    if connected_result != null and connected_result is Object and connected_result.has_method("is_exception") and connected_result.is_exception():
        realtime_world_failed.emit("Koneksi realtime gagal: " + str(connected_result.get_exception()))
        return
    var channel_result: Variant = await _nakama_socket.join_chat_async("eternal_kingdom_global", 3, true, false)
    if channel_result == null or (channel_result is Object and channel_result.has_method("is_exception") and channel_result.is_exception()):
        realtime_world_failed.emit("Dunia tersambung, tetapi chat global gagal: " + str(channel_result))
        return
    _global_channel_id = str(channel_result.id)
    var bridge_script := load("res://addons/com.heroiclabs.nakama/utils/NakamaMultiplayerBridge.gd")
    if bridge_script == null:
        realtime_world_failed.emit("Nakama multiplayer bridge tidak ditemukan.")
        return
    _multiplayer_bridge = bridge_script.new(_nakama_socket)
    _multiplayer_bridge.match_joined.connect(_on_realtime_match_joined)
    _multiplayer_bridge.match_join_error.connect(_on_realtime_match_join_error)
    _multiplayer_bridge.join_named_match(match_name)

func _on_realtime_match_joined() -> void:
    _world_match_id = str(_multiplayer_bridge.match_id)
    realtime_world_joined.emit(_world_match_id)

func _on_realtime_match_join_error(exception: Variant) -> void:
    realtime_world_failed.emit("Gagal masuk dunia online: " + str(exception))

func _on_global_chat_message(message: Variant) -> void:
    # The socket broadcasts this signal for every joined channel. Never leak
    # guild/private channel messages into the global chat UI.
    if str(_read_nakama_field(message, "channel_id")) != _global_channel_id:
        return
    var sender := str(_read_nakama_field(message, "username"))
    var content: Variant = JSON.parse_string(str(_read_nakama_field(message, "content")))
    if content is Dictionary:
        global_chat_message_received.emit(sender, str(content.get("text", "")).substr(0, 240))

func _on_global_chat_presence(event: Variant) -> void:
    var joins: Array = event.joins if event.joins is Array else []
    var leaves: Array = event.leaves if event.leaves is Array else []
    for presence in joins:
        global_chat_presence_changed.emit("%s bergabung ke chat." % str(presence.username))
    for presence in leaves:
        global_chat_presence_changed.emit("%s meninggalkan chat." % str(presence.username))

func send_global_chat(message: String) -> void:
    var clean_message := message.strip_edges()
    if clean_message.is_empty() or _global_channel_id.is_empty() or _nakama_socket == null:
        return
    await _nakama_socket.write_chat_message_async(_global_channel_id, {"text": clean_message.substr(0, 240)})

func _on_realtime_socket_error(exception: Variant) -> void:
    realtime_world_failed.emit("Gangguan koneksi realtime: " + str(exception))

func _on_realtime_socket_closed() -> void:
    _world_match_id = ""
    _dungeon_match_id = ""
    _global_channel_id = ""
    _guild_channel_id = ""
    _guild_channel_group_id = ""
    _direct_channel_id = ""
    _direct_recipient_id = ""
    _active_party_id = ""
    _active_party_members.clear()
    party_updated.emit("Koneksi party terputus.")
    realtime_world_failed.emit("Koneksi dunia online terputus.")


# Dedicated four-player dungeon room. The Nakama match handler enforces capacity.
func create_dungeon_match() -> void:
    if _nakama_socket == null or _active_session == null:
        dungeon_match_failed.emit("Login dan koneksi dunia online diperlukan.")
        return
    if not _dungeon_match_id.is_empty():
        dungeon_match_failed.emit("Kamu sudah berada di dungeon.")
        return
    var result: Variant = await _nakama_socket.create_match_async("eternal_kingdom_dungeon")
    if _is_nakama_exception(result):
        dungeon_match_failed.emit("Gagal membuat dungeon: " + str(result.get_exception()))
        return
    _dungeon_match_id = str(_read_nakama_field(result, "match_id"))
    if _dungeon_match_id.is_empty():
        dungeon_match_failed.emit("Server tidak mengembalikan ID dungeon.")
        return
    dungeon_match_joined.emit(_dungeon_match_id)

func join_dungeon_match(match_id: String) -> void:
    if _nakama_socket == null or _active_session == null:
        dungeon_match_failed.emit("Login dan koneksi dunia online diperlukan.")
        return
    var clean_id := match_id.strip_edges()
    if clean_id.is_empty():
        dungeon_match_failed.emit("Masukkan ID dungeon.")
        return
    var result: Variant = await _nakama_socket.join_match_async(clean_id)
    if _is_nakama_exception(result):
        dungeon_match_failed.emit("Gagal masuk dungeon: " + str(result.get_exception()))
        return
    _dungeon_match_id = str(_read_nakama_field(result, "match_id"))
    dungeon_match_joined.emit(_dungeon_match_id)

func get_dungeon_match_id() -> String:
    return _dungeon_match_id

func send_dungeon_match_state(op_code: int, payload: Dictionary) -> void:
    if _nakama_socket == null or _dungeon_match_id.is_empty():
        return
    if op_code < 10 or op_code > 13:
        return
    var encoded := JSON.stringify(payload)
    if encoded.to_utf8_buffer().size() > 1024:
        return
    _nakama_socket.send_match_state_async(_dungeon_match_id, op_code, encoded)

func leave_dungeon_match() -> void:
    if _nakama_socket == null or _dungeon_match_id.is_empty():
        return
    var leaving_id := _dungeon_match_id
    _dungeon_match_id = ""
    await _nakama_socket.leave_match_async(leaving_id)

func _on_dungeon_match_state(message: Variant) -> void:
    var match_id := str(_read_nakama_field(message, "match_id"))
    if match_id != _dungeon_match_id:
        return
    var op_code := int(_read_nakama_field(message, "op_code"))
    var data := str(_read_nakama_field(message, "data"))
    var presence: Variant = _read_nakama_field(message, "presence")
    var sender := str(_read_nakama_field(presence, "username"))
    dungeon_match_state_received.emit(op_code, data, sender)

func _on_dungeon_match_presence(event: Variant) -> void:
    var match_id := str(_read_nakama_field(event, "match_id"))
    if match_id != _dungeon_match_id:
        return
    var joins: Variant = _read_nakama_field(event, "joins")
    var leaves: Variant = _read_nakama_field(event, "leaves")
    dungeon_match_presence_changed.emit("Dungeon: %d pemain bergabung, %d keluar." % [
        joins.size() if joins is Array else 0,
        leaves.size() if leaves is Array else 0
    ])

func get_multiplayer_peer() -> MultiplayerPeer:
    if _multiplayer_bridge == null:
        return null
    return _multiplayer_bridge.multiplayer_peer

func get_world_match_id() -> String:
    return _world_match_id

func send_friend_request(username: String) -> void:
    var clean_name := username.strip_edges()
    if _active_session == null or _nakama_client == null:
        friends_action_result.emit("Hubungkan akun ke dunia online terlebih dahulu.")
        return
    if clean_name.is_empty():
        friends_action_result.emit("Masukkan username pemain.")
        return
    var result: Variant = await _nakama_client.add_friends_async(_active_session, null, PackedStringArray([clean_name]))
    if _is_nakama_exception(result):
        friends_action_result.emit("Permintaan teman gagal: " + str(result.get_exception()))
        return
    friends_action_result.emit("Permintaan pertemanan dikirim ke %s." % clean_name)
    await refresh_friends()

func accept_friend_request(user_id: String) -> void:
    if _active_session == null or _nakama_client == null:
        friends_action_result.emit("Hubungkan akun ke dunia online terlebih dahulu.")
        return
    var clean_id := user_id.strip_edges()
    if clean_id.is_empty():
        return
    var result: Variant = await _nakama_client.add_friends_async(_active_session, PackedStringArray([clean_id]))
    if _is_nakama_exception(result):
        friends_action_result.emit("Gagal menerima permintaan: " + str(result.get_exception()))
        return
    friends_action_result.emit("Permintaan teman diterima.")
    await refresh_friends()

func remove_friend(user_id: String) -> void:
    if _active_session == null or _nakama_client == null:
        friends_action_result.emit("Hubungkan akun ke dunia online terlebih dahulu.")
        return
    var result: Variant = await _nakama_client.delete_friends_async(_active_session, PackedStringArray([user_id]))
    if _is_nakama_exception(result):
        friends_action_result.emit("Gagal menghapus teman: " + str(result.get_exception()))
        return
    friends_action_result.emit("Teman dihapus.")
    await refresh_friends()

func refresh_friends() -> void:
    if _active_session == null or _nakama_client == null:
        friends_updated.emit("Login dan hubungkan ke dunia online untuk melihat teman.")
        return
    var result: Variant = await _nakama_client.list_friends_async(_active_session)
    if _is_nakama_exception(result):
        friends_action_result.emit("Gagal memuat teman: " + str(result.get_exception()))
        return
    var entries := PackedStringArray()
    var friends: Variant = _read_nakama_field(result, "friends")
    if friends is Array:
        for friend in friends:
            var user: Variant = _read_nakama_field(friend, "user")
            var username := str(_read_nakama_field(user, "username"))
            var user_id := str(_read_nakama_field(user, "id"))
            var state := int(_read_nakama_field(friend, "state"))
            var label := "Teman"
            if state == 1:
                label = "Menunggu diterima"
            elif state == 2:
                label = "Permintaan masuk — gunakan ID untuk menerima"
            elif state == 3:
                label = "Diblokir"
            entries.append("%s | %s | ID: %s" % [username, label, user_id])
    if entries.is_empty():
        friends_updated.emit("Belum ada teman. Cari username untuk mengirim permintaan.")
    else:
        friends_updated.emit("\\n".join(entries))

func _read_nakama_field(value: Variant, field: String) -> Variant:
    if value is Dictionary:
        return value.get(field, "")
    if value is Object:
        return value.get(field)
    return ""

func _is_nakama_exception(value: Variant) -> bool:
    return value is Object and value.has_method("is_exception") and value.is_exception()



func leave_realtime_world() -> void:
    await leave_online_guild_chat()
    await close_direct_message()
    if not _global_channel_id.is_empty() and _nakama_socket != null:
        await _nakama_socket.leave_chat_async(_global_channel_id)
        _global_channel_id = ""
    if _multiplayer_bridge != null:
        await _multiplayer_bridge.leave()
    if _nakama_socket != null:
        _nakama_socket.close()
    _multiplayer_bridge = null
    _nakama_socket = null
    _nakama_client = null
    _world_match_id = ""


signal guilds_updated(display_text: String)
signal guild_action_result(message: String)
var _active_guild_id := ""

func create_online_guild(guild_name: String, description: String) -> void:
    if _active_session == null or _nakama_client == null:
        guild_action_result.emit("Login dan hubungkan ke dunia online terlebih dahulu.")
        return
    var clean_name := guild_name.strip_edges()
    if clean_name.length() < 3 or clean_name.length() > 32:
        guild_action_result.emit("Nama guild harus 3–32 karakter.")
        return
    var result: Variant = await _nakama_client.create_group_async(_active_session, clean_name, description.strip_edges(), null, "id", true, 50)
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal membuat guild: " + str(result.get_exception()))
        return
    _active_guild_id = str(_read_nakama_field(result, "id"))
    guild_action_result.emit("Guild berhasil dibuat: %s" % clean_name)
    await refresh_online_guild_members()

func search_online_guilds(name_filter: String = "") -> void:
    if _active_session == null or _nakama_client == null:
        guilds_updated.emit("Login dan hubungkan ke dunia online terlebih dahulu.")
        return
    var result: Variant = await _nakama_client.list_groups_async(_active_session, name_filter.strip_edges(), 20, null, "id", null, true)
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal mencari guild: " + str(result.get_exception()))
        return
    var entries := PackedStringArray()
    var groups: Variant = _read_nakama_field(result, "groups")
    if groups is Array:
        for group in groups:
            var gid := str(_read_nakama_field(group, "id"))
            var gname := str(_read_nakama_field(group, "name"))
            var count := int(_read_nakama_field(group, "edge_count"))
            entries.append("%s | Anggota: %d | ID: %s" % [gname, count, gid])
    guilds_updated.emit("\\n".join(entries) if not entries.is_empty() else "Belum ada guild yang cocok.")

func join_online_guild(group_id: String) -> void:
    if _active_session == null or _nakama_client == null:
        guild_action_result.emit("Login dan hubungkan ke dunia online terlebih dahulu.")
        return
    var gid := group_id.strip_edges()
    if gid.is_empty():
        guild_action_result.emit("Masukkan ID guild.")
        return
    var result: Variant = await _nakama_client.join_group_async(_active_session, gid)
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal bergabung: " + str(result.get_exception()))
        return
    # Switching guilds must release the previous group's realtime channel.
    await leave_online_guild_chat()
    _active_guild_id = gid
    guild_action_result.emit("Berhasil bergabung / permintaan bergabung dikirim.")
    await refresh_online_guild_members()

func invite_online_guild_member(user_id: String) -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guild_action_result.emit("Pilih guild aktif terlebih dahulu.")
        return
    var uid := user_id.strip_edges()
    if uid.is_empty():
        guild_action_result.emit("Masukkan ID pemain.")
        return
    var result: Variant = await _nakama_client.add_group_users_async(_active_session, _active_guild_id, PackedStringArray([uid]))
    if _is_nakama_exception(result):
        guild_action_result.emit("Undangan guild gagal: " + str(result.get_exception()))
        return
    guild_action_result.emit("Undangan / penambahan anggota dikirim.")
    await refresh_online_guild_members()

func refresh_online_guild_members() -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guilds_updated.emit("Cari atau pilih guild menggunakan ID untuk melihat anggota.")
        return
    var result: Variant = await _nakama_client.list_group_users_async(_active_session, _active_guild_id, null, 50, null)
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal memuat anggota: " + str(result.get_exception()))
        return
    var entries := PackedStringArray()
    var members: Variant = _read_nakama_field(result, "group_users")
    if members is Array:
        for member in members:
            var user: Variant = _read_nakama_field(member, "user")
            var uname := str(_read_nakama_field(user, "username"))
            var uid := str(_read_nakama_field(user, "id"))
            var state := int(_read_nakama_field(member, "state"))
            var role := "Anggota"
            if state == 0:
                role = "Pemilik"
            elif state == 1:
                role = "Admin"
            elif state == 3:
                role = "Permintaan bergabung"
            entries.append("%s | %s | ID: %s" % [uname, role, uid])
    guilds_updated.emit("\\n".join(entries) if not entries.is_empty() else "Daftar anggota kosong / belum dapat dilihat.")

func leave_online_guild() -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guild_action_result.emit("Belum ada guild aktif.")
        return
    await leave_online_guild_chat()
    var result: Variant = await _nakama_client.leave_group_async(_active_session, _active_guild_id)
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal keluar dari guild: " + str(result.get_exception()))
        return
    _active_guild_id = ""
    guild_action_result.emit("Kamu keluar dari guild.")
    guilds_updated.emit("Belum memilih guild.")


func promote_online_guild_member(user_id: String) -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guild_action_result.emit("Pilih guild aktif terlebih dahulu.")
        return
    var uid := user_id.strip_edges()
    if uid.is_empty():
        guild_action_result.emit("Masukkan ID pemain.")
        return
    var result: Variant = await _nakama_client.promote_group_users_async(_active_session, _active_guild_id, PackedStringArray([uid]))
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal menaikkan peran: " + str(result.get_exception()))
        return
    guild_action_result.emit("Peran anggota berhasil dinaikkan.")
    await refresh_online_guild_members()

func demote_online_guild_member(user_id: String) -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guild_action_result.emit("Pilih guild aktif terlebih dahulu.")
        return
    var uid := user_id.strip_edges()
    if uid.is_empty():
        guild_action_result.emit("Masukkan ID pemain.")
        return
    var result: Variant = await _nakama_client.demote_group_users_async(_active_session, _active_guild_id, [uid])
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal menurunkan peran: " + str(result.get_exception()))
        return
    guild_action_result.emit("Peran anggota berhasil diturunkan.")
    await refresh_online_guild_members()

func kick_online_guild_member(user_id: String) -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guild_action_result.emit("Pilih guild aktif terlebih dahulu.")
        return
    var uid := user_id.strip_edges()
    if uid.is_empty():
        guild_action_result.emit("Masukkan ID pemain.")
        return
    var result: Variant = await _nakama_client.kick_group_users_async(_active_session, _active_guild_id, PackedStringArray([uid]))
    if _is_nakama_exception(result):
        guild_action_result.emit("Gagal mengeluarkan anggota: " + str(result.get_exception()))
        return
    guild_action_result.emit("Anggota dikeluarkan dari guild.")
    await refresh_online_guild_members()


func attack_online_guild_raid() -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guild_action_result.emit("Login dan pilih guild aktif sebelum ikut raid.")
        return
    var result: Variant = await _nakama_client.rpc_async(
        _active_session,
        "guild_raid_attack",
        JSON.stringify({"group_id": _active_guild_id})
    )
    if _is_nakama_exception(result):
        guild_action_result.emit("Guild Raid gagal: " + str(result.get_exception()))
        return
    var payload_text := str(_read_nakama_field(result, "payload"))
    var parsed: Variant = JSON.parse_string(payload_text)
    if not parsed is Dictionary:
        guild_action_result.emit("Respons Guild Raid tidak valid.")
        return
    var message := str(parsed.get("message", "Raid selesai."))
    message += " Damage: %d | HP Boss: %d/%d." % [
        int(parsed.get("damage", 0)),
        int(parsed.get("boss_hp", 0)),
        int(parsed.get("boss_max_hp", 100000))
    ]
    guild_action_result.emit(message)
    guild_raid_status_updated.emit(_format_guild_raid_status(parsed))
    await refresh_online_guild_raid_status()

signal guild_raid_status_updated(display_text: String)

func _format_guild_raid_status(data: Dictionary) -> String:
    var lines := PackedStringArray()
    lines.append("BOSS GUILD — HP %d / %d" % [
        int(data.get("boss_hp", 100000)), int(data.get("boss_max_hp", 100000))
    ])
    if bool(data.get("defeated", false)):
        lines.append("Boss dikalahkan! Hadiah sudah dibagikan.")
    var ranking: Variant = data.get("ranking", [])
    if ranking is Array:
        lines.append("LEADERBOARD KONTRIBUSI")
        for index in range(ranking.size()):
            var entry: Variant = ranking[index]
            lines.append("%d. %s — %d damage" % [
                index + 1, str(entry.get("user_id", "Pemain")),
                int(entry.get("damage", 0))
            ])
    return "\\n".join(lines)

func refresh_online_guild_raid_status() -> void:
    if _active_session == null or _nakama_client == null or _active_guild_id.is_empty():
        guild_raid_status_updated.emit("Pilih guild untuk melihat raid.")
        return
    var result: Variant = await _nakama_client.rpc_async(
        _active_session, "guild_raid_status",
        JSON.stringify({"group_id": _active_guild_id})
    )
    if _is_nakama_exception(result):
        guild_raid_status_updated.emit("Gagal memuat status raid: " + str(result.get_exception()))
        return
    var parsed: Variant = JSON.parse_string(str(_read_nakama_field(result, "payload")))
    if parsed is Dictionary:
        guild_raid_status_updated.emit(_format_guild_raid_status(parsed))
    else:
        guild_raid_status_updated.emit("Data raid tidak valid.")


signal market_updated(display_text: String)
signal market_action_result(message: String)

func _market_rpc(rpc_name: String, payload: Dictionary) -> Variant:
    if _active_session == null or _nakama_client == null:
        market_action_result.emit("Login akun online terlebih dahulu.")
        return null
    var result: Variant = await _nakama_client.rpc_async(_active_session, rpc_name, JSON.stringify(payload))
    if _is_nakama_exception(result):
        market_action_result.emit("Pasar gagal: " + str(result.get_exception()))
        return null
    var parsed: Variant = JSON.parse_string(str(_read_nakama_field(result, "payload")))
    if not parsed is Dictionary:
        market_action_result.emit("Respons pasar tidak valid.")
        return null
    return parsed

signal market_inventory_updated(display_text: String)

signal equipment_updated(display_text: String)
signal quests_updated(display_text: String)

func refresh_player_quests() -> void:
    var parsed: Variant = await _market_rpc("player_quests_status", {})
    if parsed == null:
        return
    var quests: Variant = parsed.get("quests", [])
    if not quests is Array:
        market_action_result.emit("Data quest server tidak valid.")
        return
    var lines := ["QUEST JOURNAL • SERVER"]
    for quest in quests:
        if not quest is Dictionary:
            continue
        var status := "CLAIMED" if bool(quest.get("claimed", false)) else ("READY TO CLAIM" if bool(quest.get("completed", false)) else "IN PROGRESS")
        lines.append("%s  %d/%d kills  •  %s" % [str(quest.get("id", "")).replace("_", " ").to_upper(), int(quest.get("current_kills", 0)), int(quest.get("required_kills", 0)), status])
        lines.append("Reward: %d gold + %d %s" % [int(quest.get("coins", 0)), int(quest.get("quantity", 0)), str(quest.get("item", ""))])
    quests_updated.emit("\n".join(lines))

func claim_player_quest(quest_id: String) -> void:
    if quest_id not in ["first_hunt", "monster_slayer", "shadow_hunter"]:
        market_action_result.emit("Quest tidak dikenal.")
        return
    var parsed: Variant = await _market_rpc("player_quest_claim", {"quest_id": quest_id})
    if parsed == null:
        return
    if bool(parsed.get("success", false)):
        market_action_result.emit("Quest %s selesai: +%d gold, %d %s." % [quest_id, int(parsed.get("coins", 0)), int(parsed.get("quantity", 0)), str(parsed.get("item", ""))])
        await refresh_player_quests()
        await refresh_market_inventory()

func choose_player_specialization(choice: String) -> bool:
    if choice not in ["shadow_monarch", "plague_necromancer"]:
        market_action_result.emit("Specialization tidak valid.")
        return false
    var parsed: Variant = await _market_rpc("player_specialization_choose", {"choice": choice})
    if parsed == null or not bool(parsed.get("success", false)):
        return false
    return true

signal skill_tree_updated(display_text: String)

func refresh_player_skill_tree() -> void:
    var parsed: Variant = await _market_rpc("player_skill_tree_get", {})
    if parsed == null:
        return
    var skills: Variant = parsed.get("skills", {})
    if not skills is Dictionary:
        market_action_result.emit("Data skill tree server tidak valid.")
        return
    var lines := [
        "NECROMANCER SKILL TREE • SERVER",
        "Class: %s  |  Level: %d" % [str(parsed.get("class_path", "necromancer")).replace("_", " ").to_upper(), int(parsed.get("level", 1))],
        "Skill points: %d available / %d earned" % [int(parsed.get("skill_points_available", 0)), int(parsed.get("skill_points_earned", 0))]
    ]
    for skill_id in ["shadow_bolt", "summon_mastery", "soul_drain", "dark_command"]:
        var definition: Variant = skills.get(skill_id, {})
        if not definition is Dictionary:
            continue
        var state := "UNLOCKED" if bool(definition.get("unlocked", false)) else "LOCKED"
        lines.append("%s • Lv.%d • %s" % [skill_id.replace("_", " ").to_upper(), int(definition.get("required_level", 1)), state])
        var prerequisite := str(definition.get("requires", ""))
        if not prerequisite.is_empty():
            lines.append("  Requires: " + prerequisite.replace("_", " "))
    skill_tree_updated.emit("\n".join(lines))

func unlock_player_skill(skill_id: String) -> void:
    if skill_id not in ["shadow_bolt", "summon_mastery", "soul_drain", "dark_command"]:
        market_action_result.emit("Skill tidak dikenal.")
        return
    var parsed: Variant = await _market_rpc("player_skill_tree_unlock", {"skill_id": skill_id})
    if parsed == null:
        return
    if bool(parsed.get("success", false)):
        market_action_result.emit("Skill %s berhasil dibuka." % skill_id.replace("_", " ").to_upper())
        await refresh_player_skill_tree()

func refresh_player_equipment() -> void:
    var parsed: Variant = await _market_rpc("player_equipment_get", {})
    if parsed == null:
        return
    equipment_updated.emit("EQUIPMENT SERVER\nWeapon Lv.%d | Damage +%d\nArmor Lv.%d | Defense +%d" % [
        int(parsed.get("weapon_level", 0)), int(parsed.get("damage_bonus", 0)),
        int(parsed.get("armor_level", 0)), int(parsed.get("defense_bonus", 0))
    ])

func upgrade_player_equipment(slot: String) -> void:
    if slot != "weapon" and slot != "armor":
        market_action_result.emit("Slot equipment tidak valid.")
        return
    var parsed: Variant = await _market_rpc("player_equipment_upgrade", {"slot": slot})
    if parsed == null:
        return
    if bool(parsed.get("success", false)):
        market_action_result.emit("%s upgrade ke level %d. Gold -%d." % [
            slot.capitalize(), int(parsed.get("level", 0)), int(parsed.get("gold_spent", 0))
        ])
        await refresh_player_equipment()
        await refresh_market_inventory()

func refresh_market_inventory() -> void:
    var parsed: Variant = await _market_rpc("market_inventory_status", {})
    if parsed == null:
        return
    var items: Variant = parsed.get("items", {})
    var lines := PackedStringArray()
    lines.append("INVENTORI SERVER")
    if items is Dictionary:
        for item in ["iron_ore", "slime_gel", "healing_herb", "wolf_fang"]:
            lines.append("%s: %d" % [item, int(items.get(item, 0))])
    market_inventory_updated.emit("\\n".join(lines))

func browse_player_market() -> void:
    var parsed: Variant = await _market_rpc("market_browse", {})
    if parsed == null:
        return
    var listings: Variant = parsed.get("listings", [])
    var lines := PackedStringArray()
    if listings is Array:
        for entry in listings:
            lines.append("%s | x%d | %d gold | ID: %s" % [
                str(entry.get("item", "")), int(entry.get("quantity", 0)),
                int(entry.get("price", 0)), str(entry.get("id", ""))
            ])
    market_updated.emit("\\n".join(lines) if not lines.is_empty() else "Belum ada barang di pasar pemain.")

func create_player_market_listing(item: String, quantity_text: String, price_text: String) -> void:
    var parsed: Variant = await _market_rpc("market_list", {
        "item": item.strip_edges().to_lower(),
        "quantity": int(quantity_text),
        "price": int(price_text)
    })
    if parsed != null:
        market_action_result.emit("Listing dibuat. ID: " + str(parsed.get("listing", {}).get("id", "")))
        await browse_player_market()

func buy_player_market_listing(listing_id: String) -> void:
    var parsed: Variant = await _market_rpc("market_buy", {"listing_id": listing_id.strip_edges()})
    if parsed != null:
        market_action_result.emit("Pembelian berhasil: %s x%d seharga %d gold." % [
            str(parsed.get("item", "")), int(parsed.get("quantity", 0)), int(parsed.get("price", 0))
        ])
        await browse_player_market()

func cancel_player_market_listing(listing_id: String) -> void:
    var parsed: Variant = await _market_rpc("market_cancel", {"listing_id": listing_id.strip_edges()})
    if parsed != null:
        market_action_result.emit(str(parsed.get("message", "Listing dibatalkan.")))
        await browse_player_market()


# Private guild chat uses Nakama's group channel (channel type 2).
# It is available only to authenticated members after a realtime socket is open.
signal guild_chat_message_received(sender: String, message: String)
signal guild_chat_action_result(message: String)
var _guild_channel_id := ""
var _guild_channel_group_id := ""

func join_online_guild_chat() -> void:
    if _active_session == null or _nakama_socket == null:
        guild_chat_action_result.emit("Hubungkan akun ke dunia online terlebih dahulu.")
        return
    if _active_guild_id.is_empty():
        guild_chat_action_result.emit("Pilih atau bergabung dengan guild terlebih dahulu.")
        return
    if not _guild_channel_id.is_empty():
        if _guild_channel_group_id == _active_guild_id:
            guild_chat_action_result.emit("Chat guild sudah tersambung.")
            return
        await leave_online_guild_chat()
    if not _nakama_socket.received_channel_message.is_connected(_on_guild_chat_message):
        _nakama_socket.received_channel_message.connect(_on_guild_chat_message)
    var result: Variant = await _nakama_socket.join_chat_async(_active_guild_id, 2, true, false)
    if _is_nakama_exception(result):
        guild_chat_action_result.emit("Gagal masuk chat guild: " + str(result.get_exception()))
        return
    if result == null:
        guild_chat_action_result.emit("Server tidak mengembalikan channel chat guild.")
        return
    _guild_channel_id = str(_read_nakama_field(result, "id"))
    if _guild_channel_id.is_empty():
        guild_chat_action_result.emit("ID channel chat guild tidak valid.")
        return
    _guild_channel_group_id = _active_guild_id
    guild_chat_action_result.emit("Chat guild tersambung.")

func send_online_guild_chat(message: String) -> void:
    var clean_message := message.strip_edges()
    if clean_message.is_empty():
        return
    if _nakama_socket == null or _guild_channel_id.is_empty():
        guild_chat_action_result.emit("Masuk ke chat guild terlebih dahulu.")
        return
    var result: Variant = await _nakama_socket.write_chat_message_async(
        _guild_channel_id,
        {"text": clean_message.substr(0, 240)}
    )
    if _is_nakama_exception(result):
        guild_chat_action_result.emit("Pesan guild gagal dikirim: " + str(result.get_exception()))

func leave_online_guild_chat() -> void:
    if _nakama_socket != null and not _guild_channel_id.is_empty():
        await _nakama_socket.leave_chat_async(_guild_channel_id)
    _guild_channel_id = ""
    _guild_channel_group_id = ""

func _on_guild_chat_message(message: Variant) -> void:
    if str(_read_nakama_field(message, "channel_id")) != _guild_channel_id:
        return
    var content: Variant = JSON.parse_string(str(_read_nakama_field(message, "content")))
    if content is Dictionary:
        guild_chat_message_received.emit(
            str(_read_nakama_field(message, "username")),
            str(content.get("text", "")).substr(0, 240)
        )


# One-to-one direct messages use Nakama's DM channel type (1).
signal direct_message_received(sender: String, message: String)
signal direct_message_action_result(message: String)
var _direct_channel_id := ""
var _direct_recipient_id := ""

func open_direct_message(target_user_id: String) -> void:
    if _active_session == null or _nakama_socket == null:
        direct_message_action_result.emit("Hubungkan akun online terlebih dahulu.")
        return
    var target := target_user_id.strip_edges()
    if target.is_empty() or target == _user_id:
        direct_message_action_result.emit("ID penerima tidak valid.")
        return
    if not _direct_channel_id.is_empty():
        await close_direct_message()
    if not _nakama_socket.received_channel_message.is_connected(_on_direct_message):
        _nakama_socket.received_channel_message.connect(_on_direct_message)
    var result: Variant = await _nakama_socket.join_chat_async(target, 1, true, false)
    if _is_nakama_exception(result) or result == null:
        direct_message_action_result.emit("Gagal membuka pesan pribadi.")
        return
    _direct_channel_id = str(_read_nakama_field(result, "id"))
    if _direct_channel_id.is_empty():
        direct_message_action_result.emit("Server tidak memberikan ID kanal pesan.")
        return
    _direct_recipient_id = target
    direct_message_action_result.emit("Pesan pribadi siap.")

func send_direct_message(message: String) -> void:
    var clean := message.strip_edges()
    if clean.is_empty():
        return
    if _nakama_socket == null or _direct_channel_id.is_empty():
        direct_message_action_result.emit("Buka percakapan terlebih dahulu.")
        return
    var result: Variant = await _nakama_socket.write_chat_message_async(
        _direct_channel_id, {"text": clean.substr(0, 240)}
    )
    if _is_nakama_exception(result):
        direct_message_action_result.emit("Pesan pribadi gagal dikirim.")

func close_direct_message() -> void:
    if _nakama_socket != null and not _direct_channel_id.is_empty():
        await _nakama_socket.leave_chat_async(_direct_channel_id)
    _direct_channel_id = ""
    _direct_recipient_id = ""

func _on_direct_message(message: Variant) -> void:
    if str(_read_nakama_field(message, "channel_id")) != _direct_channel_id:
        return
    var content: Variant = JSON.parse_string(str(_read_nakama_field(message, "content")))
    if content is Dictionary:
        direct_message_received.emit(
            str(_read_nakama_field(message, "username")),
            str(content.get("text", "")).substr(0, 240)
        )


# Realtime four-player party using Nakama's native Party API.
signal party_updated(display_text: String)
signal party_action_result(message: String)
var _active_party_id := ""
var _active_party_name := "Party"
var _active_party_members: Array[String] = []

func _format_party_members() -> String:
    var member_lines := PackedStringArray()
    for member in _active_party_members:
        member_lines.append("• " + member)
    return "Party: %s\nID: %s\nAnggota (%d/4):\n%s" % [
        _active_party_name,
        _active_party_id,
        _active_party_members.size(),
        "\n".join(member_lines)
    ]

func _on_native_party_received(party: Variant) -> void:
    var party_id := str(_read_nakama_field(party, "party_id"))
    if party_id.is_empty():
        return
    _active_party_id = party_id
    _active_party_name = "Party Online"
    _active_party_members.clear()
    var presences: Variant = _read_nakama_field(party, "presences")
    if presences is Array:
        for presence in presences:
            var username := str(_read_nakama_field(presence, "username"))
            if username.is_empty():
                username = str(_read_nakama_field(presence, "user_id"))
            if not username.is_empty():
                _active_party_members.append(username)
    if _active_party_members.is_empty():
        _active_party_members.append(get_username())
    party_updated.emit(_format_party_members())

func _on_native_party_presence(event: Variant) -> void:
    if str(_read_nakama_field(event, "party_id")) != _active_party_id:
        return
    var joins: Variant = _read_nakama_field(event, "joins")
    if joins is Array:
        for presence in joins:
            var username := str(_read_nakama_field(presence, "username"))
            if not username.is_empty() and not _active_party_members.has(username):
                _active_party_members.append(username)
    var leaves: Variant = _read_nakama_field(event, "leaves")
    if leaves is Array:
        for presence in leaves:
            var username := str(_read_nakama_field(presence, "username"))
            _active_party_members.erase(username)
    party_updated.emit(_format_party_members())

func _on_native_party_closed(_event: Variant) -> void:
    _active_party_id = ""
    _active_party_members.clear()
    party_updated.emit("Party telah dibubarkan.")

func create_online_party(_party_name: String = "") -> void:
    if _active_session == null or _nakama_socket == null:
        party_action_result.emit("Login dan hubungkan ke dunia online terlebih dahulu.")
        return
    if not _active_party_id.is_empty():
        party_action_result.emit("Keluar dari party aktif sebelum membuat party baru.")
        return
    # max_size excludes the leader, so 3 gives a total of four players.
    var result: Variant = await _nakama_socket.create_party_async(true, 3)
    if _is_nakama_exception(result):
        party_action_result.emit("Gagal membuat party: " + str(result.get_exception()))
        return
    _on_native_party_received(result)
    party_action_result.emit("Party 4 pemain berhasil dibuat. Bagikan ID party kepada teman.")

func join_online_party(party_id: String) -> void:
    if _active_session == null or _nakama_socket == null:
        party_action_result.emit("Login dan hubungkan ke dunia online terlebih dahulu.")
        return
    var pid := party_id.strip_edges()
    if pid.is_empty():
        party_action_result.emit("Masukkan ID party.")
        return
    if not _active_party_id.is_empty() and _active_party_id != pid:
        await leave_online_party()
    var result: Variant = await _nakama_socket.join_party_async(pid)
    if _is_nakama_exception(result):
        party_action_result.emit("Gagal bergabung ke party: " + str(result.get_exception()))
        return
    _active_party_id = pid
    _active_party_name = "Party Online"
    party_action_result.emit("Permintaan bergabung party dikirim.")
    await refresh_online_party()

func refresh_online_party() -> void:
    if _active_party_id.is_empty():
        party_updated.emit("Belum ada party aktif.")
        return
    party_updated.emit(_format_party_members())

func get_active_party_id() -> String:
    return _active_party_id

func leave_online_party() -> void:
    if _nakama_socket == null or _active_party_id.is_empty():
        party_action_result.emit("Belum ada party aktif.")
        return
    var result: Variant = await _nakama_socket.leave_party_async(_active_party_id)
    if _is_nakama_exception(result):
        party_action_result.emit("Gagal keluar dari party: " + str(result.get_exception()))
        return
    _active_party_id = ""
    _active_party_members.clear()
    party_updated.emit("Berhasil keluar dari party.")

func close_online_party() -> void:
    if _nakama_socket == null or _active_party_id.is_empty():
        party_action_result.emit("Belum ada party aktif.")
        return
    var result: Variant = await _nakama_socket.close_party_async(_active_party_id)
    if _is_nakama_exception(result):
        party_action_result.emit("Gagal membubarkan party: " + str(result.get_exception()))
        return
    _active_party_id = ""
    _active_party_members.clear()
    party_updated.emit("Party berhasil dibubarkan.")
