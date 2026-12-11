import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    function to(view) {
        if (view != Context.appLauncher)
            Context.appLauncher.visible = false;

        if (view != Context.controlCenter)
            Context.controlCenter.visible = false;

        if (view != Context.shutdownMenu)
            Context.shutdownMenu.visible = false;

        if (view == Context.controlCenter || view == Context.shutdownMenu)
            Context.statusBar.visible = true;

        view.visible = true;
    }

    IpcHandler {
        function toggle() {
            if (!Context.controlCenter.visible)
                Navigate.to(Context.controlCenter);
            else
                Context.controlCenter.visible = false;
        }

        target: "controlCenter"
    }

    IpcHandler {
        function toggle() {
            statusBar.shouldBeVisible = !statusBar.shouldBeVisible;
            statusBar.visible = statusBar.shouldBeVisible;
        }

        target: "statusBar"
    }

    IpcHandler {
        function toggle() {
            if (!Context.appLauncher.visible)
                Navigate.to(Context.appLauncher);
            else
                Context.appLauncher.visible = false;
        }

        target: "appRunner"
    }

    IpcHandler {
        function toggle() {
            if (!Context.shutdownMenu.visible)
                Navigate.to(Context.shutdownMenu);
            else
                Context.shutdownMenu.visible = false;
        }

        target: "shutdownMenu"
    }

}
