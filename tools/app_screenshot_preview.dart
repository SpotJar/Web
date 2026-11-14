// Copy into app-spotjar/lib/website_preview.dart and run with flutter run.
// Genuine app screens backed by disposable snapshots of the simulator data.
// All stored places/photos remain visible. No writes to the normal database.
import 'dart:io';
import 'package:spotjar/data/repositories/location/location_repository.dart';
import 'package:spotjar/data/repositories/location/location_repository_fake.dart';
import 'package:spotjar/utils/geo.dart';
import 'package:flutter/material.dart';
import 'package:spotjar/data/repositories/shared_trip/shared_trip_photos.dart';
import 'package:spotjar/data/services/photo_storage/shared_photo_cache_service.dart';
import 'package:spotjar/data/services/database/app_database.dart';
import 'package:spotjar/data/services/photo_storage/photo_storage_service.dart';
import 'package:provider/provider.dart';
import 'package:spotjar/config/dependencies.dart';
import 'package:spotjar/main.dart';
import 'package:spotjar/utils/result.dart';
import 'package:spotjar/data/model/auth_user.dart';
import 'package:spotjar/data/repositories/onboarding/onboarding_repository.dart';
import 'package:spotjar/data/repositories/onboarding/onboarding_repository_fake.dart';
import 'package:spotjar/data/repositories/account/account_repository.dart';
import 'package:spotjar/data/repositories/account/account_repository_fake.dart';
import 'package:spotjar/data/repositories/place/place_repository.dart';
import 'package:spotjar/data/repositories/place/place_repository_fake.dart';
import 'package:spotjar/data/repositories/trip/trip_repository.dart';
import 'package:spotjar/data/repositories/trip/trip_repository_fake.dart';
import 'package:spotjar/data/repositories/settings/settings_repository.dart';
import 'package:spotjar/data/repositories/settings/settings_repository_fake.dart';
import 'package:spotjar/data/repositories/shared_trip/shared_trip_repository.dart';
import 'package:spotjar/data/repositories/shared_trip/shared_trip_repository_fake.dart';
import 'package:spotjar/data/services/account/auth_service_fake.dart';
import 'package:spotjar/data/services/shared_trip/shared_trip_service_memory.dart';
import 'package:spotjar/domain/models/app_settings.dart';
import 'package:spotjar/domain/models/place.dart';
import 'package:spotjar/domain/models/trip.dart';
import 'package:spotjar/domain/models/spot_swipe.dart';

Future<void> main() async {
  await configureApp();
  const de = bool.fromEnvironment('SCREENSHOTS_DE', defaultValue: true);
  // Read the existing simulator data once, then close the database. All UI
  // actions below operate on disposable memory copies, including group votes.
  final database = AppDatabase();
  const photoStorage = PhotoStorageService();
  final rows = await database.select(database.places).get();
  final spots = <Place>[
    for (final row in rows)
      if (row.deletedAt == null)
        Place(
          id: row.id,
          name: row.name,
          source: row.source,
          savedAt: row.savedAt,
          enrichmentStatus: row.enrichmentStatus,
          latitude: row.latitude,
          longitude: row.longitude,
          city: row.city,
          country: row.country,
          categoryId: row.categoryId,
          note: row.note,
          isFavorite: row.isFavorite,
          isMustSee: row.isMustSee,
          visitedAt: row.visitedAt,
          photoPath: row.photoPath,
        ),
  ];
  if (spots.isEmpty) {
    await database.close();
    throw StateError('No saved spots. Open the normal app with your data first.');
  }
  final tripRows = await database.select(database.trips).get();
  final entryRows = await database.select(database.tripEntries).get();
  final savedTrips = <Trip>[
    for (final row in tripRows)
      if (row.deletedAt == null)
        Trip(
          id: row.id,
          name: row.name,
          regionName: row.regionName,
          dayCount: row.dayCount,
          radiusKm: row.radiusKm,
          createdAt: row.createdAt,
          regionLatitude: row.regionLatitude,
          regionLongitude: row.regionLongitude,
          photoPath: row.photoPath,
        ),
  ];
  final savedEntries = <TripEntry>[
    for (final row in entryRows)
      TripEntry(
        id: row.id,
        tripId: row.tripId,
        placeId: row.placeId,
        sortOrder: row.sortOrder,
        dayIndex: row.dayIndex,
        isBackup: row.isBackup,
        label: row.label,
      ),
  ];
  await database.close();
  final paths = <String, String>{
    for (final spot in spots)
      if (spot.photoPath != null)
        spot.photoPath!: await photoStorage.resolvePath(spot.photoPath!),
  };
  for (final row in tripRows) {
    if (row.photoPath != null) {
      paths[row.photoPath!] = await photoStorage.resolvePath(row.photoPath!);
    }
  }
  final places = ScreenshotPlaces(spots, paths);
  final kyoto = savedTrips.firstWhere((t) => t.regionName.contains('Kyoto'));
  final voting = kyoto.copyWith(
    id: 'website-swipe-preview',
    name: de ? 'Gemeinsam nach Kyoto' : 'Kyoto with the crew',
  );
  final entries = <TripEntry>[
    ...savedEntries,
    for (final (i, entry) in savedEntries
        .where((e) => e.tripId == kyoto.id && e.placeId != null)
        .indexed)
      entry.copyWith(
        id: 'website-vote-$i',
        tripId: voting.id,
        isBackup: true,
        dayIndex: null,
        sortOrder: i,
      ),
  ];
  final trips = TripRepositoryFake(
    initialTrips: [...savedTrips, voting],
    initialEntries: entries,
  );
  const anna = AuthUser(
    uid: 'demo-anna',
    providerId: 'google.com',
    displayName: 'Anna',
  );
  final auth = AuthServiceFake(signedInAs: anna, user: anna);
  final server = SharedTripServiceMemory();
  final cacheDirectory = await Directory.systemTemp.createTemp('spotjar-preview-');
  final shared = SharedTripRepositoryFake(
    auth: auth,
    service: server,
    photos: (service) => SharedTripPhotos(
      service: service,
      photoStorage: photoStorage,
      cache: SharedPhotoCacheService(baseDirectory: () async => cacheDirectory),
    ),
  );
  final group = (await shared.shareTrip(
    trip: voting,
    entries: entries.where((e) => e.tripId == voting.id).toList(),
    places: {for (final p in spots) p.id: p},
  )).valueOrNull!;
  final ben = SharedTripRepositoryFake(
    service: server,
    auth: AuthServiceFake(
      signedInAs: const AuthUser(
        uid: 'demo-ben',
        providerId: 'apple.com',
        displayName: 'Ben',
      ),
    ),
  );
  await ben.joinTrip(group.inviteCode);
  await shared.setSwipePhase(voting.id, SpotSwipePhase.collect);
  await shared.setSwipePhase(voting.id, SpotSwipePhase.vote);
  runApp(
    MainApp(
      providers: [
        ...providersFake,
        Provider<LocationRepository>.value(
          value: LocationRepositoryFake(location: const LatLng(48.2082, 16.3738)),
        ),
        Provider<OnboardingRepository>.value(
          value: OnboardingRepositoryFake(completed: true),
        ),
        Provider<PlaceRepository>.value(value: places),
        Provider<TripRepository>.value(value: trips),
        Provider<AccountRepository>.value(value: AccountRepositoryFake(auth)),
        Provider<SharedTripRepository>.value(value: shared),
        Provider<SettingsRepository>.value(
          value: SettingsRepositoryFake(
            initialSettings: AppSettings(
              language: de ? AppLanguage.german : AppLanguage.english,
              themeMode: AppThemeMode.light,
            ),
          ),
        ),
      ],
    ),
  );
}

// The fake repository normally treats filenames as paths. Resolve only this
// read-only snapshot's filenames to their existing simulator image files.
class ScreenshotPlaces extends PlaceRepositoryFake {
  ScreenshotPlaces(List<Place> spots, this.paths) : super(initialPlaces: spots);
  final Map<String, String> paths;
  @override
  Future<Result<String>> resolvePhotoPath(String name) async =>
      Result.ok(paths[name] ?? name);
}
