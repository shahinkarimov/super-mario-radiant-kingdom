#include "flutter_window.h"

#include <algorithm>
#include <cstring>
#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"

namespace {

constexpr uint32_t kSampleRate = 22050;
constexpr uint16_t kChannels = 1;
constexpr uint16_t kBitsPerSample = 16;
constexpr size_t kWavHeaderBytes = 44;

WAVEFORMATEX MakeWaveFormat() {
  WAVEFORMATEX wfx = {};
  wfx.wFormatTag = WAVE_FORMAT_PCM;
  wfx.nChannels = kChannels;
  wfx.nSamplesPerSec = kSampleRate;
  wfx.wBitsPerSample = kBitsPerSample;
  wfx.nBlockAlign = (kChannels * kBitsPerSample) / 8;
  wfx.nAvgBytesPerSec = kSampleRate * wfx.nBlockAlign;
  return wfx;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {
  StopBgm();
  for (auto& slot : sfx_slots_) {
    CleanupWaveSlot(slot);
  }
}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetupNativeChannel();
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();
  return true;
}

void FlutterWindow::SetupNativeChannel() {
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(),
      "super_mario_kingdom/native",
      &flutter::StandardMethodCodec::GetInstance());

  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const auto& method = call.method_name();
        if (method == "playSfx") {
          const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
          if (args) {
            auto it = args->find(flutter::EncodableValue("bytes"));
            if (it != args->end()) {
              if (const auto* bytes =
                      std::get_if<std::vector<uint8_t>>(&it->second)) {
                PlaySfxPcm(*bytes);
              }
            }
          }
          result->Success(flutter::EncodableValue(true));
        } else if (method == "playBgm") {
          const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
          if (args) {
            auto it = args->find(flutter::EncodableValue("bytes"));
            if (it != args->end()) {
              if (const auto* bytes =
                      std::get_if<std::vector<uint8_t>>(&it->second)) {
                PlayBgmPcm(*bytes);
              }
            }
          }
          result->Success(flutter::EncodableValue(true));
        } else if (method == "stopBgm") {
          StopBgm();
          result->Success(flutter::EncodableValue(true));
        } else if (method == "toggleFullscreen") {
          ToggleFullscreen();
          result->Success(flutter::EncodableValue(is_fullscreen_));
        } else if (method == "getSaveDir") {
          char* app_data = nullptr;
          size_t len = 0;
          std::string path;
          if (_dupenv_s(&app_data, &len, "APPDATA") == 0 && app_data != nullptr) {
            path = std::string(app_data) + "\\SuperMarioKingdom";
            free(app_data);
          }
          result->Success(flutter::EncodableValue(path));
        } else {
          result->NotImplemented();
        }
      });
}

void FlutterWindow::CleanupWaveSlot(WaveSlot& slot) {
  if (slot.handle != nullptr) {
    waveOutReset(slot.handle);
    if (slot.prepared) {
      waveOutUnprepareHeader(slot.handle, &slot.header, sizeof(WAVEHDR));
      slot.prepared = false;
    }
    waveOutClose(slot.handle);
    slot.handle = nullptr;
  }
  slot.pcm.clear();
  std::memset(&slot.header, 0, sizeof(WAVEHDR));
}

void FlutterWindow::PlaySfxPcm(const std::vector<uint8_t>& wav_bytes) {
  if (wav_bytes.size() <= kWavHeaderBytes) {
    return;
  }
  WaveSlot& slot = sfx_slots_[next_sfx_slot_];
  next_sfx_slot_ = (next_sfx_slot_ + 1) % kSfxPoolSize;
  CleanupWaveSlot(slot);

  slot.pcm.assign(wav_bytes.begin() + kWavHeaderBytes, wav_bytes.end());
  WAVEFORMATEX wfx = MakeWaveFormat();
  if (waveOutOpen(&slot.handle, WAVE_MAPPER, &wfx, 0, 0, CALLBACK_NULL) !=
      MMSYSERR_NOERROR) {
    slot.pcm.clear();
    return;
  }
  slot.header.lpData = reinterpret_cast<LPSTR>(slot.pcm.data());
  slot.header.dwBufferLength = static_cast<DWORD>(slot.pcm.size());
  if (waveOutPrepareHeader(slot.handle, &slot.header, sizeof(WAVEHDR)) !=
      MMSYSERR_NOERROR) {
    CleanupWaveSlot(slot);
    return;
  }
  slot.prepared = true;
  waveOutSetVolume(slot.handle, 0xCCCC'CCCC);
  waveOutWrite(slot.handle, &slot.header, sizeof(WAVEHDR));
}

void FlutterWindow::PlayBgmPcm(const std::vector<uint8_t>& wav_bytes) {
  if (wav_bytes.size() <= kWavHeaderBytes) {
    return;
  }
  StopBgm();

  bgm_slot_.pcm.assign(wav_bytes.begin() + kWavHeaderBytes, wav_bytes.end());
  WAVEFORMATEX wfx = MakeWaveFormat();
  if (waveOutOpen(&bgm_slot_.handle, WAVE_MAPPER, &wfx, 0, 0, CALLBACK_NULL) !=
      MMSYSERR_NOERROR) {
    bgm_slot_.pcm.clear();
    return;
  }
  bgm_slot_.header.lpData = reinterpret_cast<LPSTR>(bgm_slot_.pcm.data());
  bgm_slot_.header.dwBufferLength = static_cast<DWORD>(bgm_slot_.pcm.size());
  bgm_slot_.header.dwFlags = WHDR_BEGINLOOP | WHDR_ENDLOOP;
  bgm_slot_.header.dwLoops = 0xFFFFFFFF;
  if (waveOutPrepareHeader(bgm_slot_.handle, &bgm_slot_.header,
                           sizeof(WAVEHDR)) != MMSYSERR_NOERROR) {
    StopBgm();
    return;
  }
  bgm_slot_.prepared = true;
  waveOutSetVolume(bgm_slot_.handle, 0x7777'7777);
  waveOutWrite(bgm_slot_.handle, &bgm_slot_.header, sizeof(WAVEHDR));
}

void FlutterWindow::StopBgm() {
  CleanupWaveSlot(bgm_slot_);
}

void FlutterWindow::ToggleFullscreen() {
  HWND hwnd = GetHandle();
  if (!hwnd) return;
  DWORD style = static_cast<DWORD>(GetWindowLong(hwnd, GWL_STYLE));
  if (!is_fullscreen_) {
    MONITORINFO mi = {sizeof(MONITORINFO)};
    if (GetWindowPlacement(hwnd, &saved_placement_) &&
        GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTOPRIMARY),
                       &mi)) {
      SetWindowLong(hwnd, GWL_STYLE, style & ~WS_OVERLAPPEDWINDOW);
      SetWindowPos(hwnd, HWND_TOP, mi.rcMonitor.left, mi.rcMonitor.top,
                   mi.rcMonitor.right - mi.rcMonitor.left,
                   mi.rcMonitor.bottom - mi.rcMonitor.top,
                   SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
      is_fullscreen_ = true;
    }
  } else {
    SetWindowLong(hwnd, GWL_STYLE, style | WS_OVERLAPPEDWINDOW);
    SetWindowPlacement(hwnd, &saved_placement_);
    SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER |
                     SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
    is_fullscreen_ = false;
  }
}

void FlutterWindow::OnDestroy() {
  StopBgm();
  for (auto& slot : sfx_slots_) {
    CleanupWaveSlot(slot);
  }
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
