#include "desktop_lyrics_item.h"

#include <QFontMetricsF>
#include <QLinearGradient>
#include <QPainter>
#include <QPen>
#include <QVariantMap>

#include <algorithm>
#include <cmath>
#include <numbers>

namespace cirrus::ui
{

namespace
{

constexpr int kMaxWordFloatSegments = 64;
constexpr double kLongNoteThresholdMs = 650.0;
constexpr double kSettleDurationMs = 240.0;

} // namespace

OutlinedLyricItem::OutlinedLyricItem(QQuickItem* parent) : QQuickPaintedItem(parent)
{
    setRenderTarget(QQuickPaintedItem::Image);
    setAntialiasing(true);
    setOpaquePainting(false);
}

void OutlinedLyricItem::setText(const QString& text)
{
    if (m_text == text)
        return;
    m_text = text;
    invalidateLayout();
    emit textChanged();
}

void OutlinedLyricItem::setWords(const QVariantList& words)
{
    m_words = words;
    invalidateLayout();
    emit wordsChanged();
}

void OutlinedLyricItem::setLineStartMs(double ms)
{
    if (qFuzzyCompare(m_lineStartMs, ms))
        return;
    m_lineStartMs = ms;
    emit lineStartMsChanged();
    update();
}

void OutlinedLyricItem::setLineEndMs(double ms)
{
    if (qFuzzyCompare(m_lineEndMs, ms))
        return;
    m_lineEndMs = ms;
    emit lineEndMsChanged();
    update();
}

void OutlinedLyricItem::setTimeMs(double ms)
{
    if (qFuzzyCompare(m_timeMs, ms))
        return;
    m_timeMs = ms;
    emit timeMsChanged();
    if (useWordFloatPath())
        update();
}

void OutlinedLyricItem::setProgress(double progress)
{
    const double clamped = std::clamp(progress, 0.0, 1.0);
    if (qFuzzyCompare(m_progress, clamped))
        return;
    m_progress = clamped;
    emit progressChanged();
    update();
}

void OutlinedLyricItem::setLyricFont(const QFont& font)
{
    if (m_hasLyricFont && m_lyricFont == font)
        return;
    m_lyricFont = font;
    m_hasLyricFont = true;
    invalidateLayout();
    emit lyricFontChanged();
}

void OutlinedLyricItem::setFontSize(double size)
{
    const double clamped = std::clamp(size, 12.0, 96.0);
    if (qFuzzyCompare(m_fontSize, clamped))
        return;
    m_fontSize = clamped;
    invalidateLayout();
    emit fontSizeChanged();
}

void OutlinedLyricItem::setFontFamily(const QString& family)
{
    if (m_fontFamily == family)
        return;
    m_fontFamily = family;
    invalidateLayout();
    emit fontFamilyChanged();
}

void OutlinedLyricItem::setFontWeight(int weight)
{
    const int clamped = std::clamp(weight, 100, 900);
    if (m_fontWeight == clamped)
        return;
    m_fontWeight = clamped;
    invalidateLayout();
    emit fontWeightChanged();
}

void OutlinedLyricItem::setTextColor(const QColor& color)
{
    if (m_textColor == color)
        return;
    m_textColor = color;
    emit textColorChanged();
    update();
}

void OutlinedLyricItem::setHighlightColor(const QColor& color)
{
    if (m_highlightColor == color)
        return;
    m_highlightColor = color;
    emit highlightColorChanged();
    update();
}

void OutlinedLyricItem::setStrokeColor(const QColor& color)
{
    if (m_strokeColor == color)
        return;
    m_strokeColor = color;
    emit strokeColorChanged();
    update();
}

void OutlinedLyricItem::setStrokeWidth(double width)
{
    const double clamped = std::clamp(width, 0.0, 6.0);
    if (qFuzzyCompare(m_strokeWidth, clamped))
        return;
    m_strokeWidth = clamped;
    invalidateLayout();
    emit strokeWidthChanged();
}

void OutlinedLyricItem::setSweepGlow(bool enabled)
{
    if (m_sweepGlow == enabled)
        return;
    m_sweepGlow = enabled;
    emit sweepGlowChanged();
    update();
}

void OutlinedLyricItem::setWordFloat(bool enabled)
{
    if (m_wordFloat == enabled)
        return;
    m_wordFloat = enabled;
    invalidateLayout();
    emit wordFloatChanged();
}

void OutlinedLyricItem::setWordGlow(bool enabled)
{
    if (m_wordGlow == enabled)
        return;
    m_wordGlow = enabled;
    emit wordGlowChanged();
    update();
}

void OutlinedLyricItem::setMaxWidth(double maxWidth)
{
    const double clamped = std::max(120.0, maxWidth);
    if (qFuzzyCompare(m_maxWidth, clamped))
        return;
    m_maxWidth = clamped;
    invalidateLayout();
    emit maxWidthChanged();
}

QFont OutlinedLyricItem::buildFont() const
{
    if (m_hasLyricFont) {
        QFont font = m_lyricFont;
        font.setStyleStrategy(QFont::PreferAntialias);
        return font;
    }
    QFont font;
    if (!m_fontFamily.isEmpty())
        font.setFamily(m_fontFamily);
    font.setPixelSize(std::max(12, static_cast<int>(std::lround(m_fontSize))));
    font.setWeight(static_cast<QFont::Weight>(m_fontWeight));
    font.setStyleStrategy(QFont::PreferAntialias);
    return font;
}

void OutlinedLyricItem::invalidateLayout()
{
    m_layoutDirty = true;
    ensureLayout();
    update();
}

void OutlinedLyricItem::ensureLayout()
{
    if (!m_layoutDirty)
        return;
    m_layoutDirty = false;

    m_linePath = QPainterPath();
    m_segments.clear();
    m_lineWidth = 0.0;
    m_segmentsTotalWidth = 0.0;

    const QFont font = buildFont();
    const QFontMetricsF metrics(font);
    m_ascent = metrics.ascent();
    m_descent = metrics.descent();
    m_headroom = m_wordFloat ? std::ceil(m_fontSize * 0.22) + 4.0 : 4.0;

    const double padX = std::ceil(m_strokeWidth * 2.0) + 12.0;
    const double padBottom = std::ceil(m_strokeWidth * 2.0) + 8.0;

    if (m_text.isEmpty()) {
        setImplicitSize(0.0, m_headroom + m_ascent + m_descent + padBottom);
        return;
    }

    // Whole-line path (elided if wider than maxWidth).
    const QString shown = metrics.horizontalAdvance(m_text) > m_maxWidth
                              ? metrics.elidedText(m_text, Qt::ElideRight, m_maxWidth)
                              : m_text;
    m_linePath.addText(0.0, 0.0, font, shown);
    m_lineWidth = metrics.horizontalAdvance(shown);

    // Per-word segments when word timings are present and reasonable in count.
    if (m_wordFloat && !m_words.isEmpty() && m_words.size() <= kMaxWordFloatSegments) {
        double cursorX = 0.0;
        m_segments.reserve(static_cast<size_t>(m_words.size()));
        for (const QVariant& item : m_words) {
            const QVariantMap map = item.toMap();
            const QString wordText = map.value(QStringLiteral("text")).toString();
            if (wordText.isEmpty())
                continue;
            WordSegment seg;
            seg.x = cursorX;
            seg.width = metrics.horizontalAdvance(wordText);
            seg.startMs = map.value(QStringLiteral("startMs")).toDouble();
            seg.endMs = map.value(QStringLiteral("endMs")).toDouble();
            seg.isSpace = wordText.trimmed().isEmpty();
            if (!seg.isSpace)
                seg.path.addText(0.0, 0.0, font, wordText);
            cursorX += seg.width;
            m_segments.push_back(std::move(seg));
        }
        m_segmentsTotalWidth = cursorX;
    }

    const double contentWidth =
        useWordFloatPath() ? m_segmentsTotalWidth : std::min(m_lineWidth, m_maxWidth);
    setImplicitSize(contentWidth + padX * 2.0, m_headroom + m_ascent + m_descent + padBottom);
}

bool OutlinedLyricItem::useWordFloatPath() const
{
    return m_wordFloat && !m_segments.empty() && m_segmentsTotalWidth > 0.0 &&
           m_segmentsTotalWidth <= m_maxWidth;
}

void OutlinedLyricItem::paint(QPainter* painter)
{
    ensureLayout();
    if (m_text.isEmpty() || width() <= 0.0 || height() <= 0.0)
        return;

    painter->setRenderHints(QPainter::Antialiasing | QPainter::TextAntialiasing);

    const double baselineY = m_headroom + m_ascent;
    if (useWordFloatPath()) {
        const double startX = (width() - m_segmentsTotalWidth) * 0.5;
        paintWordByWord(painter, startX, baselineY);
    } else {
        const double startX = (width() - m_lineWidth) * 0.5;
        paintWholeLine(painter, startX, baselineY);
    }
}

void OutlinedLyricItem::paintWholeLine(QPainter* painter, double offsetX, double baselineY) const
{
    painter->save();
    painter->translate(offsetX, baselineY);

    // 1. Single-layer crisp outline.
    if (m_strokeWidth > 0.0 && m_strokeColor.alpha() > 0) {
        QPen pen(m_strokeColor, m_strokeWidth * 2.0, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
        painter->strokePath(m_linePath, pen);
    }

    // 2. Base unsung fill.
    painter->fillPath(m_linePath, m_textColor);

    // 3. Sung highlight sweep.
    if (m_progress > 0.0005 && m_lineWidth > 0.0) {
        if (m_progress >= 0.9995) {
            painter->fillPath(m_linePath, m_highlightColor);
        } else if (m_sweepGlow) {
            const double feather = std::clamp(m_fontSize * 0.65, 16.0, m_lineWidth * 0.35);
            const double sweepX = m_lineWidth * m_progress;
            const double leadX = sweepX - feather * 0.5;
            const double trailX = sweepX + feather * 0.5;
            QLinearGradient grad(leadX, 0.0, trailX, 0.0);
            grad.setColorAt(0.0, m_highlightColor);
            QColor transparent = m_highlightColor;
            transparent.setAlpha(0);
            grad.setColorAt(1.0, transparent);
            painter->fillPath(m_linePath, grad);
        } else {
            painter->save();
            painter->setClipRect(QRectF(-m_strokeWidth * 2.0, -m_ascent - 16.0,
                                        m_lineWidth * m_progress + m_strokeWidth * 2.0,
                                        m_ascent + m_descent + 32.0));
            painter->fillPath(m_linePath, m_highlightColor);
            painter->restore();
        }
    }

    painter->restore();
}

void OutlinedLyricItem::paintWordByWord(QPainter* painter, double startX, double baselineY) const
{
    const double maxLift = std::clamp(m_fontSize * 0.125, 3.0, 7.0);
    const double pi = std::numbers::pi;

    for (const WordSegment& seg : m_segments) {
        if (seg.isSpace || seg.path.isEmpty())
            continue;

        const double duration = std::max(1.0, seg.endMs - seg.startMs);
        double wordProg = 0.0;
        if (m_timeMs >= seg.endMs)
            wordProg = 1.0;
        else if (m_timeMs > seg.startMs)
            wordProg = std::clamp((m_timeMs - seg.startMs) / duration, 0.0, 1.0);

        // Smooth lift + subtle scale while singing, then settle back smoothly.
        double liftFactor = 0.0;
        if (wordProg > 0.0 && wordProg < 1.0) {
            liftFactor = std::sin(wordProg * pi);
        } else if (m_timeMs >= seg.endMs && m_timeMs < seg.endMs + kSettleDurationMs) {
            const double settleT = (m_timeMs - seg.endMs) / kSettleDurationMs;
            liftFactor = 0.25 * (1.0 - settleT) * (1.0 - settleT);
        }

        const double liftY = -maxLift * liftFactor;
        const double scale = 1.0 + 0.065 * liftFactor;

        painter->save();
        const double cx = startX + seg.x + seg.width * 0.5;
        painter->translate(cx, baselineY + liftY);
        if (scale > 1.0005)
            painter->scale(scale, scale);
        painter->translate(-seg.width * 0.5, 0.0);

        // Long-note breathing halo behind the word.
        if (m_wordGlow && duration >= kLongNoteThresholdMs && wordProg > 0.05 && wordProg < 0.98) {
            const double breath = 0.45 + 0.55 * std::sin((m_timeMs - seg.startMs) * 0.011);
            QColor halo = m_highlightColor;
            halo.setAlphaF(static_cast<float>(0.36 * breath));
            QPen haloPen(halo, std::max(3.5, m_fontSize * 0.14), Qt::SolidLine, Qt::RoundCap,
                         Qt::RoundJoin);
            painter->strokePath(seg.path, haloPen);
        }

        // Single-layer crisp outline.
        if (m_strokeWidth > 0.0 && m_strokeColor.alpha() > 0) {
            QPen pen(m_strokeColor, m_strokeWidth * 2.0, Qt::SolidLine, Qt::RoundCap,
                     Qt::RoundJoin);
            painter->strokePath(seg.path, pen);
        }

        // Base unsung fill.
        painter->fillPath(seg.path, m_textColor);

        // Highlight fill for this word.
        if (wordProg >= 0.9995) {
            painter->fillPath(seg.path, m_highlightColor);
        } else if (wordProg > 0.0005 && seg.width > 0.0) {
            if (m_sweepGlow) {
                const double feather = std::clamp(m_fontSize * 0.45, 10.0, seg.width * 0.65);
                const double sweepX = seg.width * wordProg;
                QLinearGradient grad(sweepX - feather * 0.5, 0.0, sweepX + feather * 0.5, 0.0);
                grad.setColorAt(0.0, m_highlightColor);
                QColor transparent = m_highlightColor;
                transparent.setAlpha(0);
                grad.setColorAt(1.0, transparent);
                painter->fillPath(seg.path, grad);
            } else {
                painter->save();
                painter->setClipRect(QRectF(-m_strokeWidth * 2.0, -m_ascent - 16.0,
                                            seg.width * wordProg + m_strokeWidth * 2.0,
                                            m_ascent + m_descent + 32.0));
                painter->fillPath(seg.path, m_highlightColor);
                painter->restore();
            }
        }

        painter->restore();
    }
}

} // namespace cirrus::ui
