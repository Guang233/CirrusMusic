#include "desktop_lyrics_helper.h"

#include <QCursor>
#include <QRect>

#ifdef Q_OS_WIN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif

namespace cirrus::ui
{

DesktopLyricsHelper::DesktopLyricsHelper(QObject* parent) : QObject(parent) {}

void DesktopLyricsHelper::applyClickThrough(QWindow* window, bool clickThrough) const
{
    if (!window)
        return;

#ifdef Q_OS_WIN
    const auto hwnd = reinterpret_cast<HWND>(window->winId());
    if (!hwnd)
        return;
    LONG_PTR exStyle = GetWindowLongPtrW(hwnd, GWL_EXSTYLE);
    if (clickThrough)
        exStyle |= WS_EX_TRANSPARENT | WS_EX_NOACTIVATE;
    else
        exStyle &= ~(WS_EX_TRANSPARENT | WS_EX_NOACTIVATE);
    SetWindowLongPtrW(hwnd, GWL_EXSTYLE, exStyle);
    SetWindowPos(hwnd, HWND_TOPMOST, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_FRAMECHANGED);
#else
    window->setFlag(Qt::WindowTransparentForInput, clickThrough);
#endif
}

bool DesktopLyricsHelper::cursorInside(QWindow* window, int marginPx) const
{
    if (!window || !window->isVisible())
        return false;
    const QRect rect = window->geometry().adjusted(-marginPx, -marginPx, marginPx, marginPx);
    return rect.contains(QCursor::pos());
}

} // namespace cirrus::ui
