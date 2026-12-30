pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    // Suggested default (Douis, Djelfa, Algeria). Only a saved
    // weather-location.json overrides these; edits in Mando save to that file,
    // so a new install starts with this suggestion and every user can change it.
    property string name: "Douis"
    property string province: "Djelfa"
    property string country: "Algeria"
    property string lat: "34.3666"
    property string lon: "2.7022"

    // A manual location only takes effect once valid coordinates are set
    readonly property bool hasCoords: isCoordinate(lat) && isCoordinate(lon)
    readonly property bool isSet: name !== "" || province !== "" || country !== "" || lat !== "" || lon !== ""

    function isCoordinate(value: string): bool {
        return value.trim() !== "" && Number.isFinite(Number(value))
    }

    function save(): void {
        storage.setText(JSON.stringify({
            "name": name,
            "province": province,
            "country": country,
            "lat": lat,
            "lon": lon
        }, null, 2));
    }

    function clear(): void {
        name = "";
        province = "";
        country = "";
        lat = "";
        lon = "";
        save();
    }

    FileView {
        id: storage

        printErrors: false
        path: `${Paths.config}/weather-location.json`

        onLoaded: {
            try {
                const data = JSON.parse(text());
                root.name = data.name ?? "";
                root.province = data.province ?? "";
                root.country = data.country ?? "";
                root.lat = data.lat ?? "";
                root.lon = data.lon ?? "";
            } catch (error) {
                console.warn(lc, `Unable to parse weather location file: ${error}`);
            }
        }

        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound) {
                // No saved location yet: keep the suggested default above.
                // An explicit "Use automatic location" saves an empty file,
                // which onLoaded then applies, so clearing still persists.
                return;
            }
            console.warn(lc, `Unable to load weather location: ${err}`);
        }
    }

    LoggingCategory {
        id: lc

        name: "sentaku.qml.services.weatherlocation"
        defaultLogLevel: LoggingCategory.Info
    }
}
