# Aturan R8/ProGuard untuk build release News Reader.
#
# Flutter engine dan plugin (http, provider, cached_network_image,
# shared_preferences, url_launcher, intl) sudah membawa consumer rules
# masing-masing, jadi tidak perlu keep rule tambahan untuk aplikasi ini.
#
# Tambahkan rule di sini hanya jika ada class yang dipanggil lewat
# reflection/dynamic lookup (mis. model JSON dari library tertentu).
# Model JSON di proyek ini di-parse manual, jadi aman dari shrinking.
