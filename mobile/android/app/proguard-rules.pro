# WorkManager builds its Room database by reflection; R8 strips the constructor otherwise.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
