#pragma once
#include "automix/spectrum.h"
#include "domain/playback/playback_types.h"
#include <array>
#include <atomic>
#include <tuple>
#include <vector>

namespace cirrus::media
{
// Single writer (the sink callback), single reader (the engine's tick). One block each
// and one in transit: a slow reader misses frames but can never hold up the writer.
class AudioVisualizer final
{
  public:
    explicit AudioVisualizer(int sampleRate);

    // Owner thread. Starting a new capture invalidates even an in-flight callback.
    void setEnabled(bool on);
    [[nodiscard]] domain::PlaybackSpectrum take();

    // Audio thread. Read the generation before filling the sink's buffer; copy the final
    // interleaved stereo samples afterwards. No FFT, waiting, allocation or Qt calls here.
    [[nodiscard]] unsigned generation() const
    {
        return m_generation.load(std::memory_order_acquire);
    }
    void add(unsigned generation, const float* stereo, qsizetype frames);

  private:
    struct Block {
        unsigned generation = 0;
        std::vector<float> samples;
    };
    std::array<Block, 3> m_blocks;
    static constexpr unsigned kFresh = 4; // above the two bits of the block index
    std::atomic<unsigned> m_middle{1};
    std::atomic<unsigned> m_generation{0};
    // Writer only.
    unsigned m_write = 0;
    qsizetype m_filled = 0;
    // Reader only.
    unsigned m_read = 2;
    unsigned m_serial = 0;
    automix::Spectrum m_fft;
    std::vector<float> m_frame, m_power;
    std::array<int, std::tuple_size_v<domain::PlaybackSpectrum> + 1> m_edges{};
};
} // namespace cirrus::media
