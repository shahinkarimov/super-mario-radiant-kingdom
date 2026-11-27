#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <vector>

#include <mmsystem.h>

#include "win32_window.h"

// A window that hosts the Flutter view and native audio/window channels.
class FlutterWindow : public Win32Window {
 public:
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  struct WaveSlot {
    HWAVEOUT handle = nullptr;
    WAVEHDR header = {};
    std::vector<uint8_t> pcm;
    bool prepared = false;
  };

  void SetupNativeChannel();
  void PlaySfxPcm(const std::vector<uint8_t>& wav_bytes);
  void PlayBgmPcm(const std::vector<uint8_t>& wav_bytes);
  void StopBgm();
  void CleanupWaveSlot(WaveSlot& slot);
  void ToggleFullscreen();

  flutter::DartProject project_;
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;

  static constexpr size_t kSfxPoolSize = 6;
  WaveSlot sfx_slots_[kSfxPoolSize];
  size_t next_sfx_slot_ = 0;
  WaveSlot bgm_slot_;

  bool is_fullscreen_ = false;
  WINDOWPLACEMENT saved_placement_ = {sizeof(WINDOWPLACEMENT)};
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
