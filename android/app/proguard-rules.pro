# SQLCipher uses reflection and JNI. Keep its implementation intact in release.
-keep class net.sqlcipher.** { *; }
-keep class net.sqlcipher.database.** { *; }
-dontwarn net.sqlcipher.**
