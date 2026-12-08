# Android AAB derleme

1. Keystore üret (bir kez): `keytool -genkey -v -keystore release.keystore -alias fanstar -keyalg RSA -keysize 2048 -validity 10000`
2. GitHub repo Secrets: `ANDROID_KEYSTORE_BASE64` (`base64 -w0 release.keystore`), `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
3. Actions > "Android AAB" > Run workflow (veya `v1.0.0` etiketi at). Çıktı: `fanstar-aab` artifact'ı.
4. Play Console'a yükle. Her sürümde `godot_project/export_presets.cfg` içindeki `version/code` değerini artır.

Notlar: `package/unique_name` değerini kendi paket adınla değiştir. Workflow Godot 4.3 kullanır (project.godot ile aynı).
Yerelde denemek için: Godot 4.3 editöründe Project > Install Android Build Template, sonra Export > "Android AAB".
