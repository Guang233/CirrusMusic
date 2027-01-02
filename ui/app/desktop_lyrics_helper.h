#pragma once

#include <QObject>
#include <QWindow>
#include <QtQml/qqmlregistration.h>

namespace cirrus::ui
{

// Platform window helpers for the desktop lyrics overlay:
// - native click-through toggle (WS_EX_TRANSPARENT on Windows, WindowTransparentForInput elsewhere)
// - global cursor hit-testing while click-through is enabled so a tiny unlock handle can appear.
class DesktopLyricsHelper : public QObject
{
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit DesktopLyricsHelper(QObject* parent = nullptr);

    Q_INVOKABLE void applyClickThrough(QWindow* window, bool clickThrough) const;
    Q_INVOKABLE bool cursorInside(QWindow* window, int marginPx = 0) const;
};

} // namespace cirrus::ui
