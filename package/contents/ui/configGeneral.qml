import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_refreshMin: refresh.value
    QQC2.SpinBox {
        id: refresh
        Kirigami.FormData.label: i18n("Refresh (minutes):")
        from: 1
        to: 60
    }
}
