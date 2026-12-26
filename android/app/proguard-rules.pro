# Keep Flutter and MainActivity entry points intact for release R8 builds
-keep class com.openblast.openblast.MainActivity { *; }
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
