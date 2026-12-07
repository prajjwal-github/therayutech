App launcher icon
=================

Export the Therayu logo from "Therayu Icon.pdf" as a 1024 x 1024 PNG
(transparent or solid background) and save it here as:

    app_icon.png

Then generate all launcher icons (Android + iOS, incl. adaptive):

    flutter pub get
    dart run flutter_launcher_icons

Config lives in pubspec.yaml under `flutter_launcher_icons:`.
