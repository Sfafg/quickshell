import QtQuick
import Quickshell
import qs.modules.appLauncher
import qs.modules.pillClock
import qs.modules.showBar
import qs.modules.shutdownMenu
import qs.services

// Dodać zakresy dla ustawień monitorów
// Jak się przełącza na inny workspace (taki który nie jest otworzony) podczas gdy view jest otwarte to traci focus
Scope {
    Component.onCompleted: {
        console.log(Navigate.id);
        console.log(MonitorsConfig.id);
    }

    ShowBar {
    }

    PillClock {
    }

    AppLauncher {
    }

}
