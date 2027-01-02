#pragma once

#include <QColor>
#include <QFont>
#include <QPainterPath>
#include <QQuickPaintedItem>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

#include <vector>

namespace cirrus::ui
{

// Outlined karaoke lyric renderer for the desktop lyrics overlay.
// Caches glyph outlines as QPainterPaths and supports:
// - single-layer crisp outline (classic/match) or fill-only (soft/none),
// - feathered gradient sweep fill or crisp clip sweep,
// - per-word float/scale animation and long-note breathing halo when word timings exist.
class OutlinedLyricItem : public QQuickPaintedItem
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(QVariantList words READ words WRITE setWords NOTIFY wordsChanged)
    Q_PROPERTY(double lineStartMs READ lineStartMs WRITE setLineStartMs NOTIFY lineStartMsChanged)
    Q_PROPERTY(double lineEndMs READ lineEndMs WRITE setLineEndMs NOTIFY lineEndMsChanged)
    Q_PROPERTY(double timeMs READ timeMs WRITE setTimeMs NOTIFY timeMsChanged)
    Q_PROPERTY(double progress READ progress WRITE setProgress NOTIFY progressChanged)
    Q_PROPERTY(QFont lyricFont READ lyricFont WRITE setLyricFont NOTIFY lyricFontChanged)
    Q_PROPERTY(double fontSize READ fontSize WRITE setFontSize NOTIFY fontSizeChanged)
    Q_PROPERTY(QString fontFamily READ fontFamily WRITE setFontFamily NOTIFY fontFamilyChanged)
    Q_PROPERTY(int fontWeight READ fontWeight WRITE setFontWeight NOTIFY fontWeightChanged)
    Q_PROPERTY(QColor textColor READ textColor WRITE setTextColor NOTIFY textColorChanged)
    Q_PROPERTY(QColor highlightColor READ highlightColor WRITE setHighlightColor NOTIFY
                   highlightColorChanged)
    Q_PROPERTY(QColor strokeColor READ strokeColor WRITE setStrokeColor NOTIFY strokeColorChanged)
    Q_PROPERTY(double strokeWidth READ strokeWidth WRITE setStrokeWidth NOTIFY strokeWidthChanged)
    Q_PROPERTY(bool sweepGlow READ sweepGlow WRITE setSweepGlow NOTIFY sweepGlowChanged)
    Q_PROPERTY(bool wordFloat READ wordFloat WRITE setWordFloat NOTIFY wordFloatChanged)
    Q_PROPERTY(bool wordGlow READ wordGlow WRITE setWordGlow NOTIFY wordGlowChanged)
    Q_PROPERTY(double maxWidth READ maxWidth WRITE setMaxWidth NOTIFY maxWidthChanged)

  public:
    explicit OutlinedLyricItem(QQuickItem* parent = nullptr);

    [[nodiscard]] QString text() const { return m_text; }
    void setText(const QString& text);

    [[nodiscard]] QVariantList words() const { return m_words; }
    void setWords(const QVariantList& words);

    [[nodiscard]] double lineStartMs() const { return m_lineStartMs; }
    void setLineStartMs(double ms);

    [[nodiscard]] double lineEndMs() const { return m_lineEndMs; }
    void setLineEndMs(double ms);

    [[nodiscard]] double timeMs() const { return m_timeMs; }
    void setTimeMs(double ms);

    [[nodiscard]] double progress() const { return m_progress; }
    void setProgress(double progress);

    [[nodiscard]] QFont lyricFont() const { return m_lyricFont; }
    void setLyricFont(const QFont& font);

    [[nodiscard]] double fontSize() const { return m_fontSize; }
    void setFontSize(double size);

    [[nodiscard]] QString fontFamily() const { return m_fontFamily; }
    void setFontFamily(const QString& family);

    [[nodiscard]] int fontWeight() const { return m_fontWeight; }
    void setFontWeight(int weight);

    [[nodiscard]] QColor textColor() const { return m_textColor; }
    void setTextColor(const QColor& color);

    [[nodiscard]] QColor highlightColor() const { return m_highlightColor; }
    void setHighlightColor(const QColor& color);

    [[nodiscard]] QColor strokeColor() const { return m_strokeColor; }
    void setStrokeColor(const QColor& color);

    [[nodiscard]] double strokeWidth() const { return m_strokeWidth; }
    void setStrokeWidth(double width);

    [[nodiscard]] bool sweepGlow() const { return m_sweepGlow; }
    void setSweepGlow(bool enabled);

    [[nodiscard]] bool wordFloat() const { return m_wordFloat; }
    void setWordFloat(bool enabled);

    [[nodiscard]] bool wordGlow() const { return m_wordGlow; }
    void setWordGlow(bool enabled);

    [[nodiscard]] double maxWidth() const { return m_maxWidth; }
    void setMaxWidth(double maxWidth);

    void paint(QPainter* painter) override;

  signals:
    void textChanged();
    void wordsChanged();
    void lineStartMsChanged();
    void lineEndMsChanged();
    void timeMsChanged();
    void progressChanged();
    void lyricFontChanged();
    void fontSizeChanged();
    void fontFamilyChanged();
    void fontWeightChanged();
    void textColorChanged();
    void highlightColorChanged();
    void strokeColorChanged();
    void strokeWidthChanged();
    void sweepGlowChanged();
    void wordFloatChanged();
    void wordGlowChanged();
    void maxWidthChanged();

  private:
    struct WordSegment {
        QPainterPath path;
        double x = 0.0;
        double width = 0.0;
        double startMs = 0.0;
        double endMs = 0.0;
        bool isSpace = false;
    };

    void invalidateLayout();
    void ensureLayout();
    [[nodiscard]] QFont buildFont() const;
    [[nodiscard]] bool useWordFloatPath() const;
    void paintWholeLine(QPainter* painter, double offsetX, double baselineY) const;
    void paintWordByWord(QPainter* painter, double startX, double baselineY) const;

    QString m_text;
    QVariantList m_words;
    double m_lineStartMs = 0.0;
    double m_lineEndMs = 0.0;
    double m_timeMs = 0.0;
    double m_progress = 0.0;
    QFont m_lyricFont;
    bool m_hasLyricFont = false;
    double m_fontSize = 36.0;
    QString m_fontFamily;
    int m_fontWeight = 700;
    QColor m_textColor{Qt::white};
    QColor m_highlightColor{0xFF, 0x5A, 0x5F};
    QColor m_strokeColor{0x10, 0x10, 0x14, 0xEB};
    double m_strokeWidth = 1.5;
    bool m_sweepGlow = true;
    bool m_wordFloat = true;
    bool m_wordGlow = true;
    double m_maxWidth = 860.0;

    bool m_layoutDirty = true;
    QPainterPath m_linePath;
    double m_lineWidth = 0.0;
    double m_ascent = 0.0;
    double m_descent = 0.0;
    double m_headroom = 0.0;
    std::vector<WordSegment> m_segments;
    double m_segmentsTotalWidth = 0.0;
};

} // namespace cirrus::ui
