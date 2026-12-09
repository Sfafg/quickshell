import QtQuick
import Quickshell
import qs.modules.launcher
import qs.modules.pillClock
import qs.modules.showBar
import qs.modules.shutdownMenu
import qs.services

// Dodać zakresy dla ustawień monitorów
// Dodać nawigacje klawiaturą przy nawigacji monitorów
Scope {
    ShowBar {
        Component.onCompleted: {
            console.log(Display.monitors.length);
        }
    }

    PillClock {
    }

    AppRunner {
    }

    Item {
        Component.onCompleted: {
            console.log(Wallpaper.currentWallpaper);
        }
    }

}
