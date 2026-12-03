# Room creates each generated database class by reflection. Android Gradle
# Plugin 9's R8 drops the no-argument constructor unless a rule names it, and
# the rule bundled with the old room-runtime that WorkManager pulls in (through
# google_mobile_ads) doesn't. Without this the app crashes at launch with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { void <init>(); }
