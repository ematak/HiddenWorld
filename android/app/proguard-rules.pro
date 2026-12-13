# The ads SDK uses WorkManager, whose Room database is created by reflection;
# R8 would strip the generated class and the app would crash at start.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
