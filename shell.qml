import QtQuick
import Quickshell
import qs.modules.launcher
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

    Bar {
    }

    AppRunner {
    }

    Item {
        Component.onCompleted: {
            console.log(Wallpaper.currentWallpaper);
        }
    }

    NotifyWindow {
    }

}
