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

        if (view.focusGrab !== undefined)
            view.focusGrab = true;

        view.visible = true;
    }

    function toggle(view) {
        if (!view.visible)
            Navigate.to(view);
        else
            view.visible = false;
    }

    IpcHandler {
        function toggle() {
            Navigate.toggle(Context.controlCenter);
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
            Navigate.toggle(Context.appLauncher);
        }

        target: "appRunner"
    }

    IpcHandler {
        function toggle() {
            Navigate.toggle(Context.shutdownMenu);
        }

        target: "shutdownMenu"
    }

}
