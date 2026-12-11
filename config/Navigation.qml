import QtQuick
import Quickshell
pragma Singleton

Singleton {
    property int left: Qt.Key_H
    property int right: Qt.Key_L
    property int up: Qt.Key_K
    property int down: Qt.Key_J
    property int child: Qt.Key_Tab
    property int parent: Qt.Key_Escape
    property int select: Qt.Key_Return
    property int selectAlternative: Qt.Key_Space

    function handleKeys(event, navigationObject) {
        event.accepted = false;
        let handleKey = (field) => {
            if (navigationObject[field] === undefined)
                return ;

            if (navigationObject[field]() === undefined)
                event.accepted = true;

        };
        switch (event.key) {
        case Navigation.left:
            handleKey("left");
            break;
        case Navigation.right:
            handleKey("right");
            break;
        case Navigation.up:
            handleKey("up");
            break;
        case Navigation.down:
            handleKey("down");
            break;
        case Navigation.child:
            handleKey("child");
            break;
        case Navigation.parent:
            handleKey("parent");
            break;
        case Navigation.select:
            handleKey("select");
            break;
        case Navigation.selectAlternative:
            handleKey("selectAlternative");
            break;
        default:
            return ;
        }
    }

}
