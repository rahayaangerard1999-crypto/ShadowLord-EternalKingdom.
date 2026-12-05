extends Node
## Nakama REST authentication bootstrap. Uses only the public client API key.
## The API key is not an admin credential; never place admin/database secrets here.

signal authentication_succeeded(user_id: String, username: String)
signal authentication_failed(message: String)
signal session_restored(user_id: String)

const DEFAULT_HOST := "127.0.0.1"
const DEFAULT_PORT := 7350
const CLIENT_API_KEY := "defaultkey"
const SESSION_PATH := "user://nakama_session.cfg"

var server_host := DEFAULT_HOST
var server_port := DEFAULT_PORT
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

func configure_server(host: String, port: int = DEFAULT_PORT) -> void:
    var clean_host := host.strip_edges()
    if clean_host.is_empty():
        authentication_failed.emit("Alamat server belum diisi.")
        return
    server_host = clean_host
    server_port = port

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
    var url := "http://%s:%d/v2/account/authenticate/email%s" % [server_host, server_port, query]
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
