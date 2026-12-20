# Release-build fix: R8 was removing the no-arg constructor of WorkManager's
# Room database, which the Sign3 SDK's startup initializer creates by reflection
# (crash: NoSuchMethodException androidx.work.impl.WorkDatabase_Impl.<init>).
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
