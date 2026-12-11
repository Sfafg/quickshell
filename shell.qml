import QtQuick
import Quickshell
import qs.modules.appLauncher
import qs.modules.pillClock
import qs.modules.showBar
import qs.modules.shutdownMenu
import qs.services

// Dodać zakresy dla ustawień monitorów
// Dodać nawigacje klawiaturą przy nawigacji monitorów
Scope {
    Component.onCompleted: {
        console.log(Navigate.id);
    }

    ShowBar {
    }

    PillClock {
    }

    AppLauncher {
    }

}
