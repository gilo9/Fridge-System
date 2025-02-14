# Smart Fridge R Us

### Authors: Mikhail Teslenko, Jay Ferrier, Lucas Chan and Giles Mwa

# Setup
## Internal
Required framework - `Flutter`. Recommended version is `3.27.1`. \
Android SDK & Command-line tools. Recommended: `Platform android-35, build-tools 35.0.0`.

## External
MySQL database must be running on an open server. \
Pass the Database IP via Dart defines during run/build like this: \
`flutter run --dart-define=DB_IP=172.0.0.1` \
Change `172.0.0.1` with your server open IP. \
The application will be trying to connect to port `3306`. \
Recommended MySQL version is `9.2.0`.

### Database setup
MySQL database should have a schema - `smart_fr_db`. \
MySQL root password - `root`. \
MySQL tables should be taken from [`db_support/tables.sql`](db_support/tables.sql). \
For additional support with quick db setup withing 5 mins using `docker` look into [`db_support/docker_setup.sh`](db_support/docker_setup.sh).

## Recommended
`Visual Studio Code` with `Flutter` Extension, \
Git.

# Build
## General Setup
`flutter pub get` - get the Flutter packages. \
It will be done automatically anyway during `build/run` but recommended to be done prior to them.

## Platform independent
### Debug on a connected device/emulator
`flutter run --dart-define=DB_IP=DatabaseServerIP`. \
This command will launch a debug version on a conneted device.

## Android
### Build .apk file for destribution
`flutter build apk --release --dart-define=DB_IP=DatabaseServerIP`. \
This command would build `.apk` file with `release` build. \
`release` build prioritises memory and performance, but migth take a while to build.

# Tests
## Database test
`flutter test --dart-define=DB_IP=DatabaseServerIP test/smart_database_test.dart`. \
Pre-condition: Database must be setup, but empty. When not empty, some tests will not pass.

## Integration test
`flutter test --dart-define=DB_IP=172.16.17.156 test/integration_tests.dart`.